# Textures des mutations (H-043) : sept motifs raccordables, dessinés par calcul.
# Usage : python generer.py  (numpy et pillow). Écrit <Mutation>_couleur / _relief / _lueur .png à côté du script.
# Motifs grands et peu nombreux : ils doivent se lire sur téléphone. Relief au format OpenGL (vert vers le haut).
from pathlib import Path

import numpy as np
from PIL import Image

N = 512
ICI = Path(__file__).parent
yy, xx = np.mgrid[0:N, 0:N] / N


def bruit(graine, echelle, pente=2.0):
    """Nuage raccordable entre 0 et 1 ; echelle = nombre de grandes taches par côté."""
    r = np.random.default_rng(graine)
    f = np.hypot(np.fft.fftfreq(N) * N, (np.fft.fftfreq(N) * N)[:, None])
    filtre = np.where(f > 0, 1 / (1 + (f / echelle) ** pente), 0)
    v = np.fft.ifft2(np.fft.fft2(r.normal(size=(N, N))) * filtre).real
    bas, haut = np.percentile(v, [1, 99])
    return np.clip((v - bas) / (haut - bas), 0, 1)


def points(graine, n):
    """n × n points sur une grille secouée, pour des cellules de taille voisine."""
    r = np.random.default_rng(graine)
    g = np.stack(np.meshgrid(np.arange(n), np.arange(n)), -1).reshape(-1, 2)
    return ((g + 0.5 + r.uniform(-0.38, 0.38, (n * n, 2))) / n) % 1


def cellules(pts, dx=0, dy=0):
    """Cellules raccordables : numéro, distance au bord, écart au centre."""
    ex = (xx + dx)[..., None] - pts[:, 0]
    ey = (yy + dy)[..., None] - pts[:, 1]
    ex -= np.round(ex)
    ey -= np.round(ey)
    d = ex * ex + ey * ey
    o = np.argpartition(d, 1, -1)[..., :2]  # les deux plus proches, dans l'ordre
    prend = lambda a, k: np.take_along_axis(a, o[..., k : k + 1], -1)[..., 0]
    return o[..., 0], np.sqrt(prend(d, 1)) - np.sqrt(prend(d, 0)), prend(ex, 0), prend(ey, 0)


def degrade(t, *arrets):
    t = np.clip(t, 0, 1)
    p = [a[0] for a in arrets]
    return np.stack([np.interp(t, p, [a[1][c] for a in arrets]) for c in range(3)], -1)


