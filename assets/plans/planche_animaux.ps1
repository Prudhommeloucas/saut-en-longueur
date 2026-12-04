# Planche Claude Design des animaux d'une zone, tirée du script de construction (assets/plans/animaux_zN.luau).
# Le script Luau reste la seule source : on modifie un animal là, puis on relance ceci et on republie la planche.
#   powershell -File assets/plans/planche_animaux.ps1 -Source assets/plans/animaux_z5.luau -Sortie <dossier>/project/Main.dc.html -Titre "Animaux de la zone 5 — Forêt" -Texte "..."
# Lignes lues : { "Nom", fx, fw, pz, pw, haut, h, C.couleur|"#hex"[, NEON] }, yeux(l, fxG, fxD, zAvant, haut, t[, C.couleur]),
# les couleurs C (local C = { a = "#..." } et C.a, C.b = "#...", "#..."), et ANIMAUX.Id = { rang, rarete, nom, phrase, ... }.
param(
	[Parameter(Mandatory = $true)][string]$Source,
	[Parameter(Mandatory = $true)][string]$Sortie,
	[Parameter(Mandatory = $true)][string]$Titre,
	[string]$Texte = "",
	[string]$Fond = "#EEF3E6",
	[string]$FondVue = "#E2ECD6",
	[string]$Sol = "#4A3A28",
	[string]$SolBord = "#5E8A3A"
)

$ErrorActionPreference = "Stop"
$lignes = [IO.File]::ReadAllLines((Resolve-Path $Source), [Text.Encoding]::UTF8)

$animaux = @()
$C = @{}
$parties = New-Object System.Collections.ArrayList

$reCouleurs = '(\w+)\s*=\s*"#([0-9A-Fa-f]{6})"'
$rePartie = '^\s*\{\s*"(\w+)",\s*(-?\d+),\s*(-?\d+),\s*(-?\d+),\s*(-?\d+),\s*(-?\d+),\s*(-?\d+),\s*(?:C\.(\w+)|"#([0-9A-Fa-f]{6})")(,\s*NEON)?\s*\},?\s*$'
$reYeux = '^\s*yeux\(l,\s*(-?\d+),\s*(-?\d+),\s*(-?\d+),\s*(-?\d+),\s*(\d+)(?:,\s*C\.(\w+))?\)'
$tete = $null
$reMulti = '^\s*((?:C\.\w+,\s*)*C\.\w+)\s*=\s*(.+)$'

function Ajouter($nom, $fx, $fw, $pz, $pw, $haut, $h, $couleur, $neon) {
	[void]$parties.Add([pscustomobject]@{ nom = $nom; fx = $fx; fw = $fw; pz = $pz; pw = $pw; haut = $haut; h = $h; couleur = $couleur; neon = $neon; i = $parties.Count })
}

