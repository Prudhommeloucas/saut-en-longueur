# Particules des mutations (H-043) : une forme par mutation, en blanc et gris (la couleur vient de l'émetteur),
# fond transparent. Usage : python generer_particules.py [planche.png]  (numpy et pillow)
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ICI = Path(__file__).parent
S = 1024  # dessiné en grand puis réduit : bords doux


def toile():
    im = Image.new("RGBA", (S, S), (255, 255, 255, 0))
    return im, ImageDraw.Draw(im)


def rendre(im, nom, taille=128):
    # réduit en alpha prémultiplié, puis blanc sous les pixels vides : pas de liseré sombre
    a = np.asarray(im, float) / 255
    pre = Image.fromarray((np.dstack([a[..., :3] * a[..., 3:], a[..., 3]]) * 255).astype("uint8"))
    r = np.asarray(pre.resize((taille, taille), Image.BOX), float) / 255
    al = r[..., 3:]
    rgb = np.where(al > 0.004, r[..., :3] / np.maximum(al, 0.004), 1)
    Image.fromarray((np.clip(np.dstack([rgb, al]), 0, 1) * 255).astype("uint8")).save(ICI / f"p_{nom}.png")


def polaire(r, degres, c=S / 2):
    t = np.radians(degres)
    return (c + r * np.cos(t), c + r * np.sin(t))


def g(v):
    return (v, v, v, 255)


# Étoile à quatre branches, fine (Doré, Diamant, Galaxie)
y, x = np.mgrid[0:S, 0:S] / (S / 2) - 1
forme = np.clip((1 - (np.abs(x) ** 0.5 + np.abs(y) ** 0.5)) * 6, 0, 1)
coeur = np.exp(-((np.hypot(x, y) / 0.16) ** 2))
al = np.clip(forme + coeur * 0.8, 0, 1)
rendre(Image.fromarray((np.dstack([np.ones((S, S, 3)), al]) * 255).astype("uint8")), "etoile")

# Flocon à six branches (Cristal)
im, d = toile()
for k in range(6):
    t = 60 * k + 30
    d.line([polaire(0, 0), polaire(450, t)], fill=g(255), width=62)
    d.ellipse([c + o for c, o in zip(polaire(450, t) * 2, (-31, -31, 31, 31))], fill=g(255))
    for r, l in ((210, 130), (330, 120)):
        base = polaire(r, t)
        for cote in (-55, 55):
            a = np.radians(t + cote)
            d.line([base, (base[0] + l * np.cos(a), base[1] + l * np.sin(a))], fill=g(255), width=50)
rendre(im, "flocon")


# Pierres taillées : gemme à huit pans (Émeraude), brillant vu de côté (Diamant)
def pans(d, dehors, dedans, tons, table):
    n = len(dehors)
    for k in range(n):
        d.polygon([dehors[k], dehors[(k + 1) % n], dedans[(k + 1) % n], dedans[k]], fill=g(tons[k]))
    d.polygon(dedans, fill=g(table))


im, d = toile()
octo = [polaire(470, 45 * k + 22.5) for k in range(8)]
petit = [polaire(265, 45 * k + 22.5) for k in range(8)]
pans(d, octo, petit, [120, 105, 130, 175, 235, 255, 215, 160], 200)
rendre(im, "gemme")

im, d = toile()
h, b = 330, 960
haut = [(250, 110), (774, 110), (990, h), (34, h)]
d.polygon(haut, fill=g(235))
d.polygon([(250, 110), (34, h), (350, h)], fill=g(200))
d.polygon([(774, 110), (990, h), (674, h)], fill=g(180))
d.polygon([(250, 110), (774, 110), (674, h), (350, h)], fill=g(255))
d.polygon([(34, h), (350, h), (512, b)], fill=g(225))
d.polygon([(350, h), (674, h), (512, b)], fill=g(245))
d.polygon([(674, h), (990, h), (512, b)], fill=g(165))
rendre(im, "brillant")


# Flamme en goutte, cœur clair (Flamme)
def goutte(echelle, bas):
    t = np.linspace(0, 2 * np.pi, 90)
    gx = np.sin(t) * np.sin(t / 2) ** 1.6 * 330 * echelle
    gy = np.cos(t) * 440 * echelle
    return [(S / 2 + u + 50 * echelle * np.sin(v / 180), bas - 440 * echelle - v) for u, v in zip(gx, gy)]


im, d = toile()
d.polygon(goutte(1, 960), fill=g(175))
d.polygon(goutte(0.6, 930), fill=g(255))
rendre(im, "flamme")

# Quatre éclairs en planche 2 × 2 (Foudre) : trait effilé, halo doux
planche = Image.new("RGBA", (S * 2, S * 2), (255, 255, 255, 0))
rng = np.random.default_rng(5)
for k in range(4):
    im, d = toile()
    n = 6
    px = np.concatenate([[0], rng.uniform(70, 150, n - 1) * np.where(np.arange(n - 1) % 2, 1, -1), [0]]) + S / 2
    py = np.linspace(70, S - 70, n + 1) + np.concatenate([[0], rng.uniform(-35, 35, n - 1), [0]])
    ep = np.array([8, 34, 46, 50, 42, 28, 6])
    d.polygon([(a - e, b) for a, b, e in zip(px, py, ep)] + [(a + e, b) for a, b, e in reversed(list(zip(px, py, ep)))], fill=g(255))
    i = rng.integers(2, 4)
    d.polygon([(px[i], py[i] - 24), (px[i], py[i] + 24), (px[i] + (170 if px[i] > S / 2 else -170), py[i] + 190)], fill=g(255))
    halo = np.asarray(im.filter(ImageFilter.GaussianBlur(34)), float)
    net = np.asarray(im, float)
    net[..., 3] = np.maximum(net[..., 3], halo[..., 3] * 0.55)
    net[..., :3] = 255
    planche.paste(Image.fromarray(net.astype("uint8")), (k % 2 * S, k // 2 * S))
rendre(planche, "eclairs", 256)

# Disque de galaxie à deux bras, posé à plat autour de l'animal (Galaxie)
r, t = np.hypot(x, y), np.arctan2(y, x)
bras = (0.5 + 0.5 * np.cos(2 * (t - 3.2 * np.log(r + 0.08)))) ** 2.2
al = bras * np.clip((r - 0.3) / 0.25, 0, 1) * np.clip((1 - r) / 0.35, 0, 1)
for _ in range(60):
    a, q = rng.uniform(0, 2 * np.pi), rng.uniform(0.45, 0.9)
    al = np.maximum(al, np.exp(-((np.hypot(x - q * np.cos(a), y - q * np.sin(a)) / rng.uniform(0.008, 0.016)) ** 2)))
rendre(Image.fromarray((np.dstack([np.ones((S, S, 3)), al]) * 255).astype("uint8")), "disque", 256)

if len(sys.argv) > 1:
    noms = ["etoile", "flocon", "gemme", "brillant", "flamme", "eclairs", "disque"]
    vue = Image.new("RGB", (len(noms) * 220, 220), (40, 60, 120))
    for i, nom in enumerate(noms):
        im = Image.open(ICI / f"p_{nom}.png").resize((200, 200))
        vue.paste(im, (i * 220 + 10, 10), im)
    vue.save(sys.argv[1])
