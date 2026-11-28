# T-216 : ville (trois immeubles, voiture, enseigne) et collines des champions (éolienne, bannière, six statues,
# monument des 500 m), construits par script dans Blender (sans fenêtre), d'après les planches Gemini de Loucas.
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

# ---------------------------------------------------------------- Immeubles (ville_immeuble_*)
# Façade côté bac vers -Y. Largeur X, profondeur 50 (Y), balcon devant à Z 12 (le public s'y pose dans Studio).
def fenetre(largeur, haut, ep):
    # contour d'une fenêtre à haut arrondi, dans le plan XZ, bas en z = 0
    pts = [(-largeur / 2, 0), (largeur / 2, 0)]
    for i in range(7):
        a = math.pi * i / 6
        pts.append((largeur / 2 * math.cos(a), haut - largeur / 2 + largeur / 2 * math.sin(a)))
    return prisme(pts, ep)

def fenetre_posee(blanc, vitre, x, z, face, demi, w=7.0, h=8.0):
    # face : "avant" (-Y), "gauche" (+X), "droite" (-X) ; demi : demi-largeur ou demi-profondeur du corps
    pieces = [(blanc, fenetre(w + 1.0, h + 0.8, 0.5), 0.25, -0.4), (vitre, fenetre(w, h, 0.5), 0.35, 0),
              (blanc, boite(0.35, 0.5, h - 1.5, centre=(0, 0, (h - 1.5) / 2 + 0.2)), 0.45, 0),
              (blanc, boite(w + 1.6, 0.9, 0.5, centre=(0, 0, 0)), 0.45, -0.6)]
    for liste, bm, avance, dz in pieces:
        bmesh.ops.translate(bm, vec=(0, -avance, z + dz), verts=bm.verts)
        if face == "avant":
            transformer(bm, None, (x, -demi, 0))
        elif face == "gauche":
            transformer(bm, ROT_Z90, (demi, x, 0))
        else:
            transformer(bm, ROT_Z90.inverted(), (-demi, x, 0))
        liste.append(bm)