foreach ($ligne in $lignes) {
	if ($ligne -match '^\s*do\s*$') { $C = @{}; $parties = New-Object System.Collections.ArrayList; continue }
	# Couleurs : « local C = { a = "#..." } », y compris coupé sur plusieurs lignes par StyLua
	if ($ligne -match '\w+\s*=\s*"#[0-9A-Fa-f]{6}"' -and $ligne -notmatch '^\s*C\.') {
		foreach ($m in [regex]::Matches($ligne, $reCouleurs)) { $C[$m.Groups[1].Value] = "#" + $m.Groups[2].Value.ToUpper() }
		continue
	}
	$mm = [regex]::Match($ligne, $reMulti)
	if ($mm.Success -and $ligne -notmatch '^\s*\{') {
		$noms = [regex]::Matches($mm.Groups[1].Value, 'C\.(\w+)') | ForEach-Object { $_.Groups[1].Value }
		$hex = [regex]::Matches($mm.Groups[2].Value, '"#([0-9A-Fa-f]{6})"') | ForEach-Object { "#" + $_.Groups[1].Value.ToUpper() }
		for ($k = 0; $k -lt @($noms).Count; $k++) { $C[@($noms)[$k]] = @($hex)[$k] }
		continue
	}
	$m = [regex]::Match($ligne, $rePartie)
	if ($m.Success) {
		$g = $m.Groups
		$couleur = if ($g[8].Success) { $C[$g[8].Value] } else { "#" + $g[9].Value.ToUpper() }
		if (-not $couleur) { throw "Couleur inconnue C.$($g[8].Value) : $ligne" }
		Ajouter $g[1].Value ([int]$g[2].Value) ([int]$g[3].Value) ([int]$g[4].Value) ([int]$g[5].Value) ([int]$g[6].Value) ([int]$g[7].Value) $couleur $g[10].Success
		continue
	}
	$m = [regex]::Match($ligne, $reYeux)
	if ($m.Success) {
		$g = $m.Groups
		$xg = [int]$g[1].Value; $xd = [int]$g[2].Value; $za = [int]$g[3].Value; $y = [int]$g[4].Value; $t = [int]$g[5].Value
		$c = if ($g[6].Success) { $C[$g[6].Value] } else { "#1B1B22" }
		Ajouter "OeilG" $xg $t ($za - $t) $t $y $t $c $false
		Ajouter "OeilD" $xd $t ($za - $t) $t $y $t $c $false
		Ajouter "RefletG" ($xg + 1) 2 $za 1 ($y + 1) 2 "#FFFFFF" $true
		Ajouter "RefletD" ($xd + $t - 3) 2 $za 1 ($y + 1) 2 "#FFFFFF" $true
		continue
	}
	# Fiche de l'animal, sur une ligne ou coupée sur plusieurs par StyLua
	if ($ligne -match '^\s*ANIMAUX\.\w+\s*=') { $tete = "" }
	if ($null -ne $tete) {
		$tete += " " + $ligne.Trim()
		if ($ligne -match '\}\s*$') {
			$champ = { param($n) [regex]::Match($tete, "$n\s*=\s*""?([^"",}]+)""?").Groups[1].Value.Trim() }
			$animaux += [pscustomobject]@{
				id = [regex]::Match($tete, 'ANIMAUX\.(\w+)').Groups[1].Value
				rang = [int](& $champ "rang"); rarete = (& $champ "rarete")
				nom = [regex]::Match($tete, 'nom\s*=\s*"([^"]+)"').Groups[1].Value
				phrase = [regex]::Match($tete, 'phrase\s*=\s*"([^"]+)"').Groups[1].Value
				parties = @($parties)
			}
			$tete = $null
		}
	}
}
if ($animaux.Count -eq 0) { throw "Aucun animal lu dans $Source" }

$RARETES = @{
	Commun    = @{ libelle = "Commun"; couleur = "#6B7280"; carte = ""; eclat = "" }
	PeuCommun = @{ libelle = "Peu commun"; couleur = "#2E8B3E"; carte = ""; eclat = "" }
	Rare      = @{ libelle = "Rare"; couleur = "#2563EB"; carte = ""; eclat = "blu" }
	Epique    = @{ libelle = "Épique"; couleur = "#8B3FD9"; carte = " epi"; eclat = "vio" }
	Mythique  = @{ libelle = "Mythique"; couleur = "#D6336C"; carte = " myth"; eclat = "pk" }
	Secret    = @{ libelle = "Secret"; couleur = "#14142A"; carte = " secret"; eclat = "cy" }
}

function Bloc($p, $gauche, $largeur) {
	$cl = if ($p.neon) { "c l" } else { "c" }
	$ombre = if ($p.neon) { ";box-shadow:0 0 6px $($p.couleur)" } else { "" }
	"<div class=`"$cl`" style=`"left:$($gauche)px;top:$($p.haut)px;width:$($largeur)px;height:$($p.h)px;background-color:$($p.couleur)$ombre`"></div>"
}