def doux(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def melange(a, b, t):
    return a + (np.asarray(b, float) - a) * t[..., None]


def enregistrer(nom, couleur, hauteur, force, lueur=None):
    Image.fromarray(np.clip(couleur, 0, 255).astype("uint8")).save(ICI / f"{nom}_couleur.png")
    gx = (np.roll(hauteur, -1, 1) - np.roll(hauteur, 1, 1)) * force
    gy = (np.roll(hauteur, -1, 0) - np.roll(hauteur, 1, 0)) * force
    n = np.stack([-gx, gy, np.ones_like(gx)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    Image.fromarray(np.round(127 + 127 * n).astype("uint8")).save(ICI / f"{nom}_relief.png")
    if lueur is not None:
        Image.fromarray(np.clip(lueur * 255, 0, 255).astype("uint8")).save(ICI / f"{nom}_lueur.png")


def facettes(graine, n):
    """Éclats taillés : chaque cellule est un plan incliné. Rend ton, bord et hauteur."""
    num, bord, ex, ey = cellules(points(graine, n))
    r = np.random.default_rng(graine + 1)
    a = r.uniform(0, 2 * np.pi, n * n)[num]
    pente = (ex * np.cos(a) + ey * np.sin(a)) * n
    return r.permutation(n * n)[num] / (n * n - 1), bord * n, pente, num


# Doré : or martelé, creux ronds et bords polis
_, bord, ex, ey = cellules(points(3, 6))
creux = np.clip(np.hypot(ex, ey) * 6 / 0.75, 0, 1) ** 2
ton = 0.55 * creux + 0.3 * bruit(4, 3) + 0.15 * (0.5 - (ex + ey) * 4)
or_ = degrade(ton, (0, (240, 164, 20)), (0.45, (255, 206, 48)), (0.8, (255, 232, 110)), (1, (255, 250, 200)))
enregistrer("Dore", or_, creux, 9)

# Cristal : grands éclats de glace, arêtes blanches
ton, bord, pente, _ = facettes(11, 4)
t = 0.62 * ton + 0.38 * (0.5 + pente * 0.6)
glace = degrade(t, (0, (24, 112, 226)), (0.4, (66, 176, 255)), (0.75, (142, 224, 255)), (1, (226, 250, 255)))
arete = 1 - doux(0.03, 0.09, bord)
enregistrer("Cristal", melange(glace, (255, 255, 255), arete * 0.9), pente * 0.5, 14, arete * 0.6 + 0.08)

# Émeraude : pierres à pans coupés, taille à degrés, en quinconce


u, v = (xx * 2) % 1 * 2 - 1, (yy * 2 + 0.5 * (np.floor(xx * 2) % 2)) % 1 * 2 - 1
d = np.maximum(np.maximum(abs(u), abs(v)), (abs(u) + abs(v)) / 1.45)
cote = np.floor((np.arctan2(v, u) / (2 * np.pi) * 8 + 0.5) % 8).astype(int)
eclat = np.array([0.35, 0.05, 0.2, 0.55, 0.75, 1.0, 0.85, 0.6])[cote]
degre = np.digitize(d, [0.42, 0.68, 0.93])
t = np.choose(degre, [0.62 + 0.25 * (-u - v), 0.25 + 0.6 * eclat, 0.08 + 0.62 * eclat, 0 * d])
vert = degrade(t, (0, (0, 128, 62)), (0.35, (0, 178, 82)), (0.7, (40, 232, 118)), (1, (190, 255, 212)))
arete = sum(np.exp(-(((d - r) / 0.014) ** 2)) for r in (0.42, 0.68, 0.91))
h = np.interp(d, [0, 0.42, 0.68, 0.93, 1], [1, 1, 0.72, 0.2, 0])
enregistrer("Emeraude", melange(vert, (190, 255, 214), np.clip(arete, 0, 1) * 0.55), h, 12)

# Flamme : plaques de roche brûlée, lave dans les fissures
dx, dy = (bruit(21, 5) - 0.5) * 0.09, (bruit(22, 5) - 0.5) * 0.09
num, bord, _, _ = cellules(points(23, 4), dx, dy)
bord *= 4
lave = 1 - doux(0.02, 0.2, bord)
roche = degrade(bruit(24, 9), (0, (58, 16, 14)), (0.6, (112, 30, 18)), (1, (168, 48, 20)))
feu = degrade(lave, (0, (190, 40, 10)), (0.5, (255, 104, 10)), (1, (255, 226, 84)))
enregistrer("Flamme", melange(roche, feu, doux(0, 0.45, lave)), doux(0.08, 0.4, bord), 7, lave**1.3)

# Foudre : arcs électriques en réseau, cyan sur un orage bleu (pas de traits blancs)
def arcs(graine, n, secousse):
    dx, dy = (bruit(graine, 7, 2.7) - 0.5) * secousse, (bruit(graine + 1, 7, 2.7) - 0.5) * secousse
    return cellules(points(graine + 2, n), dx, dy)[1] * n


gros, fins = arcs(31, 3, 0.22), arcs(36, 5, 0.14)
coeur = np.clip(np.exp(-((gros / 0.05) ** 2)) + 0.45 * np.exp(-((fins / 0.04) ** 2)), 0, 1)
halo = np.clip(np.exp(-gros / 0.16) + 0.3 * np.exp(-fins / 0.12), 0, 1)
orage = degrade(bruit(33, 4), (0, (6, 14, 84)), (0.6, (14, 44, 172)), (1, (28, 84, 226)))
plasma = melange(melange(orage, (24, 132, 255), halo * 0.85), (120, 240, 255), coeur)
enregistrer("Foudre", plasma, coeur, 3, np.clip(coeur + 0.35 * halo, 0, 1))

# Diamant : grands triangles taillés, blancs et bleu glace, quelques éclats de couleur franche
k = 4
i, j = np.floor(xx * k).astype(int), np.floor(yy * k).astype(int)
u, v = (xx * k) % 1, (yy * k) % 1
u = np.where((i + j) % 2 == 1, 1 - u, u)  # diagonales alternées : les triangles forment des étoiles
tri = (i * k + j) * 2 + (u > v)
rng = np.random.default_rng(56)
lum = rng.permutation(np.linspace(0, 1, 2 * k * k))[tri]
angle = rng.uniform(0, 2 * np.pi, 2 * k * k)[tri]
pente = (u - 0.5) * np.cos(angle) + (v - 0.5) * np.sin(angle)
brillant = degrade(lum * 0.8 + 0.1 + pente * 0.35, (0, (96, 158, 226)), (0.45, (196, 228, 252)), (0.8, (255, 255, 255)))
arc = np.array([(255, 92, 164), (255, 206, 64), (64, 232, 168), (70, 168, 255), (164, 104, 255)], float)
teinte = np.where(rng.permutation(2 * k * k) < 9, np.arange(2 * k * k) % 5, -1)[tri]
brillant = brillant + (arc[teinte] - brillant) * ((teinte >= 0) * (0.5 + pente * 0.5))[..., None]
bord = np.minimum(np.minimum(np.minimum(u, 1 - u), np.minimum(v, 1 - v)), abs(u - v) / 1.414)
arete = 1 - doux(0.012, 0.04, bord)
enregistrer("Diamant", melange(brillant, (255, 255, 255), arete), pente, 14, arete * 0.5 + 0.05)

# Galaxie : nébuleuse violette, rose et bleue, étoiles à quatre branches
n1, n2 = bruit(41, 2.2, 2.6), bruit(42, 2.4, 2.6)
nuit = degrade(n1, (0, (12, 8, 48)), (0.45, (52, 22, 128)), (0.75, (150, 40, 196)), (1, (255, 112, 214)))
nuit = melange(nuit, (38, 128, 255), doux(0.62, 1, n2) * 0.75)
etoiles = np.zeros((N, N))
rng = np.random.default_rng(43)
for i in range(70):
    x, y, grande = rng.uniform(), rng.uniform(), i < 9
    ex, ey = abs((xx - x + 0.5) % 1 - 0.5) * N, abs((yy - y + 0.5) % 1 - 0.5) * N
    if grande:
        t = rng.uniform(16, 28)
        forme = np.clip(1 - (np.sqrt(ex / t) + np.sqrt(ey / t)), 0, 1) * 3
    else:
        forme = np.exp(-((np.hypot(ex, ey) / rng.uniform(1.4, 2.8)) ** 2))
    etoiles = np.maximum(etoiles, np.clip(forme, 0, 1))
enregistrer("Galaxie", melange(nuit, (255, 250, 255), etoiles), n1, 2, np.clip(etoiles + 0.3 * doux(0.55, 1, n1), 0, 1))

# Cartes unies partagées : poli (rugosité basse) et mat
for nom, g in (("poli", 46), ("mat", 190)):
    Image.fromarray(np.full((16, 16), g, "uint8")).save(ICI / f"uni_{nom}.png")

if __name__ == "__main__":
    noms = ["Dore", "Cristal", "Emeraude", "Flamme", "Foudre", "Diamant", "Galaxie"]
    planche = Image.new("RGB", (4 * 400, 2 * 400))
    for i, nom in enumerate(noms):
        t = Image.open(ICI / f"{nom}_couleur.png").resize((200, 200))
        for q in range(4):  # 2 × 2 pour voir les raccords
            planche.paste(t, (i % 4 * 400 + q % 2 * 200, i // 4 * 400 + q // 2 * 200))
    import sys

    if len(sys.argv) > 1:
        planche.save(sys.argv[1])
