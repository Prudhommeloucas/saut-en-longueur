# T-503 : podium à médailles, panneau de classement, drapeau du record, construits par script dans Blender (sans fenêtre),
# d'après les planches Gemini de Loucas. Mêmes fonctions que t216_modeles.py (copiées pour que le script tienne seul).
# 1 unité = 1 stud, Z vers le haut, avant vers -Y, un mesh par couleur nommé identifiant_Couleur.
# Couleurs à changer dans Studio : « Corps » et « Corniche » (immeubles), « Caisse » (voiture), « Toile_Rouge »
# (bannière bleue au sud). Pièces mobiles séparées : Rotor_ (éolienne), Toile_ (bannière), Panneau_ (enseigne),
# Etoile_ (monument).
import bpy, bmesh, math, os, sys
from mathutils import Vector, Matrix

RACINE = r"C:\Users\prudh\Desktop\projet roblox\saut en longueur\assets\modeles"
SOURCE = os.path.join(RACINE, "source")
EXPORT = os.path.join(RACINE, "export")
APERCU = os.path.join(RACINE, "planches")
JOURNAL = sys.argv[sys.argv.index("--") + 1]
lignes = []

def hexa(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [x ** 2.2 for x in c] + [1]

COULEURS = {
    "Or": "#F2C230", "OrClair": "#FFE58A", "Lumiere": "#FFE58A", "Blanc": "#FFFFFF", "Bleu": "#1E90FF",
    "Nuit": "#16213E", "Gris": "#9AA3AE", "Vitre": "#2E4A7A", "Corps": "#F4A259", "Corniche": "#C9773A",
    "Caisse": "#E63946", "Verre": "#CDEBFF", "Noir": "#1F2229", "Feu": "#B3122E", "Turquoise": "#4ECDC4",
    "Rouge": "#E63946", "Chaine": "#7A8290",
}

def vider():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def matiere(nom):
    m = bpy.data.materials.get(nom)
    if not m:
        m = bpy.data.materials.new(nom)
        m.diffuse_color = hexa(COULEURS[nom])
    return m

def objet_bm(nom, bm):
    me = bpy.data.meshes.new(nom)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(nom, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob

def boite(sx, sy, sz, centre=(0, 0, 0), biseau=0.0, segments=2):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    if biseau > 0:
        bmesh.ops.bevel(bm, geom=bm.edges[:] + bm.verts[:], offset=biseau, segments=segments, affect="EDGES", profile=0.5)
    bmesh.ops.translate(bm, vec=Vector(centre), verts=bm.verts)
    return bm

def cylindre(r1, r2, h, centre=(0, 0, 0), seg=16, rot=None):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r1, radius2=r2, depth=h)
    if rot:
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=rot)
    bmesh.ops.translate(bm, vec=Vector(centre), verts=bm.verts)
    return bm

def ico(r, centre, sub=2, echelle=(1, 1, 1), rot=None):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    bmesh.ops.scale(bm, vec=echelle, verts=bm.verts)
    if rot:
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=rot)
    bmesh.ops.translate(bm, vec=Vector(centre), verts=bm.verts)
    return bm

def tore(R, r, seg=24, segmin=8, centre=(0, 0, 0), horizontal=False):
    # tore dans le plan XZ (face vers -Y), ou horizontal (plan XY)
    bm = bmesh.new()
    anneaux = []
    for i in range(seg):
        a = 2 * math.pi * i / seg
        ligne = []
        for j in range(segmin):
            b = 2 * math.pi * j / segmin
            rr = R + r * math.cos(b)
            if horizontal:
                p = (rr * math.cos(a), rr * math.sin(a), r * math.sin(b))
            else:
                p = (rr * math.cos(a), r * math.sin(b), rr * math.sin(a))
            ligne.append(bm.verts.new((p[0] + centre[0], p[1] + centre[1], p[2] + centre[2])))
        anneaux.append(ligne)
    for i in range(seg):
        for j in range(segmin):
            a, b = anneaux[i], anneaux[(i + 1) % seg]
            bm.faces.new((a[j], b[j], b[(j + 1) % segmin], a[(j + 1) % segmin]))
    return bm

