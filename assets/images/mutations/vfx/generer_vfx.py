"""H-043 : planches animées (4 x 4 images, 1024 px) des effets de mutation. Lancer : python generer_vfx.py [apercu.png]"""

import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image

ICI = Path(__file__).parent
C, SUR = 256, 2  # taille d'une image, suréchantillonnage
N = C * SUR
yy, xx = np.mgrid[0:N, 0:N]
X, Y = (xx + 0.5) / N * 2 - 1, 1 - (yy + 0.5) / N * 2  # -1..1, Y vers le haut


def doux(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def bruit(graine, x, y, octaves=4):
    """Bruit lisse, qui se répète tous les 16."""
    g = np.random.default_rng(graine).random((16, 16))
    s, amp, tot = 0, 1, 0
    for _ in range(octaves):
        xi, yi = np.floor(x).astype(int), np.floor(y).astype(int)
        u, v = x - xi, y - yi
        u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
        q = lambda i, j: g[(yi + j) % 16, (xi + i) % 16]
        s = s + amp * ((q(0, 0) * (1 - u) + q(1, 0) * u) * (1 - v) + (q(0, 1) * (1 - u) + q(1, 1) * u) * v)
        tot, amp, x, y = tot + amp, amp / 2, x * 2 + 3.1, y * 2 + 1.7
    return s / tot


def rampe(t, *cles):
    p = [c[0] for c in cles]
    return np.stack([np.interp(t, p, [c[1][k] / 255 for c in cles]) for k in range(3)], -1)


def reduire(rgb, a):
    """Moyenne pondérée par l'alpha ; la couleur déborde sous le transparent pour éviter un liseré."""
    f = lambda m: m.reshape(C, SUR, C, SUR, -1).mean((1, 3))
    al = f(a[..., None])
    pr = f(rgb * a[..., None])
    moy = pr.sum((0, 1)) / max(al.sum(), 1e-6)
    return np.concatenate([np.where(al > 0.004, pr / np.maximum(al, 0.004), moy), al], -1)


def planche(nom, image):
    p = np.zeros((4 * C, 4 * C, 4))
    for k in range(16):
        p[k // 4 * C : (k // 4 + 1) * C, k % 4 * C : (k % 4 + 1) * C] = reduire(*image(k / 16))
    Image.fromarray((np.clip(p, 0, 1) * 255).round().astype("uint8"), "RGBA").save(ICI / f"{nom}.png")


def blanc(a):
    return np.ones((N, N, 3)), np.clip(a, 0, 1)


def flamme(t):
    """Une langue de feu qui monte, se déchire et s'éteint ; bandes de couleur nettes, façon dessin animé."""
    y = (Y + 0.92) / 1.8
    n = bruit(3, X * 1.7 + 5, Y * 1.5 + 8 - t * 5)
    fin = bruit(4, X * 3.4 + 5, Y * 2.6 + 8 - t * 8)
    x = X + (n - 0.5) * 0.95 * np.clip(y, 0, 1)
    pousse = 0.62 + 0.38 * doux(0, 0.35, t)
    h = np.clip(y / pousse, 0, 1)
    large = 0.62 * np.sqrt(np.clip(h, 0, 1)) * (1 - h) ** 0.75 * 1.75
    v = 1 - np.abs(x) / np.maximum(large, 1e-3)
    v = np.where((y < 0) | (h >= 1), -1, v) + (fin - 0.5) * 0.55 - 1.25 * doux(0.4, 1, t) * (0.55 + n * 0.8)
    rgb = rampe(np.clip(v, 0, 1), (0, (205, 28, 8)), (0.14, (238, 62, 12)), (0.2, (255, 112, 16)), (0.42, (255, 140, 24)), (0.5, (255, 196, 46)), (0.72, (255, 214, 84)), (0.8, (255, 246, 190)), (1, (255, 252, 226)))
    return rgb, doux(0.0, 0.07, v)


def brume(t):
    """Volute douce qui s'enroule et se dissipe."""
    r = np.hypot(X, Y)
    ang = np.arctan2(Y, X) + (1 - r) * 2.2 + t * 1.1
    u, v = r * np.cos(ang), r * np.sin(ang)
    n = bruit(11, u * 1.8 + 6, v * 1.8 + 6 + t * 0.7)
    n = bruit(12, u * 2.2 + 5 + n * 2, v * 2.2 + 5 + n * 1.6, 5)
    a = doux(0.36 + 0.24 * t, 0.86, n + 0.32 * (1 - r)) * (1 - doux(0.45, 0.96, r))
    return blanc(a * 0.92)


def eclat(t):
    """Scintillement : cœur vif, rayons très fins qui s'ouvrent puis se referment."""
    f = np.sin(np.pi * (t + 0.03)) ** 0.8
    rayon = lambda a, b, l, e: np.exp(-((a / (e * (1.15 - np.minimum(np.abs(b) / l, 1)))) ** 2)) * np.clip(1 - np.abs(b) / l, 0, 1) ** 1.6
    d1, d2 = (X + Y) / 2**0.5, (X - Y) / 2**0.5
    a = rayon(X, Y, 0.96 * f + 1e-3, 0.028) + rayon(Y, X, 0.72 * f + 1e-3, 0.028)
    a = a + 0.55 * (rayon(d1, d2, 0.34 * f + 1e-3, 0.022) + rayon(d2, d1, 0.34 * f + 1e-3, 0.022))
    r = np.hypot(X, Y)
    return blanc(a + np.exp(-((r / (0.085 * f + 1e-3)) ** 2)) * 1.2 + 0.32 * f * np.exp(-((r / 0.24) ** 2)))


def lumiere(d):
    """Décor lumineux que reflètent les objets taillés."""
    s = 0
    for v, dur, f in (((-0.5, 0.75, 0.45), 10, 1.0), ((0.8, 0.25, 0.5), 22, 0.8), ((0.1, -0.7, 0.7), 14, 0.35), ((-0.8, -0.2, 0.5), 30, 0.7)):
        v = np.array(v) / np.linalg.norm(v)
        s = s + f * np.clip(d @ v, 0, 1) ** dur
    return s


def solide(normales, dist):
    """Lancer de rayons droit devant sur un solide convexe : normale d'entrée, normale de sortie, présence."""
    ent, sor = np.full((N, N), -9.0), np.full((N, N), 9.0)
    ne, ns = np.zeros((N, N, 3)), np.zeros((N, N, 3))
    dedans = np.ones((N, N), bool)
    for n, d in zip(normales, dist):
        reste = d - (n[0] * X + n[1] * Y)
        if abs(n[2]) < 1e-6:
            dedans &= reste >= 0
            continue
        z = -reste / n[2]  # profondeur comptée vers le fond
        if n[2] > 0:
            m = z > ent
            ent, ne = np.where(m, z, ent), np.where(m[..., None], n, ne)
        else:
            m = z < sor
            sor, ns = np.where(m, z, sor), np.where(m[..., None], n, ns)
    return ne, ns, dedans & (ent < sor)


def tourner(n, lacet, tangage):
    c, s = np.cos(lacet), np.sin(lacet)
    n = n @ np.array([[c, 0, -s], [0, 1, 0], [s, 0, c]])
    c, s = np.cos(tangage), np.sin(tangage)
    return n @ np.array([[1, 0, 0], [0, c, s], [0, -s, c]])


def gemme(t):
    """Pierre taillée qui tourne (huit faces : un huitième de tour suffit pour boucler). Grise, teintée par la particule."""
    ns, ds = [(0, 1, 0)], [0.36]
    for k in range(8):
        a = k * np.pi / 4
        for elev, d in ((np.radians(38), 0.60), (np.radians(-42), 0.575)):
            ns.append((np.cos(a) * np.cos(elev), np.sin(elev), np.sin(a) * np.cos(elev)))
            ds.append(d)
    n = tourner(np.array(ns, float), t * np.pi / 4, np.radians(20))
    ne, nsor, la = solide(n, ds)
    vue = np.array([0, 0, 1.0])
    refl = 2 * (ne @ vue)[..., None] * ne - vue
    inter = 2 * (nsor @ -vue)[..., None] * nsor + vue  # reflet sur la face du fond
    ton = 0.68 + 0.17 * (ne @ np.array([-0.35, 0.8, 0.48])) + 0.4 * lumiere(refl) + 0.3 * lumiere(-inter * [1, -1, 1])
    ton = ton + 0.09 * np.sign(np.sin(4 * np.arctan2(ne[..., 2], ne[..., 0]) + 0.6))  # une face sur deux plus claire
    dn = sum(np.abs(np.roll(ne, 2, ax) - ne).sum(-1) for ax in (0, 1))
    ton = ton + 0.35 * (dn > 0.05)  # arêtes claires
    ton = np.clip(ton, 0.4, 1)
    return np.repeat(ton[..., None], 3, -1), la.astype(float)


def cristal(t):
    """Aiguille de glace à six pans qui tourne (un sixième de tour suffit pour boucler)."""
    ns, ds = [], []
    for k in range(6):
        a = k * np.pi / 3
        for elev, d in ((0, 0.31), (np.radians(45), 0.6), (np.radians(-35), 0.49)):
            ns.append((np.cos(a) * np.cos(elev), np.sin(elev), np.sin(a) * np.cos(elev)))
            ds.append(d)
    n = tourner(np.array(ns, float), t * np.pi / 3, np.radians(14))
    ne, nsor, la = solide(n, ds)
    vue = np.array([0, 0, 1.0])
    refl = 2 * (ne @ vue)[..., None] * ne - vue
    ton = 0.52 + 0.34 * (ne @ np.array([-0.6, 0.55, 0.3])) + 0.4 * lumiere(refl) + 0.10 * (nsor @ np.array([0.6, 0.5, 0]))
    dn = sum(np.abs(np.roll(ne, 2, ax) - ne).sum(-1) for ax in (0, 1))
    ton = np.clip(ton + 0.35 * (dn > 0.05), 0, 1)
    return rampe(ton, (0.1, (24, 150, 214)), (0.4, (64, 214, 244)), (0.65, (150, 244, 255)), (0.9, (255, 255, 255))), la.astype(float)


def trait(points, epais):
    """Distance signée à une ligne brisée qui s'affine : positive à l'intérieur."""
    v = np.full((N, N), -9.0)
    for i in range(len(points) - 1):
        (x0, y0), (x1, y1) = points[i], points[i + 1]
        dx, dy = x1 - x0, y1 - y0
        u = np.clip(((X - x0) * dx + (Y - y0) * dy) / (dx * dx + dy * dy), 0, 1)
        e = epais * (1 - (i + u) / (len(points) - 1) * 0.8)
        v = np.maximum(v, e - np.hypot(X - x0 - u * dx, Y - y0 - u * dy))
    return v


def foudre(t):
    """Éclair qui jaillit, change de tracé toutes les quatre images, puis s'amincit et se coupe."""
    k = int(round(t * 16))
    r = np.random.default_rng(20 + k // 4)
    petit = np.random.default_rng(90 + k)
    force = (1.0, 0.8, 0.55, 0.3)[k % 4]
    n = 6
    pts = [(0 if i in (0, n) else (0.24 if i % 2 else -0.24) * r.uniform(0.6, 1.3), 0.9 - 1.8 * i / n + (0 if i in (0, n) else r.uniform(-0.1, 0.1))) for i in range(n + 1)]
    pts = [(x + petit.uniform(-0.02, 0.02), y) for x, y in pts]
    v = trait(pts, 0.085 * force)
    for depart in (2, 4):
        x, y = pts[depart]
        s = 1 if x > 0 else -1
        br = [(x, y), (x + s * 0.2, y - 0.08), (x + s * 0.3, y - 0.28), (x + s * 0.52, y - 0.36)]
        v = np.maximum(v, trait(br, 0.05 * force))
    rgb = rampe(np.clip(v, 0, 0.05), (0, (255, 176, 0)), (0.012, (255, 214, 30)), (0.02, (255, 244, 130)), (0.03, (255, 255, 240)))
    halo = 0.30 * force * np.exp(-((np.clip(-v, 0, None) / 0.07) ** 2))
    return np.where((v < 0)[..., None], np.array([255, 200, 40]) / 255, rgb), np.maximum(doux(-0.004, 0.004, v), halo * (np.maximum(abs(X), abs(Y)) < 0.98))


def piece(t):
    """Pièce d'or qui tourne, étoile en relief ; un demi-tour suffit pour boucler."""
    ns, ds = [(0, 0, 1), (0, 0, -1)], [0.11, 0.11]
    for k in range(48):
        a = k * np.pi / 24
        ns.append((np.cos(a), np.sin(a), 0))
        ds.append(0.84)
        for z in (1, -1):
            v = np.array([np.cos(a), np.sin(a), z * 1.2])
            ns.append(tuple(v / np.linalg.norm(v)))
            ds.append((0.84 + 0.055 * 1.2) / np.linalg.norm(v))
    lacet = t * np.pi + 1e-3
    n = tourner(np.array(ns, float), lacet, 0.0)
    ne, _, la = solide(n, ds)
    plat = np.abs(ne @ tourner(np.array([[0, 0, 1.0]]), lacet, 0)[0]) > 0.99
    u = X / max(abs(np.cos(lacet)), 0.02)
    r, a = np.hypot(u, Y), np.arctan2(u, Y)
    etoile = r * (1 + 0.36 * np.cos(5 * a)) / 1.1
    creux = plat & (r < 0.64) & ~(etoile < 0.33)
    refl = 2 * ne[..., 2:3] * ne - np.array([0, 0, 1.0])
    ton = 0.5 + 0.22 * (ne @ np.array([-0.4, 0.75, 0.5])) + 0.5 * lumiere(refl)
    bande = np.exp(-(((u * 0.6 + Y * 0.8) - (1.9 - 3.8 * ((t * 2 + 0.25) % 1))) / 0.16) ** 2)  # reflet qui balaie
    ton = ton - 0.20 * creux + 0.35 * bande * plat
    ton = ton + 0.16 * (plat & (np.abs(r - 0.66) < 0.025)) - 0.1 * (plat & (np.abs(etoile - 0.35) < 0.02))
    return rampe(np.clip(ton, 0, 1), (0, (150, 74, 0)), (0.35, (226, 136, 6)), (0.6, (255, 190, 26)), (0.8, (255, 222, 84)), (1, (255, 250, 206))), la.astype(float)


def ruban():
    """Filets de lumière pour les Beam : la largeur est en travers (X), le motif se répète dans la longueur (Y)."""
    h, l = 512, 256
    y, x = np.mgrid[0:h, 0:l]
    x, y = (x + 0.5) / l * 2 - 1, (y + 0.5) / h
    a = np.zeros((h, l))
    r = np.random.default_rng(5)
    for i in range(11):
        c, dec, lon, e = r.uniform(-0.62, 0.62), r.random(), r.uniform(0.35, 0.8), r.uniform(0.02, 0.075)
        s = (y - dec) % 1 / lon  # 0 : tête, 1 : queue
        prof = np.where(s < 1, np.clip(s / 0.08, 0, 1) * np.clip(1 - s, 0, 1) ** 1.5, 0)
        a = np.maximum(a, prof * np.exp(-(((x - c - 0.05 * np.sin(2 * np.pi * (y + dec))) / e) ** 2)))
    a = np.maximum(a, 0.16 * np.exp(-((x / 0.5) ** 2)))
    im = np.dstack([np.ones((h, l, 3)), np.clip(a, 0, 1)])
    Image.fromarray((im * 255).round().astype("uint8"), "RGBA").save(ICI / "ruban.png")



def colorer(nom, *cles):
    """Tire de la pierre grise une pierre de couleur : ombres teintées, reflets blancs."""
    a = np.asarray(Image.open(ICI / "gemme.png")).astype(float) / 255
    a = np.concatenate([rampe(a[..., 0], *cles), a[..., 3:]], -1)
    Image.fromarray((a * 255).round().astype("uint8"), "RGBA").save(ICI / f"{nom}.png")


def pierres():
    colorer("diamant", (0.45, (58, 150, 236)), (0.65, (112, 200, 255)), (0.82, (178, 232, 255)), (1, (255, 255, 255)))
    colorer("emeraude", (0.45, (0, 120, 62)), (0.65, (16, 184, 92)), (0.82, (82, 232, 144)), (1, (226, 255, 236)))


PLANCHES = {"flamme": flamme, "brume": brume, "eclat": eclat, "gemme": gemme, "piece": piece, "cristal": cristal, "foudre": foudre}


def faire(nom):
    planche(nom, PLANCHES[nom])


if __name__ == "__main__":
    with ProcessPoolExecutor(3) as p:
        list(p.map(faire, PLANCHES))
    ruban()
    pierres()
    if len(sys.argv) > 1:
        fond = Image.new("RGBA", (7 * 520 + 260, 520), (70, 84, 120, 255))
        for i, nom in enumerate(("flamme", "brume", "eclat", "gemme", "piece", "cristal", "foudre")):
            im = Image.open(ICI / f"{nom}.png").resize((512, 512))
            fond.alpha_composite(im, (i * 520, 4))
        fond.alpha_composite(Image.open(ICI / "ruban.png"), (7 * 520, 4))
        fond.convert("RGB").save(sys.argv[1])
