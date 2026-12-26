# Textures des mutations (H-043) : sept motifs raccordables, dessinés par calcul.
# Usage : python generer.py  (numpy et pillow). Écrit <Mutation>_couleur / _relief / _lueur .png à côté du script.
# Motifs grands et discrets : ils doivent se lire sur téléphone. Relief au format OpenGL (vert vers le haut).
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


# Textures calmes (demande de KHALDI, 2026-12-26) : peu de contraste, traits fins et rares. Ce sont les particules qui
# signent la mutation (generer_particules.py).

# Doré : or satiné, larges ondes douces
onde = 0.5 + 0.5 * np.sin(2 * np.pi * (xx + yy + 0.35 * (bruit(3, 2, 3) - 0.5)))
or_ = degrade(onde, (0, (255, 194, 40)), (0.6, (255, 208, 62)), (1, (255, 226, 112)))
enregistrer("Dore", or_, onde, 5)

# Cristal : grands pans de glace, arêtes fines
ton, bord, pente, _ = facettes(11, 3)
t = 0.5 * ton + 0.5 * (0.5 + pente * 0.5)
glace = degrade(t, (0, (96, 188, 250)), (0.5, (134, 212, 255)), (1, (190, 236, 255)))
arete = 1 - doux(0.0, 0.035, bord)
enregistrer("Cristal", melange(glace, (240, 252, 255), arete * 0.7), pente * 0.5, 8)

# Émeraude : larges pans verts en biais, sans trait
ton, bord, pente, _ = facettes(61, 3)
t = 0.55 * ton + 0.45 * (0.5 + pente * 0.8)
enregistrer("Emeraude", degrade(t, (0, (10, 150, 74)), (0.5, (22, 182, 92)), (1, (74, 222, 134))), pente * 0.5, 10)

# Flamme : braise unie, quelques fissures fines qui brillent
dx, dy = (bruit(21, 4, 2.6) - 0.5) * 0.12, (bruit(22, 4, 2.6) - 0.5) * 0.12
_, bord, _, _ = cellules(points(23, 2), dx, dy)
lave = 1 - doux(0.0, 0.07, bord * 2)
braise = degrade(bruit(24, 2, 3), (0, (176, 40, 18)), (1, (222, 74, 22)))
enregistrer("Flamme", melange(braise, (255, 196, 64), lave), 1 - lave, 3, lave)

# Foudre : bleu électrique uni, un réseau d'arcs fins
dx, dy = (bruit(31, 7, 3.6) - 0.5) * 0.2, (bruit(32, 7, 3.6) - 0.5) * 0.2
arc = cellules(points(33, 2), dx, dy)[1] * 2
coeur, halo = np.exp(-((arc / 0.022) ** 2)), np.exp(-arc / 0.12)
bleu = degrade(bruit(34, 2, 3), (0, (22, 62, 196)), (1, (34, 92, 236)))
enregistrer("Foudre", melange(melange(bleu, (40, 140, 255), halo * 0.6), (130, 236, 255), coeur), coeur, 2, coeur)

# Diamant : grands pans blancs et bleu très clair, un soupçon d'irisé
ton, bord, pente, num = facettes(71, 3)
t = 0.5 * ton + 0.5 * (0.5 + pente * 0.7)
blanc = degrade(t, (0, (190, 220, 248)), (0.5, (226, 242, 255)), (1, (255, 255, 255)))
irise = np.array([(255, 206, 232), (255, 244, 204), (206, 255, 232)], float)[num % 3]
enregistrer("Diamant", blanc + (irise - blanc) * ((num % 9 < 3) * 0.55)[..., None], pente * 0.5, 9)

# Galaxie : dégradé violet et bleu nuit, quelques étoiles
n1 = bruit(41, 1.6, 3.2)
nuit = degrade(n1, (0, (34, 20, 104)), (0.5, (74, 34, 158)), (1, (142, 58, 206)))
etoiles = np.zeros((N, N))
rng = np.random.default_rng(43)
for i in range(16):
    x, y = rng.uniform(), rng.uniform()
    ex, ey = abs((xx - x + 0.5) % 1 - 0.5) * N, abs((yy - y + 0.5) % 1 - 0.5) * N
    etoiles = np.maximum(etoiles, np.exp(-((np.hypot(ex, ey) / rng.uniform(2, 4)) ** 2)))
enregistrer("Galaxie", melange(nuit, (255, 240, 255), etoiles), n1, 1, etoiles)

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
