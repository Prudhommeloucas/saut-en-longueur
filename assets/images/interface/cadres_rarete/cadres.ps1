# Cadres de rareté (256 × 256, fond transparent), même dessin que t306_cadres.py (Blender), sans Blender :
# carré arrondi, fond teinté transparent à 70 %, bord épais avec liseré sombre dehors et reflet clair dedans.
# T-503 (2026-12-15) : ajoute Peu commun et Secret (couleurs de Config/Index.RARETES) ; les cinq autres
# restent ceux de t306_cadres.py.
# Usage : powershell -File cadres.ps1  (écrit cadre_PeuCommun.png et cadre_Secret.png à côté du script)
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class Cadres {
	static double[] Rgb(string h) {
		return new double[] { Convert.ToInt32(h.Substring(0, 2), 16) / 255.0, Convert.ToInt32(h.Substring(2, 2), 16) / 255.0, Convert.ToInt32(h.Substring(4, 2), 16) / 255.0 };
	}
	static double Lisse(double v) { return Math.Max(0, Math.Min(1, 0.5 - v)); }
	// Distance signée à un carré arrondi centré (négative à l'intérieur)
	static double Dist(double x, double y, double demi, double r) {
		double qx = Math.Abs(x) - (demi - r), qy = Math.Abs(y) - (demi - r);
		double dehors = Math.Sqrt(Math.Pow(Math.Max(qx, 0), 2) + Math.Pow(Math.Max(qy, 0), 2));
		return dehors + Math.Min(Math.Max(qx, qy), 0) - r;
	}
	// melange : couleur vers laquelle le bord glisse en diagonale (null : aucune)
	public static void Faire(string fichier, string fonce, string clair, string melange) {
		const int T = 256; const double RAYON = 40, BORD = 14;
		double[] c = Rgb(fonce), cl = Rgb(clair), m = string.IsNullOrEmpty(melange) ? null : Rgb(melange);
		var bmp = new Bitmap(T, T, PixelFormat.Format32bppArgb);
		var px = new int[T * T];
		for (int py = 0; py < T; py++) for (int pxx = 0; pxx < T; pxx++) {
			double x = pxx + 0.5 - T / 2.0, y = (T / 2.0) - (py + 0.5); // y vers le haut
			double d = Dist(x, y, T / 2.0 - 3, RAYON);
			double t = y / T + 0.5;
			double aFond = Lisse(d) * 0.7;
			double dansBord = Lisse(d) * (1 - Lisse(d + BORD));
			double etale = Math.Pow(Math.Max(0, Math.Min(1, 1 - Math.Abs(x) / (T / 2.0 - RAYON))), 0.5);
			double reflet = (y > 0 && d < -3 && d > -BORD + 3) ? etale * 0.3 : 0;
			double mel = (x - y) / (2.0 * T) + 0.5;
			double[] col = new double[3];
			for (int k = 0; k < 3; k++) {
				double fond = c[k] * (0.22 + 0.16 * t) + cl[k] * 0.06 * t;
				double cb = d > -3 ? c[k] * 0.45 : (d < -BORD + 3 ? cl[k] : c[k]);
				double v = fond * (1 - dansBord) + cb * dansBord;
				v = Math.Min(1, v + reflet * dansBord);
				if (m != null) v = v * (1 - dansBord * mel * 0.7) + m[k] * dansBord * mel * 0.7;
				col[k] = Math.Max(0, Math.Min(1, v));
			}
			double a = Math.Max(aFond, dansBord);
			int A = (int)Math.Round(a * 255), R = (int)Math.Round(col[0] * 255), G = (int)Math.Round(col[1] * 255), B = (int)Math.Round(col[2] * 255);
			px[py * T + pxx] = (A << 24) | (R << 16) | (G << 8) | B;
		}
		var d2 = bmp.LockBits(new Rectangle(0, 0, T, T), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
		Marshal.Copy(px, 0, d2.Scan0, px.Length);
		bmp.UnlockBits(d2);
		bmp.Save(fichier, ImageFormat.Png);
		bmp.Dispose();
	}
}
"@
$ici = Split-Path -Parent $MyInvocation.MyCommand.Path
# Peu commun : vert de Config/Index ; Secret : bleu nuit de Config/Index, bord qui glisse vers le cyan (mystère)
[Cadres]::Faire((Join-Path $ici "cadre_PeuCommun.png"), "3DCB6C", "A6F0BE", $null)
[Cadres]::Faire((Join-Path $ici "cadre_Secret.png"), "2A2A55", "9A9AE0", "2BD9FF")
"cadres faits"