def immeuble(ident, L, H, colonnes, etages, tour=False):
    vider()
    P = 50
    corps, corniche, blanc, vitre, gris = [], [], [], [], []
    corps.append(boite(L, P, H, centre=(0, 0, H / 2), biseau=1.2, segments=2))
    corniche.append(boite(L + 2.4, P + 2.4, 2.4, centre=(0, 0, H + 0.6), biseau=0.8, segments=2))
    corniche.append(boite(L + 1.2, P + 1.2, 1.0, centre=(0, 0, H - 1.4), biseau=0.3, segments=1))
    blanc.append(boite(L + 0.8, P + 0.8, 0.8, centre=(0, 0, 10.6), biseau=0.3, segments=1))  # bandeau du rez-de-chaussée
    # fenêtres de façade et des côtés (étages 2 et plus ; rang 1 au-dessus du balcon)
    zs = [13.6 + 10.5 * k for k in range(etages)]
    pas = L / (colonnes + (1 if tour else 0))
    xs = [-L / 2 + pas * (k + 0.5) for k in range(colonnes)]
    for z in zs:
        for x in xs:
            fenetre_posee(blanc, vitre, x, z, "avant", P / 2)
        for y in (-14, 0, 14):
            if not (tour and y < 0):  # la tour avance sur ce côté
                fenetre_posee(blanc, vitre, y, z, "gauche", L / 2)
            fenetre_posee(blanc, vitre, y, z, "droite", L / 2)
    # balcon devant, au premier étage
    largB = L - 6 - (16 if tour else 0)
    xb = -8 if tour else 0
    blanc.append(boite(largB, 3.2, 0.6, centre=(xb, -P / 2 - 1.6, 11.7), biseau=0.2, segments=1))
    blanc.append(boite(largB, 0.4, 0.4, centre=(xb, -P / 2 - 3.0, 14.4), biseau=0.1, segments=1))
    n = int(largB / 2.0)
    for k in range(n + 1):
        x = xb - largB / 2 + 0.2 + k * (largB - 0.4) / n
        blanc.append(boite(0.3, 0.3, 2.4, centre=(x, -P / 2 - 3.0, 13.2)))
    # rez-de-chaussée : vitrine, porte, store rayé (bandes blanches et couleur du corps)
    vitre.append(boite(L * 0.45, 0.5, 5.2, centre=(-L * 0.12, -P / 2 - 0.1, 4.2), biseau=0.3, segments=1))
    blanc.append(boite(L * 0.45 + 1.2, 0.4, 6.4, centre=(-L * 0.12, -P / 2 + 0.05, 4.2), biseau=0.3, segments=1))
    vitre.append(boite(3.2, 0.5, 6.4, centre=(L * 0.28, -P / 2 - 0.1, 3.4), biseau=0.2, segments=1))
    blanc.append(boite(4.2, 0.4, 7.2, centre=(L * 0.28, -P / 2 + 0.05, 3.6), biseau=0.2, segments=1))
    nb = 8
    largS = L * 0.62
    for k in range(nb):
        x0 = -L * 0.12 - largS / 2 + k * largS / nb
        bande = prisme([(x0, -3.0), (x0 + largS / nb, -3.0), (x0 + largS / nb, 0), (x0, 0)], 0.4)
        # store accroché au mur en haut, qui descend vers l'avant (-Y) à 35° de l'horizontale
        bmesh.ops.rotate(bande, verts=bande.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(-55), 3, "X"))
        transformer(bande, None, (0, -P / 2, 9.8))
        (blanc if k % 2 == 0 else corps).append(bande)
    # toit : réservoir d'eau sur pieds, cheminées
    xr = -L / 2 + 8
    for dx in (-1.6, 1.6):
        for dy in (-1.6, 1.6):
            gris.append(poteau((xr + dx, 8 + dy, H + 1.8), (xr + dx, 8 + dy, H + 5), 0.25, seg=6))
    gris.append(cylindre(2.6, 2.6, 4.2, centre=(xr, 8, H + 7.1), seg=16))
    gris.append(cylindre(2.9, 0.4, 2.0, centre=(xr, 8, H + 10.2), seg=16))
    for k, dx in enumerate((6, 9)):
        gris.append(cylindre(0.8, 0.8, 3 + k, centre=(L / 2 - dx, 12, H + 3.3 + k / 2), seg=10))
    if tour:
        tx, ty, R = L / 2 - 8, -P / 2 + 7, 8.5
        corps.append(cylindre(R, R, H + 6, centre=(tx, ty, (H + 6) / 2), seg=24))
        corniche.append(cylindre(R + 1, R + 1, 2.2, centre=(tx, ty, H + 7), seg=24))
        corniche.append(cylindre(R + 0.4, R + 0.4, 1, centre=(tx, ty, H + 4.6), seg=24))
        blanc.append(cylindre(R + 0.4, R + 0.4, 0.8, centre=(tx, ty, 10.6), seg=24))
        for z in zs:
            for a in (-40, 0, 40, 80):
                # fenêtre faite face à -Y à l'origine, tournée puis posée sur le bord du cylindre
                ar = math.radians(a)
                pieces_b, pieces_v = [], []
                fenetre_posee(pieces_b, pieces_v, 0, z, "avant", 0, w=3.4, h=5.4)
                for bm in pieces_b + pieces_v:
                    transformer(bm, Matrix.Rotation(ar, 3, "Z"), (tx + R * math.sin(ar), ty - R * math.cos(ar), 0))
                blanc.extend(pieces_b); vitre.extend(pieces_v)
    fusion(ident + "_Corps", "Corps", corps)
    fusion(ident + "_Corniche", "Corniche", corniche)
    fusion(ident + "_Blanc", "Blanc", blanc)
    fusion(ident + "_Vitre", "Vitre", vitre)
    fusion(ident + "_Gris", "Gris", gris)
    finir(ident)

immeuble("ville_immeuble_etroit", 40, 48, 2, 3)
immeuble("ville_immeuble_moyen", 50, 55, 3, 4)
immeuble("ville_immeuble_large", 62, 45, 3, 3, tour=True)

