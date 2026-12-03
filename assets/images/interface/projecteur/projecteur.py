# Faisceaux du projecteur de la boutique (2026-12-04, P1) : écrit projecteur.png (512 × 512, blanc sur fond
# transparent). Dix faisceaux partent du centre : fins au départ, ils s'élargissent en s'effaçant vers le bord.
# Le jeu fait tourner l'image (Lumiere.luau) et la teinte par ImageColor3 si besoin.
# Lancer : python projecteur.py (Pillow et numpy).
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

TAILLE = 512
SUR = 2  # suréchantillonnage, pour des bords doux
FAISCEAUX = 10
DEPART = 0.1  # rayon où naît un faisceau (part du rayon de l'image)
DEMI_ANGLE_DEPART, DEMI_ANGLE_FIN = math.radians(1.2), math.radians(8.5)  # largeur au départ et au bout
OPACITE = 1.0

n = TAILLE * SUR
y, x = np.mgrid[0:n, 0:n].astype(np.float64)
c = (n - 1) / 2
dx, dy = x - c, y - c
r = np.hypot(dx, dy) / c  # 0 au centre, 1 au bord
a = np.arctan2(dy, dx)

alpha = np.zeros((n, n))
pas = 2 * math.pi / FAISCEAUX
for i in range(FAISCEAUX):
    centre = i * pas
    ecart = np.abs((a - centre + math.pi) % (2 * math.pi) - math.pi)
    t = np.clip((r - DEPART) / (1 - DEPART), 0, 1)  # 0 au départ du faisceau, 1 au bord
    demi = DEMI_ANGLE_DEPART + (DEMI_ANGLE_FIN - DEMI_ANGLE_DEPART) * t
    # bord du faisceau adouci sur 25 % de sa demi-largeur
    bord = np.clip((demi - ecart) / (demi * 0.25), 0, 1)
    # naissance douce, puis fondu jusqu'au bord de l'image
    naissance = np.clip((r - DEPART) / 0.08, 0, 1)
    fondu = (1 - t) ** 0.9
    alpha = np.maximum(alpha, bord * naissance * fondu)
alpha[r >= 1] = 0

image = np.zeros((n, n, 4), dtype=np.uint8)
image[..., :3] = 255
image[..., 3] = np.clip(alpha * OPACITE * 255, 0, 255).astype(np.uint8)
sortie = Image.fromarray(image, "RGBA").filter(ImageFilter.GaussianBlur(SUR)).resize((TAILLE, TAILLE), Image.LANCZOS)
sortie.save(Path(__file__).with_name("projecteur.png"))
print("projecteur.png écrit")
