#!/usr/bin/env bash
# T-211 : icônes d'interface (256 × 256, fond transparent, même trait pour toutes).
# Écrit les SVG dans ce dossier, puis les convertit en PNG dans assets/images/icones/ avec Edge sans fenêtre.
# Lancer depuis Git Bash : bash assets/images/icones/source/icones.sh
# Style : contour #1B1B2F de 12 px, aplats de la palette de Direction artistique, reflet blanc, ombre portée.
set -e
cd "$(dirname "$0")"
EDGE="/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"

e() {
	{
		echo '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
		echo '<defs><filter id="ombre" x="-10%" y="-10%" width="120%" height="125%"><feDropShadow dx="0" dy="5" stdDeviation="0" flood-color="#000" flood-opacity="0.28"/></filter></defs>'
		echo '<g filter="url(#ombre)" stroke="#1B1B2F" stroke-width="12" stroke-linejoin="round" stroke-linecap="round">'
		cat
		echo '</g></svg>'
	} >"$1.svg"
}

ETOILE='M128,88 L138,114.2 L166,115.6 L144.2,133.3 L151.5,160.4 L128,145 L104.5,160.4 L111.8,133.3 L90,115.6 L118,114.2 Z'

PIECE=$(cat <<EOF
<circle cx="128" cy="128" r="98" fill="#FFC83D"/>
<circle cx="128" cy="128" r="70" fill="#FFD966" stroke="#D99A1E" stroke-width="8"/>
<path d="$ETOILE" fill="#F2B227" stroke="#D99A1E" stroke-width="6"/>
<path d="M62,104 A68,68 0 0 1 112,58" fill="none" stroke="#FFFFFF" stroke-width="10" opacity="0.65"/>
EOF
)

HALTERE=$(cat <<'EOF'
<g transform="rotate(-25 128 128)">
<rect x="56" y="114" width="144" height="28" rx="8" fill="#C9CFD8"/>
<rect x="20" y="92" width="26" height="72" rx="9" fill="#B8323A"/>
<rect x="40" y="70" width="32" height="116" rx="11" fill="#E5484D"/>
<rect x="210" y="92" width="26" height="72" rx="9" fill="#B8323A"/>
<rect x="184" y="70" width="32" height="116" rx="11" fill="#E5484D"/>
<path d="M50,84 V124 M194,84 V124" stroke="#FFFFFF" stroke-width="7" opacity="0.55"/>
</g>
EOF
)

# Pastille « ×2 » des boosts, en bas à droite
BADGE=$(cat <<'EOF'
<rect x="134" y="168" width="108" height="66" rx="24" fill="#FF7A1A" stroke-width="10"/>
<text x="188" y="217" text-anchor="middle" font-family="Arial Black, Arial" font-weight="900" font-size="46" fill="#FFFFFF" stroke-width="8" paint-order="stroke">×2</text>
EOF
)

# ---------- Monnaies ----------
echo "$PIECE" | e piece

e gemme <<'EOF'
<polygon points="80,52 176,52 224,100 128,214 32,100" fill="#9B5CFF"/>
<polygon points="80,52 176,52 152,100 104,100" fill="#C9A6FF" stroke-width="6"/>
<polygon points="104,100 152,100 128,214" fill="#B48AFF" stroke-width="6"/>
<polygon points="32,100 104,100 128,214" fill="#7E3FE0" stroke-width="6"/>
<polygon points="80,52 176,52 224,100 128,214 32,100" fill="none"/>
<path d="M92,66 L112,66" stroke="#FFFFFF" stroke-width="8" opacity="0.8"/>
EOF

e medaille <<EOF
<polygon points="74,22 116,22 146,112 104,112" fill="#B8323A"/>
<polygon points="140,22 182,22 152,112 110,112" fill="#E5484D"/>
<circle cx="128" cy="164" r="66" fill="#FFC83D"/>
<circle cx="128" cy="164" r="44" fill="#FFD966" stroke="#D99A1E" stroke-width="7"/>
<path d="$ETOILE" transform="translate(128 167) scale(0.62) translate(-128 -126)" fill="#F2B227" stroke="#D99A1E" stroke-width="8"/>
EOF

