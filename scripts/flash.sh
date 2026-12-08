#!/bin/bash
# Compile le firmware sur GitHub Actions et le flashe sur le Kyria.
#
# Usage : scripts/flash.sh [dongle|left|right|all]...   (défaut : dongle)
#
#   1. Vérifie que le commit courant est poussé, propose de le pousser sinon.
#   2. Attend la fin du build GitHub de ce commit.
#   3. Télécharge les firmwares.
#   4. Pour chaque cible, attend la carte en mode bootloader et y copie son .uf2.
#
# Un changement de keymap ne demande que le dongle. Les moitiés ne sont à
# reflasher que si leur matériel (build.yaml) ou la version de ZMK change.

set -euo pipefail

WORKFLOW=build.yml

die() { echo "Erreur : $*" >&2; exit 1; }
ask() { # ask "question" -> 0 si oui
    local reply
    read -r -p "$1 [o/N] " reply </dev/tty
    [[ $reply =~ ^[oOyY] ]]
}

cd "$(git rev-parse --show-toplevel)"
command -v gh >/dev/null || die "gh (GitHub CLI) est requis."

# --- Cibles ---------------------------------------------------------------
[ $# -eq 0 ] && set -- dongle
targets=()
for t in "$@"; do
    case $t in
        dongle | left | right) targets+=("$t") ;;
        all) targets+=(dongle left right) ;;
        *) die "cible inconnue « $t » (dongle, left, right ou all)." ;;
    esac
done

# --- Commit poussé ? ------------------------------------------------------
git fetch --quiet
upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null) ||
    die "la branche courante n'a pas de branche distante."

if [ -n "$(git status --porcelain)" ]; then
    echo "Attention : des modifications ne sont pas commitées, elles ne seront pas dans le firmware."
    ask "Continuer quand même ?" || exit 1
fi

read -r ahead behind < <(git rev-list --left-right --count "HEAD...$upstream")
[ "$behind" -eq 0 ] || die "$behind commit(s) de retard sur $upstream : fais d'abord un git pull."
if [ "$ahead" -gt 0 ]; then
    git log --oneline "$upstream..HEAD"
    ask "Pousser ce(s) $ahead commit(s) sur $upstream ?" || exit 1
    git push --quiet
fi

sha=$(git rev-parse HEAD)

# Dépôt GitHub du remote suivi, passé à gh : sur un fork, gh ne le devine pas.
remote_url=$(git remote get-url "${upstream%%/*}")
repo=$(sed -E 's#^(git@|ssh://git@|https://)github\.com[:/]##; s#\.git$##' <<<"$remote_url")
[[ $repo == */* ]] || die "dépôt GitHub introuvable dans « $remote_url »."

# --- Build ----------------------------------------------------------------
echo "Recherche du build pour ${sha:0:7}…"
run_id=""
for _ in $(seq 60); do
    run_id=$(gh run list -R "$repo" --workflow "$WORKFLOW" --commit "$sha" --limit 1 \
        --json databaseId --jq '.[0].databaseId // empty')
    [ -n "$run_id" ] && break
    sleep 2
done
[ -n "$run_id" ] || die "aucun build trouvé pour ${sha:0:7} après 2 minutes."

gh run watch -R "$repo" "$run_id" --exit-status --compact --interval 10 ||
    die "le build a échoué. Détails : gh run view -R $repo $run_id --log-failed"

dir=$(mktemp -d -t kyria-firmware)
trap 'rm -rf "$dir"' EXIT
gh run download -R "$repo" "$run_id" --dir "$dir"

# --- Flash ----------------------------------------------------------------
uf2_volume() { # affiche le premier volume UF2 monté, s'il y en a un
    local v
    for v in /Volumes/*/; do
        [ -f "${v}INFO_UF2.TXT" ] && { echo "${v%/}"; return 0; }
    done
    return 1
}

hint() {
    case $1 in
        dongle) echo "Dongle : branche-le en USB et double-appuie sur son bouton reset." ;;
        left) echo "Moitié gauche : branche-la en USB, puis Adjust + touche en haut à gauche (ou double reset)." ;;
        right) echo "Moitié droite : branche-la en USB, puis Adjust + touche en haut à droite (ou double reset)." ;;
    esac
}

for t in "${targets[@]}"; do
    fw=$(find "$dir" -type f -name "kyria_$t.uf2" | head -n 1)
    [ -n "$fw" ] || die "kyria_$t.uf2 introuvable dans les artefacts du build $run_id."

    echo
    echo "== $t =="
    hint "$t"
    echo "En attente d'une carte en mode bootloader…"
    until vol=$(uf2_volume); do sleep 1; done

    board=$(grep -i '^Board-ID' "$vol/INFO_UF2.TXT" || true)
    ask "Copier kyria_$t.uf2 sur « $(basename "$vol") » (${board:-Board-ID inconnu}) ?" ||
        die "flash de $t annulé."

    # La carte redémarre pendant la copie : cp peut alors signaler une erreur.
    # La réussite se lit à la disparition du volume.
    cp -X "$fw" "$vol/" 2>/dev/null || true
    for _ in $(seq 30); do
        [ -d "$vol" ] || break
        sleep 1
    done
    if [ -d "$vol" ]; then
        die "« $vol » est toujours monté : la copie a sans doute échoué."
    fi
    echo "$t flashé."
done

echo
echo "Terminé."
