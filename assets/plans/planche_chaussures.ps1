# Planche Claude Design d'une série de chaussures, dessinée d'après les pièces réelles des modèles de Studio.
# 1. Construire les modèles (assets/plans/chaussures_16_30.luau ou chaussures_31_60.luau, AJOUTER = false), puis exporter leurs pièces avec
#    l'extrait EXPORT ci-dessous (execute_luau, contexte Edit) et coller le résultat dans un fichier .pieces.txt.
# 2. powershell -File assets/plans/planche_chaussures.ps1 -Pieces assets/plans/chaussures_16_30.pieces.txt -Sortie <dossier>/project/Main.dc.html
# Chaque paire est dessinée en deux vues de 3/4 (avant et arrière), projection orthogonale, faces ombrées.
#
# EXPORT (une ligne par paire : Id|couleurs|pièces « x y z sx sy sz couleur [rx ry rz] [n] » séparées par « ; ») :
#   local d = game:GetService("ServerStorage").ChaussuresApercu
#   for chaque modèle : Position, Size, index de couleur, CFrame:ToEulerAnglesXYZ() en degrés si tournée, « n » si Neon
param(
	[Parameter(Mandatory = $true)][string]$Pieces,
	[Parameter(Mandatory = $true)][string]$Sortie,
	# Taille d'une vue en px ; -Inspection écrit une simple page, une paire par ligne, pour relire les modèles
	[int]$Largeur = 280,
	[int]$Hauteur = 200,
	[switch]$Inspection,
	# Titre et sous-titre de la planche
	[string]$Titre = "Chaussures des zones 6 à 10",
	[string]$SousTitre = "Paires 16 à 30, trois par zone, une par sous-zone."
)

$ErrorActionPreference = "Stop"
$inv = [Globalization.CultureInfo]::InvariantCulture

