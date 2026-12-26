# Icône et miniatures de la page du jeu (T-804) : scènes Blender avec nos animaux relevés cube par cube dans Studio
# (donnees/pieces_<Espece>.txt : nom forme x y z rx ry rz sx sy sz r g b transparence matière).
# Usage : blender-launcher --background --python miniatures.py -- <dossier de sortie> <échelle %> <scènes...>
# Chaque scène sort un fond et des couches détourées ; le contour noir est ajouté ici, les textes par miniatures_textes.ps1.
import bpy, bmesh, math, random, sys, os, json, traceback
import numpy as np
from mathutils import Matrix, Vector, Euler
from bpy_extras.object_utils import world_to_camera_view

ICI = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[sys.argv.index("--") + 1:]
SORTIE, ECH, SCENES = args[0], int(args[1]), args[2:]
os.makedirs(SORTIE, exist_ok=True)
C = Matrix.Rotation(math.pi / 2, 3, "X")
CI = C.inverted()


def lin(c):
	return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def hexa(h):
	return tuple(lin(int(h[i:i + 2], 16) / 255) for i in (1, 3, 5))


_mats = {}


def mat(coul, emis=0.0, rough=0.35, studs=0.0, damier=None, pas=4.0):
	"""coul : « #RRGGBB » ou triplet linéaire ; damier : seconde couleur ; studs : relief des plots (procédural)."""
	coul = hexa(coul) if isinstance(coul, str) else tuple(coul)
	cle = (coul, emis, rough, studs, damier, pas)
	if cle in _mats:
		return _mats[cle]
	m = bpy.data.materials.new("M")
	m.use_nodes = True
	nt = m.node_tree
	p = nt.nodes.get("Principled BSDF")
	p.inputs["Base Color"].default_value = (*coul, 1)
	p.inputs["Roughness"].default_value = rough
	p.inputs["Emission Color"].default_value = (*coul, 1)
	p.inputs["Emission Strength"].default_value = emis
	if damier or studs:
		tc = nt.nodes.new("ShaderNodeTexCoord")
		geo = tc.outputs["Object"]
	if damier:
		ch = nt.nodes.new("ShaderNodeTexChecker")
		ch.inputs["Scale"].default_value = 1 / pas
		ch.inputs["Color1"].default_value = (*coul, 1)
		ch.inputs["Color2"].default_value = (*hexa(damier), 1)
		dec = nt.nodes.new("ShaderNodeVectorMath")
		dec.inputs[1].default_value = (0.013, 0.013, 0.013)
		nt.links.new(geo, dec.inputs[0])
		nt.links.new(dec.outputs[0], ch.inputs["Vector"])
		nt.links.new(ch.outputs["Color"], p.inputs["Base Color"])
	if studs:
		fr = nt.nodes.new("ShaderNodeVectorMath")
		fr.operation = "FRACTION"
		nt.links.new(geo, fr.inputs[0])
		sub = nt.nodes.new("ShaderNodeVectorMath")
		sub.operation = "SUBTRACT"
		sub.inputs[1].default_value = (0.5, 0.5, 0.5)
		nt.links.new(fr.outputs[0], sub.inputs[0])
		ab = nt.nodes.new("ShaderNodeVectorMath")
		ab.operation = "ABSOLUTE"
		nt.links.new(sub.outputs[0], ab.inputs[0])
		# masque la composante perpendiculaire à la face (normale)
		no = nt.nodes.new("ShaderNodeVectorMath")
		no.operation = "ABSOLUTE"
		nt.links.new(tc.outputs["Normal"], no.inputs[0])
		mu = nt.nodes.new("ShaderNodeVectorMath")
		mu.operation = "SUBTRACT"
		nt.links.new(ab.outputs[0], mu.inputs[0])
		nt.links.new(no.outputs[0], mu.inputs[1])
		sp = nt.nodes.new("ShaderNodeSeparateXYZ")
		nt.links.new(mu.outputs[0], sp.inputs[0])
		m1, m2 = nt.nodes.new("ShaderNodeMath"), nt.nodes.new("ShaderNodeMath")
		m1.operation = m2.operation = "MAXIMUM"
		nt.links.new(sp.outputs[0], m1.inputs[0])
		nt.links.new(sp.outputs[1], m1.inputs[1])
		nt.links.new(m1.outputs[0], m2.inputs[0])
		nt.links.new(sp.outputs[2], m2.inputs[1])
		mr = nt.nodes.new("ShaderNodeMapRange")
		mr.inputs["From Min"].default_value, mr.inputs["From Max"].default_value = 0.34, 0.26
		nt.links.new(m2.outputs[0], mr.inputs["Value"])
		bu = nt.nodes.new("ShaderNodeBump")
		bu.inputs["Strength"].default_value = studs
		bu.inputs["Distance"].default_value = 0.2
		nt.links.new(mr.outputs[0], bu.inputs["Height"])
		nt.links.new(bu.outputs[0], p.inputs["Normal"])
	_mats[cle] = m
	return m


