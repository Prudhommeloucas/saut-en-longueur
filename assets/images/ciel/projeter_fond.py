"""Fond du ciel (H-015, 2026-12-17, P3) : pose l'image de Mathieu (fond_mathieu.webp, faite par lui) sur les
six faces du Sky de Lighting.

L'image couvre le ciel devant le joueur (bout du couloir, +X), un peu vers le haut. Tout le ciel est calculé
d'un seul tenant en angles autour de ce regard : au centre l'image, autour sa version très floue, étirée
jusqu'à faire le tour (les bords gauche et droit se rejoignent derrière), bleu au zénith. Pas de couture.
Le soleil de l'image est placé à ELEVATION_SOLEIL et AZIMUT_SOLEIL ; le script affiche sa direction
pour régler Lighting (plan assets/plans/ciel.luau).

Faces de Roblox (relevées avec des faces de repère, H-011) : Lf regarde +X, Rt -X, Bk +Z, Ft -Z ;
le haut de Up pointe vers +X. Dn est caché par la map : couleur unie.
Usage : python projeter_fond.py
"""

import math
import os

import numpy as np
from PIL import Image, ImageFilter

ICI = os.path.dirname(os.path.abspath(__file__))
TAILLE = 1024
CHAMP_H = math.radians(110)  # largeur de ciel couverte par l'image
ELEVATION_SOLEIL = math.radians(10)  # au-dessus des murs du couloir vu du spawn
AZIMUT_SOLEIL = math.radians(15)  # à gauche du couloir vu du spawn (vers -Z)
FONDU = 0.15  # largeur du fondu entre l'image et son prolongement flou (fraction de l'image)

source = Image.open(os.path.join(ICI, "fond_mathieu.webp")).convert("RGB")
img = np.asarray(source).astype(np.float64) / 255
flou = np.asarray(source.filter(ImageFilter.GaussianBlur(source.width / 10))).astype(np.float64) / 255
H, L = img.shape[:2]
CHAMP_V = CHAMP_H * H / L
ZENITH = flou[: max(4, H // 12)].mean(axis=(0, 1)) * 0.6 + np.array([0.36, 0.6, 0.85]) * 0.4

# soleil de l'image : centre des pixels les plus clairs, en angles dans le regard de l'image
lum = img.mean(axis=2)
ys, xs = np.nonzero(lum > np.percentile(lum, 99.5))
su, sv = xs.mean() / L, ys.mean() / H
soleil_az, soleil_el = (su - 0.5) * CHAMP_H, (0.5 - sv) * CHAMP_V


def repere(incl, lacet):
    avant = np.array([math.cos(incl) * math.cos(lacet), math.sin(incl), math.cos(incl) * math.sin(lacet)])
    droite = np.array([-math.sin(lacet), 0.0, math.cos(lacet)])  # regarder +X : la droite de l'écran est +Z
    return avant, droite, np.cross(droite, avant)


def direction_soleil(incl, lacet):
    av, dr, ht = repere(incl, lacet)
    v = math.cos(soleil_el) * (math.cos(soleil_az) * av + math.sin(soleil_az) * dr) + math.sin(soleil_el) * ht
    return v / np.linalg.norm(v)


# inclinaison et lacet du regard pour que le soleil tombe à la place voulue (recherche simple)
inclinaison, lacet = 0.0, 0.0
for _ in range(80):
    ds = direction_soleil(inclinaison, lacet)
    inclinaison += ELEVATION_SOLEIL - math.asin(ds[1])
    lacet += -AZIMUT_SOLEIL - math.atan2(ds[2], ds[0])
AVANT, DROITE, HAUT = repere(inclinaison, lacet)


def lisse(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def lire(tab, u, v):
    x = np.clip(u * (L - 1), 0, L - 1)
    y = np.clip(v * (H - 1), 0, H - 1)
    x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int)
    x1, y1 = np.minimum(x0 + 1, L - 1), np.minimum(y0 + 1, H - 1)
    fx, fy = (x - x0)[..., None], (y - y0)[..., None]
    a = tab[y0, x0] * (1 - fx) + tab[y0, x1] * fx
    b = tab[y1, x0] * (1 - fx) + tab[y1, x1] * fx
    return a * (1 - fy) + b * fy


def ciel(d):
    x, y, z = d @ DROITE, d @ HAUT, d @ AVANT
    az = np.arctan2(x, z)
    el = np.arcsin(np.clip(y, -1, 1))
    u = 0.5 + az / CHAMP_H
    v = 0.5 - el / CHAMP_V

    # prolongement : l'image floue, bords étirés ; derrière, les deux bords se mêlent
    autour = lire(flou, u, v)
    autre = lire(flou, 1 - np.clip(u, 0, 1), v)
    derriere = (0.5 * lisse(math.radians(140), math.pi, np.abs(az)))[..., None]
    autour = autour * (1 - derriere) + autre * derriere
    haut = lisse(0.05, -0.45, v)[..., None]  # au-dessus de l'image : vers le bleu du zénith
    autour = autour * (1 - haut) + ZENITH * haut

    bordure = np.minimum(np.minimum(u, 1 - u), np.minimum(v, 1 - v))
    m = lisse(0, FONDU, bordure)[..., None]
    return np.clip(lire(img, u, v) * m + autour * (1 - m), 0, 1)


Y = np.array([0.0, 1.0, 0.0])
FACES = {
    "Lf": (np.array([1.0, 0, 0]), np.array([0, 0, 1.0]), Y),
    "Rt": (np.array([-1.0, 0, 0]), np.array([0, 0, -1.0]), Y),
    "Bk": (np.array([0, 0, 1.0]), np.array([-1.0, 0, 0]), Y),
    "Ft": (np.array([0, 0, -1.0]), np.array([1.0, 0, 0]), Y),
    "Up": (np.array([0, 1.0, 0]), np.array([0, 0, -1.0]), np.array([1.0, 0, 0])),
}

if __name__ == "__main__":
    t = (np.arange(TAILLE) + 0.5) / TAILLE * 2 - 1
    uu, vv = np.meshgrid(t, t)
    for nom, (n, r, h) in FACES.items():
        d = n + uu[..., None] * r - vv[..., None] * h
        d = d / np.linalg.norm(d, axis=-1, keepdims=True)
        Image.fromarray((ciel(d) * 255 + 0.5).astype(np.uint8)).save(os.path.join(ICI, nom + ".png"))
    bas = flou[-max(4, H // 12) :].mean(axis=(0, 1))
    Image.new("RGB", (64, 64), tuple(int(c * 255) for c in bas)).save(os.path.join(ICI, "Dn.png"))
    s = direction_soleil(inclinaison, lacet)
    print("soleil de l'image : pixel (%.0f, %.0f), direction (%.4f, %.4f, %.4f)" % (su * L, sv * H, *s))
