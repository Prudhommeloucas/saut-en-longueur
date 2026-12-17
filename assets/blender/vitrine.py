# Vitrine du jeu (T-803, P2, 2026-12-17) : icône rendue dans Blender avec un animal reconstruit cube pour cube
# depuis Studio. Voir Réalisation/Images.md. La scène est aussi dans vitrine.blend.
#
# 1. Relever un animal dans Studio (execute_luau, Client ou Edit), coller le texte dans donnees/<Espece>.txt
#    en ajoutant la palette (lignes « #P lettre r g b ») et en remplaçant chaque couleur par sa lettre :
#      local m = game.ReplicatedStorage.Assets.Animaux.Phenix
#      local piv, t = m:GetPivot(), {}
#      for _, d in m:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 0.95 then
#        local cf = piv:ToObjectSpace(d.CFrame); local rx, ry, rz = cf:ToEulerAnglesXYZ(); local c = d.Color
#        t[#t+1] = string.format("%.2f %.2f %.2f %.3f %.3f %.3f %.2f %.2f %.2f %.3f %.3f %.3f",
#          cf.X, cf.Y, cf.Z, rx, ry, rz, d.Size.X, d.Size.Y, d.Size.Z, c.R, c.G, c.B) end end
#      return table.concat(t, "\n")
# 2. Lancer ce script dans Blender : il refait la scène de l'icône et la rend dans SORTIE.
import bpy, bmesh, math
from mathutils import Matrix, Vector

DOS = bpy.path.abspath("//donnees/") if bpy.data.filepath else "C:/Users/prudh/Desktop/projet roblox/saut en longueur/assets/blender/donnees/"
SORTIE = "//rendus/icone_1024.png"
sc = bpy.context.scene


def materiau(nom, coul, emis=0.0, rough=0.25, coat=0.6):
	m = bpy.data.materials.get(nom) or bpy.data.materials.new(nom)
	m.use_nodes = True
	p = m.node_tree.nodes.get("Principled BSDF")
	p.inputs["Base Color"].default_value = (*coul, 1)
	p.inputs["Roughness"].default_value = rough
	p.inputs["Coat Weight"].default_value = coat
	p.inputs["Coat Roughness"].default_value = 0.1
	p.inputs["Emission Color"].default_value = (*coul, 1)
	p.inputs["Emission Strength"].default_value = emis
	return m


def srgb(c):
	return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


# Repère Roblox (Y en haut, face vers -Z) vers Blender (Z en haut) : rotation de 90° autour de X
C = Matrix.Rotation(math.pi / 2, 3, "X")
CI = C.inverted()


def cube_mesh():
	me = bpy.data.meshes.get("CubeUnite")
	if not me:
		me = bpy.data.meshes.new("CubeUnite")
		bm = bmesh.new()
		bmesh.ops.create_cube(bm, size=1.0)
		bm.to_mesh(me)
		bm.free()
		me.materials.append(None)
	return me


def charger(nom, coll, emis=0.0, biseau=0.06):
	pal, lignes = {}, []
	for l in open(DOS + nom + ".txt", encoding="utf-8"):
		l = l.strip()
		if l.startswith("#P "):
			k, r, g, b = l[3:].split()
			pal[k] = (srgb(float(r)), srgb(float(g)), srgb(float(b)))
		elif l and not l.startswith("#"):
			lignes.append(l.split())
	racine = bpy.data.objects.new(nom, None)
	coll.objects.link(racine)
	me = cube_mesh()
	for i, t in enumerate(lignes):
		x, y, z, rx, ry, rz, sx, sy, sz = map(float, t[:9])
		R = Matrix.Rotation(rx, 3, "X") @ Matrix.Rotation(ry, 3, "Y") @ Matrix.Rotation(rz, 3, "Z")
		o = bpy.data.objects.new(f"{nom}_{i}", me)
		coll.objects.link(o)
		o.matrix_world = Matrix.Translation(C @ Vector((x, y, z))) @ (C @ R @ CI).to_4x4()
		o.scale = (max(sx, 0.03), max(sz, 0.03), max(sy, 0.03))
		o.material_slots[0].link = "OBJECT"
		o.material_slots[0].material = materiau(f"{nom}_{t[9]}", pal[t[9]], emis=emis * (1.6 if t[9] in "dgi" else 1.0))
		b = o.modifiers.new("B", "BEVEL")
		b.width, b.segments = min(biseau, 0.3 * min(sx, sy, sz) + 0.005), 2
		o.parent = racine
	return racine


def boite(coll, nom, taille, loc, m, parent, biseau=0.12):
	o = bpy.data.objects.new(nom, cube_mesh())
	coll.objects.link(o)
	o.material_slots[0].link = "OBJECT"
	o.material_slots[0].material = m
	o.scale, o.location, o.parent = taille, loc, parent
	b = o.modifiers.new("B", "BEVEL")
	b.width, b.segments = biseau, 3
	return o


def pivot(coll, nom, loc, parent, rot=(0, 0, 0)):
	e = bpy.data.objects.new(nom, None)
	coll.objects.link(e)
	e.location, e.parent = loc, parent
	e.rotation_euler = [math.radians(a) for a in rot]
	return e