class Mod:
	"""Assemble des blocs biseautés dans un seul maillage."""

	def __init__(self):
		self.bm, self.mats = bmesh.new(), []

	def bloc(self, M, t, m, biseau=0.06):
		if m not in self.mats:
			self.mats.append(m)
		k = self.mats.index(m)
		tmp = bmesh.new()
		bmesh.ops.create_cube(tmp, size=1.0)
		bmesh.ops.scale(tmp, vec=t, verts=tmp.verts)
		b = min(biseau, 0.3 * min(t))
		if b > 0.004:
			bmesh.ops.bevel(tmp, geom=tmp.edges[:], offset=b, segments=2, profile=0.6, affect="EDGES")
		tmp.transform(M)
		for f in tmp.faces:
			f.material_index = k
		me = bpy.data.meshes.new("t")
		tmp.to_mesh(me)
		tmp.free()
		self.bm.from_mesh(me)
		bpy.data.meshes.remove(me)

	def objet(self, nom, coll):
		me = bpy.data.meshes.new(nom)
		self.bm.to_mesh(me)
		self.bm.free()
		for m in self.mats:
			me.materials.append(m)
		o = bpy.data.objects.new(nom, me)
		coll.objects.link(o)
		return o


def animal(nom, coll, hauteur, loc, rot=0, gueule=0, tangage=0, sature=1.0, noir=False, flamme=False):
	"""Animal posé au sol en loc ; rot : 0 = face à la caméra (-Y), degrés ; gueule : ouverture de la mâchoire."""
	P = {}
	pieces = []
	for l in open(f"{ICI}/donnees/pieces_{nom}.txt", encoding="utf-8"):
		t = l.split()
		v = list(map(float, t[2:15]))
		R = Matrix.Rotation(v[3], 3, "X") @ Matrix.Rotation(v[4], 3, "Y") @ Matrix.Rotation(v[5], 3, "Z")
		M = Matrix.Translation(C @ Vector(v[:3])) @ (C @ R @ CI).to_4x4()
		taille = (max(v[6], 0.03), max(v[8], 0.03), max(v[7], 0.03))
		c = [lin(x) for x in v[9:12]]
		if flamme and max(c) < 0.12:  # corps sombre -> rouge de la mutation Flamme
			c = [0.75 + 2 * c[0], 0.02 + 0.6 * c[1], 0.02]
		if sature != 1.0:
			g = sum(c) / 3
			c = [max(0, g + (x - g) * sature) for x in c]
		pieces.append([t[0], M, taille, tuple(round(x, 4) for x in c)])
		P.setdefault(t[0], (M, taille))
	H = max((M @ Vector((0, 0, s[2] / 2))).z for _, M, s, _ in pieces)
	bas = min(min((M @ Vector((a * s[0] / 2, b * s[1] / 2, d * s[2] / 2))).z for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)) for _, M, s, _ in pieces)
	bi = 0.012 * (H - bas)
	mo = Mod()
	MN = plein("#000000")
	charn = None
	if gueule and "Machoire" in P:
		Mm, sm = P["Machoire"]
		h = Mm @ Vector((0, -sm[1] / 2, 0))
		charn = Matrix.Translation(h) @ Matrix.Rotation(math.radians(-gueule), 4, "X") @ Matrix.Translation(-h)
	for n, M, s, c in pieces:
		if charn and n.startswith("Machoire"):
			M = charn @ M
		if gueule and n in ("OeilD", "OeilG"):  # yeux agrandis, pupille noire, pour rester lisibles en tout petit
			k = 1 if n == "OeilD" else -1
			mo.bloc(M, (s[0] * 1.15, s[1] * 1.7, s[2] * 1.5), MN if noir else mat("#FFE95A", emis=0.5), bi)
			mo.bloc(M @ Matrix.Translation((k * s[0] * 0.12, s[1] * 0.25, -s[2] * 0.1)), (s[0] * 1.15, s[1] * 0.7, s[2] * 1.0), MN, bi)
			continue
		if flamme and n.startswith("AileToile") and not noir:
			c = (1.0, 0.25, 0.02)
		mo.bloc(M, s, MN if noir else mat(c, rough=0.32), bi)
	if charn:
		blanc, langue, fond = (MN,) * 3 if noir else (mat("#FFFFFF", emis=0.25), mat("#FF4F7B", emis=0.1), mat("#5A0716"))
		haut = P.get("Museau")
		Mm, sm = P["Machoire"]
		Mb = charn @ Mm
		mo.bloc(Mb @ Matrix.Translation((0, 0, sm[2] / 2)), (sm[0] * 0.86, sm[1] * 0.94, sm[2] * 0.12), fond, 0.01)
		mo.bloc(Mb @ Matrix.Translation((0, sm[1] * 0.02, sm[2] / 2 + sm[2] * 0.14)), (sm[0] * 0.5, sm[1] * 0.8, sm[2] * 0.22), langue, 0.1)
		n = 5
		def dents(M, s, sens):
			t = s[0] * 0.13
			for i in range(n):
				y = -s[1] * 0.18 + s[1] * 0.62 * i / (n - 1)
				for cx in (-1, 1):
					l = t * (2.4 if i == n - 1 else 1.6)
					mo.bloc(M @ Matrix.Translation((cx * (s[0] / 2 - t * 0.6), y, sens * (s[2] / 2 + l * 0.35))), (t, t, l), blanc, t * 0.3)
			for cx in (-0.22, 0.22):
				mo.bloc(M @ Matrix.Translation((cx * s[0], s[1] / 2 - t * 0.7, sens * (s[2] / 2 + t * 0.5))), (t, t, t * 1.4), blanc, t * 0.3)
		dents(Mb, sm, 1)
		if haut:
			Mh, sh = haut
			mo.bloc(Mh @ Matrix.Translation((0, 0, -sh[2] / 2)), (sh[0] * 0.86, sh[1] * 0.94, sm[2] * 0.12), fond, 0.01)
			dents(Mh, sh, -1)
	if nom == "DragonGalaxie":  # toile des ailes (une union dans Studio), retendue entre les doigts
		for cote in "DG":
			def bouts(q):
				Mq, sq = P[f"Aile{cote}{q}"]
				return [Mq @ Vector((0, 0, e * sq[2] / 2)) for e in (-1, 1)]
			a0, a1 = sorted(bouts("Bras"), key=lambda v: abs(v.x))
			b1, d2, d1 = (max(bouts(q), key=lambda v: (v - a1).length) for q in ("Bras2", "Doigt2", "Doigt1"))
			mt = MN if noir else mat("#D24DFF", emis=0.15)
			if mt not in mo.mats:
				mo.mats.append(mt)
			for tri in ((a1, b1, d2), (a1, d2, d1), (a1, d1, a0)):
				mo.bm.faces.new([mo.bm.verts.new(v) for v in tri]).material_index = mo.mats.index(mt)
	o = mo.objet(nom, coll)
	k = hauteur / (H - bas)
	o.matrix_world = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(180 + rot), 4, "Z") @ Matrix.Rotation(math.radians(tangage), 4, "X") @ Matrix.Scale(k, 4) @ Matrix.Translation((0, 0, -bas))
	return o