def prisme(points, ep, y=0.0):
    # polygone (x, z) extrudé en Y sur l'épaisseur ep, centré en y
    bm = bmesh.new()
    av = [bm.verts.new((x, y - ep / 2, z)) for x, z in points]
    ar = [bm.verts.new((x, y + ep / 2, z)) for x, z in points]
    bm.faces.new(av)
    bm.faces.new(list(reversed(ar)))
    n = len(points)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((av[i], av[j], ar[j], ar[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def etoile(r, ep, cx, cz, y, ratio=0.45):
    pts = []
    for i in range(10):
        a = math.pi / 2 + math.pi * i / 5
        rr = r if i % 2 == 0 else r * ratio
        pts.append((cx + rr * math.cos(a), cz + rr * math.sin(a)))
    return prisme(pts, ep, y)

def poteau(p0, p1, r, seg=8, r1=None):
    p0, p1 = Vector(p0), Vector(p1)
    d = p1 - p0
    bm = cylindre(r, r if r1 is None else r1, d.length, seg=seg)
    rot = d.to_track_quat("Z", "Y").to_matrix()
    bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=rot)
    bmesh.ops.translate(bm, vec=(p0 + p1) / 2, verts=bm.verts)
    return bm

def transformer(bm, rot=None, dep=(0, 0, 0)):
    if rot:
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=rot)
    bmesh.ops.translate(bm, vec=Vector(dep), verts=bm.verts)
    return bm

def fusion(nom, couleur, morceaux):
    bm = bmesh.new()
    for m in morceaux:
        me = bpy.data.meshes.new("tmp")
        m.to_mesh(me)
        m.free()
        bm.from_mesh(me)
        bpy.data.meshes.remove(me)
    ob = objet_bm(nom, bm)
    ob.data.materials.append(matiere(couleur))
    return ob

def finir(ident, lisse=False):
    tris = 0
    for ob in bpy.context.scene.objects:
        if ob.type != "MESH":
            continue
        bm = bmesh.new()
        bm.from_mesh(ob.data)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=0.0005)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        bm.normal_update()
        bm.to_mesh(ob.data)
        tris += len(bm.faces)
        bm.free()
        if lisse or ob.get("lisse", False):
            ob.data.shade_smooth()
        else:
            ob.data.shade_flat()
    mins = Vector((1e9,) * 3); maxs = Vector((-1e9,) * 3)
    for ob in bpy.context.scene.objects:
        if ob.type == "MESH":
            for v in ob.data.vertices:
                w = ob.matrix_world @ v.co
                mins = Vector(map(min, mins, w)); maxs = Vector(map(max, maxs, w))
    taille = maxs - mins
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SOURCE, ident + ".blend"))
    bpy.ops.export_scene.fbx(filepath=os.path.join(EXPORT, ident + ".fbx"), use_selection=False,
                             apply_scale_options="FBX_SCALE_UNITS", object_types={"MESH"}, mesh_smooth_type="FACE")
    apercu(ident, mins, maxs)
    lignes.append(f"{ident}: {tris} triangles, taille {taille.x:.2f} x {taille.y:.2f} x {taille.z:.2f}, min z {mins.z:.2f}, objets {[o.name for o in bpy.context.scene.objects if o.type == 'MESH']}")

def apercu(ident, mins, maxs):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "MATERIAL"
    sc.display.shading.show_cavity = True
    sc.render.film_transparent = False
    sc.world = bpy.data.worlds.new("Monde") if not sc.world else sc.world
    sc.world.color = (1, 1, 1)
    sc.render.resolution_x, sc.render.resolution_y = 900, 600
    sc.render.image_settings.file_format = "PNG"
    centre = (mins + maxs) / 2
    rayon = (maxs - mins).length
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.type = "ORTHO"
    t = maxs - mins
    cam_data.ortho_scale = max(t.x, t.y, t.z * 1.5) * 1.35
    cam = bpy.data.objects.new("Cam", cam_data)
    sc.collection.objects.link(cam)
    sc.camera = cam
    for nom, d in (("face", Vector((0, -1, 0))), ("34", Vector((0.8, -1, 0.55)))):
        pos = centre + d.normalized() * rayon * 3
        cam.location = pos
        cam.rotation_euler = (centre - pos).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(APERCU, f"{ident}_apercu{'' if nom == '34' else '_' + nom}.png")
        bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam)

