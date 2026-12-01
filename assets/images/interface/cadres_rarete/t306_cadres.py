# T-306 : cinq cadres de rareté pour les cases de compagnons (256 × 256, fond transparent).
# Lancer sans fenêtre : blender-launcher.exe -b --factory-startup --python t306_cadres.py
# Couleurs : Config/Compagnons.COULEURS_RARETE. Le cadre a un fond teinté et un bord épais ; l'icône du compagnon
# se pose par-dessus, à 80 % de la case. Découpe en neuf zones possible (SliceCenter 48, 48, 208, 208).
import bpy, numpy as np, os

DOSSIER = os.path.dirname(os.path.abspath(__file__))
T = 256
RAYON = 40
BORD = 14

RARETES = {
    "Commun": ("9AA4B2", "C9CFD8"),
    "Rare": ("1E90FF", "7CC4FF"),
    "Epique": ("9B5CFF", "C9A6FF"),
    "Legendaire": ("FFC83D", "FFF0A8"),
    "Mythique": ("FF4F8B", "FFB0D0"),
}


def rgb(h):
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)], dtype=np.float32)


def distance_rect(x, y, demi, r):
    # Distance signée à un carré arrondi centré (négative à l'intérieur)
    qx = np.abs(x) - (demi - r)
    qy = np.abs(y) - (demi - r)
    dehors = np.sqrt(np.maximum(qx, 0) ** 2 + np.maximum(qy, 0) ** 2)
    return dehors + np.minimum(np.maximum(qx, qy), 0) - r


yy, xx = np.mgrid[0:T, 0:T].astype(np.float32) + 0.5
x = xx - T / 2
y = yy - T / 2  # y vers le haut (les pixels de Blender partent du bas)
d = distance_rect(x, y, T / 2 - 3, RAYON)


def lisse(v):
    return np.clip(0.5 - v, 0, 1)


for nom, (fonce, clair) in RARETES.items():
    c, cl = rgb(fonce), rgb(clair)
    sombre = c * 0.45
    img = np.zeros((T, T, 4), dtype=np.float32)
    # Fond : dégradé sombre de la couleur (plus clair en haut), transparent à 70 %, pour qu'un compagnon
    # Or ou Argent reste lisible sur un cadre Légendaire ou Commun
    t = (y / T + 0.5)[..., None]
    fond = c * (0.22 + 0.16 * t) + cl * 0.06 * t
    a_fond = lisse(d) * 0.7
    # Bord : couleur pleine, liseré sombre à l'extérieur et reflet clair à l'intérieur
    dans_bord = lisse(d) * (1 - lisse(d + BORD))
    couleur_bord = np.where((d > -3)[..., None], sombre, np.where((d < -BORD + 3)[..., None], cl, c))
    # Reflet du haut : bande brillante dans le bord seulement (sans toucher le liseré sombre), estompée vers les coins
    etale = np.clip(1 - np.abs(x) / (T / 2 - RAYON), 0, 1) ** 0.5
    reflet = ((y > 0) & (d < -3) & (d > -BORD + 3)).astype(np.float32) * etale
    reflet = reflet[..., None] * 0.3
    col = fond * (1 - dans_bord[..., None]) + couleur_bord * dans_bord[..., None]
    col = np.clip(col + reflet * dans_bord[..., None], 0, 1)
    if nom == "Mythique":
        # Mythique : dégradé rose vers violet sur le bord
        mel = ((x - y) / (2 * T) + 0.5)[..., None]
        col = col * (1 - dans_bord[..., None] * mel * 0.7) + rgb("9B5CFF") * dans_bord[..., None] * mel * 0.7
    alpha = np.maximum(a_fond, dans_bord)
    img[..., :3] = col
    img[..., 3] = alpha
    im = bpy.data.images.new(nom, T, T, alpha=True)
    im.colorspace_settings.name = "sRGB"
    im.pixels = img.ravel()
    im.filepath_raw = os.path.join(DOSSIER, f"cadre_{nom}.png")
    im.file_format = "PNG"
    im.save()