def plat(coll, nom, pts, y, ep, m, parent):
	me = bpy.data.meshes.new(nom)
	bm = bmesh.new()
	f = bm.faces.new([bm.verts.new((x, 0, z)) for x, z in pts])
	for v in bmesh.ops.extrude_face_region(bm, geom=[f])["geom"]:
		if isinstance(v, bmesh.types.BMVert):
			v.co.y -= ep
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	bm.to_mesh(me)
	bm.free()
	me.materials.append(m)
	o = bpy.data.objects.new(nom, me)
	coll.objects.link(o)
	o.location.y, o.parent = y, parent
	return o


def ellipse(cx, cz, rx, rz, n=28, a0=0, a1=360):
	return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cz + rz * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n if a1 - a0 == 360 else n + 1)]


def sauteur(coll, loc, rot, ech, poses, cri=False):
	"""Notre sauteur : cheveux roux en mèches, bandeau rouge, sweat bleu, baskets jaunes à éclair. Regarde vers -Y."""
	peau, haut, clair, bas = mat("#FFC48A", rough=0.45), mat("#0E6BFF"), mat("#FFFFFF"), mat("#20264A", rough=0.5)
	chev, chev2, rouge = mat("#C4541A", rough=0.4), mat("#E8782A", rough=0.4), mat("#FF2338")
	bask, noir, blanc = mat("#FFD200", emis=0.1, rough=0.25), mat("#0A0A12", rough=0.3), mat("#FFFFFF", emis=0.35)
	r = bpy.data.objects.new("Sauteur", None)
	coll.objects.link(r)

	def piv(nom, l, parent):
		e = bpy.data.objects.new(nom, None)
		coll.objects.link(e)
		e.location, e.parent = l, parent
		e.rotation_euler = [math.radians(a) for a in poses.get(nom, (0, 0, 0))]
		return e

	def bte(t, l, m, parent, b=0.12, rot3=(0, 0, 0)):
		mo = Mod()
		mo.bloc(Matrix.Translation(l) @ Euler([math.radians(a) for a in rot3]).to_matrix().to_4x4(), t, m, b)
		o = mo.objet("b", coll)
		o.parent = parent
		return o

	tr = piv("Tronc", (0, 0, 0), r)
	bte((2, 1, 2), (0, 0, 0), haut, tr)
	bte((0.62, 0.06, 1.9), (0, -0.5, 0), clair, tr, 0.02)
	bte((2.04, 1.04, 0.22), (0, 0, -0.92), noir, tr, 0.04)
	bte((1.5, 0.5, 0.45), (0, 0.55, 0.95), haut, tr, 0.18)
	te = piv("Cou", (0, 0, 1.0), tr)
	bte((1.35, 1.25, 1.25), (0, 0, 0.62), peau, te, 0.36)
	bte((1.42, 1.32, 0.2), (0, 0, 0.98), rouge, te, 0.08)
	bte((0.16, 0.5, 0.5), (0.35, 0.85, 0.85), rouge, te, 0.05, (30, 0, 25))
	bte((0.16, 0.5, 0.4), (0.1, 0.85, 0.7), rouge, te, 0.05, (-20, 0, -15))
	bte((1.46, 1.3, 0.42), (0, 0.06, 1.24), chev, te, 0.18)
	bte((1.44, 0.5, 1.0), (0, 0.48, 0.75), chev, te, 0.18)
	g = random.Random(4)
	for i in range(26):
		a = g.uniform(0, 2 * math.pi)
		d = g.uniform(0.15, 0.72)
		bte((0.3, 0.3, g.uniform(0.6, 0.95)), (d * math.cos(a), d * math.sin(a) + 0.08, 1.4 - 0.25 * d), chev2 if i % 3 else chev, te, 0.1, (-math.degrees(d * math.sin(a)) * 0.9 + 25, math.degrees(d * math.cos(a)) * 0.9, 0))
	for x in (-0.5, -0.2, 0.12, 0.42):
		bte((0.3, 0.2, 0.45), (x, -0.62, 1.15), chev2, te, 0.08, (12, x * 50, 0))
	Y = -0.625
	for s in (-1, 1):
		plat(coll, "o", ellipse(0.27 * s, 0.68, 0.13, 0.19), Y, 0.02, noir, te)
		plat(coll, "r", ellipse(0.27 * s - 0.04, 0.75, 0.045, 0.06), Y - 0.02, 0.012, blanc, te)
		plat(coll, "s", [(s * 0.1, 0.87), (s * 0.44, 0.96), (s * 0.44, 1.02), (s * 0.1, 0.95)], Y, 0.03, noir, te)
	if cri:
		plat(coll, "b", ellipse(0, 0.32, 0.25, 0.2), Y, 0.02, noir, te)
		plat(coll, "l", ellipse(0, 0.23, 0.16, 0.09), Y - 0.02, 0.012, mat("#FF4F6B"), te)
	else:
		plat(coll, "b", ellipse(0, 0.46, 0.36, 0.3, 24, 180, 360), Y, 0.02, noir, te)
		plat(coll, "d", ellipse(0, 0.435, 0.31, 0.13, 24, 180, 360), Y - 0.02, 0.012, blanc, te)
	for nom, s in (("BrasG", -1), ("BrasD", 1)):
		p = piv(nom, (1.02 * s, 0, 0.75), tr)
		bte((0.96, 0.96, 1.5), (0.5 * s, 0, -0.5), haut, p)
		bte((1.0, 1.0, 0.18), (0.5 * s, 0, -1.2), clair, p, 0.05)
		bte((0.86, 0.86, 0.6), (0.5 * s, 0, -1.5), peau, p, 0.2)
	for nom, s in (("JambeG", -1), ("JambeD", 1)):
		p = piv(nom, (0.5 * s, 0, -0.95), tr)
		bte((0.97, 0.97, 1.5), (0, 0, -0.75), bas, p)
		bte((1.12, 1.55, 0.5), (0, -0.22, -1.72), bask, p, 0.18)
		bte((1.16, 1.62, 0.18), (0, -0.22, -1.98), clair, p, 0.06)
		bte((1.08, 1.08, 0.3), (0, 0, -1.45), clair, p, 0.1)
		for c in (-1, 1):
			bte((0.06, 0.6, 0.16), (0.56 * c, -0.1, -1.7), rouge, p, 0.02, (25, 0, 0))
	r.location, r.scale = loc, (ech,) * 3
	r.rotation_euler = [math.radians(a) for a in rot]
	return r


