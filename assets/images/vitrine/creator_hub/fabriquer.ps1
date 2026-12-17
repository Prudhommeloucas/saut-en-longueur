# Icones 512 x 512 des passes et produits pour le Creator Hub (H-016, preparation de T-703).
# Chaque icone : degrade de la famille, icone 3D du HUD (assets/images/icones/hud), quantite ou multiplicateur.
# Roblox montre les passes dans un cercle : tout le contenu tient dans le disque central.
# Lancer depuis la racine du depot :
#   powershell -NoProfile -ExecutionPolicy Bypass -File assets/images/vitrine/creator_hub/fabriquer.ps1
Add-Type -AssemblyName System.Drawing
$racine = Resolve-Path (Join-Path $PSScriptRoot '../../../..')
$hud = Join-Path $racine 'assets/images/icones/hud'
$x = [char]0xD7

function Couleur($hex) { [System.Drawing.ColorTranslator]::FromHtml('#' + $hex) }

function Icone($dossier, $nom, $c1, $c2, $image, $texte, $badge) {
	$t = 512
	$b = New-Object System.Drawing.Bitmap $t, $t
	$g = [System.Drawing.Graphics]::FromImage($b)
	$g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'
	$g.TextRenderingHint = 'AntiAliasGridFit'; $g.PixelOffsetMode = 'HighQuality'
	$r = New-Object System.Drawing.Rectangle 0, 0, $t, $t
	$fond = New-Object System.Drawing.Drawing2D.LinearGradientBrush $r, (Couleur $c1), (Couleur $c2), 90
	$g.FillRectangle($fond, $r)
	# halo clair derriere l'icone
	$halo = New-Object System.Drawing.Drawing2D.GraphicsPath
	$halo.AddEllipse(56, 40, 400, 400)
	$pb = New-Object System.Drawing.Drawing2D.PathGradientBrush $halo
	$pb.CenterColor = [System.Drawing.Color]::FromArgb(110, 255, 255, 255)
	$pb.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 255, 255, 255))
	$g.FillPath($pb, $halo)
	$im = [System.Drawing.Image]::FromFile((Join-Path $hud "$image.png"))
	if ($texte) { $g.DrawImage($im, 106, 40, 300, 300) } else { $g.DrawImage($im, 76, 76, 360, 360) }
	$im.Dispose()
	# badge : petite icone posee en haut a droite (le trefle du saut chanceux cache la fleche du saut auto)
	if ($badge) { $bi = [System.Drawing.Image]::FromFile((Join-Path $hud "$badge.png")); $g.DrawImage($bi, 268, 22, 170, 170); $bi.Dispose() }
	if ($texte) {
		$taille = if ($texte.Length -le 3) { 120 } elseif ($texte.Length -le 5) { 96 } else { 80 }
		$chemin = New-Object System.Drawing.Drawing2D.GraphicsPath
		$format = New-Object System.Drawing.StringFormat
		$format.Alignment = 'Center'; $format.LineAlignment = 'Center'
		$famille = New-Object System.Drawing.FontFamily 'Arial Black'
		$chemin.AddString($texte, $famille, 0, $taille, (New-Object System.Drawing.RectangleF 0, 300, $t, 160), $format)
		$contour = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 25, 20, 45)), 18
		$contour.LineJoin = 'Round'
		$g.DrawPath($contour, $chemin)
		$g.FillPath([System.Drawing.Brushes]::White, $chemin)
	}
	New-Item -ItemType Directory -Force (Join-Path $PSScriptRoot $dossier) | Out-Null
	$b.Save((Join-Path $PSScriptRoot "$dossier/$nom.png"), [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose(); $b.Dispose()
}

# Passes : une couleur par passe
Icone passes Pieces '3DF06A' '0B8F3A' 'argent_x2' $null
Icone passes Squats 'FF6B6B' 'B3122E' 'squats_x2' $null
Icone passes SautAuto '5EC8FF' '1D5FD1' 'saut_auto' $null
Icone passes Chance '9BF26B' '1F9E4A' 'chance' "$x`2"
Icone passes GrandEnclos 'FFD36B' 'D9861A' 'enclos' '+10'
Icone passes Repos '8E7BFF' '2E1F8F' 'repos' $null

# Produits : une couleur par famille, la quantite en bas
$sauts = @{ SautChanceux = '1'; SautsChanceux3 = '3'; SautsChanceux10 = '10'; SautsChanceux35 = '35'; SautsChanceux60 = '60' }
foreach ($k in $sauts.Keys) { Icone produits $k 'C77DFF' '6A1FC2' 'saut_auto' "$x$($sauts[$k])" 'chance' }
$argent = @{ Argent15 = '15 min'; Argent45 = '45 min'; Argent90 = '90 min'; Argent300 = '5 h' }
foreach ($k in $argent.Keys) { Icone produits $k '00E339' '00A52E' $(if ($k -eq 'Argent300') { 'coffre' } else { 'argent' }) $argent[$k] }
$sueur = @{ Sueur30 = '30 min'; Sueur90 = '90 min'; Sueur240 = '4 h' }
foreach ($k in $sueur.Keys) { Icone produits $k 'FFB700' 'FF7D00' 'force' $sueur[$k] }
foreach ($m in 2, 4, 8, 16) { Icone produits "ChanceServeur$m" '4FE3FF' '1478D4' 'chance_serveur' "$x$m" }
'Icones faites.'
