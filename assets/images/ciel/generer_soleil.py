"""Texture du soleil de Lighting (H-011, P3) : gros disque rond blanc doré avec sa lueur, sur fond noir
(le soleil de Roblox s'ajoute au ciel : le noir ne se voit pas). Usage : python generer_soleil.py"""

import os

import numpy as np
from PIL import Image

T = 512
ICI = os.path.dirname(os.path.abspath(__file__))
u = (np.arange(T) + 0.5) / T * 2 - 1
x, y = np.meshgrid(u, u)
r = np.sqrt(x * x + y * y)
R = 0.36  # rayon du disque (bord fondu, comme une boule de lumière)
disque = np.clip((R - r) / 0.06 + 0.5, 0, 1)
lueur = np.exp(-(((r - R).clip(0)) / 0.1) ** 2) * 0.6 + np.exp(-(((r - R).clip(0)) / 0.32) ** 2) * 0.3
lueur = lueur * (1 - disque) * np.clip((1 - r) / 0.15, 0, 1)
centre = np.array([1.0, 0.99, 0.94])
bord = np.array([1.0, 0.93, 0.7])
t = np.clip(r / R, 0, 1)[..., None] ** 3
couleur_disque = centre * (1 - t) + bord * t
couleur_lueur = np.array([1.0, 0.78, 0.45])
img = couleur_disque * disque[..., None] + couleur_lueur * lueur[..., None]
Image.fromarray((np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8)).save(os.path.join(ICI, "Soleil.png"))
print("ok")