ARC = ("#FF1E3C", "#FF8A00", "#FFE600", "#22E03A", "#12B5FF", "#9B30FF")


def bezier(pts, n=60):
	a, b, c, d = map(Vector, pts)
	return [((1 - t) ** 3) * a + 3 * t * (1 - t) ** 2 * b + 3 * t * t * (1 - t) * c + t ** 3 * d for t in (i / n for i in range(n + 1))]


def ruban(coll, pts, l0, l1, dirv=None, couls=ARC, emis=1.0):
	"""Traînée arc-en-ciel : bande face à la caméra, large de l0 (départ) à l1 (arrivée)."""
	cam = sc.camera.location
	for k, coul in enumerate(couls):
		me = bpy.data.meshes.new("ruban")
		v, f = [], []
		for i, p in enumerate(pts):
			t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
			w = t.cross(p - cam).normalized() if dirv is None else Vector(dirv)
			l = l0 + (l1 - l0) * (i / (len(pts) - 1))
			v += [p + w * l * (k / len(couls) - 0.5), p + w * l * ((k + 1) / len(couls) - 0.5)]
			if i:
				f.append((2 * i - 2, 2 * i - 1, 2 * i + 1, 2 * i))
		me.from_pydata(v, [], f)
		me.materials.append(plein(coul, emis))
		coll.objects.link(bpy.data.objects.new("ruban", me))


