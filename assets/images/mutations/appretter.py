"""H-043 : prépare les matières peintes (peintes/, Higgsfield) pour les MaterialVariant de Roblox.

Pour chaque mutation : raccord des bords, réglage des couleurs, puis carte de relief et, au besoin, de lueur.
Lancer : python appretter.py [planche.png]   (numpy et pillow)
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

ICI = Path(__file__).parent


def flou(a, r):
    """Flou gaussien qui se répète d'un bord à l'autre (par Fourier)."""
    fy, fx = np.fft.fftfreq(a.shape[0]), np.fft.rfftfreq(a.shape[1])
    g = np.exp(-2 * (np.pi * r) ** 2 * (fy[:, None] ** 2 + fx[None] ** 2))
    return np.fft.irfft2(np.fft.rfft2(a) * g, a.shape)


def raccorder(a, large=70):
    """Partage l'écart de ton entre deux bords opposés sur « large » pixels de chaque côté."""
    for axe in (1, 0):
        a = np.moveaxis(a, axe, 0)
        ecart = (a[:3].mean(0) - a[-3:].mean(0)) / 2
        ecart = np.stack([flou(np.tile(ecart[:, c], (8, 1)), 5)[0] for c in range(3)], -1)
        poids = (np.clip(1 - np.arange(large) / large, 0, 1) ** 2)[:, None, None]
        a[:large] -= ecart * poids
        a[-large:] += ecart * poids[::-1]
        a = np.moveaxis(a, 0, axe)
    return np.clip(a, 0, 1)


def regler(a, gamma=1.0, gain=1.0, satur=1.0, teinte=(1, 1, 1)):
    a = np.clip(a**gamma * gain * np.array(teinte), 0, 1)
    gris = (a @ [0.3, 0.59, 0.11])[..., None]
    return np.clip(gris + (a - gris) * satur, 0, 1)


def doux(bas, haut, x):
    t = np.clip((x - bas) / (haut - bas), 0, 1)
    return t * t * (3 - 2 * t)


REGLAGES = {
    # relief : force des bosses ; lueur : seuils de clarté qui brillent
    "Dore": dict(gamma=0.86, gain=1.16, satur=1.25, teinte=(1.02, 1.0, 0.72), relief=5),
    "Cristal": dict(gamma=0.95, gain=1.06, satur=1.25, relief=4),
    "Emeraude": dict(gamma=0.83, gain=1.14, satur=1.12, relief=3.6),
    "Flamme": dict(gamma=1.0, gain=1.1, satur=1.1, relief=3, lueur=(0.42, 0.72), dose=0.25),
    "Foudre": dict(gamma=0.82, gain=1.1, satur=1.12, relief=2.5, lueur=(0.55, 0.85), dose=0.2),
    "Diamant": dict(gamma=1.3, gain=1.17, satur=2.5, teinte=(0.97, 1.0, 1.05), relief=3.6),
    "Galaxie": dict(gamma=0.85, gain=1.5, satur=1.5, relief=1, lueur=(0.42, 0.8), dose=0.4),
}


def decaler(a, m, dose):
    """Une petite pièce ne montre que le coin de l'image : on y amène un endroit où la lueur couvre la part « dose »."""
    ecart = 0
    for cote in (100, 200, 320):  # pièces fines, moyennes, grandes
        boite = np.zeros(m.shape)
        boite[:cote, :cote] = 1 / cote**2
        part = np.fft.irfft2(np.fft.rfft2(m) * np.conj(np.fft.rfft2(boite)), m.shape)
        ecart = ecart + abs(part - dose)
    y, x = np.unravel_index(np.argmin(ecart), m.shape)
    return np.roll(a, (-y, -x), (0, 1))


def appretter(nom, relief, lueur=None, dose=None, **couleur):
    a = np.asarray(Image.open(ICI / "peintes" / f"{nom}.png").convert("RGB")).astype(float) / 255
    a = regler(raccorder(a.copy()), **couleur)
    if dose:
        a = decaler(a, doux(*lueur, a.max(-1) * 0.4 + a @ [0.3, 0.59, 0.11] * 0.6), dose)
    Image.fromarray((a * 255).round().astype("uint8")).save(ICI / f"{nom}_couleur.png")
    clair = a @ [0.3, 0.59, 0.11]
    h = 0.5 * flou(clair, 2) + 1.5 * flou(clair, 6)  # grandes formes d'abord, un peu de détail
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * relief * 4
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * relief * 4
    n = np.stack([-gx, gy, np.ones_like(gx)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    Image.fromarray((127.5 + 127.5 * n).round().astype("uint8")).save(ICI / f"{nom}_relief.png")
    if lueur:
        m = doux(*lueur, a.max(-1) * 0.4 + clair * 0.6)
        Image.fromarray((m * 255).round().astype("uint8")).save(ICI / f"{nom}_lueur.png")


for nom, r in REGLAGES.items():
    appretter(nom, **r)
for nom, g in (("poli", 46), ("mat", 190)):  # rugosité unie, partagée
    Image.fromarray(np.full((16, 16), g, "uint8")).save(ICI / f"uni_{nom}.png")

if len(sys.argv) > 1:
    planche = Image.new("RGB", (4 * 500, 2 * 500))
    for i, nom in enumerate(REGLAGES):
        t = Image.open(ICI / f"{nom}_couleur.png").resize((250, 250))
        for q in range(4):  # 2 × 2 pour voir les raccords
            planche.paste(t, (i % 4 * 500 + q % 2 * 250, i // 4 * 500 + q // 2 * 250))
    for j, nom in enumerate(("Flamme_lueur", "Foudre_lueur", "Galaxie_lueur", "Dore_relief")):
        planche.paste(Image.open(ICI / f"{nom}.png").convert("RGB").resize((250, 250)), (1500 + j % 2 * 250, 500 + j // 2 * 250))
    planche.save(sys.argv[1])