# ---------- Stats (Puissance rouge, Vitesse bleu, Aéro vert) ----------
echo "$HALTERE" | e puissance

e vitesse <<'EOF'
<polygon points="150,16 56,140 118,140 96,240 202,104 138,104 172,16" fill="#1E90FF"/>
<polyline points="146,34 86,124" fill="none" stroke="#FFFFFF" stroke-width="9" opacity="0.6"/>
EOF

e aero <<'EOF'
<path d="M200,150 C168,150 124,160 84,186 C130,204 176,206 212,190 Z" fill="#2E9E52"/>
<path d="M200,116 C152,108 92,116 44,140 C96,166 160,170 210,160 Z" fill="#3DCB6C"/>
<path d="M204,84 C150,48 84,40 26,56 C74,98 142,128 210,130 Z" fill="#5FE08A"/>
<path d="M188,62 C226,58 244,100 236,144 C230,182 204,200 178,190 C196,150 200,104 188,62 Z" fill="#3DCB6C"/>
<path d="M64,66 C112,62 150,74 180,92" fill="none" stroke="#FFFFFF" stroke-width="8" opacity="0.6"/>
EOF

# ---------- Menus ----------
e boutique <<'EOF'
<path d="M92,96 V74 A36,36 0 0 1 164,74 V96" fill="none" stroke-width="14"/>
<polygon points="52,94 204,94 218,228 38,228" fill="#FF7A1A"/>
<polygon points="52,94 204,94 206,116 50,116" fill="#FFA45C" stroke-width="8"/>
<polygon points="52,94 204,94 218,228 38,228" fill="none"/>
<circle cx="92" cy="140" r="8" fill="#1B1B2F" stroke="none"/>
<circle cx="164" cy="140" r="8" fill="#1B1B2F" stroke="none"/>
<path d="M92,140 C96,176 160,176 164,140" fill="none" stroke-width="9"/>
EOF

e compagnons <<'EOF'
<path d="M128,124 C172,124 198,168 192,196 C186,224 152,218 128,214 C104,218 70,224 64,196 C58,168 84,124 128,124 Z" fill="#F4A259"/>
<ellipse cx="62" cy="108" rx="24" ry="30" transform="rotate(-22 62 108)" fill="#F4A259"/>
<ellipse cx="104" cy="62" rx="24" ry="32" transform="rotate(-8 104 62)" fill="#F4A259"/>
<ellipse cx="152" cy="62" rx="24" ry="32" transform="rotate(8 152 62)" fill="#F4A259"/>
<ellipse cx="194" cy="108" rx="24" ry="30" transform="rotate(22 194 108)" fill="#F4A259"/>
<path d="M96,156 C108,142 122,140 134,142" fill="none" stroke="#FFFFFF" stroke-width="9" opacity="0.6"/>
EOF

e categorie <<'EOF'
<path d="M128,20 L214,50 V118 C214,176 174,214 128,236 C82,214 42,176 42,118 V50 Z" fill="#1E90FF"/>
<path d="M128,40 L194,62 V118 C194,164 164,196 128,214 C92,196 62,164 62,118 V62 Z" fill="#7CC4FF" stroke-width="6"/>
<path d="M86,104 L128,80 L170,104 M86,140 L128,116 L170,140 M86,176 L128,152 L170,176" fill="none" stroke-width="28"/>
<path d="M86,104 L128,80 L170,104 M86,140 L128,116 L170,140 M86,176 L128,152 L170,176" fill="none" stroke="#FFFFFF" stroke-width="14"/>
EOF

e quetes <<'EOF'
<rect x="50" y="38" width="156" height="200" rx="18" fill="#C98B4E"/>
<rect x="70" y="64" width="116" height="156" rx="8" fill="#FFFFFF" stroke-width="7"/>
<rect x="94" y="22" width="68" height="36" rx="11" fill="#C9CFD8"/>
<path d="M82,100 L93,111 L110,90 M82,142 L93,153 L110,132" fill="none" stroke="#3DCB6C" stroke-width="10"/>
<path d="M122,100 H170 M122,142 H170 M90,184 H170" fill="none" stroke="#9AA4B2" stroke-width="11"/>
EOF