# Fiches des paires : numéro, nom, prix (Conception/Progression.md), description courte
$fiches = @{
	ChaussuresSafari  = @(16, "Chaussures de safari", "520 M", "Bottines kaki à semelle crêpe, guêtres olive à boucle dorée, écusson à l'acacia")
	SandalesTressees  = @(17, "Sandales tressées", "1,5 B", "Semelle de paille, brides tressées de deux tons, perles de couleur")
	BottesZebre       = @(18, "Bottes zèbre", "4,5 B", "Rayures noires obliques, museau au bout, crinière et oreilles en haut de la tige")
	BottesExplorateur = @(19, "Bottes d'explorateur", "13 B", "Cuir brun, semelle crantée, crochets d'argent, boussole sur chaque flanc")
	SandalesFeuille   = @(20, "Sandales feuille", "38 B", "Semelle en grande feuille à nervures, brides de liane, hibiscus rouge")
	BasketsToucan     = @(21, "Baskets toucan", "110 B", "Noires, bout en bec orange et jaune à pointe rouge, œil bleu sur le flanc")
	CuissardesPecheur = @(22, "Cuissardes de pêcheur", "320 B", "Hautes bottes olive, genouillère, sangle à boucle, mouche de pêche")
	SabotsNenuphar    = @(23, "Sabots nénuphar", "950 B", "Sabot rose pâle sur une feuille de nénuphar, pétales de lotus, gouttes d'eau")
	BottesCrocodile   = @(24, "Bottes crocodile", "2,8 T", "Museau allongé à dents et narines, yeux jaunes, écailles et crête")
	ChaussuresRando   = @(25, "Chaussures de randonnée", "8,1 T", "Sable et terre cuite, pare-pierres, lacets rouges, montagne sur le flanc")
	Mocassins         = @(26, "Mocassins à franges", "24 T", "Cuir fauve cousu, franges sur les flancs, perles turquoise et rouges")
	BottesCactus      = @(27, "Bottes cactus", "69 T", "Côtes et épines, bras de cactus, fleur rose, semelle en pot de terre cuite")
	ChaussonsEscalade = @(28, "Chaussons d'escalade", "200 T", "Violets à bout pointu, gomme noire, brides jaunes à scratch, magnésie")
	BottesAlpinisme   = @(29, "Bottes d'alpinisme", "590 T", "Rouges à jonc noir, crampons d'argent dessous, lacets jaunes, guêtre")
	BottesGlacier     = @(30, "Bottes de glacier", "1,7 Qa", "Blocs de glace, bord de neige bosselé, cristaux à cœur lumineux")
	ChaussonsCumulus    = @(31, "Chaussons cumulus", "5 Qa", "Chaussons blancs bouffis comme un nuage, semelle bleu ciel, gouttes de pluie")
	BottesArcEnCiel     = @(32, "Bottes arc-en-ciel", "15 Qa", "Tige blanche rayée des six couleurs, petit arc sur le bout, bord en nuage")
	BottesMontgolfiere  = @(33, "Bottes montgolfière", "43 Qa", "Pied en nacelle d'osier, cordes, tige en ballon rouge à fuseaux jaunes, brûleur allumé")
	TennisGuimauve      = @(34, "Tennis guimauve", "120 Qa", "Roses à semelle blanche, guimauves sur les flancs, vermicelles de couleur sur le bout")
	BottesReglisse      = @(35, "Bottes réglisse", "360 Qa", "Noires striées, bandes rose, blanche et jaune, spirale de réglisse sur chaque flanc")
	BasketsSucreDOrge   = @(36, "Baskets sucre d'orge", "1,1 Qi", "Blanches à rayures rouges obliques, lacets menthe, canne en sucre d'orge au talon")
	SabotsQuartz        = @(37, "Sabots quartz", "3,1 Qi", "Quartz rose à facettes, trois pointes de cristal à cœur lumineux sur le dessus")
	BasketsPrisme       = @(38, "Baskets prisme", "9,1 Qi", "Verre bleuté, prisme sur le flanc qui défait un rayon blanc en arc-en-ciel lumineux")
	BottesDiamant       = @(39, "Bottes diamant", "27 Qi", "Tige de diamant à facettes, bord d'argent, gros diamant à cœur cyan, éclats")
	BottesDePluie       = @(40, "Bottes de pluie", "77 Qi", "Caoutchouc jaune, bout renforcé, anse au talon, nuage et gouttes sur la tige")
	BasketsEclair       = @(41, "Baskets éclair", "230 Qi", "Bleu nuit à col et lacets jaunes, éclair lumineux sur chaque flanc et au talon")
	BottesTonnerre      = @(42, "Bottes tonnerre", "660 Qi", "Ardoise, bord en nuage d'orage bosselé, éclairs lumineux qui descendent la tige")
	SabotsChampignon    = @(43, "Sabots champignon", "1,9 Sx", "Pied crème à lamelles, chapeau rouge à pois blancs, touffe de mousse au talon")
	ChaussonsMousse     = @(44, "Chaussons mousse", "5,6 Sx", "Mousse verte en touffes, petites fleurs, champignon rose au talon, une luciole")
	BottesLucioles      = @(45, "Bottes lucioles", "16 Sx", "Vert nuit, bord en feuilles, liane, lucioles lumineuses tout le long de la tige")
	PantouflesRoyales   = @(46, "Pantoufles royales", "48 Sx", "Velours pourpre à galon d'or, col d'hermine moucheté, couronne à rubis sur le bout")
	SoleretsChevalier   = @(47, "Solerets de chevalier", "140 Sx", "Acier à lames articulées, bout pointu, grève à bord doré, rivets, plumet et éperon")
	BottesSeptLieues    = @(48, "Bottes de sept lieues", "410 Sx", "Cuir brun à grand revers, sangle à boucle d'or, un 7 doré, traînées de vitesse")
	SabotsObsidienne    = @(49, "Sabots d'obsidienne", "1,2 Sp", "Pierre noire à reflets violets, fissures de lave lumineuses, lave sous la semelle")
	BasketsBraise       = @(50, "Baskets de braise", "3,5 Sp", "Charbon à col rouge braise, braises lumineuses sur les flancs, flamme au talon")
	BottesCornues       = @(51, "Bottes cornues", "10 Sp", "Rouge sombre, cornes d'os recourbées, griffes au bout, piques au talon, yeux de lave")
	BottesLunaires      = @(52, "Bottes lunaires", "30 Sp", "Bottes d'astronaute blanches matelassées, sangle bleu nuit, croissant de lune, étoiles")
	BottesAntigravite   = @(53, "Bottes antigravité", "87 Sp", "Argent à bande cyan, ailerons, coussins lumineux et anneau flottant sous la semelle")
	BottesFusees        = @(54, "Bottes-fusées", "250 Sp", "Blanches à ogive rouge, hublot, ailerons, tuyère au talon qui crache une flamme")
	BottesMartiennes    = @(55, "Bottes martiennes", "740 Sp", "Rouille à crampons, poussière de sable, lacets orange, cratères et deux petites lunes")
	BasketsAAnneaux     = @(56, "Baskets à anneaux", "2,2 Oc", "Sable et ocre en bandes comme une planète, entourées d'un anneau lumineux")
	BottesAsteroide     = @(57, "Bottes astéroïde", "6,3 Oc", "Roche grise bosselée à cratères, pics au bord, minerais violets lumineux")
	BasketsComete       = @(58, "Baskets comète", "18 Oc", "Bleu nuit, tête de comète glacée sur le bout, queue lumineuse le long des flancs")
	BottesNebuleuse     = @(59, "Bottes nébuleuse", "54 Oc", "Violet profond, nuages roses et cyan lumineux, semées d'étoiles")
	ChaussuresSupernova = @(60, "Chaussures supernova", "160 Oc", "Blanc et or, cœur d'étoile éclatante sur le bout, rayons et éclats lumineux")
}
$zones = @(
	@(6, "Savane", "#F3E3B5", "#7A5A1E"),
	@(7, "Jungle", "#CFEBC2", "#2D6A25"),
	@(8, "Marais", "#DCE2BE", "#4E5C28"),
	@(9, "Canyon", "#F4D3BF", "#8E4024"),
	@(10, "Montagne", "#DCE6EE", "#3E5568"),
	@(11, "Nuages", "#E4F1FC", "#2F6A9E"),
	@(12, "Bonbons", "#FCE3EE", "#A3305F"),
	@(13, "Cristaux", "#EDE4FA", "#5E3E9A"),
	@(14, "Orage", "#DDE1EA", "#36405A"),
	@(15, "Forêt enchantée", "#DDEFD6", "#2E6A2A"),
	@(16, "Royaume des géants", "#F4E6CF", "#7A4E16"),
	@(17, "Enfers de lave", "#F6D9CC", "#9A2E14"),
	@(18, "Lune", "#E6E8F0", "#3E4766"),
	@(19, "Planètes", "#F3E1D3", "#8A4426"),
	@(20, "Galaxie", "#E3DDF4", "#43327E")
)