# ---------------------------------------------------------------- Voiture (ville_voiture)
# Avant vers -Y, 10 de long. « Caisse » se recolore dans Studio.
vider()
ID = "ville_voiture"
caisse = [boite(4.8, 9.6, 2.4, centre=(0, 0, 2.3), biseau=1.0, segments=3),
          ico(1, (0, 0.7, 4.3), echelle=(2.15, 2.75, 1.0))]
verre = [ico(1, (0, 0.6, 3.75), echelle=(2.25, 2.85, 1.25))]
noir, blanc, feu = [], [], []
for sx in (-1, 1):
    for sy in (-1, 1):
        noir.append(cylindre(1.35, 1.35, 1.1, centre=(sx * 2.3, sy * 3.1, 1.35), seg=16, rot=AXE_X))
        blanc.append(cylindre(0.65, 0.65, 0.3, centre=(sx * 2.88, sy * 3.1, 1.35), seg=12, rot=AXE_X))
    blanc.append(ico(0.5, (sx * 1.5, -4.75, 2.6), echelle=(1, 0.6, 1)))
    feu.append(ico(0.35, (sx * 1.6, 4.8, 2.7), echelle=(1, 0.5, 1)))
noir.append(boite(4.4, 0.6, 0.6, centre=(0, -4.95, 1.5), biseau=0.25, segments=2))
noir.append(boite(4.4, 0.6, 0.6, centre=(0, 4.95, 1.5), biseau=0.25, segments=2))
fusion(ID + "_Caisse", "Caisse", caisse)
fusion(ID + "_Verre", "Verre", verre)
fusion(ID + "_Noir", "Noir", noir)
fusion(ID + "_Blanc", "Blanc", blanc)
fusion(ID + "_Feu", "Feu", feu)
finir(ID, lisse=True)

# ---------------------------------------------------------------- Enseigne (ville_enseigne)
# Potence le long de +X depuis le mur (x = 0) ; panneau (« Panneau_* ») suspendu sous la potence, face vers -Y.
vider()
ID = "ville_enseigne"
nuit = [boite(0.5, 1.0, 2.4, centre=(0, 0, 6.0), biseau=0.15, segments=1),
        poteau((0, 0, 6.4), (6.4, 0, 6.4), 0.2, seg=8), ico(0.35, (6.5, 0, 6.6), sub=1)]
chaine = [poteau((x, 0, 6.3), (x, 0, 5.0), 0.09, seg=5) for x in (1.8, 5.0)]
fusion(ID + "_Nuit", "Nuit", nuit)
fusion(ID + "_Chaine", "Chaine", chaine)
fusion(ID + "_Panneau_Blanc", "Blanc", [boite(5.0, 0.5, 3.6, centre=(3.4, 0, 3.2), biseau=0.4, segments=2)])
fusion(ID + "_Panneau_Turquoise", "Turquoise", [boite(4.4, 0.6, 3.0, centre=(3.4, 0, 3.2), biseau=0.3, segments=2)])
fusion(ID + "_Panneau_Or", "Or", [etoile(1.1, 0.75, 3.4, 3.15, 0, ratio=0.5)])
finir(ID)

# ---------------------------------------------------------------- Éolienne (collines_eolienne)
# Mât de 60, rotor (« Rotor_* ») face à -Y, centre du moyeu en (0, -4.3, 61).
vider()
ID = "collines_eolienne"
blanc = [cylindre(3.4, 1.9, 60, centre=(0, 0, 30), seg=16), ico(1, (0, 0.9, 61), echelle=(2.6, 4.8, 2.6))]
orr = [cylindre(2.45, 2.4, 2.6, centre=(0, 0, 46), seg=16)]
fusion(ID + "_Blanc", "Blanc", blanc)
fusion(ID + "_Or", "Or", orr)
HUB = Vector((0, -4.6, 61))
pales, pointes = [], []
for k in range(3):
    rot = Matrix.Rotation(k * 2 * math.pi / 3, 3, "Y")
    pales.append(transformer(ico(1, (0, 0, 9.0), echelle=(2.4, 0.6, 7.8)), rot, HUB))
    pointes.append(transformer(ico(1, (0, 0, 16.0), echelle=(2.3, 0.64, 2.0)), rot, HUB))