ROT_Z90 = Matrix.Rotation(math.pi / 2, 3, "Z")
AXE_X = Matrix.Rotation(math.pi / 2, 3, "Y")  # cylindre couché selon X
COULEURS.update({"Argent": "#C9CFD8", "Bronze": "#D99058", "Sable": "#EED48A"})
AXE_Y = Matrix.Rotation(math.pi / 2, 3, "X")  # cylindre couché selon Y (face vers -Y)

# ---------------------------------------------------------------- Podium (podium_marches)
# Marches centrées en (0, 0), avant vers -Y : argent à -X (gauche vu de face), or au milieu, bronze à +X.
# Arche : piliers à X ±12, médailles pendues sous la poutre. Canons aux coins avant (bouches à poser dans Studio).
vider()
ID = "podium_marches"
orr, argent, bronze, blanc, bleu = [], [], [], [], []
L = 6.67
for x, h, liste, r in ((-L, 3.5, argent, 1.35), (0, 4.5, orr, 1.75), (L, 2.8, bronze, 1.0)):
    liste.append(boite(L - 0.1, 7, h - 0.4, centre=(x, 0, (h - 0.4) / 2), biseau=0.35, segments=2))
    blanc.append(boite(L - 0.05, 7.05, 0.5, centre=(x, 0, h - 0.25), biseau=0.2, segments=2))
    blanc.append(cylindre(r, r, 0.4, centre=(x, -3.6, (h - 0.4) / 2), seg=20, rot=AXE_Y))
for s in (-1, 1):
    x = s * 12
    orr.append(cylindre(2.1, 2.1, 0.8, centre=(x, 1, 0.4), seg=20))
    bleu.append(cylindre(1.45, 1.35, 13.4, centre=(x, 1, 0.8 + 6.7), seg=16))
    orr.append(ico(1.9, (x, 1, 14.6), sub=2, echelle=(1, 1, 0.9)))
# poutre en arc d'un pilier à l'autre
pts = [Vector((-12 + 24 * i / 12, 1, 14.9 + 2.4 * math.sin(math.pi * i / 12))) for i in range(13)]
for i in range(12):
    orr.append(poteau(pts[i], pts[i + 1], 1.05, seg=10))
    orr.append(ico(1.05, pts[i + 1], sub=1))
orr.append(etoile(2.3, 1.3, 0, 18.9, 1, ratio=0.5))
# rubans et médailles (étoile en relief sur les deux faces)
argentm, orm, bronzem = [], [], []
for x, r, z, liste in ((-6.5, 1.9, 11.6, argentm), (0, 2.5, 11.9, orm), (6.5, 1.9, 11.6, bronzem)):
    bleu.append(boite(0.9, 0.3, 16.6 - (z + r) + 0.3, centre=(x, 1, (16.6 + z + r) / 2), biseau=0.1, segments=1))
    liste.append(cylindre(r, r, 0.6, centre=(x, 1, z), seg=24, rot=AXE_Y))
    liste.append(etoile(r * 0.55, 0.85, x, z, 1, ratio=0.5))
# canons à confettis aux coins avant
for s in (-1, 1):
    pied = Vector((s * 13.6, -3, 0))
    orr.append(cylindre(1.5, 1.5, 0.5, centre=pied + Vector((0, 0, 0.25)), seg=16))
    d = Vector((s * 0.55, -0.35, 0.76)).normalized()
    bas = pied + Vector((0, 0, 0.7))
    haut = bas + d * 2.6
    bleu.append(poteau(bas, haut, 0.85, seg=14))
    orr.append(ico(0.8, bas, sub=1))
    anneau = tore(0.85, 0.22, seg=16, segmin=6, horizontal=True)
    transformer(anneau, d.to_track_quat("Z", "Y").to_matrix(), haut)
    orr.append(anneau)
fusion(ID + "_Or", "Or", orr)
fusion(ID + "_Argent", "Argent", argent + argentm)
fusion(ID + "_Bronze", "Bronze", bronze + bronzem)
fusion(ID + "_Blanc", "Blanc", blanc)
fusion(ID + "_Bleu", "Bleu", bleu)
fusion(ID + "_MedailleOr", "Or", orm)
finir(ID)

