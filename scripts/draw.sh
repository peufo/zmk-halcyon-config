#!/bin/bash
# Dessine le keymap du Kyria dans keymap.svg, avec keymap-drawer.
#
# Usage : scripts/draw.sh
#
# Le keymap est lu sans keys_fr_swiss_mac.h : sinon le préprocesseur
# remplace certains FR_* par leur définition (FR_TILDE devient LA(N)).
# Les FR_* restent ainsi des noms, traduits par keymap_drawer.yaml.
# Le script ne commite rien.

set -euo pipefail

die() { echo "Erreur : $*" >&2; exit 1; }

cd "$(git rev-parse --show-toplevel)"
command -v uvx >/dev/null || die "uvx (uv) est requis : brew install uv"

keymap=config/halcyon_kyria.keymap
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

grep -v '#include "keys_fr_swiss_mac.h"' "$keymap" > "$tmp/halcyon_kyria.keymap"

draw() { uvx --quiet --from keymap-drawer keymap -c keymap_drawer.yaml "$@"; }
draw parse -z "$tmp/halcyon_kyria.keymap" > "$tmp/keymap.yaml"
draw draw "$tmp/keymap.yaml" -j config/halcyon_kyria.json > keymap.svg

# Signale les FR_* restés sans traduction.
if grep -q '>FR ' keymap.svg; then
    echo "Attention : sans traduction dans keymap_drawer.yaml :" >&2
    grep -o '>FR [A-Z0-9 ]*<' keymap.svg | tr -d '<>' | sort -u | sed 's/^/  /' >&2
fi
echo "keymap.svg généré."