def plein(coul, force=1.0):
	cle = ("plein", coul, force)
	if cle not in _mats:
		m = bpy.data.materials.new("E")
		m.use_nodes = True
		nt = m.node_tree
		nt.nodes.clear()
		e, o = nt.nodes.new("ShaderNodeEmission"), nt.nodes.new("ShaderNodeOutputMaterial")
		e.inputs[0].default_value, e.inputs[1].default_value = (*hexa(coul), 1), force
		nt.links.new(e.outputs[0], o.inputs[0])
		_mats[cle] = m
	return _mats[cle]


def dalle(coll, x0, x1, y0, y1, z0, z1, m, biseau=0.0):
	mo = Mod()
	mo.bloc(Matrix.Identity(4), (x1 - x0, y1 - y0, z1 - z0), m, biseau)
	o = mo.objet("dalle", coll)
	o.location = ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	return o


ZONES = {  # sol A, sol B, mur A, mur B
	"plaine": ("#1FD40C", "#7DF53A", "#B0713F", "#94592F"),
	"desert": ("#FFD257", "#FFE48A", "#E8923A", "#CF7826"),
	"glace": ("#C9F1FF", "#FFFFFF", "#7CC4F5", "#A5DBFF"),
	"volcan": ("#7A3038", "#4E1E28", "#D8401E", "#A82A16"),
	"galaxie": ("#7A2BFF", "#A64DFF", "#3A1799", "#51209E"),
}


def couloir(coll, bandes, larg, haut):
	"""bandes : [(zone, y0, y1)] ; murs en damier avec l'herbe (ou le sol de la zone) qui coule en haut."""
	g = random.Random(2)
	for z, y0, y1 in bandes:
		a, b, ma, mb = ZONES[z]
		dalle(coll, -larg, larg, y0, y1, -2, 0, mat(a, rough=0.5, studs=0.6, damier=b))
		dalle(coll, -larg, larg, y0 - 0.5, y0 + 0.5, 0, 0.06, mat("#FFFFFF", emis=0.4))
		for s in (-1, 1):
			dalle(coll, min(s * larg, s * (larg + 40)), max(s * larg, s * (larg + 40)), y0, y1, 0, haut, mat(ma, rough=0.6, studs=0.6, damier=mb))
			dalle(coll, min(s * (larg - 0.6), s * (larg + 40)), max(s * (larg - 0.6), s * (larg + 40)), y0, y1, haut, haut + 1.5, mat(a, rough=0.5, studs=0.5, damier=b))
			y = y0
			while y < y1:
				h = g.choice((2, 3, 4, 5, 6))
				l = min(4, y1 - y)
				dalle(coll, min(s * (larg - 0.6), s * larg), max(s * (larg - 0.6), s * larg), y, y + l, haut - h, haut, mat(a, rough=0.5, studs=0.5, damier=b))
				y += l


def nuages(coll, positions, taille=1.0):
	g = random.Random(7)
	m = mat("#FFFFFF", emis=0.55, rough=1)
	for x, y, z in positions:
		mo = Mod()
		for _ in range(6):
			mo.bloc(Matrix.Translation((g.uniform(-7, 7), g.uniform(-2, 2), g.uniform(-1, 2))), (g.uniform(5, 10), 4, g.uniform(2.5, 5)), m, 0.8)
		o = mo.objet("nuage", coll)
		o.location, o.scale = (x, y, z), (taille,) * 3


def etoiles(coll, n, y, ex, z0, z1, t=0.5):
	g = random.Random(5)
	for i in range(n):
		s = t * g.uniform(0.3, 1.3)
		pts = [(r * math.cos(a), r * math.sin(a)) for j in range(8) for r, a in ((s * (1 if j % 2 == 0 else 0.25), j * math.pi / 4),)]
		o = plat(coll, "et", pts, y, 0.01, plein("#FFFFFF" if i % 3 else "#FFE66B", 1.0), None)
		o.location = (g.uniform(-ex, ex), y, g.uniform(z0, z1))