# ---------------------------------------------------------------- Panneau de classement (classement_panneau)
# Écran vers -Y : écran nuit 6,6 × 6,4 centré à Z 7,6 (la liste est écrite dans Studio sur une Part devant).
vider()
ID = "classement_panneau"
orr = [boite(7.6, 1.0, 8.4, centre=(0, 0, 7.4), biseau=0.45, segments=2)]
fronton = [(-3.8, 11.4), (3.8, 11.4), (3.8, 11.9)]
for i in range(9):
    a = math.pi * i / 8
    fronton.append((3.8 - 7.6 * i / 8, 11.9 + 0.5 * math.sin(a) + (0.6 if 3 <= i <= 5 else 0)))
orr.append(prisme(fronton, 0.9))
for s in (-1, 1):
    orr.append(cylindre(0.45, 0.45, 2.8, centre=(s * 2.6, 0, 1.8), seg=12))
    orr.append(cylindre(1.1, 1.0, 0.6, centre=(s * 2.6, 0, 0.3), seg=16))
fusion(ID + "_Or", "Or", orr)
fusion(ID + "_Nuit", "Nuit", [boite(6.6, 0.3, 6.4, centre=(0, -0.45, 7.8), biseau=0.15, segments=1)])
fusion(ID + "_Bleu", "Bleu", [boite(6.6, 0.32, 0.35, centre=(0, -0.45, 4.3), biseau=0.1, segments=1)])
fusion(ID + "_Blanc", "Blanc", [cylindre(1.15, 1.15, 0.4, centre=(0, -0.55, 12.0), seg=20, rot=AXE_Y)])
fusion(ID + "_Lumiere", "Lumiere", [ico(0.6, (s * 3.3, 0, 12.3), sub=2) for s in (-1, 1)])
finir(ID)

# ---------------------------------------------------------------- Drapeau du record (drapeau_record)
# Mât au pied (0, 0, 0) dans une butte de sable ; drapeau (« Drapeau_* ») vers +X, face vers -Y.
vider()
ID = "drapeau_record"
butte = ico(2.3, (0, 0, 0), sub=2, echelle=(1, 1, 0.45))
bmesh.ops.bisect_plane(butte, geom=butte.verts[:] + butte.edges[:] + butte.faces[:], plane_co=(0, 0, 0), plane_no=(0, 0, 1), clear_inner=True)
fusion(ID + "_Sable", "Sable", [butte])
fusion(ID + "_Blanc", "Blanc", [cylindre(0.3, 0.3, 12, centre=(0, 0, 6), seg=12)])
orr = [ico(0.75, (0, 0, 12.4), sub=2), boite(1.7, 1.0, 1.0, centre=(0, 0, 6.8), biseau=0.25, segments=2)]
for (x, y, z, r) in ((-1.9, -1.0, 1.4, 0.45), (1.8, -1.2, 1.0, 0.35), (1.4, 1.6, 1.6, 0.4), (-1.5, 1.4, 0.9, 0.3)):
    orr.append(etoile(r, 0.15, x, z, y, ratio=0.3))
fusion(ID + "_Or", "Or", orr)
fusion(ID + "_Nuit", "Nuit", [boite(1.35, 1.1, 0.65, centre=(0, 0, 6.8), biseau=0.1, segments=1)])
def bord_ondule(x0, x1, z0, z1, n=10, amp=0.3):
    haut = [(x0 + (x1 - x0) * i / n, z1 + amp * math.sin(2 * math.pi * i / n)) for i in range(n + 1)]
    bas = [(x0 + (x1 - x0) * i / n, z0 + amp * math.sin(2 * math.pi * i / n)) for i in range(n, -1, -1)]
    return haut + bas
fusion(ID + "_Drapeau_Bleu", "Bleu", [prisme(bord_ondule(0.25, 5.0, 8.4, 11.7), 0.25)])
fusion(ID + "_Drapeau_Or", "Or", [prisme(bord_ondule(0.45, 4.8, 8.65, 11.45), 0.4)])
fusion(ID + "_Drapeau_Blanc", "Blanc", [etoile(0.85, 0.5, 2.6, 10.1, 0, ratio=0.48)])
finir(ID)

if JOURNAL:
    open(JOURNAL, "w", encoding="utf-8").write("\n".join(lignes) + "\nFIN\n")