function Eclats($r, $secret) {
	$e = $RARETES[$r].eclat
	if (-not $e) { return "" }
	$s = "<div class=`"sp $e`" style=`"left:14px;top:24px`"></div><div class=`"sp $e d2`" style=`"left:140px;top:40px`"></div><div class=`"sp $e d3`" style=`"left:16px;top:104px`"></div>"
	if ($r -eq "Mythique") { $s = "<div class=`"halo`" style=`"left:20px;top:-4px;width:120px;height:120px;background:radial-gradient(circle,rgba(255,92,138,.45) 0%,rgba(255,180,90,.18) 45%,transparent 70%)`"></div>" + $s }
	if ($r -eq "Secret") { $s = "<div class=`"halo`" style=`"left:20px;top:-4px;width:120px;height:120px;background:radial-gradient(circle,rgba(110,231,255,.45) 0%,rgba(110,123,255,.22) 45%,transparent 70%)`"></div>" + $s }
	$s
}

function Carte($a) {
	$r = $RARETES[$a.rarete]
	$secret = $a.rarete -eq "Secret"
	$fondVue = if ($secret) { "#1E2A2E" } else { $FondVue }
	$face = ($a.parties | Sort-Object @{ e = { $_.pz + $_.pw } }, @{ e = { $_.i } }) | ForEach-Object { Bloc $_ $_.fx $_.fw }
	$profil = ($a.parties | Sort-Object @{ e = { -($_.fx) } }, @{ e = { $_.i } }) | ForEach-Object { Bloc $_ $_.pz $_.pw }
	$couleurs = @($a.parties | Where-Object { -not $_.neon -and $_.couleur -ne "#1B1B22" } | ForEach-Object { $_.couleur } | Select-Object -Unique -First 4)
	$sw = ($couleurs | ForEach-Object { "<span style=`"background-color:$_`"></span>" }) -join ""
	$ecl = Eclats $a.rarete $secret
	$sol = "<div class=`"g`" style=`"background-color:$Sol;box-shadow:inset 0 3px 0 $SolBord`"></div>"
	@"
<div class="card$($r.carte)">
<div class="hd"><div><div class="nm">$($a.nom)</div><div class="tag">$($a.phrase)</div></div><span class="pill" style="background-color: $($r.couleur)">$($r.libelle)</span></div>
<div class="views">
<figure class="fig"><div class="vf" style="background-color:$fondVue"><div class="v">
$ecl
$($face -join "`n")
$sol
</div></div><figcaption>Face</figcaption></figure>
<figure class="fig"><div class="vp" style="background-color:$fondVue"><div class="v">
$($profil -join "`n")
$sol
</div></div><figcaption>Profil</figcaption></figure>
</div>
<div class="ft"><div class="sw">$sw</div><span>$($a.parties.Count) Parts</span></div>
</div>
"@
}

function Rangee($titre, $sous, $liste) {
	$cartes = ($liste | ForEach-Object { Carte $_ }) -join "`n"
	@"
<div class="row">
<div class="rowlab"><b>$titre</b><span>$sous</span></div>
<div class="cards">
$cartes
</div>
</div>
"@
}

$parRang = @{}
foreach ($a in $animaux) { $parRang[$a.rang] = $a }
$r1 = Rangee "Sous-zone 1" "rangs 1 à 3 · chances 75 %, 20 %, 5 %" @($parRang[1], $parRang[2], $parRang[3])
$r2 = Rangee "Sous-zone 2" "rangs 4 et 5 · chances 80 %, 20 %" @($parRang[4], $parRang[5])
$r3 = Rangee "Sous-zone 3" "rangs 6 à 8 · chances 75 %, 20 %, 5 % · secret 0,1 %" @($parRang[6], $parRang[7], $parRang[8], $parRang[0])

$pills = ($RARETES.Keys | Sort-Object { @("Commun", "PeuCommun", "Rare", "Epique", "Mythique", "Secret").IndexOf($_) } | ForEach-Object {
		$x = $RARETES[$_]
		$extra = if ($_ -eq "Secret") { "; box-shadow: inset 0 0 0 2px #6E7BFF" } else { "" }
		"<span class=`"pill`" style=`"background-color: $($x.couleur)$extra`">$($x.libelle)</span>"
	}) -join "`n"

$html = @"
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
<link href="https://fonts.googleapis.com/css2?family=Nunito:wght@600;700;800;900&amp;display=swap" rel="stylesheet">
<style>
body{margin:0}
a{color:#2F6B1E}a:hover{color:#1E4A12}
.card{width:376px;box-sizing:border-box;background:#FFFFFF;border-radius:20px;padding:16px 20px 14px;display:flex;flex-direction:column;gap:10px;box-shadow:0 3px 0 #CFDCC2;border:3px solid #FFFFFF}
.card.secret{background:#14142A;color:#F2F2FF;box-shadow:0 0 0 2px #6E7BFF,0 0 28px rgba(110,123,255,.45);border-color:#14142A}
.card.myth{box-shadow:0 0 0 2px #FF5C8A,0 0 26px rgba(255,92,138,.5)}
.card.epi{box-shadow:0 0 0 2px #B98CF0,0 0 18px rgba(155,81,224,.35)}
.hd{display:flex;justify-content:space-between;align-items:flex-start;gap:12px}
.nm{font-size:25px;font-weight:900;line-height:1.1}
.tag{font-size:14px;font-weight:700;color:#3E4E32;margin-top:3px;font-style:italic}
.secret .tag{color:#C3C6F5}
.pill{font-size:13px;font-weight:800;padding:5px 12px;border-radius:999px;color:#FFFFFF;white-space:nowrap}
.views{display:flex;gap:16px;align-items:flex-end}
.fig{margin:0;display:flex;flex-direction:column;align-items:center;gap:4px}
.fig figcaption{font-size:11px;font-weight:800;color:#4A5A3C;text-transform:uppercase;letter-spacing:.08em}
.secret .fig figcaption{color:#B9B9D6}
.vf{width:200px;height:170px;border-radius:14px;overflow:hidden;position:relative}
.vp{width:120px;height:102px;border-radius:12px;overflow:hidden;position:relative}
.v{position:absolute;left:0;top:0;width:160px;height:136px;transform-origin:0 0}
.vf .v{transform:scale(1.25)}
.vp .v{transform:scale(.75)}
.g{position:absolute;left:0;top:128px;width:160px;height:8px}
.c{position:absolute;box-shadow:inset 0 -3px 0 rgba(0,0,0,.14),inset 0 2px 0 rgba(255,255,255,.26);background-image:radial-gradient(circle at 4px 4px,rgba(255,255,255,.3) 1.4px,transparent 2px);background-size:8px 8px;border-radius:1px}
.l{background-image:none}
.sp{position:absolute;width:6px;height:6px;transform:rotate(45deg);background:#FFFFFF;box-shadow:0 0 6px #FFFFFF;animation:tw 1.8s ease-in-out infinite}
.sp.blu{background:#CFE0FF;box-shadow:0 0 6px #8FB4FF}
.sp.vio{background:#E4CCFF;box-shadow:0 0 8px #B98CF0}
.sp.pk{background:#FFD1DE;box-shadow:0 0 8px #FF5C8A}
.sp.cy{background:#BFF6FF;box-shadow:0 0 8px #6EE7FF}
.sp.d2{animation-delay:.6s}.sp.d3{animation-delay:1.2s}
@keyframes tw{0%,100%{opacity:.25;transform:rotate(45deg) scale(.6)}50%{opacity:1;transform:rotate(45deg) scale(1.1)}}
.halo{position:absolute;border-radius:50%;animation:pu 2.6s ease-in-out infinite}
@keyframes pu{0%,100%{opacity:.55}50%{opacity:1}}
.ft{display:flex;justify-content:space-between;align-items:center;font-size:13px;font-weight:700;color:#4A5A3C}
.secret .ft{color:#B9B9D6}
.sw{display:flex;gap:6px}
.sw span{width:20px;height:20px;border-radius:6px;box-shadow:inset 0 0 0 1px rgba(0,0,0,.15)}
.row{display:flex;flex-direction:column;gap:12px}
.rowlab{display:flex;align-items:baseline;gap:12px}
.rowlab b{font-size:20px;font-weight:900}
.rowlab span{font-size:14px;font-weight:700;color:#4A5A3C}
.cards{display:flex;gap:24px;align-items:stretch}
</style>
</helmet>
<div style="width: 1680px; height: 1440px; box-sizing: border-box; padding: 44px 52px; background-color: $Fond; color: #1F2A1A; font-family: 'Nunito', system-ui, sans-serif; display: flex; flex-direction: column; gap: 26px">

<div style="display: flex; justify-content: space-between; align-items: flex-end; gap: 32px">
<div>
<h1 style="margin: 0; font-size: 44px; font-weight: 900">$Titre</h1>
<p style="margin: 8px 0 0; font-size: 17px; font-weight: 600; color: #3E4E32; max-width: 980px">$Texte</p>
</div>
<div style="display: flex; gap: 8px; flex-wrap: wrap; justify-content: flex-end; max-width: 560px">
$pills
</div>
</div>

$r1
$r2
$r3

</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"`$preview":{"width":1680,"height":1440}}'>
class Component extends DCLogic {
renderVals() {
return {};
}
}
</script>
</body>
</html>
"@

$dossier = Split-Path -Parent $Sortie
if ($dossier -and -not (Test-Path $dossier)) { New-Item -ItemType Directory -Force $dossier | Out-Null }
[IO.File]::WriteAllText($Sortie, $html, (New-Object Text.UTF8Encoding($false)))
"Planche écrite : $Sortie ($($animaux.Count) animaux : " + (($animaux | ForEach-Object { "$($_.id)=$($_.parties.Count)" }) -join ", ") + ")"