def rayons(coll, centre, y, r, coul, n=16):
	"""Rayons clairs en éventail derrière le sujet."""
	for i in range(n):
		a, d = 2 * math.pi * i / n, math.pi / n * 0.5
		o = plat(coll, "rayon", [(0, 0), (r * math.cos(a - d), r * math.sin(a - d)), (r * math.cos(a + d), r * math.sin(a + d))], y, 0.01, plein(coul), None)
		o.location = (centre[0], y, centre[1])


def ciel(bas, haut, ambiant=0.75):
	w = bpy.data.worlds.new("W")
	sc.world = w
	w.use_nodes = True
	nt = w.node_tree
	nt.nodes.clear()
	tc, sep, ra = nt.nodes.new("ShaderNodeTexCoord"), nt.nodes.new("ShaderNodeSeparateXYZ"), nt.nodes.new("ShaderNodeValToRGB")
	nt.links.new(tc.outputs["Window"], sep.inputs[0])
	nt.links.new(sep.outputs["Y"], ra.inputs[0])
	ra.color_ramp.elements[0].color, ra.color_ramp.elements[0].position = (*hexa(bas), 1), 0.35
	ra.color_ramp.elements[1].color = (*hexa(haut), 1)
	f, a, lp, ms, out = (nt.nodes.new("ShaderNode" + n) for n in ("Background", "Background", "LightPath", "MixShader", "OutputWorld"))
	nt.links.new(ra.outputs[0], f.inputs[0])
	a.inputs[0].default_value, a.inputs[1].default_value = (0.8, 0.9, 1, 1), ambiant
	nt.links.new(lp.outputs["Is Camera Ray"], ms.inputs[0])
	nt.links.new(a.outputs[0], ms.inputs[1])
	nt.links.new(f.outputs[0], ms.inputs[2])
	nt.links.new(ms.outputs[0], out.inputs[0])


def soleil(rot, e=3.2):
	l = bpy.data.lights.new("S", "SUN")
	l.energy, l.angle, l.color = e, 0.05, (1, 0.96, 0.88)
	o = bpy.data.objects.new("S", l)
	sc.collection.objects.link(o)
	o.rotation_euler = [math.radians(a) for a in rot]