fusion(ID + "_Rotor_Blanc", "Blanc", pales)
fusion(ID + "_Rotor_Or", "Or", pointes + [ico(2.4, HUB, sub=2, echelle=(1, 1.1, 1))])
finir(ID, lisse=True)

# ---------------------------------------------------------------- Bannière (collines_banniere)
# Mât au pied (0, 0, 0) ; toile (« Toile_* ») accrochée à la barre, vers +X, face vers -Y.
vider()
ID = "collines_banniere"
fusion(ID + "_Blanc", "Blanc", [cylindre(0.3, 0.3, 18, centre=(0, 0, 9), seg=10),
                                poteau((-0.2, 0, 16.9), (4.3, 0, 16.9), 0.16, seg=8)])
fusion(ID + "_Or", "Or", [ico(0.8, (0, 0, 18.7), sub=2)])
fusion(ID + "_Toile_Rouge", "Rouge", [prisme([(0.4, 16.7), (4.0, 16.7), (4.0, 8.8), (2.2, 10.3), (0.4, 8.8)], 0.25)])
fusion(ID + "_Toile_Blanc", "Blanc", [etoile(0.95, 0.4, 2.2, 13.9, 0, ratio=0.48)])
finir(ID)

# ---------------------------------------------------------------- Statues des champions (collines_statue_*)
# Athlète doré sur son socle (12 × 6 × 12), face vers -Y. Une pose par modèle.
def statue(ident, pose, appui=None):
    vider()
    o = Vector((0, 0, 6.0))
    q = {k: Vector(v) + o for k, v in pose.items()}
    orr = []
    # tronc (bassin vers poitrine) et tête
    axe = q["C"] - q["P"]
    rot = axe.to_track_quat("Z", "Y").to_matrix()
    orr.append(ico(1, (q["P"] + q["C"]) / 2, echelle=(1.55, 1.05, axe.length / 2 + 0.9), rot=rot))
    orr.append(ico(1, q["C"] + axe.normalized() * 0.3, echelle=(1.95, 1.2, 1.25), rot=rot))
    cou = q["C"] + axe.normalized() * 1.3
    orr.append(poteau(cou, q["H"], 0.55, seg=8))
    orr.append(ico(1.75, q["H"], sub=2))
    orr.append(ico(1, q["H"] + axe.normalized() * 1.1 + Vector((0, 0.4, 0)), echelle=(1.5, 1.5, 0.9), rot=rot))
    bandeau = tore(1.72, 0.28, seg=20, segmin=6, horizontal=True)
    transformer(bandeau, rot, q["H"] + axe.normalized() * 0.55)
    orr.append(bandeau)
    cote = Vector((1, 0, 0))
    for s in (1, -1):
        cotes = "G" if s > 0 else "D"
        epaule = q["C"] + cote * 1.85 * s + axe.normalized() * 0.5
        hanche = q["P"] + cote * 0.85 * s
        orr += [ico(0.8, epaule, sub=1), poteau(epaule, q["E" + cotes], 0.72), ico(0.62, q["E" + cotes], sub=1),
                poteau(q["E" + cotes], q["W" + cotes], 0.6), ico(0.72, q["W" + cotes], sub=1)]
        orr += [poteau(hanche, q["K" + cotes], 0.88), ico(0.75, q["K" + cotes], sub=1),
                poteau(q["K" + cotes], q["F" + cotes], 0.72), ico(1, q["F" + cotes] + Vector((0, -0.35, -0.05)), echelle=(0.75, 1.3, 0.55))]
    if appui:
        # support du vol : traînée dorée du socle au ventre
        pts = [Vector(p) + o for p in appui]
        for i in range(len(pts) - 1):
            r0 = 1.1 - 0.5 * i / (len(pts) - 1)
            orr.append(poteau(pts[i], pts[i + 1], r0, seg=10, r1=r0 - 0.5 / (len(pts) - 1)))
            orr.append(ico(r0, pts[i], sub=1))
    fusion(ident + "_Or", "Or", orr)
    fusion(ident + "_Blanc", "Blanc", [boite(12, 12, 5.6, centre=(0, 0, 2.8), biseau=1.0, segments=3)])
    fusion(ident + "_Bande", "Or", [boite(12.3, 12.3, 0.7, centre=(0, 0, 5.2), biseau=0.3, segments=2)])
    for ob in bpy.context.scene.objects:
        if ob.name.endswith("_Or"):
            ob["lisse"] = True
    finir(ident)