e classements <<'EOF'
<path d="M74,62 H40 C36,104 56,122 84,124 M182,62 H216 C220,104 200,122 172,124" fill="none" stroke-width="30"/>
<path d="M74,62 H40 C36,104 56,122 84,124 M182,62 H216 C220,104 200,122 172,124" fill="none" stroke="#FFC83D" stroke-width="12"/>
<rect x="112" y="160" width="32" height="38" fill="#F2B227"/>
<rect x="74" y="192" width="108" height="38" rx="9" fill="#8B5E3C"/>
<path d="M70,36 H186 V96 C186,142 158,168 128,170 C98,168 70,142 70,96 Z" fill="#FFC83D"/>
<path d="M128,62 L136,84 L158,85 L141,99 L147,121 L128,109 L109,121 L115,99 L98,85 L120,84 Z" fill="#F2B227" stroke="#D99A1E" stroke-width="5"/>
<path d="M88,56 V100" fill="none" stroke="#FFFFFF" stroke-width="9" opacity="0.6"/>
EOF

e mondes <<'EOF'
<defs><clipPath id="globe"><circle cx="128" cy="128" r="100"/></clipPath></defs>
<circle cx="128" cy="128" r="100" fill="#1E90FF"/>
<g clip-path="url(#globe)" fill="#3DCB6C" stroke-width="6">
<path d="M58,66 C84,42 124,52 118,84 C112,108 84,100 80,124 C76,148 50,142 40,120 C34,100 40,82 58,66 Z"/>
<path d="M144,118 C170,104 198,122 194,152 C190,180 168,196 150,186 C134,170 154,150 144,118 Z"/>
<path d="M148,44 C172,36 204,54 212,76 C192,84 166,78 148,44 Z"/>
<path d="M70,196 C96,184 122,198 128,236 L60,236 Z"/>
</g>
<circle cx="128" cy="128" r="100" fill="none"/>
<path d="M60,92 A76,76 0 0 1 96,58" fill="none" stroke="#FFFFFF" stroke-width="10" opacity="0.6"/>
EOF

# Menu Robux : billets génériques, sans reprendre le symbole de Roblox
e robux <<'EOF'
<rect x="44" y="66" width="176" height="108" rx="14" transform="rotate(-14 132 120)" fill="#2E9E52"/>
<rect x="36" y="96" width="184" height="112" rx="14" transform="rotate(-4 128 152)" fill="#3DCB6C"/>
<g transform="rotate(-4 128 152)">
<rect x="52" y="112" width="152" height="80" rx="8" fill="none" stroke="#2E9E52" stroke-width="6"/>
<circle cx="128" cy="152" r="26" fill="#A8EBBE" stroke-width="7"/>
<path d="M128,138 V166 M114,152 H142" fill="none" stroke="#2E9E52" stroke-width="8"/>
</g>
EOF

DENT='<rect x="108" y="18" width="40" height="64" rx="9"'
e reglages <<EOF
<g fill="#9AA4B2">
$DENT/>
$DENT transform="rotate(45 128 128)"/>
$DENT transform="rotate(90 128 128)"/>
$DENT transform="rotate(135 128 128)"/>
$DENT transform="rotate(180 128 128)"/>
$DENT transform="rotate(225 128 128)"/>
$DENT transform="rotate(270 128 128)"/>
$DENT transform="rotate(315 128 128)"/>
</g>
<circle cx="128" cy="128" r="80" fill="#9AA4B2"/>
<circle cx="128" cy="128" r="32" fill="#4A5568"/>
<path d="M72,110 A58,58 0 0 1 104,74" fill="none" stroke="#FFFFFF" stroke-width="9" opacity="0.55"/>
EOF

