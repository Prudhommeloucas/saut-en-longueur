# Textes, flèches et assemblage final des miniatures (T-804), après miniatures.py.
# Usage : powershell -File miniatures_textes.ps1 -Rendus <dossier des *_brut.png et *.json> -Sortie <dossier>
# Police : Luckiest Guy (licence libre), lue dans l'installation de Roblox. Peu de texte, valable en français et en anglais.
param([string]$Rendus, [string]$Sortie = "$PSScriptRoot/../images/vitrine/jeu")
Add-Type -AssemblyName System.Drawing
$police = Get-ChildItem "$env:LOCALAPPDATA/Roblox/Versions/*/content/fonts/LuckiestGuy-Regular.ttf" | Select-Object -First 1
$pfc = New-Object Drawing.Text.PrivateFontCollection
$pfc.AddFontFile($police.FullName)
$fam = $pfc.Families[0]

function Open-Image($n) { $i = [Drawing.Image]::FromFile("$Rendus/${n}_brut.png"); $b = New-Object Drawing.Bitmap $i; $i.Dispose(); $b }
function New-Dessin($b) { $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'; $g }
function Get-Degrade($r) {
	$br = New-Object Drawing.Drawing2D.LinearGradientBrush $r, ([Drawing.Color]::Red), ([Drawing.Color]::Blue), 0.0
	$cb = New-Object Drawing.Drawing2D.ColorBlend
	$cb.Colors = @('#FF2B4A', '#FF9A1F', '#FFEB24', '#35E84A', '#1FC4FF', '#B14DFF' | ForEach-Object { [Drawing.ColorTranslator]::FromHtml($_) })
	$cb.Positions = [single[]](0, 0.2, 0.4, 0.6, 0.8, 1)
	$br.InterpolationColors = $cb
	$br
}
# Texte centré en (x, y), haut de h pixels, cerné de noir ; couleur « arc » = dégradé arc-en-ciel
function Write-Titre($g, $t, $x, $y, $h, $coul = '#FFFFFF', $angle = 0, $bord = 0.2) {
	$p = New-Object Drawing.Drawing2D.GraphicsPath
	$p.AddString($t, $fam, 0, [single]$h, (New-Object Drawing.PointF 0, 0), [Drawing.StringFormat]::GenericTypographic)
	$r = $p.GetBounds()
	$m = New-Object Drawing.Drawing2D.Matrix
	$m.Translate([single]$x, [single]$y); $m.Rotate([single]$angle); $m.Translate([single](-$r.X - $r.Width / 2), [single](-$r.Y - $r.Height / 2))
	$pen = New-Object Drawing.Pen ([Drawing.Color]::FromArgb(255, 8, 8, 16)), ([single]($h * $bord)); $pen.LineJoin = 'Round'
	$etat = $g.Save(); $g.MultiplyTransform($m)
	$g.TranslateTransform(0, [single]($h * 0.05)); $g.DrawPath($pen, $p); $g.TranslateTransform(0, [single](-$h * 0.05)); $g.DrawPath($pen, $p)
	$br = if ($coul -eq 'arc') { Get-Degrade $r } else { New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml($coul)) }
	$g.FillPath($br, $p)
	$g.Restore($etat)
}
function Save-Png($b, $n) { $b.Save((Join-Path $Sortie "$n.png"), [Drawing.Imaging.ImageFormat]::Png) }
function Get-Reperes($n) { Get-Content "$Rendus/$n.json" -Raw | ConvertFrom-Json }

# 1. Couloir : les distances jusqu'au bout
$b = Open-Image 'couloir'; $g = New-Dessin $b; $W = $b.Width; $H = $b.Height; $k = $H / 1080; $p = Get-Reperes 'couloir'
Write-Titre $g '180m' ($W * 0.475) ($p.'180'[1] * $H) (92 * $k)
Write-Titre $g '360m' ($W * 0.468) ($p.'360'[1] * $H) (62 * $k)
Write-Titre $g '3600m' ($W * 0.70) ($H * 0.105) (150 * $k) 'arc' -6
$g.Dispose(); Save-Png $b 'miniature_1_couloir'; $b.Dispose()

# 2. Arc au-dessus des biomes, vers l'animal secret (gain réel : Dragon de lave, mutation Flamme)
$b = Open-Image 'arc'; $g = New-Dessin $b
Write-Titre $g 'SECRET' ($W * 0.855) ($H * 0.105) (104 * $k)
Write-Titre $g '$9.5M/s' ($W * 0.855) ($H * 0.215) (104 * $k) 'arc'
$g.Dispose(); Save-Png $b 'miniature_2_arc'; $b.Dispose()

# 3. Avant / après
$b = New-Object Drawing.Bitmap $W, $H; $g = New-Dessin $b
$i = Open-Image 'avant'; $g.DrawImage($i, 0, 0, [int]($W / 2), $H); $i.Dispose()
$i = Open-Image 'apres'; $g.DrawImage($i, [int]($W / 2), 0, [int]($W / 2), $H); $i.Dispose()
$g.FillRectangle([Drawing.Brushes]::White, [single]($W / 2 - 7 * $k), 0, [single](14 * $k), $H)
Write-Titre $g '10m' ($W * 0.25) ($H * 0.115) (180 * $k)
Write-Titre $g '3600m' ($W * 0.75) ($H * 0.115) (180 * $k) 'arc'
$f = New-Object Drawing.Drawing2D.GraphicsPath
$pts = @(-150, -38), @(30, -38), @(30, -95), @(160, 0), @(30, 95), @(30, 38), @(-150, 38) | ForEach-Object { New-Object Drawing.PointF ([single]($W / 2 + $_[0] * $k)), ([single]($H * 0.92 + $_[1] * $k)) }
$f.AddPolygon([Drawing.PointF[]]$pts)
$pen = New-Object Drawing.Pen ([Drawing.Color]::White), ([single](26 * $k)); $pen.LineJoin = 'Round'; $g.DrawPath($pen, $f)
$g.FillPath((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#FF1F35'))), $f)
$g.Dispose(); Save-Png $b 'miniature_3_avant_apres'; $b.Dispose()

# 4. Animal mystère
$b = Open-Image 'mystere'; $g = New-Dessin $b; $p = Get-Reperes 'mystere'
Write-Titre $g '?' ($p.bete[0] * $W) ($H * 0.665) (280 * $k) '#FFFFFF' 0 0.02
Write-Titre $g '!!' ($W * 0.50) ($H * 0.20) (230 * $k) '#FF1F35' 12
$g.Dispose(); Save-Png $b 'miniature_4_mystere'; $b.Dispose()

# Icône, sans texte
$b = Open-Image 'icone'
Save-Png $b 'icone_1024'
$c = New-Object Drawing.Bitmap 512, 512; $g = New-Dessin $c; $g.DrawImage($b, 0, 0, 512, 512); $g.Dispose(); Save-Png $c 'icone_512'; $c.Dispose(); $b.Dispose()
