/*
 * Suisse romand macOS, par-dessus zmk-locales.
 *
 * <locale/keys_fr_swiss.h> est généré depuis la disposition Windows (CLDR
 * fr-CH-t-k0-windows). Lettres, chiffres et symboles sans modificateur ou
 * avec Maj sont identiques sur macOS. Les combinaisons AltGr ne le sont pas :
 * les macros ci-dessous sont redéfinies d'après CLDR fr-CH-t-k0-osx, où
 * Option remplace AltGr. Les alias (FR_AT, FR_LBKT, ...) pointent vers ces
 * noms et suivent automatiquement.
 *
 * Touches mortes sur macOS : ^ ` ¨ ´ ~ (taper ensuite Espace pour le signe seul).
 */

#pragma once

#include <dt-bindings/zmk/keys.h>
#include <locale/keys_fr_swiss.h>

#undef FR_AT_SIGN
#define FR_AT_SIGN (LA(G)) /* @ : Option+G */

#undef FR_LEFT_BRACKET
#define FR_LEFT_BRACKET (LA(N5)) /* [ : Option+5 */

#undef FR_RIGHT_BRACKET
#define FR_RIGHT_BRACKET (LA(N6)) /* ] : Option+6 */

#undef FR_LEFT_BRACE
#define FR_LEFT_BRACE (LA(N8)) /* { : Option+8 */

#undef FR_RIGHT_BRACE
#define FR_RIGHT_BRACE (LA(N9)) /* } : Option+9 */

#undef FR_BACKSLASH
#define FR_BACKSLASH (LA(LS(N7))) /* \ : Option+Maj+7 */

#undef FR_TILDE
#define FR_TILDE (LA(N)) /* ~ : Option+N, touche morte */

#undef FR_ACUTE
#define FR_ACUTE (LA(EQUAL)) /* ´ : Option+^, touche morte */

#undef FR_CENT
#define FR_CENT (LA(SEMICOLON)) /* ¢ : Option+é */

#undef FR_NOT
#define FR_NOT (LA(L)) /* ¬ : Option+L */

/* Pas de ¦ dans la disposition macOS : toute utilisation échoue à la compilation. */
#undef FR_BROKEN_BAR

/*
 * Touche à gauche de 1 et touche à gauche de Y. macOS détecte le Kyria comme
 * un clavier ANSI (type 40 dans com.apple.keyboardtype) : < > sont sur
 * NON_US_BSLH et § ° sur GRAVE, comme sous Windows. Si < produit § sur une
 * machine qui le détecte comme ISO (type 41), inverse GRAVE et NON_US_BSLH
 * dans ces quatre lignes.
 */
#undef FR_LESS_THAN
#define FR_LESS_THAN (NON_US_BSLH)
#undef FR_GREATER_THAN
#define FR_GREATER_THAN (LS(NON_US_BSLH))
#undef FR_SECTION
#define FR_SECTION (GRAVE)
#undef FR_DEGREE
#define FR_DEGREE (LS(GRAVE))

/* Guillemets : absents de la disposition Windows, donc de zmk-locales. */
#define FR_LEFT_GUILLEMET (LA(COMMA))       /* « : Option+, */
#define FR_LGUIL (FR_LEFT_GUILLEMET)
#define FR_RIGHT_GUILLEMET (LA(LS(COMMA)))  /* » : Option+Maj+, */
#define FR_RGUIL (FR_RIGHT_GUILLEMET)
