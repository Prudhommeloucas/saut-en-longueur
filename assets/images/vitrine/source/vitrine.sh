#!/usr/bin/env bash
# T-601 : icônes 512 × 512 des passes et des produits (Creator Hub), même style que les icônes d'interface (T-211).
# Un disque coloré à contour sombre, le dessin au centre (souvent une icône de assets/images/icones/source/),
# une pastille de texte court en bas. Roblox découpe l'icône d'un passe en cercle : tout tient dans le disque.
# Lancer depuis Git Bash : bash assets/images/vitrine/source/vitrine.sh  (fiches : Réalisation/Fiches Creator Hub.md)
set -e
cd "$(dirname "$0")"
EDGE="/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
ICI="$(pwd -W)"
ICONES="$(cd ../../icones/source && pwd -W)"
mkdir -p ../passes ../produits

# image NOM X Y TAILLE : une icône de T-211 posée dans le carré (X, Y, TAILLE)
image() { echo "<image href=\"file:///$ICONES/$1.svg\" x=\"$2\" y=\"$3\" width=\"$4\" height=\"$4\"/>"; }

# dessin 256 × 256 (contenu SVG) posé dans le carré (X, Y, TAILLE)
dessin() {
	local s
	s=$(awk "BEGIN{print $4/256}")
	echo "<g transform=\"translate($2 $3) scale($s)\" stroke=\"#1B1B2F\" stroke-width=\"12\" stroke-linejoin=\"round\" stroke-linecap=\"round\">$1</g>"
}