# ---------- Actions ----------
e fermer <<'EOF'
<circle cx="128" cy="128" r="98" fill="#E5484D"/>
<path d="M88,88 L168,168 M168,88 L88,168" fill="none" stroke="#FFFFFF" stroke-width="28"/>
EOF

e valider <<'EOF'
<circle cx="128" cy="128" r="98" fill="#3DCB6C"/>
<path d="M76,132 L114,168 L182,90" fill="none" stroke="#FFFFFF" stroke-width="28"/>
EOF

e verrou <<'EOF'
<path d="M82,118 V86 A46,46 0 0 1 174,86 V118" fill="none" stroke-width="40"/>
<path d="M82,118 V86 A46,46 0 0 1 174,86 V118" fill="none" stroke="#C9CFD8" stroke-width="16"/>
<rect x="48" y="112" width="160" height="122" rx="22" fill="#FFC83D"/>
<circle cx="128" cy="160" r="16" fill="#1B1B2F" stroke="none"/>
<rect x="120" y="166" width="16" height="36" rx="7" fill="#1B1B2F" stroke="none"/>
<path d="M66,134 V196" fill="none" stroke="#FFFFFF" stroke-width="9" opacity="0.6"/>
EOF

e cadeau <<'EOF'
<path d="M128,84 C96,28 52,48 80,84 Z M128,84 C160,28 204,48 176,84 Z" fill="#FFC83D"/>
<rect x="40" y="112" width="176" height="122" rx="12" fill="#E5484D"/>
<rect x="28" y="80" width="200" height="42" rx="10" fill="#FF6B6F"/>
<rect x="110" y="80" width="36" height="154" fill="#FFC83D"/>
EOF

e calendrier <<'EOF'
<rect x="34" y="50" width="188" height="184" rx="20" fill="#FFFFFF"/>
<path d="M54,50 H202 A20,20 0 0 1 222,70 V102 H34 V70 A20,20 0 0 1 54,50 Z" fill="#E5484D"/>
<rect x="34" y="50" width="188" height="184" rx="20" fill="none"/>
<g fill="#9AA4B2" stroke="none">
<rect x="62" y="120" width="28" height="24" rx="5"/><rect x="114" y="120" width="28" height="24" rx="5"/><rect x="166" y="120" width="28" height="24" rx="5"/>
<rect x="62" y="160" width="28" height="24" rx="5"/><rect x="166" y="160" width="28" height="24" rx="5"/>
<rect x="62" y="198" width="28" height="22" rx="5"/><rect x="114" y="198" width="28" height="22" rx="5"/>
</g>
<rect x="112" y="158" width="32" height="28" rx="6" fill="#FF7A1A" stroke-width="6"/>
<rect x="72" y="28" width="20" height="46" rx="10" fill="#C9CFD8" stroke-width="8"/>
<rect x="164" y="28" width="20" height="46" rx="10" fill="#C9CFD8" stroke-width="8"/>
EOF

e roue <<'EOF'
<g stroke-width="5">
<path d="M128,138 L224,138 A96,96 0 0 1 195.9,205.9 Z" fill="#FF7A1A"/>
<path d="M128,138 L195.9,205.9 A96,96 0 0 1 128,234 Z" fill="#FFC83D"/>
<path d="M128,138 L128,234 A96,96 0 0 1 60.1,205.9 Z" fill="#1E90FF"/>
<path d="M128,138 L60.1,205.9 A96,96 0 0 1 32,138 Z" fill="#3DCB6C"/>
<path d="M128,138 L32,138 A96,96 0 0 1 60.1,70.1 Z" fill="#9B5CFF"/>
<path d="M128,138 L60.1,70.1 A96,96 0 0 1 128,42 Z" fill="#E5484D"/>
<path d="M128,138 L128,42 A96,96 0 0 1 195.9,70.1 Z" fill="#FFC83D"/>
<path d="M128,138 L195.9,70.1 A96,96 0 0 1 224,138 Z" fill="#1E90FF"/>
</g>
<circle cx="128" cy="138" r="96" fill="none"/>
<circle cx="128" cy="138" r="18" fill="#FFFFFF" stroke-width="8"/>
<polygon points="128,62 108,16 148,16" fill="#FFFFFF" stroke-width="10"/>
EOF

