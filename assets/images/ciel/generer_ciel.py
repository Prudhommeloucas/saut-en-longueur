"""Ciel de coucher de soleil (H-011, 2026-12-17, P3) : dessine les six faces du Sky de Lighting.

Le soleil est bas au bout du couloir (+X), comme le vrai soleil de Lighting (plan assets/plans/ciel.luau) :
dégradé bleu en haut, pêche puis orange doré à l'horizon côté soleil, rose de l'autre côté, halo et rayons
autour du soleil, nuages doux éclairés du côté du soleil.

Chaque face est calculée par direction (vue de l'intérieur du cube, haut = +Y) :
  face tournée vers n, droite r : direction = n + u * r - v * haut (u, v de -1 à 1, v vers le bas).
Usage : python generer_ciel.py   (écrit Rt, Lf, Ft, Bk, Up, Dn .png à côté de ce fichier)
"""

import math
import os

import numpy as np
from PIL import Image

TAILLE = 1024
ICI = os.path.dirname(os.path.abspath(__file__))

ALTITUDE_SOLEIL = math.radians(13)  # au-dessus des murs du couloir vu du spawn ; même direction que le soleil de Lighting (plan ciel.luau)
AZIMUT_SOLEIL = math.radians(13)  # un peu à gauche du couloir vu du spawn (vers -Z)
SOLEIL = np.array([
    math.cos(ALTITUDE_SOLEIL) * math.cos(AZIMUT_SOLEIL),
    math.sin(ALTITUDE_SOLEIL),
    -math.cos(ALTITUDE_SOLEIL) * math.sin(AZIMUT_SOLEIL),
])


def hexa(c):
    c = c.lstrip("#")
    return np.array([int(c[i : i + 2], 16) / 255 for i in (0, 2, 4)])


ZENITH = hexa("#3A8AD0")
BLEU = hexa("#5DA6DA")
PALE = hexa("#A9CFE8")
PECHE_SOLEIL = hexa("#FFC98E")
OR_HORIZON = hexa("#FF9A55")
PECHE_OPPOSE = hexa("#FBB48A")
ROSE_HORIZON = hexa("#F58F6A")
SOL = hexa("#E9925E")