POSES = {
    "victoire": {"P": (0, 0, 6.6), "C": (0, 0.2, 9.8), "H": (0, 0.3, 12.9),
                 "EG": (3.0, 0.2, 11.8), "WG": (3.4, 0, 13.9), "ED": (-3.0, 0.2, 11.8), "WD": (-3.4, 0, 13.9),
                 "KG": (0.9, -0.4, 3.6), "FG": (0.9, 0.4, 0.5), "KD": (-0.9, -2.0, 5.0), "FD": (-1.0, 0.9, 3.0)},
    "sprint": {"P": (0, 0, 6.4), "C": (0, -0.5, 9.6), "H": (0, -0.9, 12.7),
               "EG": (2.0, -1.8, 8.8), "WG": (1.9, -2.6, 10.5), "ED": (-2.0, 1.6, 8.4), "WD": (-1.8, 2.7, 8.2),
               "KG": (0.85, -2.6, 5.0), "FG": (0.85, -2.5, 1.8), "KD": (-0.85, 1.0, 3.4), "FD": (-0.85, 3.0, 0.6)},
    "appel": {"P": (0, 0, 6.8), "C": (0, -0.3, 10.0), "H": (0, -0.4, 13.1),
              "EG": (2.0, -1.6, 11.6), "WG": (1.8, -2.4, 13.5), "ED": (-2.0, 0.8, 10.0), "WD": (-1.9, 0.2, 12.0),
              "KG": (0.85, 0.9, 3.7), "FG": (0.85, 1.8, 0.5), "KD": (-0.85, -2.8, 7.0), "FD": (-0.85, -2.2, 4.0)},
    "salut": {"P": (0, 0, 6.4), "C": (0, 0, 9.6), "H": (0, 0, 12.7),
              "EG": (2.9, 0.3, 8.4), "WG": (1.7, 0, 7.0), "ED": (-3.0, 0, 11.0), "WD": (-3.2, -0.3, 13.6),
              "KG": (0.9, -0.2, 3.4), "FG": (0.95, 0, 0.5), "KD": (-0.9, -0.2, 3.4), "FD": (-0.95, 0, 0.5)},
    "reception": {"P": (0, 0.6, 2.8), "C": (0, -0.6, 6.0), "H": (0, -1.4, 8.9),
                  "EG": (1.9, -2.6, 5.8), "WG": (1.6, -4.3, 6.6), "ED": (-1.9, -2.6, 5.8), "WD": (-1.6, -4.3, 6.6),
                  "KG": (0.9, -2.2, 3.8), "FG": (0.9, -4.3, 0.5), "KD": (-0.9, -2.2, 3.8), "FD": (-0.9, -4.3, 0.5)},
    "vol": {"P": (0, 1.5, 8.5), "C": (0, -1.6, 9.6), "H": (0, -4.3, 10.5),
            "EG": (1.7, -4.6, 10.6), "WG": (1.4, -6.6, 11.0), "ED": (-1.7, -4.6, 10.6), "WD": (-1.4, -6.6, 11.0),
            "KG": (0.8, 4.4, 8.3), "FG": (0.8, 7.0, 8.7), "KD": (-0.8, 4.4, 8.3), "FD": (-0.8, 7.0, 8.7)},
}
APPUIS = {"vol": [(0, 3.2, 0), (0, 3.6, 2.5), (0, 3.0, 5.0), (0, 1.6, 7.2), (0, 0.4, 8.4)],
          "reception": [(0, 0.8, 0), (0, 0.7, 1.6)]}
for nom, pose in POSES.items():
    statue("collines_statue_" + nom, pose, APPUIS.get(nom))