def camera(loc, vers, focale):
	c = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
	sc.collection.objects.link(c)
	c.location, c.data.lens, c.data.clip_end = loc, focale, 5000
	c.rotation_euler = (Vector(vers) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
	sc.camera = c


def raz(w, h):
	global sc
	bpy.ops.wm.read_factory_settings(use_empty=True)
	_mats.clear()
	sc = bpy.context.scene
	sc.render.engine = "BLENDER_EEVEE"
	sc.eevee.taa_render_samples = 24 if ECH < 100 else 64
	sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = w, h, ECH
	sc.view_settings.view_transform = "Standard"
	sc.render.image_settings.file_format = "PNG"
	sc.render.image_settings.color_mode = "RGBA"


def couche(nom):
	c = bpy.data.collections.new(nom)
	sc.collection.children.link(c)
	return c


def decale(a, dy, dx):
	R = 40
	b = np.pad(a, R, mode="edge")
	return b[R - dy:R - dy + a.shape[0], R - dx:R - dx + a.shape[1]]


def rendre(nom, couches, fond, contours, reperes=None):
	"""Rend le fond (les couches n'y laissent que leur ombre), puis chaque couche seule, détourée, et assemble."""
	def lire():
		im = bpy.data.images.load(sc.render.filepath, check_existing=False)
		a = np.array(im.pixels[:], dtype=np.float32).reshape(im.size[1], im.size[0], 4)
		bpy.data.images.remove(im)
		return a

	def tous(c):
		return list(c.all_objects)

	sc.render.filepath = f"{SORTIE}/_{nom}.png"
	for c in couches:
		for o in tous(c):
			o.visible_camera = False
	sc.render.film_transparent = False
	bpy.ops.render.render(write_still=True)
	img = lire()[..., :3]
	sc.render.film_transparent = True
	fond.hide_render = True
	for c in couches:
		for d in couches:
			d.hide_render = d is not c
		for o in tous(c):
			o.visible_camera = True
		bpy.ops.render.render(write_still=True)
		a = lire()
		ep, coul = contours.get(c.name, (0, None))
		al = a[..., 3:4]
		if ep:
			r = ep * ECH / 100 * sc.render.resolution_y / 1080
			d = al[..., 0].copy()
			R = int(math.ceil(r))
			for dy in range(-R, R + 1):
				for dx in range(-R, R + 1):
					k = r + 0.5 - math.hypot(dx, dy)
					if k > 0 and (dx or dy) and math.hypot(dx, dy) > r - 2:
						d = np.maximum(d, min(k, 1) * decale(al[..., 0], dy, dx))
			img = img * (1 - d[..., None]) + np.array(coul, dtype=np.float32) * d[..., None]
		img = img * (1 - al) + a[..., :3] * al
	h, w = img.shape[:2]
	im = bpy.data.images.new("s", w, h)
	im.pixels = np.dstack([np.clip(img, 0, 1), np.ones((h, w), np.float32)]).ravel()
	im.filepath_raw, im.file_format = f"{SORTIE}/{nom}_brut.png", "PNG"
	im.save()
	os.remove(sc.render.filepath)
	bpy.context.view_layer.update()
	pos = {}
	for k, p in (reperes or {}).items():
		v = world_to_camera_view(sc, sc.camera, Vector(p))
		pos[k] = (v.x, 1 - v.y)
	json.dump(pos, open(f"{SORTIE}/{nom}.json", "w"))


N, B = (0.0, 0.0, 0.02), (1.0, 1.0, 1.0)
SUPER = {"Tronc": (62, 0, 0), "Cou": (-48, 0, 0), "BrasD": (-172, 0, 0), "BrasG": (35, 25, 0), "JambeG": (18, 0, 0), "JambeD": (-38, 0, 0)}
JOIE = {"Tronc": (-8, 0, 0), "Cou": (6, 0, 0), "BrasD": (0, -140, 0), "BrasG": (0, 140, 0), "JambeD": (-55, -12, 0), "JambeG": (35, 12, 0)}


def s_couloir():
	raz(1920, 1080)
	F, T, D, H = couche("Fond"), couche("Trainee"), couche("Dragon"), couche("Heros")
	ciel("#A8ECFF", "#1E9BFF")
	soleil((48, 0, -35))
	camera((-3, -30, 27), (1, 60, 7), 24)
	couloir(F, [("plaine", -40, 45), ("desert", 45, 95), ("glace", 95, 150), ("volcan", 150, 215), ("galaxie", 215, 420)], 38, 34)
	nuages(F, [(-60, 420, 95), (70, 460, 110), (0, 480, 140)], 3.0)
	for n, h, x, y, r in (("Poussin", 4, 4, 14, -20), ("Cochon", 6, 20, 26, 30), ("Lapin", 5, -9, 31, 15), ("Vache", 8, 29, 38, 25), ("Mouton", 6, 8, 38, -25), ("Dromadaire", 14, -22, 62, -30), ("Fennec", 7, 5, 64, 20), ("Scorpion", 7, 25, 74, 40), ("OursPolaire", 13, -20, 115, -20), ("Morse", 11, 22, 118, 30), ("Phenix", 24, -20, 178, -15), ("LionDeMagma", 16, 24, 180, 25)):
		animal(n, F, h, (x, y, 0), r)
	animal("DragonGalaxie", D, 64, (5, 235, 0), -14, gueule=26, sature=1.25)
	sauteur(H, (-17, 5, 24), (0, 0, 158), 3.1, {"Tronc": (28, 0, 0), "Cou": (-18, 0, -12), "BrasD": (-150, 0, 8), "BrasG": (-20, 75, 0), "JambeG": (50, 0, 0), "JambeD": (-60, 0, 0)})
	ruban(T, bezier(((-46, -8, 0), (-36, -4, 8), (-27, 0, 16), (-17.5, 4, 22))), 1.0, 5.0)
	rendre("couloir", [D, T, H], F, {"Dragon": (5, B), "Trainee": (3, B), "Heros": (6, N)}, {"180": (-6, 46, 2), "360": (-4, 96, 3), "540": (-2, 151, 4), "3600": (6, 250, 74)})


def s_arc():
	raz(1920, 1080)
	F, T, D, H = couche("Fond"), couche("Trainee"), couche("Bete"), couche("Heros")
	ciel("#9BE6FF", "#1487FF")
	soleil((50, 0, 25))
	camera((0, -120, 27), (0, 0, 20.5), 43)
	x = -52
	for z, l, h in (("plaine", 24, 8), ("desert", 18, 4), ("glace", 18, 0), ("volcan", 62, -3)):
		a, b, ma, mb = ZONES[z]
		dalle(F, x, x + l, -12, 30, -40, h - 1.5, mat(ma, rough=0.6, studs=0.6, damier=mb))
		dalle(F, x - 0.02, x + l, -12.4, 30, h - 1.5, h, mat(a, rough=0.5, studs=0.6, damier=b))
		x += l
	for n, h, px, pz, r in (("Cochon", 6, -34, 8, 25), ("Dromadaire", 9, -19, 4, 30), ("OursPolaire", 8, -1, 0, 25), ("LionDeMagma", 9, 17, -3, 30)):
		animal(n, F, h, (px, -4, pz), r)
	nuages(F, [(-40, 90, 52), (18, 100, 60), (55, 90, 30)], 1.3)
	animal("DragonDeLave", D, 35, (41, 6, -3), -32, gueule=30, flamme=True)
	pts = bezier(((-46, -6, 9), (-40, -6, 46), (-24, -6, 48), (-9, -6, 38)))
	ruban(T, pts, 1.2, 6.0)
	sauteur(H, (-2, -8, 34.5), (0, 24, 58), 3.6, SUPER)
	rendre("arc", [T, D, H], F, {"Trainee": (4, B), "Bete": (6, N), "Heros": (6, N)}, {"tete": (28, 0, 30)})


def s_avant_apres():
	raz(960, 1080)
	F, T, D, H = couche("Fond"), couche("Trainee"), couche("Bete"), couche("Heros")
	ciel("#B5EEFF", "#2AA0FF")
	soleil((50, 0, -25))
	camera((0, -60, 12), (0, 0, 10.5), 58)
	dalle(F, -80, 80, -40, 90, -2, 0, mat(ZONES["plaine"][0], rough=0.5, studs=0.6, damier=ZONES["plaine"][1]))
	nuages(F, [(-20, 95, 36), (24, 100, 50)], 1.2)
	animal("Poussin", D, 11, (6, -4, 0), -25)
	sauteur(H, (-6, 0, 9.5), (0, 0, 28), 2.5, {"BrasD": (0, -50, 0), "BrasG": (0, 50, 0), "JambeD": (-25, 0, 0), "JambeG": (15, 0, 0)}, cri=True)
	rendre("avant", [D, H], F, {"Bete": (6, N), "Heros": (6, N)})
	raz(960, 1080)
	F, T, D, H = couche("Fond"), couche("Trainee"), couche("Bete"), couche("Heros")
	ciel("#8A2BFF", "#12063F")
	soleil((50, 0, -25), 3.6)
	camera((0, -60, 13), (0, 0, 13.5), 52)
	dalle(F, -80, 80, -40, 90, -2, 0, mat(ZONES["galaxie"][0], rough=0.5, studs=0.6, damier=ZONES["galaxie"][1]))
	etoiles(F, 60, 95, 45, 12, 75, 1.0)
	animal("DragonGalaxie", D, 27, (5.5, 10, -2), -24, gueule=30, sature=1.3)
	sauteur(H, (-7.5, -14, 8.5), (0, 10, 40), 1.75, JOIE)
	ruban(T, bezier(((-24, -13, 0), (-19, -13, 1), (-14, -13, 4), (-8, -13, 8))), 0.8, 3.4)
	rendre("apres", [D, T, H], F, {"Trainee": (3, B), "Bete": (6, B), "Heros": (6, N)})


def s_mystere():
	raz(1920, 1080)
	F, T, D, H = couche("Fond"), couche("Trainee"), couche("Bete"), couche("Heros")
	ciel("#A8ECFF", "#1E9BFF")
	soleil((50, 0, 20))
	camera((0, -80, 12), (0, 0, 15), 40)
	couloir(F, [("plaine", -60, 160)], 56, 30)
	nuages(F, [(-30, 170, 62), (45, 180, 70)], 1.8)
	animal("HydreDeCristal", D, 32, (21, 4, 0), -25, noir=True)
	pts = bezier(((-60, -6, 6), (-52, -6, 22), (-42, -6, 32), (-22, -8, 25)))
	ruban(T, pts, 1.5, 6.5)
	sauteur(H, (-18, -10, 22.5), (0, 20, 50), 3.7, SUPER, cri=True)
	rendre("mystere", [T, D, H], F, {"Trainee": (4, B), "Bete": (7, B), "Heros": (6, N)}, {"bete": (19, 4, 14)})


def s_icone():
	raz(1024, 1024)
	F, T, D, H = couche("Fond"), couche("Trainee"), couche("Bete"), couche("Heros")
	ciel("#7FE0FF", "#0A6BFF")
	soleil((50, 0, -20), 3.4)
	camera((0, -60, 13), (0, 0, 15), 56)
	rayons(F, (6, 22), 110, 160, "#5CC6FF")
	dalle(F, -90, 90, -40, 120, -2, 0, mat(ZONES["plaine"][0], rough=0.5, studs=0.6, damier=ZONES["plaine"][1]))
	animal("DragonDeLave", D, 44, (21.5, 12, -12.5), -36, gueule=34, flamme=True)
	ruban(T, bezier(((-26, -14, 1), (-22, -14, 4), (-16, -14, 8), (-7, -13, 13))), 1.5, 6.5)
	sauteur(H, (-6.2, -16, 11.8), (0, 8, 30), 3.5, JOIE)
	rendre("icone", [D, T, H], F, {"Trainee": (8, B), "Bete": (11, N), "Heros": (11, N)})


try:
	for s in SCENES:
		globals()["s_" + s]()
	open(f"{SORTIE}/fini_{'_'.join(SCENES)}.txt", "w").write("ok")
except Exception:
	open(f"{SORTIE}/fini_{'_'.join(SCENES)}.txt", "w").write(traceback.format_exc())