def lisse(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def bruit(shape_plan, graine):
    """Bruit de valeur lisse, échantillonné ensuite par coordonnées (fbm)."""
    rng = np.random.default_rng(graine)
    return rng.random(shape_plan)


GRILLES = [bruit((64, 64), g) for g in range(5)]


def valeur(grille, x, y):
    n = grille.shape[0]
    x = np.mod(x, n)
    y = np.mod(y, n)
    x0 = np.floor(x).astype(int)
    y0 = np.floor(y).astype(int)
    fx = x - x0
    fy = y - y0
    fx = fx * fx * (3 - 2 * fx)
    fy = fy * fy * (3 - 2 * fy)
    x1 = (x0 + 1) % n
    y1 = (y0 + 1) % n
    a = grille[y0, x0] * (1 - fx) + grille[y0, x1] * fx
    b = grille[y1, x0] * (1 - fx) + grille[y1, x1] * fx
    return a * (1 - fy) + b * fy


def fbm(x, y):
    total, amp, freq, norme = 0.0, 1.0, 1.0, 0.0
    for g in GRILLES:
        total = total + amp * valeur(g, x * freq, y * freq)
        norme += amp
        amp *= 0.5
        freq *= 2.03
    return total / norme


def ciel(d):
    """d : directions unitaires (..., 3) -> couleurs (..., 3) de 0 à 1."""
    y = d[..., 1]
    elev = np.arcsin(np.clip(y, -1, 1))
    # côté soleil : 1 face au soleil (azimut), 0 à l'opposé
    horiz = d[..., [0, 2]]
    hn = horiz / np.maximum(np.linalg.norm(horiz, axis=-1, keepdims=True), 1e-6)
    sh = SOLEIL[[0, 2]] / np.linalg.norm(SOLEIL[[0, 2]])
    cote = (hn[..., 0] * sh[0] + hn[..., 1] * sh[1] + 1) / 2  # 1 face au soleil
    cote = cote**1.6

    horizon = ROSE_HORIZON * (1 - cote[..., None]) + OR_HORIZON * cote[..., None]
    peche = PECHE_OPPOSE * (1 - cote[..., None]) + PECHE_SOLEIL * cote[..., None]

    e = np.degrees(elev)
    c = horizon.copy()
    t1 = lisse(0, 9, e)[..., None]
    c = c * (1 - t1) + peche * t1
    t2 = lisse(6, 15, e)[..., None]
    c = c * (1 - t2) + PALE * t2
    t3 = lisse(12, 26, e)[..., None]
    c = c * (1 - t3) + BLEU * t3
    t4 = lisse(26, 90, e)[..., None]
    c = c * (1 - t4) + ZENITH * t4

    # sous l'horizon : brume orangée (caché par la map presque partout)
    tb = lisse(0, -8, e)[..., None]
    c = c * (1 - tb) + (horizon * 0.6 + SOL * 0.4) * tb

    # halo du soleil
    cosang = np.clip(np.einsum("...k,k->...", d, SOLEIL), -1, 1)
    ang = np.degrees(np.arccos(cosang))
    halo_large = np.exp(-((ang / 45) ** 2))[..., None]
    halo = np.exp(-((ang / 16) ** 2))[..., None]
    coeur = np.exp(-((ang / 8) ** 2))[..., None]
    c = c + hexa("#FFA868") * 0.18 * halo_large + hexa("#FFC890") * 0.22 * halo + hexa("#FFD27A") * 0.3 * coeur
    disque = lisse(7.2, 6.6, ang)[..., None]  # gros soleil bien rond, bord net
    # le disque lui-même est le soleil de Lighting (Soleil.png, generer_soleil.py), qui brille davantage
    c = c * (1 - disque * 0.6) + hexa("#FFE7B0") * disque * 0.6

    # rayons : éventail au-dessus du soleil
    # angle polaire autour du soleil, dans le repère (Z, Y) vu depuis le spawn
    rel = d - cosang[..., None] * SOLEIL
    hautS = np.array([-math.sin(ALTITUDE_SOLEIL), math.cos(ALTITUDE_SOLEIL), 0.0])
    polaire = np.arctan2(rel[..., 2], np.einsum("...k,k->...", rel, hautS))
    # rayons larges et doux, couleur crème rosée, mélangés au ciel (pas ajoutés) : on voit le bleu entre eux
    stries = valeur(GRILLES[0], polaire * 5 + 100, np.zeros_like(polaire) + 3.3)
    stries = lisse(0.2, 1.0, stries)
    rayons = stries * np.exp(-((ang / 60) ** 2)) * lisse(8, 20, ang) * lisse(-2, 5, e) * lisse(60, 35, e)
    a_rayons = (0.42 * rayons)[..., None]
    c = c * (1 - a_rayons) + hexa("#FFE6CC") * a_rayons

    # nuages : plan au-dessus, fbm, entre 3 et 40 degrés
    hauteur = np.maximum(y, 0.03)
    px = d[..., 0] / hauteur * 0.55
    pz = d[..., 2] / hauteur * 0.55
    n = fbm(px + 13.7, pz * 1.5 + 4.1)
    densite = lisse(0.55, 0.72, n) * lisse(2, 8, e) * lisse(45, 25, e)
    eclaire = lisse(-0.3, 1, hn[..., 0])[..., None] * lisse(60, 5, ang)[..., None]
    blanc = lisse(6, 18, e)[..., None]  # petits nuages blancs dans le bleu, roses vers l'horizon
    couleur_nuage = hexa("#F6B9A8") * (1 - blanc) + hexa("#FFFAF2") * blanc
    couleur_nuage = couleur_nuage * (1 - eclaire) + hexa("#FFE9CF") * eclaire
    couleur_nuage = couleur_nuage * (0.92 + 0.12 * fbm(px * 3 + 7, pz * 3)[..., None])
    c = c * (1 - densite[..., None] * 0.85) + couleur_nuage * densite[..., None] * 0.85

    return np.clip(c, 0, 1)


HAUT = np.array([0.0, 1.0, 0.0])
FACES = {
    # nom : (normale, droite de l'image, haut de l'image), relevé dans Studio avec des faces de repère :
    # Lf regarde +X (le bout du couloir, côté soleil), Rt -X, Bk +Z, Ft -Z ; le haut de Up pointe vers +X.
    "Lf": (np.array([1.0, 0, 0]), np.array([0, 0, 1.0]), HAUT),
    "Rt": (np.array([-1.0, 0, 0]), np.array([0, 0, -1.0]), HAUT),
    "Bk": (np.array([0, 0, 1.0]), np.array([-1.0, 0, 0]), HAUT),
    "Ft": (np.array([0, 0, -1.0]), np.array([1.0, 0, 0]), HAUT),
    "Up": (np.array([0, 1.0, 0]), np.array([0, 0, -1.0]), np.array([1.0, 0, 0])),
}


def face(normale, droite, haut):
    u = (np.arange(TAILLE) + 0.5) / TAILLE * 2 - 1
    uu, vv = np.meshgrid(u, u)
    d = normale + uu[..., None] * droite - vv[..., None] * haut
    d = d / np.linalg.norm(d, axis=-1, keepdims=True)
    return ciel(d)


if __name__ == "__main__":
    for nom, (n, r, h) in FACES.items():
        img = (face(n, r, h) * 255 + 0.5).astype(np.uint8)
        Image.fromarray(img).save(os.path.join(ICI, nom + ".png"))
        print(nom, "ok")
    # Dn : toujours sous la brume et la map, une couleur unie suffit (pas de souci d'orientation)
    Image.new("RGB", (64, 64), tuple(int(x * 255) for x in SOL)).save(os.path.join(ICI, "Dn.png"))