function Norm($a) { $l = [math]::Sqrt($a[0] * $a[0] + $a[1] * $a[1] + $a[2] * $a[2]); @(($a[0] / $l), ($a[1] / $l), ($a[2] / $l)) }
function Cross($a, $b) { @(($a[1] * $b[2] - $a[2] * $b[1]), ($a[2] * $b[0] - $a[0] * $b[2]), ($a[0] * $b[1] - $a[1] * $b[0])) }
function Dot($a, $b) { $a[0] * $b[0] + $a[1] * $b[1] + $a[2] * $b[2] }

# Matrice de CFrame.Angles(rx, ry, rz) = Rx · Ry · Rz, colonnes = axes locaux
function Rotation($rx, $ry, $rz) {
	$a = $rx * [math]::PI / 180; $b = $ry * [math]::PI / 180; $c = $rz * [math]::PI / 180
	$ca = [math]::Cos($a); $sa = [math]::Sin($a); $cb = [math]::Cos($b); $sb = [math]::Sin($b); $cc = [math]::Cos($c); $sc = [math]::Sin($c)
	# Lignes de Rx·Ry·Rz
	$m = @(
		@(($cb * $cc), (-$cb * $sc), $sb),
		@(($ca * $sc + $sa * $sb * $cc), ($ca * $cc - $sa * $sb * $sc), (-$sa * $cb)),
		@(($sa * $sc - $ca * $sb * $cc), ($sa * $cc + $ca * $sb * $sc), ($ca * $cb))
	)
	# Axes locaux X, Y, Z (colonnes)
	@(@($m[0][0], $m[1][0], $m[2][0]), @($m[0][1], $m[1][1], $m[2][1]), @($m[0][2], $m[1][2], $m[2][2]))
}

