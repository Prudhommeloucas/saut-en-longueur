# Détoure une icône générée sur un fond uni de couleur clé (magenta par défaut, T-503, Canva) et l'enregistre
# en PNG transparent, à la taille voulue.
# Tout pixel proche de la couleur clé devient transparent, y compris dans les trous fermés (centre d'une roue).
# Bord adouci : l'alpha suit la distance à la clé, et la teinte de la clé est retirée des pixels à moitié
# transparents (pas de liseré magenta).
# Usage : powershell -File detourer.ps1 entree.png sortie.png [-Taille 1024] [-Cle auto|FF00FF] [-Seuil 60] [-Doux 90]
# -Cle auto prend la couleur des quatre coins.
param(
	[Parameter(Mandatory = $true)][string]$Entree,
	[Parameter(Mandatory = $true)][string]$Sortie,
	[int]$Taille = 1024,
	[string]$Cle = "FF00FF",
	[int]$Seuil = 60, # distance à la clé en dessous de laquelle le pixel est fond
	[int]$Doux = 90 # largeur du bord adouci (distance au-delà du seuil)
)
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class Detourage {
	public static Bitmap Detourer(Bitmap src, int kr, int kg, int kb, int seuil, int doux) {
		int w = src.Width, h = src.Height;
		var bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
		using (var g = Graphics.FromImage(bmp)) g.DrawImage(src, 0, 0, w, h);
		var d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
		int n = w * h;
		var px = new int[n];
		Marshal.Copy(d.Scan0, px, 0, n);
		for (int i = 0; i < n; i++) {
			int b = px[i] & 255, gg = (px[i] >> 8) & 255, r = (px[i] >> 16) & 255;
			double dist = Math.Sqrt((r - kr) * (r - kr) + (gg - kg) * (gg - kg) + (b - kb) * (b - kb));
			if (dist <= seuil) { px[i] = 0; continue; }
			if (dist >= seuil + doux) continue;
			double a = (dist - seuil) / doux;
			// couleur = a * vraie + (1 - a) * clé  =>  vraie = (couleur - (1 - a) * clé) / a
			Func<int, int, int> net = (c, k) => (int)Math.Max(0, Math.Min(255, (c - (1 - a) * k) / Math.Max(a, 0.05)));
			r = net(r, kr); gg = net(gg, kg); b = net(b, kb);
			int al = (int)Math.Round(a * 255);
			px[i] = (al << 24) | (r << 16) | (gg << 8) | b;
		}
		Marshal.Copy(px, 0, d.Scan0, n);
		bmp.UnlockBits(d);
		return bmp;
	}
}
"@
$src = [System.Drawing.Bitmap]::FromFile((Resolve-Path $Entree))
if ($Cle -eq "auto") {
	# Couleur clé = moyenne des quatre coins (8 × 8 pixels chacun) : le générateur ne rend pas toujours le même magenta
	$r = 0; $v = 0; $b = 0; $nb = 0
	$xd = $src.Width - 8; $yb = $src.Height - 8
	foreach ($c in @(@(0, 0), @($xd, 0), @(0, $yb), @($xd, $yb))) {
		for ($x = 0; $x -lt 8; $x++) { for ($y = 0; $y -lt 8; $y++) {
			$p = $src.GetPixel($c[0] + $x, $c[1] + $y); $r += $p.R; $v += $p.G; $b += $p.B; $nb++
		} }
	}
	$kr = [int]($r / $nb); $kg = [int]($v / $nb); $kb = [int]($b / $nb)
} else {
	$kr = [Convert]::ToInt32($Cle.Substring(0, 2), 16)
	$kg = [Convert]::ToInt32($Cle.Substring(2, 2), 16)
	$kb = [Convert]::ToInt32($Cle.Substring(4, 2), 16)
}
$det = [Detourage]::Detourer($src, $kr, $kg, $kb, $Seuil, $Doux)
$out = New-Object System.Drawing.Bitmap($Taille, $Taille, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($out)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
$g.DrawImage($det, 0, 0, $Taille, $Taille)
$g.Dispose()
$out.Save($Sortie, [System.Drawing.Imaging.ImageFormat]::Png)
$out.Dispose(); $det.Dispose(); $src.Dispose()
"detouree : $Sortie"