def sauteur(coll, poses):
	"""Personnage en cubes (pas un avatar réel), baskets à éclair ; poses : rotations en degrés par membre."""
	peau = materiau("Peau", (0.95, 0.68, 0.45), rough=0.4, coat=0.2)
	haut = materiau("Haut", (0.02, 0.25, 0.9), rough=0.35)
	bas = materiau("Bas", (0.05, 0.05, 0.12), rough=0.4)
	chauss = materiau("Chaussure", (1, 1, 1), rough=0.2)
	eclairm = materiau("EclairChaussure", (1.0, 0.75, 0.0), emis=1.5)
	noir = materiau("Noir", (0.01, 0.01, 0.02), rough=0.3, coat=0.8)
	chev = materiau("Cheveux", (0.12, 0.05, 0.02), rough=0.5)
	r = bpy.data.objects.new("Sauteur", None)
	coll.objects.link(r)
	tronc = pivot(coll, "Tronc", (0, 0, 0), r, poses.get("Tronc", (0, 0, 0)))
	boite(coll, "Torse", (2, 1, 2), (0, 0, 0), haut, tronc)
	tete = pivot(coll, "Cou", (0, 0, 1.0), tronc)
	boite(coll, "Tete", (1.25, 1.2, 1.2), (0, 0, 0.62), peau, tete, 0.22)
	boite(coll, "Cheveux", (1.32, 1.27, 0.35), (0, 0.04, 1.2), chev, tete)
	for s in (-1, 1):
		boite(coll, f"Oeil{s}", (0.16, 0.05, 0.26), (0.24 * s, -0.61, 0.72), noir, tete, 0.04)
	boite(coll, "Bouche", (0.55, 0.05, 0.3), (0, -0.61, 0.33), noir, tete, 0.03)
	for nom, s in (("BrasG", -1), ("BrasD", 1)):
		p = pivot(coll, nom, (1.0 * s, 0, 0.95), tronc, poses.get(nom, (0, 0, 0)))
		boite(coll, nom + "_b", (1, 1, 2), (0.5 * s, 0, -0.95), haut, p)
		boite(coll, nom + "_main", (0.98, 0.98, 0.55), (0.5 * s, 0, -1.72), peau, p)
	for nom, s in (("JambeG", -1), ("JambeD", 1)):
		p = pivot(coll, nom, (0.5 * s, 0, -1.0), tronc, poses.get(nom, (0, 0, 0)))
		boite(coll, nom + "_b", (1, 1, 2), (0, 0, -1.0), bas, p)
		boite(coll, nom + "_chaussure", (1.08, 1.35, 0.55), (0, -0.15, -1.85), chauss, p, 0.15)
		for c in (-1, 1):
			boite(coll, f"{nom}_eclair{c}", (0.06, 0.8, 0.18), (0.55 * c, -0.15, -1.85), eclairm, p, 0.03)
	return r


def etoile(coll, nom, loc, t, m):
	p, pts = 0.55, []
	for i in range(64):
		a = i * 2 * math.pi / 64
		r = 1 / (abs(math.cos(a)) ** p + abs(math.sin(a)) ** p) ** (1 / p)
		pts.append((t * r * math.cos(a), t * r * math.sin(a)))
	me = bpy.data.meshes.new(nom)
	bm = bmesh.new()
	f = bm.faces.new([bm.verts.new((x, 0, z)) for x, z in pts])
	for v in bmesh.ops.extrude_face_region(bm, geom=[f])["geom"]:
		if isinstance(v, bmesh.types.BMVert):
			v.co.y -= t * 0.3
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	bm.to_mesh(me)
	bm.free()
	o = bpy.data.objects.new(nom, me)
	coll.objects.link(o)
	o.data.materials.append(m)
	o.location = loc
	md = o.modifiers.new("B", "BEVEL")
	md.width, md.segments = t * 0.1, 3
	return o