$vues = @(
	@{ nom = "3/4 avant"; v = (Norm @(0.78, 0.62, -0.9)) },
	@{ nom = "3/4 arrière"; v = (Norm @(-0.78, 0.62, 0.9)) }
)
$lumiere = Norm @(0.35, 1, -0.55)
foreach ($vue in $vues) {
	$f = @(-$vue.v[0], -$vue.v[1], -$vue.v[2])
	$vue.r = Norm (Cross $f @(0, 1, 0))
	$vue.u = Cross $vue.r $f
}

# Lecture des pièces
$paires = @()
foreach ($ligne in [IO.File]::ReadAllLines((Resolve-Path $Pieces), [Text.Encoding]::UTF8)) {
	if ($ligne.Trim() -eq "") { continue }
	$id, $pal, $txt = $ligne.Split("|")
	$couleurs = $pal.Split(",")
	$parts = @()
	foreach ($p in $txt.Split(";")) {
		$t = $p.Trim().Split(" ")
		$n = [double[]]($t[0..5] | ForEach-Object { [double]::Parse($_, $inv) })
		$neon = $t[-1] -eq "n"
		$rot = if ($t.Count -ge 10) { Rotation ([double]$t[7]) ([double]$t[8]) ([double]$t[9]) } else { @(@(1, 0, 0), @(0, 1, 0), @(0, 0, 1)) }
		$parts += , @{ c = @($n[0], $n[1], $n[2]); h = @(($n[3] / 2), ($n[4] / 2), ($n[5] / 2)); k = $couleurs[[int]$t[6]]; ax = $rot; neon = $neon }
	}
	$paires += , @{ id = $id; parts = $parts }
}

function Teinte($hex, $k) {
	$r = [Convert]::ToInt32($hex.Substring(0, 2), 16); $g = [Convert]::ToInt32($hex.Substring(2, 2), 16); $b = [Convert]::ToInt32($hex.Substring(4, 2), 16)
	"#{0:x2}{1:x2}{2:x2}" -f [int][math]::Min(255, $r * $k), [int][math]::Min(255, $g * $k), [int][math]::Min(255, $b * $k)
}

# Faces visibles d'une paire dans une vue : liste de { pts (écran, en studs), profondeur, couleur }
function Faces($paire, $vue) {
	$faces = New-Object System.Collections.ArrayList
	$i = 0
	foreach ($p in $paire.parts) {
		$i++
		for ($a = 0; $a -lt 3; $a++) {
			$b = ($a + 1) % 3; $c = ($a + 2) % 3
			foreach ($s in 1, -1) {
				$nrm = @(($s * $p.ax[$a][0]), ($s * $p.ax[$a][1]), ($s * $p.ax[$a][2]))
				$vis = Dot $nrm $vue.v
				if ($vis -le 0.001) { continue }
				$pts = @()
				$somme = 0
				foreach ($sg in @(@(1, 1), @(1, -1), @(-1, -1), @(-1, 1))) {
					$w = @(0, 0, 0)
					for ($j = 0; $j -lt 3; $j++) {
						$w[$j] = $p.c[$j] + $s * $p.h[$a] * $p.ax[$a][$j] + $sg[0] * $p.h[$b] * $p.ax[$b][$j] + $sg[1] * $p.h[$c] * $p.ax[$c][$j]
					}
					$pts += , @((Dot $w $vue.r), (-(Dot $w $vue.u)))
					$somme += Dot $w $vue.v
				}
				$k = if ($p.neon) { 1.15 } else { 0.62 + 0.38 * [math]::Max(0, (Dot $nrm $lumiere)) }
				[void]$faces.Add(@{ pts = $pts; z = $somme / 4 + $i * 1e-5; fill = (Teinte $p.k $k) })
			}
		}
	}
	, ($faces | Sort-Object { $_.z })
}