# ---------------------------------------------------------------- Monument des 500 m (collines_monument)
# Largeur X (en travers du bac), plaque sur les faces ±Y, étoile (« Etoile_* ») face à -Y, centre en (0, 0, 99).
vider()
ID = "collines_monument"
blanc, orr, clair, bleu = [], [], [], []
blanc.append(boite(104, 30, 2.0, centre=(0, 0, 1.0), biseau=0.5, segments=2))
blanc.append(boite(70, 4, 1.0, centre=(0, -16.5, 0.5), biseau=0.3, segments=1))
blanc.append(boite(70, 4, 1.0, centre=(0, 16.5, 0.5), biseau=0.3, segments=1))
for s in (-1, 1):
    x = s * 40
    blanc.append(boite(16, 16, 3, centre=(x, 0, 3.5), biseau=0.5, segments=2))
    blanc.append(cylindre(7.2, 7.2, 1.2, centre=(x, 0, 5.6), seg=24))
    orr.append(cylindre(6.2, 5.6, 63.5, centre=(x, 0, 6.2 + 31.75), seg=20))
    for k in range(10):  # cannelures en relief
        a = 2 * math.pi * k / 10
        orr.append(poteau((x + 6.05 * math.cos(a), 6.05 * math.sin(a), 8), (x + 5.5 * math.cos(a), 5.5 * math.sin(a), 68), 0.45, seg=5))
    for z in (24, 46):
        clair.append(tore(6.5, 0.55, seg=24, segmin=6, centre=(x, 0, z), horizontal=True))
    clair.append(tore(6.0, 0.8, seg=24, segmin=6, centre=(x, 0, 69.0), horizontal=True))
    blanc.append(boite(16, 16, 3.2, centre=(x, 0, 71.4), biseau=0.5, segments=2))
    # coupes aux coins de la plate-forme
    for y in (-11, 11):
        xc = s * 48
        orr += [cylindre(1.4, 1.4, 0.4, centre=(xc, y, 2.2), seg=12), cylindre(0.35, 0.35, 1.4, centre=(xc, y, 3.1), seg=8),
                cylindre(0.8, 1.8, 2.4, centre=(xc, y, 5.0), seg=16)]
        orr.append(tore(1.0, 0.22, seg=12, segmin=5, centre=(xc + s * 1.9, y, 5.0)))
orr.append(boite(98, 14, 11.4, centre=(0, 0, 78.7), biseau=0.8, segments=2))
blanc.append(boite(99, 14.6, 1.0, centre=(0, 0, 84.6), biseau=0.3, segments=1))
blanc.append(boite(99, 14.6, 0.8, centre=(0, 0, 73.2), biseau=0.3, segments=1))
bleu.append(boite(42, 14.6, 9.4, centre=(0, 0, 78.8), biseau=0.6, segments=2))
blanc.append(boite(39.4, 15.0, 7.4, centre=(0, 0, 78.8), biseau=0.4, segments=2))
for s in (-1, 1):
    for f in (-1, 1):  # branches de laurier de chaque côté de la plaque, sur les deux faces
        for k in range(6):
            t = k / 5
            x = s * (24 + 10 * t)
            z = 75 + 7 * t
            a = s * (0.6 + 0.4 * t)
            clair.append(ico(1, (x, f * 7.2, z), sub=1, echelle=(1.4, 0.4, 0.6), rot=Matrix.Rotation(a, 3, "Y")))
orr.append(cylindre(1.0, 1.0, 6.0, centre=(0, 0, 88), seg=12))
orr.append(cylindre(2.6, 2.0, 1.2, centre=(0, 0, 85.6), seg=16))
fusion(ID + "_Blanc", "Blanc", blanc)
fusion(ID + "_Or", "Or", orr)
fusion(ID + "_OrClair", "OrClair", clair)
fusion(ID + "_Bleu", "Bleu", bleu)
fusion(ID + "_Etoile_Lumiere", "Lumiere", [etoile(9.0, 2.8, 0, 99, 0, ratio=0.5)])
finir(ID)

if JOURNAL:
    open(JOURNAL, "w", encoding="utf-8").write("\n".join(lignes) + "\nFIN\n")