e inviter <<'EOF'
<path d="M30,222 C30,162 62,138 100,138 C138,138 170,162 170,222 Z" fill="#1E90FF"/>
<circle cx="100" cy="86" r="40" fill="#1E90FF"/>
<circle cx="190" cy="170" r="44" fill="#3DCB6C"/>
<path d="M190,148 V192 M168,170 H212" fill="none" stroke="#FFFFFF" stroke-width="15"/>
EOF

e code <<'EOF'
<g transform="rotate(-10 128 128)">
<path d="M34,72 H222 V110 A18,18 0 0 0 222,146 V184 H34 V146 A18,18 0 0 0 34,110 Z" fill="#FF7A1A"/>
<path d="M172,86 V170" fill="none" stroke="#FFFFFF" stroke-width="7" stroke-dasharray="10 12"/>
<path d="M98,100 L106,120 L127,121 L111,134 L116,155 L98,143 L80,155 L85,134 L69,121 L90,120 Z" fill="#FFC83D" stroke-width="6"/>
<path d="M48,90 H130" fill="none" stroke="#FFFFFF" stroke-width="7" opacity="0.5"/>
</g>
EOF

# ---------- Boosts ----------
printf '<g transform="translate(10 4) scale(0.78)">%s</g>%s' "$PIECE" "$BADGE" | e boost_pieces
printf '<g transform="translate(10 4) scale(0.78)">%s</g>%s' "$HALTERE" "$BADGE" | e boost_entrainement

TREFLE=$(cat <<'EOF'
<path d="M128,150 C140,190 154,212 176,232" fill="none" stroke-width="24"/>
<path d="M128,150 C140,190 154,212 176,232" fill="none" stroke="#2E9E52" stroke-width="10"/>
<g fill="#3DCB6C"><circle cx="128" cy="78" r="44"/><circle cx="178" cy="128" r="44"/><circle cx="128" cy="178" r="44"/><circle cx="78" cy="128" r="44"/></g>
<g fill="#3DCB6C" stroke="none"><circle cx="128" cy="78" r="38"/><circle cx="178" cy="128" r="38"/><circle cx="128" cy="178" r="38"/><circle cx="78" cy="128" r="38"/><circle cx="128" cy="128" r="44"/></g>
<path d="M128,92 V164 M92,128 H164" fill="none" stroke="#2E9E52" stroke-width="8"/>
<path d="M104,62 A30,30 0 0 1 126,48" fill="none" stroke="#FFFFFF" stroke-width="9" opacity="0.6"/>
EOF
)
printf '<g transform="translate(10 4) scale(0.78)">%s</g>%s' "$TREFLE" "$BADGE" | e boost_chance

e vent_favorable <<'EOF'
<path d="M28,96 H150 A30,30 0 1 0 120,66 M28,140 H186 A28,28 0 1 1 158,168 M48,184 H116" fill="none" stroke-width="30"/>
<path d="M28,96 H150 A30,30 0 1 0 120,66 M28,140 H186 A28,28 0 1 1 158,168 M48,184 H116" fill="none" stroke="#7CC4FF" stroke-width="14"/>
<path d="M208,36 Q212,58 232,62 Q212,66 208,88 Q204,66 184,62 Q204,58 208,36 Z" fill="#FFC83D" stroke-width="7"/>
<path d="M214,190 Q217,204 230,207 Q217,210 214,224 Q211,210 198,207 Q211,204 214,190 Z" fill="#FFC83D" stroke-width="6"/>
EOF

# ---------- Conversion en PNG ----------
SORTIE="$(cd .. && pwd -W)"
ICI="$(pwd -W)"
for f in *.svg; do
	n="${f%.svg}"
	"$EDGE" --headless --disable-gpu --hide-scrollbars --default-background-color=00000000 \
		--window-size=256,256 --screenshot="$SORTIE/$n.png" "file:///$ICI/$f" >/dev/null 2>&1
done
ls "$SORTIE"/*.png | wc -l
