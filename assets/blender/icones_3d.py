# Icônes du HUD en 3D brillante, rendues dans Blender (T-503, P2, 2026-12-17). Voir Réalisation/Images.md.
# Usage : coller dans l'éditeur de texte de Blender (ou execute_blender_code du MCP Blender) puis lancer.
# Prépare la scène (caméra orthographique, trois lumières, rendu 1024 transparent), puis rend les quatre icônes
# dans le dossier SORTIE. Les outils restent dans bpy.app.driver_namespace pour faire d'autres icônes.
import bpy, bmesh, math
from mathutils import Vector

SORTIE = "//rendus/"  # relatif au fichier .blend

sc = bpy.context.scene
ns = bpy.app.driver_namespace

# ---------------------------------------------------------------- Scène
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete()
sc.render.engine = "BLENDER_EEVEE"
sc.render.resolution_x = sc.render.resolution_y = 1024
sc.render.film_transparent = True
sc.render.image_settings.file_format = "PNG"
sc.render.image_settings.color_mode = "RGBA"
sc.view_settings.view_transform = "Standard"
w = sc.world or bpy.data.worlds.new("World")
sc.world = w
w.use_nodes = True
fond = w.node_tree.nodes.get("Background")
fond.inputs[0].default_value = (0.9, 0.95, 1, 1)
fond.inputs[1].default_value = 0.35
cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.type = "ORTHO"
cam.data.ortho_scale = 4.4
cam.location = (0, -10, 0)
cam.rotation_euler = (math.radians(90), 0, 0)