# pastille TEXTE : en bas, dans le disque
pastille() {
	local larg=$((${#1} * 34 + 70))
	echo "<rect x=\"$((256 - larg / 2))\" y=\"372\" width=\"$larg\" height=\"84\" rx=\"38\" fill=\"#FF7A1A\" stroke=\"#1B1B2F\" stroke-width=\"12\"/>
<text x=\"256\" y=\"432\" text-anchor=\"middle\" font-family=\"Arial Black, Arial\" font-weight=\"900\" font-size=\"52\" fill=\"#FFFFFF\" stroke=\"#1B1B2F\" stroke-width=\"10\" paint-order=\"stroke\">$1</text>"
}

# icone DOSSIER NOM COULEUR CONTENU [PASTILLE]
icone() {
	{
		echo '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">'
		echo '<defs><radialGradient id="eclat" cx="0.38" cy="0.3" r="0.75"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0.45"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></radialGradient>'
		echo '<filter id="ombre" x="-10%" y="-10%" width="120%" height="125%"><feDropShadow dx="0" dy="8" stdDeviation="0" flood-color="#000" flood-opacity="0.28"/></filter></defs>'
		echo "<circle cx=\"256\" cy=\"256\" r=\"236\" fill=\"$3\" stroke=\"#1B1B2F\" stroke-width=\"16\"/>"
		echo '<circle cx="256" cy="256" r="228" fill="url(#eclat)"/>'
		echo '<g fill="#FFFFFF" opacity="0.10">'
		for a in 0 30 60 90 120 150 180 210 240 270 300 330; do
			echo "<polygon points=\"256,256 246,40 266,40\" transform=\"rotate($a 256 256)\"/>"
		done
		echo '</g><circle cx="256" cy="256" r="200" fill="none" stroke="#FFFFFF" stroke-width="6" opacity="0.35"/>'
		echo "<g filter=\"url(#ombre)\">$4</g>"
		[ -n "$5" ] && pastille "$5"
		echo '</svg>'
	} >"$1_$2.svg"
}

COURONNE='<path d="M40,190 L28,82 L84,126 L128,52 L172,126 L228,82 L216,190 Z" fill="#FFC83D"/>
<rect x="38" y="180" width="180" height="38" rx="9" fill="#F2B227"/>
<circle cx="28" cy="80" r="13" fill="#FFC83D"/><circle cx="128" cy="50" r="13" fill="#FFC83D"/><circle cx="228" cy="80" r="13" fill="#FFC83D"/>
<circle cx="128" cy="148" r="16" fill="#E5484D" stroke-width="8"/><circle cx="80" cy="160" r="11" fill="#1E90FF" stroke-width="7"/><circle cx="176" cy="160" r="11" fill="#3DCB6C" stroke-width="7"/>
<path d="M70,110 L80,170" fill="none" stroke="#FFFFFF" stroke-width="9" opacity="0.6"/>'

OEUF='<path d="M128,26 C180,26 214,110 214,162 C214,208 176,238 128,238 C80,238 42,208 42,162 C42,110 76,26 128,26 Z" fill="#FFF4D6"/>
<circle cx="98" cy="92" r="15" fill="#7CC4FF" stroke-width="6"/><circle cx="162" cy="112" r="11" fill="#FFC83D" stroke-width="6"/><circle cx="148" cy="200" r="17" fill="#9B5CFF" stroke-width="6"/>
<path d="M54,150 L80,132 L102,154 L128,130 L154,154 L176,132 L202,150" fill="none" stroke-width="9"/>
<path d="M84,70 C94,52 108,42 120,40" fill="none" stroke="#FFFFFF" stroke-width="9" opacity="0.8"/>'

SAUT='<ellipse cx="128" cy="222" rx="100" ry="18" fill="#EED48A" stroke-width="8"/>
<path d="M40,206 C66,64 176,40 212,150" fill="none" stroke-width="36"/>
<path d="M40,206 C66,64 176,40 212,150" fill="none" stroke="#FFC83D" stroke-width="18"/>
<polygon points="184,140 236,124 224,182" fill="#FFC83D" stroke-width="10"/>'

LUNE='<path d="M150,30 A100,100 0 1 0 226,176 A78,78 0 1 1 150,30 Z" fill="#FFE58A"/>
<path d="M164,60 L196,60 L164,96 L196,96" fill="none" stroke="#FFFFFF" stroke-width="10"/>
<path d="M200,22 L222,22 L200,46 L222,46" fill="none" stroke="#FFFFFF" stroke-width="8"/>
<path d="M60,90 A70,70 0 0 1 100,54" fill="none" stroke="#FFFFFF" stroke-width="9" opacity="0.6"/>'

# ---------------- Passes
icone passe vip "#9B5CFF" "$(dessin "$COURONNE" 96 80 320)"
icone passe pieces_x2 "#1E90FF" "$(image boost_pieces 86 70 340)"
icone passe entrainement_x2 "#3DCB6C" "$(image boost_entrainement 86 70 340)"
icone passe entrainement_auto "#FF7A1A" "$(image puissance 96 66 320)" "AUTO"
icone passe saut_auto "#1E90FF" "$(dessin "$SAUT" 96 60 320)" "AUTO"
icone passe emplacements "#3DCB6C" "$(image compagnons 106 70 300)" "+2"
icone passe eclosion_triple "#9B5CFF" "$(dessin "$OEUF" 46 120 190)$(dessin "$OEUF" 276 120 190)$(dessin "$OEUF" 146 64 220)" "×3"
icone passe eclosion_auto "#FF7A1A" "$(dessin "$OEUF" 116 60 280)" "AUTO"
icone passe chance "#9B5CFF" "$(image boost_chance 86 70 340)"
icone passe inventaire "#1E90FF" "$(image compagnons 106 70 300)" "+100"
icone passe repos "#2E3A6B" "$(dessin "$LUNE" 106 56 300)" "12 h"

# ---------------- Produits
icone produit gemmes_1 "#1E90FF" "$(image gemme 116 106 280)"
icone produit gemmes_2 "#1E90FF" "$(image gemme 80 130 230)$(image gemme 200 110 240)"
icone produit gemmes_3 "#1E90FF" "$(image gemme 60 170 200)$(image gemme 252 170 200)$(image gemme 146 90 220)"
icone produit gemmes_4 "#FFC83D" "$(image gemme 50 200 170)$(image gemme 172 210 170)$(image gemme 292 200 170)$(image gemme 110 100 170)$(image gemme 232 100 170)"
icone produit gemmes_5 "#FFC83D" "$(image gemme 40 230 150)$(image gemme 140 240 150)$(image gemme 230 240 150)$(image gemme 322 230 150)$(image gemme 92 150 150)$(image gemme 186 150 150)$(image gemme 278 150 150)$(image gemme 140 66 150)$(image gemme 232 66 150)"
icone produit boost_pieces_15 "#1E90FF" "$(image boost_pieces 96 56 320)" "15 min"
icone produit boost_entrainement_15 "#3DCB6C" "$(image boost_entrainement 96 56 320)" "15 min"
icone produit boost_chance_15 "#9B5CFF" "$(image boost_chance 96 56 320)" "15 min"
icone produit boost_pieces_60 "#1E90FF" "$(image boost_pieces 96 56 320)" "1 h"
icone produit boost_entrainement_60 "#3DCB6C" "$(image boost_entrainement 96 56 320)" "1 h"
icone produit boost_chance_60 "#9B5CFF" "$(image boost_chance 96 56 320)" "1 h"
icone produit vent_favorable "#16213E" "$(image vent_favorable 86 76 340)"
icone produit tours_roue "#16213E" "$(image roue 106 56 300)" "×3"
icone produit categorie "#FFC83D" "$(image categorie 96 76 320)"
icone produit pack_depart "#FFC83D" "$(image cadeau 76 86 300)$(image gemme 270 200 170)"

# ---------------- Conversion en PNG
for f in *.svg; do
	n="${f%.svg}"
	case "$n" in
	passe_*) d=passes ;;
	*) d=produits ;;
	esac
	"$EDGE" --headless --disable-gpu --hide-scrollbars --default-background-color=00000000 \
		--window-size=512,512 --screenshot="$(cd .. && pwd -W)/$d/$n.png" "file:///$ICI/$f" >/dev/null 2>&1
done
ls ../passes/*.png ../produits/*.png | wc -l
