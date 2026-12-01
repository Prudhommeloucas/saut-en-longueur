"""Écrit damier.png : 64 x 64, deux cases blanches opaques en diagonale, deux cases transparentes.
Teinté par Texture.Color3 dans Studio, il pose le second ton du damier sur une Part de la couleur du premier."""
import struct
import sys
import zlib

taille = 64
moitie = taille // 2
lignes = []
for y in range(taille):
    ligne = bytearray([0])  # filtre PNG : aucun
    for x in range(taille):
        plein = (x < moitie) == (y < moitie)
        ligne += bytes([255, 255, 255, 255 if plein else 0])
    lignes.append(bytes(ligne))
brut = b"".join(lignes)


def bloc(type_, donnees):
    return struct.pack(">I", len(donnees)) + type_ + donnees + struct.pack(">I", zlib.crc32(type_ + donnees) & 0xFFFFFFFF)


png = b"\x89PNG\r\n\x1a\n"
png += bloc(b"IHDR", struct.pack(">IIBBBBB", taille, taille, 8, 6, 0, 0, 0))
png += bloc(b"IDAT", zlib.compress(brut, 9))
png += bloc(b"IEND", b"")
with open(sys.argv[1], "wb") as f:
    f.write(png)
print(len(png), "octets")