def ciel():
	"""Coucher de soleil comme dans le jeu (dégradé à l'écran, halo derrière le sujet) ; lumière ambiante douce."""
	w = sc.world or bpy.data.worlds.new("World")
	sc.world = w
	w.use_nodes = True
	nt = w.node_tree
	nt.nodes.clear()
	tc = nt.nodes.new("ShaderNodeTexCoord")
	sep = nt.nodes.new("ShaderNodeSeparateXYZ")
	nt.links.new(tc.outputs["Window"], sep.inputs[0])
	ramp = nt.nodes.new("ShaderNodeValToRGB")
	nt.links.new(sep.outputs["Y"], ramp.inputs[0])
	cr = ramp.color_ramp
	cr.elements[0].color, cr.elements[1].color = (1.0, 0.42, 0.05, 1), (0.02, 0.25, 0.85, 1)
	cr.elements.new(0.35).color = (1.0, 0.75, 0.25, 1)
	cr.elements.new(0.7).color = (0.25, 0.55, 1.0, 1)
	dist = nt.nodes.new("ShaderNodeVectorMath")
	dist.operation = "DISTANCE"
	nt.links.new(tc.outputs["Window"], dist.inputs[0])
	dist.inputs[1].default_value = (0.55, 0.45, 0)
	halo = nt.nodes.new("ShaderNodeValToRGB")
	nt.links.new(dist.outputs["Value"], halo.inputs[0])
	halo.color_ramp.elements[0].color = (1, 0.95, 0.7, 1)
	halo.color_ramp.elements[1].color, halo.color_ramp.elements[1].position = (0, 0, 0, 1), 0.32
	mix = nt.nodes.new("ShaderNodeMix")
	mix.data_type, mix.blend_type = "RGBA", "ADD"
	mix.inputs["Factor"].default_value = 0.6
	nt.links.new(ramp.outputs["Color"], mix.inputs[6])
	nt.links.new(halo.outputs["Color"], mix.inputs[7])
	fond = nt.nodes.new("ShaderNodeBackground")
	nt.links.new(mix.outputs[2], fond.inputs[0])
	amb = nt.nodes.new("ShaderNodeBackground")
	amb.inputs[0].default_value, amb.inputs[1].default_value = (0.6, 0.75, 1, 1), 0.35
	lp = nt.nodes.new("ShaderNodeLightPath")
	ms = nt.nodes.new("ShaderNodeMixShader")
	nt.links.new(lp.outputs["Is Camera Ray"], ms.inputs[0])
	nt.links.new(amb.outputs[0], ms.inputs[1])
	nt.links.new(fond.outputs[0], ms.inputs[2])
	out = nt.nodes.new("ShaderNodeOutputWorld")
	nt.links.new(ms.outputs[0], out.inputs[0])


def lumiere(coll, nom, loc, e, t, c=(1, 1, 1)):
	l = bpy.data.lights.new(nom, "AREA")
	l.energy, l.size, l.color = e, t, c
	o = bpy.data.objects.new(nom, l)
	coll.objects.link(o)
	o.location = loc
	o.rotation_euler = (Vector((0, 0, 10)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()


# ---------------------------------------------------------------- Scène de l'icône
for o in list(sc.objects):
	bpy.data.objects.remove(o, do_unlink=True)
coll = bpy.data.collections.get("Vitrine") or bpy.data.collections.new("Vitrine")
if coll.name not in sc.collection.children:
	sc.collection.children.link(coll)

ph = charger("Phenix", coll, emis=0.15)
ph.scale, ph.location, ph.rotation_euler = (1.45,) * 3, (3, 0, -7.5), (math.radians(-8), 0, math.radians(195))

s = sauteur(coll, {"Tronc": (-10, 0, 0), "BrasD": (10, -145, 0), "BrasG": (10, 145, 0), "JambeD": (-40, -15, 0), "JambeG": (60, 10, 0)})
s.scale, s.location, s.rotation_euler = (2.3,) * 3, (-6.5, -10, 21.5), (0, math.radians(-8), math.radians(18))

cu = bpy.data.curves.new("Trainee", "CURVE")
cu.dimensions, cu.bevel_depth, cu.bevel_resolution = "3D", 0.5, 4
sp = cu.splines.new("BEZIER")
sp.bezier_points.add(2)
for bp, co, r in zip(sp.bezier_points, ((-17, -6, 4), (-13.5, -8, 13.5), (-8.5, -10, 19)), (0.05, 0.6, 1.3)):
	bp.co, bp.radius = co, r
	bp.handle_left_type = bp.handle_right_type = "AUTO"
tr = bpy.data.objects.new("Trainee", cu)
coll.objects.link(tr)
mt = materiau("TraineeM", (1, 1, 1), emis=1.5)
mt.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value = 0.75
cu.materials.append(mt)

OR, BLANC = materiau("EtincelleOr", (1.0, 0.75, 0.1), emis=2.0), materiau("EtincelleBlanc", (1, 1, 1), emis=3.0)
for i, (x, z, t, m) in enumerate(((-9.5, 9, 1.3, OR), (9, 26, 1.0, OR), (10, 6, 0.8, BLANC), (-10.5, 27, 0.8, BLANC), (3, 29.5, 0.6, OR), (-11, 18, 0.55, OR), (7, 1, 0.55, BLANC))):
	etoile(coll, f"Etincelle{i}", (x, -20, z), t, m)

lumiere(coll, "Cle", (-20, -30, 35), 45000, 15)
lumiere(coll, "Remplissage", (30, -20, 5), 12000, 20, (0.8, 0.9, 1))
lumiere(coll, "Contre", (0, 30, 30), 40000, 15, (1, 0.8, 0.6))
ciel()

cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
coll.objects.link(cam)
sc.camera = cam
cam.location, cam.data.lens = (0, -72, 13), 62
cam.rotation_euler = (Vector((-1.5, 0, 15)) - cam.location).to_track_quat("-Z", "Y").to_euler()

sc.render.engine = "BLENDER_EEVEE"
sc.render.resolution_x = sc.render.resolution_y = 1024
sc.render.film_transparent = False
sc.view_settings.view_transform = "Standard"
sc.render.filepath = SORTIE
bpy.ops.render.render(write_still=True)