def lumiere(nom, loc, e, taille, coul=(1, 1, 1)):
	l = bpy.data.lights.new(nom, "AREA")
	l.energy, l.size, l.color = e, taille, coul
	o = bpy.data.objects.new(nom, l)
	sc.collection.objects.link(o)
	o.location = loc
	o.rotation_euler = (Vector((0, 0, 0)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()


lumiere("Cle", (-4, -6, 5), 900, 5)
lumiere("Remplissage", (5, -5, 0), 300, 6, (0.9, 0.95, 1))
lumiere("Contre", (0, 5, 4), 700, 4)


# ---------------------------------------------------------------- Outils
def mat(nom, coul, rough=0.15, metal=0.0, coat=1.0, emis=0.0):
	m = bpy.data.materials.get(nom) or bpy.data.materials.new(nom)
	m.use_nodes = True
	p = m.node_tree.nodes.get("Principled BSDF")
	p.inputs["Base Color"].default_value = (*coul, 1)
	p.inputs["Roughness"].default_value = rough
	p.inputs["Metallic"].default_value = metal
	p.inputs["Coat Weight"].default_value = coat
	p.inputs["Coat Roughness"].default_value = 0.05
	if emis > 0:
		p.inputs["Emission Color"].default_value = (*coul, 1)
		p.inputs["Emission Strength"].default_value = emis
	return m


def lier(o):
	c = bpy.data.collections.get("Icone")
	if not c:
		c = bpy.data.collections.new("Icone")
		sc.collection.children.link(c)
	c.objects.link(o)
	return o


def lisser(o):
	for p in o.data.polygons:
		p.use_smooth = True


def plat(nom, pts, ep, m, biseau=0.06, seg=4):
	"""Forme plate : polygone pts (x, z) face à la caméra, épaisseur ep, bords biseautés."""
	me = bpy.data.meshes.new(nom)
	bm = bmesh.new()
	f = bm.faces.new([bm.verts.new((x, 0, z)) for x, z in pts])
	r = bmesh.ops.extrude_face_region(bm, geom=[f])
	for v in r["geom"]:
		if isinstance(v, bmesh.types.BMVert):
			v.co.y -= ep
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	bm.to_mesh(me)
	bm.free()
	o = lier(bpy.data.objects.new(nom, me))
	o.location.y = ep / 2
	md = o.modifiers.new("Biseau", "BEVEL")
	md.width, md.segments, md.limit_method = biseau, seg, "ANGLE"
	o.data.materials.append(m)
	lisser(o)
	return o


OR = mat("Or", (1.0, 0.36, 0.0), emis=0.08)
JAUNE = mat("Jaune", (1.0, 0.6, 0.0), emis=0.1)


def etoile(x, z, t):
	"""Étoile dorée à quatre branches aux côtés creusés (superellipse p = 0,55)."""
	p, pts = 0.55, []
	for i in range(72):
		a = i * 2 * math.pi / 72
		r = 1 / (abs(math.cos(a)) ** p + abs(math.sin(a)) ** p) ** (1 / p)
		pts.append((x + t * r * math.cos(a), z + t * r * math.sin(a)))
	o = plat("Etoile", pts, t * 0.35, OR, biseau=t * 0.14)
	o.location.y = -1.5
	return o


def eclair(x, z, t, rot=0):
	base = [(0.15, 1), (-0.45, -0.05), (-0.02, -0.05), (-0.2, -1), (0.45, 0.15), (0.02, 0.15), (0.3, 1)]
	c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
	pts = [(x + t * (px * c - pz * s), z + t * (px * s + pz * c)) for px, pz in base]
	o = plat("Eclair", pts, t * 0.28, JAUNE, biseau=t * 0.07, seg=3)
	o.location.y = -1.2
	return o


def sphere(nom, m, u=64, v=48):
	me = bpy.data.meshes.new(nom)
	bm = bmesh.new()
	bmesh.ops.create_uvsphere(bm, u_segments=u, v_segments=v, radius=1.0)
	bm.to_mesh(me)
	bm.free()
	o = lier(bpy.data.objects.new(nom, me))
	o.data.materials.append(m)
	lisser(o)
	return o


def goutte(nom, m):
	"""Goutte au profil lisse : rayon sin(t)·sin(t/2)^1,1, pointe en haut."""
	o = sphere(nom, m, 72, 56)
	for v in o.data.vertices:
		t = math.acos(max(-1, min(1, v.co.z)))
		r = math.sin(t)
		f = (r * math.sin(t / 2) ** 1.1) / r if r > 1e-5 else 0
		v.co.x *= f
		v.co.y *= f
	return o


def rect(l, h, r=0.12, n=6):
	pts = []
	for cx, cz, a0 in ((l / 2 - r, h / 2 - r, 0), (-l / 2 + r, h / 2 - r, 90), (-l / 2 + r, -h / 2 + r, 180), (l / 2 - r, -h / 2 + r, 270)):
		for i in range(n + 1):
			a = math.radians(a0 + 90 * i / n)
			pts.append((cx + r * math.cos(a), cz + r * math.sin(a)))
	return pts


def cylindre(nom, r, l, x, m, biseau=0.04):
	me = bpy.data.meshes.new(nom)
	bm = bmesh.new()
	bmesh.ops.create_cone(bm, cap_ends=True, segments=64, radius1=r, radius2=r, depth=l)
	bm.to_mesh(me)
	bm.free()
	o = lier(bpy.data.objects.new(nom, me))
	o.data.materials.append(m)
	lisser(o)
	md = o.modifiers.new("Biseau", "BEVEL")
	md.width, md.segments, md.limit_method = biseau, 4, "ANGLE"
	o.rotation_euler = (0, math.radians(90), 0)
	o.location = (x, 0, 0)
	return o


def anneau(nom, rmaj, parent, rot=(0, 0, 0), z=0.0):
	me = bpy.data.meshes.new(nom)
	bm = bmesh.new()
	n, k, rm = 96, 12, 0.045
	tours = []
	for i in range(n):
		a = 2 * math.pi * i / n
		tours.append([bm.verts.new(((rmaj + rm * math.cos(2 * math.pi * j / k)) * math.cos(a), (rmaj + rm * math.cos(2 * math.pi * j / k)) * math.sin(a), rm * math.sin(2 * math.pi * j / k))) for j in range(k)])
	for i in range(n):
		for j in range(k):
			bm.faces.new((tours[i][j], tours[(i + 1) % n][j], tours[(i + 1) % n][(j + 1) % k], tours[i][(j + 1) % k]))
	bm.to_mesh(me)
	bm.free()
	o = lier(bpy.data.objects.new(nom, me))
	o.data.materials.append(OR)
	lisser(o)
	o.parent, o.rotation_euler, o.location.z = parent, rot, z
	return o


def coeur(t, theta):
	pts = []
	for i in range(72):
		u = 2 * math.pi * i / 72
		x = math.sin(u) ** 3 * t
		z = (13 * math.cos(u) - 5 * math.cos(2 * u) - 2 * math.cos(3 * u) - math.cos(4 * u) + 17) / 16 * t
		pts.append((x * math.cos(theta) - z * math.sin(theta), x * math.sin(theta) + z * math.cos(theta)))
	return pts


def vider():
	c = bpy.data.collections.get("Icone")
	if c:
		for o in list(c.objects):
			bpy.data.objects.remove(o, do_unlink=True)


def rendre(nom):
	sc.render.filepath = SORTIE + nom + ".png"
	bpy.ops.render.render(write_still=True)


ns.update(mat=mat, lier=lier, plat=plat, etoile=etoile, eclair=eclair, goutte=goutte, vider=vider, rendre=rendre)

# ---------------------------------------------------------------- Icônes
# Sueur : goutte bleue
vider()
g = goutte("Goutte", mat("Bleu", (0.01, 0.28, 1.0), rough=0.1))
g.scale, g.location, g.rotation_euler = (1.3, 0.9, 1.55), (-0.05, 0, -0.15), (0, math.radians(-14), 0)
for e in ((-1.55, 1.15, 0.42), (1.45, 1.4, 0.3), (1.65, -0.95, 0.36), (-1.5, -1.45, 0.26)):
	etoile(*e)
rendre("sueur")

# Argent × 2 : trois billets, médaillon et $ doré, éclair
vider()
vert, vertc, med = mat("Vert", (0.0, 0.16, 0.03)), mat("VertClair", (0.03, 0.42, 0.08)), mat("Medaillon", (0.35, 0.9, 0.4))
for i, (dx, dz, rot) in enumerate(((0.25, -0.45, -8), (0.1, -0.2, -2), (-0.05, 0.05, 6))):
	b = plat(f"Billet{i}", rect(2.7, 1.45), 0.16, vert, biseau=0.05)
	b.location, b.rotation_euler = (dx, 0.4 - i * 0.25, dz), (0, math.radians(rot), 0)
	p = plat(f"Panneau{i}", rect(2.25, 1.0, 0.1), 0.04, vertc, biseau=0.02, seg=2)
	p.parent, p.location = b, (0, -0.12, 0)
m = plat("Medaillon", [(0.62 * math.cos(a * math.pi / 24), 0.62 * math.sin(a * math.pi / 24)) for a in range(48)], 0.06, med, biseau=0.03, seg=3)
m.parent, m.location = b, (0, -0.17, 0)
t = bpy.data.curves.new("Dollar", "FONT")
t.body, t.extrude, t.bevel_depth, t.bevel_resolution, t.size = "$", 0.1, 0.04, 3, 1.6
t.align_x, t.align_y = "CENTER", "CENTER"
t.font = bpy.data.fonts.load("C:/Windows/Fonts/arialbd.ttf", check_existing=True)
d = lier(bpy.data.objects.new("Dollar", t))
d.data.materials.append(OR)
d.rotation_euler, d.location = (math.radians(90), math.radians(6), 0), (-0.05, -0.38, 0.0)
e = eclair(1.6, 1.2, 0.75, rot=-12)
e.location.y = -1.0
for s in ((-1.7, 1.25, 0.36), (-1.75, -1.2, 0.26), (1.75, -1.35, 0.3)):
	etoile(*s)
rendre("argent_x2")

# Squats × 2 : haltère rouge, éclair
vider()
acier, rouge, sombre = mat("Acier", (0.75, 0.78, 0.85), rough=0.12), mat("Rose", (0.85, 0.0, 0.03), rough=0.1), mat("Sombre", (0.05, 0.06, 0.12), rough=0.2)
haltere = lier(bpy.data.objects.new("Haltere", None))
pieces = [cylindre("Barre", 0.11, 3.5, 0, acier)]
for s in (-1, 1):
	pieces += [cylindre(f"Disque1{s}", 0.78, 0.26, s * 0.85, rouge, 0.06), cylindre(f"Disque2{s}", 0.6, 0.22, s * 1.1, rouge, 0.05),
		cylindre(f"Collier{s}", 0.2, 0.14, s * 0.62, sombre), cylindre(f"Bout{s}", 0.15, 0.12, s * 1.72, sombre)]
for p in pieces:
	p.parent = haltere
haltere.rotation_euler = (math.radians(-12), math.radians(20), math.radians(-25))
haltere.location, haltere.scale = (-0.15, 0, -0.2), (1.12,) * 3
e = eclair(1.4, 1.02, 0.72, rot=-12)
e.location.y, e.scale = -2.0, (1.15,) * 3
for s in ((-1.65, 1.3, 0.38), (-1.7, -1.35, 0.26), (1.7, -1.3, 0.32)):
	etoile(*s)
rendre("squats_x2")

# Chance du serveur : globe cerclé d'or, trèfle à quatre feuilles devant
vider()
gl = sphere("Globe", mat("Globe", (0.02, 0.3, 1.0), rough=0.1))
gl.location, gl.scale = (-0.45, 0.6, 0.35), (1.25,) * 3
anneau("Equateur", 1.01, gl)
for h in (0.5, -0.5):
	anneau(f"Parallele{h}", math.sqrt(1 - h * h) + 0.01, gl, z=h)
for a in (0, 60, 120):
	anneau(f"Meridien{a}", 1.01, gl, (math.radians(90), 0, math.radians(a)))
gl.rotation_euler = (math.radians(20), math.radians(-15), 0)
trefle, clair = mat("Trefle", (0.01, 0.32, 0.03), rough=0.12), mat("TrefleClair", (0.1, 0.65, 0.12), rough=0.12)
tr = lier(bpy.data.objects.new("Trefle", None))
for k in range(4):
	a = math.pi / 4 + k * math.pi / 2
	f = plat(f"Feuille{k}", coeur(0.5, a - math.pi / 2), 0.3, trefle, biseau=0.12, seg=5)
	f.parent = tr
	n = plat(f"FeuilleN{k}", coeur(0.3, a - math.pi / 2), 0.08, clair, biseau=0.04, seg=3)
	n.parent, n.location = tr, (0.12 * math.cos(a), -0.2, 0.12 * math.sin(a))
tige = plat("Tige", [(-0.08, 0), (0.08, 0), (0.32, -1.0), (0.16, -1.04)], 0.18, trefle, biseau=0.07)
tige.parent = tr
tr.location, tr.rotation_euler, tr.scale = (0.6, -1.2, -0.45), (0, math.radians(-15), 0), (1.15,) * 3
for s in ((1.55, 1.45, 0.36), (-1.75, -1.3, 0.3), (1.75, -1.45, 0.24)):
	etoile(*s)
rendre("chance_serveur")