# Projection de toutes les paires, puis une échelle commune
$W = $Largeur; $H = $Hauteur; $marge = 10
$dessins = @{}
$etendue = [double]0
foreach ($paire in $paires) {
	$dessins[$paire.id] = @()
	foreach ($vue in $vues) {
		$fs = Faces $paire $vue
		$xs = $fs | ForEach-Object { $_.pts } | ForEach-Object { $_[0] }
		$ys = $fs | ForEach-Object { $_.pts } | ForEach-Object { $_[1] }
		$bx = @(($xs | Measure-Object -Minimum -Maximum).Minimum, ($xs | Measure-Object -Minimum -Maximum).Maximum)
		$by = @(($ys | Measure-Object -Minimum -Maximum).Minimum, ($ys | Measure-Object -Minimum -Maximum).Maximum)
		$etendue = [math]::Max($etendue, [math]::Max(($bx[1] - $bx[0]) / ($W - 2 * $marge), ($by[1] - $by[0]) / ($H - 2 * $marge)))
		$dessins[$paire.id] += , @{ faces = $fs; cx = ($bx[0] + $bx[1]) / 2; cy = ($by[0] + $by[1]) / 2; bas = $by[1] }
	}
}
$echelle = 1 / $etendue

function Svg($d, $titre) {
	$sb = New-Object Text.StringBuilder
	[void]$sb.Append("<svg width=`"$W`" height=`"$H`" viewBox=`"0 0 $W $H`" role=`"img`" aria-label=`"$titre`">")
	# Ombre au sol
	$oy = ($d.bas - $d.cy) * $echelle + $H / 2
	[void]$sb.Append(("<ellipse cx=`"{0}`" cy=`"{1}`" rx=`"{2}`" ry=`"9`" fill=`"#000000`" fill-opacity=`"0.12`"></ellipse>" -f ($W / 2), ($oy - 4).ToString("0.#", $inv), ($W * 0.36).ToString("0.#", $inv)))
	foreach ($f in $d.faces) {
		$pts = ($f.pts | ForEach-Object { (($_[0] - $d.cx) * $echelle + $W / 2).ToString("0.#", $inv) + "," + (($_[1] - $d.cy) * $echelle + $H / 2).ToString("0.#", $inv) }) -join " "
		[void]$sb.Append("<polygon points=`"$pts`" fill=`"$($f.fill)`" stroke=`"$($f.fill)`" stroke-width=`"0.6`" stroke-linejoin=`"round`"></polygon>")
	}
	[void]$sb.Append("</svg>")
	$sb.ToString()
}

if ($Inspection) {
	$sb = New-Object Text.StringBuilder
	[void]$sb.Append("<!doctype html><meta charset=`"utf-8`"><body style=`"margin:0;font:16px sans-serif;background:#eee`">")
	foreach ($paire in $paires) {
		[void]$sb.Append("<div style=`"display:flex;align-items:center;gap:4px;background:#fff;margin:4px`"><b style=`"width:120px`">$($paire.id)</b>")
		foreach ($d in $dessins[$paire.id]) { [void]$sb.Append((Svg $d $paire.id)) }
		[void]$sb.Append("</div>")
	}
	[IO.File]::WriteAllText($Sortie, $sb.ToString(), (New-Object Text.UTF8Encoding $false))
	return
}

$html = New-Object Text.StringBuilder
[void]$html.Append(@"
<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>$Titre</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Fredoka:wght@400;500;600;700&amp;display=swap" rel="stylesheet">
<style>
body{margin:0}
</style>
</helmet>
<div style="width: 1520px; box-sizing: border-box; padding: 48px 56px 56px; background: #FBF8F1; font-family: Fredoka, system-ui, sans-serif; color: #26221C; display: flex; flex-direction: column; gap: 28px">
<div style="display: flex; justify-content: space-between; align-items: flex-end; gap: 32px">
<div style="display: flex; flex-direction: column; gap: 6px">
<h1 style="margin: 0; font-size: 48px; line-height: 1.05; font-weight: 700">$Titre</h1>
<p style="margin: 0; font-size: 18px; color: #5B544A">$SousTitre Dessinées d'après les modèles construits dans Studio (cubes à studs, même échelle pour toutes).</p>
</div>
<p style="margin: 0; font-size: 15px; color: #5B544A; text-align: right">Une chaussure symétrique, clonée sur chaque pied<br>Pointe vers l'avant, rien au-dessus de 1,25 stud</p>
</div>

"@)

$parZone = @{}
foreach ($paire in $paires) { $n = $fiches[$paire.id][0]; $parZone[[int][math]::Ceiling($n / 3)] += , $paire }
$zonesPleines = @($zones | Where-Object { $parZone[[int]$_[0]] })
foreach ($z in $zonesPleines) {
	[void]$html.Append("<section style=`"background: $($z[2]); border-radius: 20px; padding: 22px 26px 26px; display: flex; flex-direction: column; gap: 14px`">`n")
	[void]$html.Append("<h2 style=`"margin: 0; font-size: 26px; font-weight: 600; color: $($z[3])`">Zone $($z[0]) · $($z[1])</h2>`n")
	[void]$html.Append("<div style=`"display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 18px`">`n")
	foreach ($paire in ($parZone[$z[0]] | Sort-Object { $fiches[$_.id][0] })) {
		$fi = $fiches[$paire.id]
		$sous = ($fi[0] - 1) % 3 + 1
		[void]$html.Append("<article style=`"background: #FFFFFF; border-radius: 16px; padding: 14px 16px 16px; display: flex; flex-direction: column; gap: 8px`">`n")
		[void]$html.Append("<div style=`"display: flex; justify-content: space-between; gap: 4px`">")
		for ($v = 0; $v -lt 2; $v++) {
			[void]$html.Append("<figure style=`"margin: 0; display: flex; flex-direction: column; align-items: center; gap: 0`">")
			[void]$html.Append((Svg $dessins[$paire.id][$v] "$($fi[1]), vue $($vues[$v].nom)"))
			[void]$html.Append("<figcaption style=`"font-size: 13px; color: #6B645A`">$($vues[$v].nom)</figcaption></figure>")
		}
		[void]$html.Append("</div>`n")
		[void]$html.Append("<div style=`"display: flex; justify-content: space-between; align-items: baseline; gap: 12px`"><h3 style=`"margin: 0; font-size: 22px; font-weight: 600`">$($fi[1])</h3><span style=`"font-size: 18px; font-weight: 600; color: $($z[3]); white-space: nowrap`">$($fi[2])</span></div>`n")
		[void]$html.Append("<p style=`"margin: 0; font-size: 15px; color: #5B544A`">Paire $($fi[0]) · sous-zone $($z[0])-$sous · $($paire.parts.Count) pièces</p>`n")
		[void]$html.Append("<p style=`"margin: 0; font-size: 15px; line-height: 1.4`">$($fi[3])</p>`n")
		[void]$html.Append("</article>`n")
	}
	[void]$html.Append("</div>`n</section>`n")
}
[void]$html.Append(@"
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"`$preview":{"width":1520,"height":$(220 + 470 * $zonesPleines.Count)}}'>
class Component extends DCLogic {
renderVals() {
return {};
}
}
</script>
</body>
</html>
"@)

$dossier = Split-Path $Sortie
if ($dossier -and -not (Test-Path $dossier)) { New-Item -ItemType Directory -Force $dossier | Out-Null }
[IO.File]::WriteAllText($Sortie, $html.ToString(), (New-Object Text.UTF8Encoding $false))
"Planche écrite : $Sortie (échelle $([math]::Round($echelle, 1)) px par stud)"
