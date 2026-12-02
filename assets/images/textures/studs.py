"""Écrit studs.png : 64 x 64 pour 1 stud, un plot carré en relief, sur fond transparent.
Posé par-dessus le damier (Texture blanche, StudsPerTile = 1), il donne des studs aux deux tons
du damier : la texture du damier cache les studs de la surface de la Part.
Le relief n'est fait que de lumière (blanc) et d'ombre (noir) semi-transparentes : il garde la couleur dessous."""
import struct
import sys
import zlib

T = 64
A, B = 14, 50  # bords du plot (pixels)
BISEAU = 5  # largeur du biseau éclairé / ombré
OMBRE = 4  # ombre portée en bas à droite

lignes = []
for y in range(T):
    ligne = bytearray([0])
    for x in range(T):
        c, a = 0, 0
        dans = A <= x < B and A <= y < B
        if dans:
            dg, dh = x - A, y - A  # distance aux bords gauche et haut
            dd, db = B - 1 - x, B - 1 - y  # droite et bas
            if min(dg, dh) < BISEAU and min(dg, dh) <= min(dd, db):
                c, a = 255, 110  # biseau éclairé (haut, gauche)
            elif min(dd, db) < BISEAU:
                c, a = 0, 85  # biseau ombré (bas, droite)
            else:
                c, a = 255, 30  # dessus du plot, à peine plus clair
        elif A + OMBRE <= x < B + OMBRE and A + OMBRE <= y < B + OMBRE:
            c, a = 0, 55  # ombre portée
        ligne += bytes([c, c, c, a])
    lignes.append(bytes(ligne))
brut = b"".join(lignes)


def bloc(type_, donnees):
    return struct.pack(">I", len(donnees)) + type_ + donnees + struct.pack(">I", zlib.crc32(type_ + donnees) & 0xFFFFFFFF)


png = b"\x89PNG\r\n\x1a\n"
png += bloc(b"IHDR", struct.pack(">IIBBBBB", T, T, 8, 6, 0, 0, 0))
png += bloc(b"IDAT", zlib.compress(brut, 9))
png += bloc(b"IEND", b"")
with open(sys.argv[1], "wb") as f:
    f.write(png)
print(len(png), "octets")
