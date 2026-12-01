# T-207 : tenue régionale, tenue de champion et quatre stands de boutique, construits par script dans Blender
# (sans fenêtre), d'après les planches Gemini de Loucas (assets/modeles/planches/tenue_regionale.webp,
# tenue_champion.webp, stands_boutique.webp). Fonctions reprises de t503_modeles.py.
# Lancer : blender-launcher.exe -b --factory-startup --python lanceur_blender.py -- <journal> t207_modeles.py
# 1 unité = 1 stud, Z vers le haut, avant vers -Y, un mesh par couleur nommé identifiant_Couleur.
#
# Tenues (Attache = Torse) : faites pour le torse R15 en blocs (UpperTorso 2 × 1,6 × 1 et LowerTorso 2 × 0,4 × 1).
# Origine = centre de l'UpperTorso : c'est là que se pose la Poignee. La coque est ouverte en haut, en bas et sur
# les côtés des bras ; les flancs sont collés au torse pour rester cachés sous les bras.
# Pièces à part : tenue_regionale_PoignetG / _PoignetD (à souder par le code à LeftLowerArm / RightLowerArm,
# posés ici à leur place pour un avatar en blocs, bras au repos) ; tenue_champion_Cape (peut être animée) ;
# tenue_champion_Couronne (au-dessus de la tête, soudée au torse avec le reste).
#
# Stands : un même kiosque de 10 × 6 × 11 ; « Rayures » (couleur de la famille) et l'enseigne changent.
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
    "Orange": "#FF7A1A", "Nuit": "#16213E", "Blanc": "#FFFFFF", "Or": "#FFC83D", "OrFonce": "#F2B227",
    "Rouge": "#E5484D", "RougeFonce": "#B8323A", "Bois": "#C98B4E", "BoisClair": "#E0A868",
    "Contour": "#1B1B2F", "Bleu": "#1E90FF", "Vert": "#3DCB6C", "Gris": "#9AA4B2",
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


def tore(R, r, seg=24, segmin=8, centre=(0, 0, 0), horizontal=False, ech=(1, 1)):
    # tore dans le plan XZ (face vers -Y), ou horizontal (plan XY) ; ech étire le grand cercle en (x, y ou z)
    bm = bmesh.new()
    anneaux = []
    for i in range(seg):
        a = 2 * math.pi * i / seg
        ligne = []
        for j in range(segmin):
            b = 2 * math.pi * j / segmin
            rr = R + r * math.cos(b)
            if horizontal:
                p = (rr * math.cos(a) * ech[0], rr * math.sin(a) * ech[1], r * math.sin(b))
            else:
                p = (rr * math.cos(a) * ech[0], r * math.sin(b), rr * math.sin(a) * ech[1])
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


def prisme_x(points, ep, x=0.0):
    # polygone (y, z) extrudé en X sur l'épaisseur ep, centré en x
    bm = bmesh.new()
    g = [bm.verts.new((x - ep / 2, y, z)) for y, z in points]
    d = [bm.verts.new((x + ep / 2, y, z)) for y, z in points]
    bm.faces.new(g)
    bm.faces.new(list(reversed(d)))
    n = len(points)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((g[i], g[j], d[j], d[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def etoile(r, ep, cx, cz, y, ratio=0.45):
    pts = []
    for i in range(10):
        a = math.pi / 2 + math.pi * i / 5
        rr = r if i % 2 == 0 else r * ratio
        pts.append((cx + rr * math.cos(a), cz + rr * math.sin(a)))
    return prisme(pts, ep, y)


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


def finir(ident):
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
        ob.data.shade_flat()
    mins = Vector((1e9,) * 3)
    maxs = Vector((-1e9,) * 3)
    for ob in bpy.context.scene.objects:
        if ob.type == "MESH":
            for v in ob.data.vertices:
                w = ob.matrix_world @ v.co
                mins = Vector(map(min, mins, w))
                maxs = Vector(map(max, maxs, w))
    taille = maxs - mins
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SOURCE, ident + ".blend"))
    bpy.ops.export_scene.fbx(filepath=os.path.join(EXPORT, ident + ".fbx"), use_selection=False,
                             apply_scale_options="FBX_SCALE_UNITS", object_types={"MESH"}, mesh_smooth_type="FACE")
    apercu(ident, mins, maxs)
    lignes.append(f"{ident}: {tris} triangles, taille {taille.x:.2f} x {taille.y:.2f} x {taille.z:.2f}, "
                  f"min z {mins.z:.2f}, objets {[o.name for o in bpy.context.scene.objects if o.type == 'MESH']}")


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
    vues = (("face", Vector((0, -1, 0))), ("dos", Vector((0, 1, 0.15))), ("34", Vector((0.8, -1, 0.55))))
    for nom, d in vues:
        pos = centre + d.normalized() * rayon * 3
        cam.location = pos
        cam.rotation_euler = (centre - pos).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(APERCU, f"{ident}_apercu{'' if nom == '34' else '_' + nom}.png")
        bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam)


AXE_Y = Matrix.Rotation(math.pi / 2, 3, "X")  # cylindre couché selon Y (face vers -Y)

# ---------------------------------------------------------------- Coque commune des tenues
BAS, HAUT = -1.15, 0.78  # bas de la coque (sur le LowerTorso) et haut des bretelles
XO = 1.06  # demi-largeur extérieure
YA, YR = -0.575, 0.575  # plans avant et arrière (épaisseur 0,1 vers l'extérieur du torse, qui va de -0,5 à 0,5)
EP = 0.1


def panneau(y, encolure):
    # devant ou dos : emmanchures arrondies, encolure en U qui descend jusqu'à « encolure »
    pts = [(-XO, BAS), (XO, BAS), (XO, 0.3)]
    for i in range(1, 5):  # emmanchure droite
        a = math.pi / 2 * i / 4
        pts.append((XO - 0.38 * (1 - math.cos(a)), 0.3 + 0.48 * math.sin(a)))
    for i in range(0, 9):  # encolure
        a = math.pi * i / 8
        pts.append((0.5 * math.cos(a), HAUT - (HAUT - encolure) * math.sin(a)))
    for i in range(0, 4):  # emmanchure gauche
        a = math.pi / 2 * (3 - i) / 4
        pts.append((-XO + 0.38 * (1 - math.cos(a)), 0.3 + 0.48 * math.sin(a)))
    return prisme(pts, EP, y)


def coque(encolure_avant, encolure_dos):
    corps = [panneau(YA, encolure_avant), panneau(YR, encolure_dos)]
    flancs = [boite(0.06, YR - YA + EP, 0.3 - BAS, centre=(s * 1.03, 0, (0.3 + BAS) / 2)) for s in (-1, 1)]
    bretelles = [boite(0.2, YR - YA + EP + 0.02, 0.1, centre=(s * 0.6, 0, HAUT - 0.02), biseau=0.03, segments=1)
                 for s in (-1, 1)]
    return corps, flancs, bretelles


def biais(points_x_z, y, ep=0.035):
    return prisme(points_x_z, ep, y)


def poignet(x, z, couleur_liste):
    # bracelet carré autour d'un avant-bras en blocs (1 × 1), centré en (x, 0, z)
    for (sx, sy, cx, cy) in ((1.16, 0.08, 0, -0.54), (1.16, 0.08, 0, 0.54), (0.08, 1.0, -0.54, 0), (0.08, 1.0, 0.54, 0)):
        couleur_liste.append(boite(sx, sy, 0.3, centre=(x + cx, cy, z), biseau=0.03, segments=1))


# ---------------------------------------------------------------- Tenue régionale (tenue_regionale)
vider()
ID = "tenue_regionale"
corps, flancs, bretelles = coque(0.5, 0.66)
orange = corps + bretelles
nuit = flancs
# bandes bleu nuit le long des flancs, sur le devant et le dos
for y in (YA - EP / 2 - 0.018, YR + EP / 2 + 0.018):
    for s in (-1, 1):
        nuit.append(boite(0.16, 0.035, 0.3 - BAS - 0.05, centre=(s * 0.97, y, (0.3 + BAS) / 2 - 0.02)))
# chevron bleu nuit sur la poitrine (deux branches qui se rejoignent au badge)
yc = YA - EP / 2 - 0.02
nuit.append(biais([(-0.98, 0.42), (-0.98, 0.14), (0, -0.36), (0, -0.08)], yc))
nuit.append(biais([(0.98, 0.42), (0, -0.08), (0, -0.36), (0.98, 0.14)], yc))
# badge : anneau doré, fond orange, étoile blanche
or_ = [tore(0.3, 0.055, seg=24, segmin=6, centre=(0, yc - 0.05, -0.18))]
orange.append(cylindre(0.3, 0.3, 0.05, centre=(0, yc - 0.03, -0.18), seg=24, rot=AXE_Y))
blanc = [etoile(0.2, 0.06, 0, -0.18, yc - 0.07, ratio=0.48)]
# foulard : tour du cou, nœud devant, deux pans qui s'écartent
foulard = [tore(0.44, 0.08, seg=20, segmin=6, centre=(0, 0.02, HAUT + 0.06), horizontal=True, ech=(1.0, 0.82))]
foulard.append(ico(0.14, (0, YA - 0.04, HAUT - 0.02), sub=1, echelle=(1.2, 0.8, 0.9)))
for s in (-1, 1):
    foulard.append(prisme([(s * 0.06, HAUT - 0.02), (s * 0.42, HAUT - 0.26), (s * 0.36, HAUT - 0.38), (s * 0.04, HAUT - 0.12)],
                          0.05, YA - 0.09))
# bracelets bleu nuit (à souder par le code aux avant-bras)
pg, pd = [], []
poignet(-1.5, -0.72, pg)
poignet(1.5, -0.72, pd)
fusion(ID + "_Orange", "Orange", orange)
fusion(ID + "_Nuit", "Nuit", nuit)
fusion(ID + "_Or", "Or", or_)
fusion(ID + "_Blanc", "Blanc", blanc)
fusion(ID + "_Foulard", "Orange", foulard)
fusion(ID + "_PoignetG", "Nuit", pg)
fusion(ID + "_PoignetD", "Nuit", pd)
finir(ID)

# ---------------------------------------------------------------- Tenue de champion (tenue_champion)
vider()
ID = "tenue_champion"
corps, flancs, bretelles = coque(0.46, 0.66)
orr = corps + flancs
blanc = [boite(0.26, YR - YA + EP + 0.06, 0.14, centre=(s * 0.6, 0, HAUT - 0.01), biseau=0.05, segments=1)
                  for s in (-1, 1)]
# liserés blancs des emmanchures, devant et dos
for y in (YA - EP / 2 - 0.015, YR + EP / 2 + 0.015):
    for s in (-1, 1):
        pts = []
        for i in range(0, 7):
            a = math.pi / 2 * i / 6
            pts.append((s * (XO - 0.38 * (1 - math.cos(a))), 0.3 + 0.48 * math.sin(a)))
        inter = [(s * (abs(x) - 0.13), z - 0.02) for x, z in reversed(pts)]
        blanc.append(prisme([(s * XO, 0.2)] + pts + inter, 0.035, y))
# ceinture rouge en bas
rouge = [boite(2 * XO + 0.08, 0.06, 0.22, centre=(0, y, BAS + 0.13)) for y in (YA - EP / 2 - 0.02, YR + EP / 2 + 0.02)]
rouge += [boite(0.06, YR - YA + EP + 0.1, 0.22, centre=(s * (XO + 0.01), 0, BAS + 0.13)) for s in (-1, 1)]
blanc.append(etoile(0.36, 0.06, 0, -0.12, YA - EP / 2 - 0.03, ratio=0.48))
# agrafes dorées sur les bretelles, devant et dos
orf = [cylindre(0.14, 0.14, 0.08, centre=(s * 0.6, y, HAUT - 0.1), seg=16, rot=AXE_Y)
       for s in (-1, 1) for y in (YA - 0.1, YR + 0.1)]
# cape rouge accrochée aux épaules, jusqu'à la taille, bas en vagues
bas_cape = [(1.25 - 2.5 * i / 10, -0.95 + 0.06 * math.sin(math.pi * i / 2.5)) for i in range(11)]
cape = [prisme([(-1.02, HAUT - 0.02), (1.02, HAUT - 0.02)] + bas_cape, 0.06, YR + EP / 2 + 0.07)]
# couronne de laurier au-dessus de la tête (tête en blocs : centre à Z 1,45, haut à 2,05), ouverte devant
couronne = []
for i in range(14):
    a = math.radians(-60 - 240 * i / 13)  # de l'avant-droite à l'avant-gauche en passant par l'arrière
    p = Vector((0.68 * math.cos(a), 0.68 * math.sin(a), 1.92))
    tang = Vector((-math.sin(a), math.cos(a), 0))
    for dz, inc in ((0.07, 0.6), (-0.05, -0.4)):
        rot = (tang.to_track_quat("Y", "Z").to_matrix() @ Matrix.Rotation(inc, 3, "X"))
        couronne.append(ico(0.13, p + Vector((0, 0, dz)), sub=1, echelle=(0.45, 1.0, 0.45), rot=rot))
couronne.append(tore(0.68, 0.03, seg=24, segmin=4, centre=(0, 0, 1.92), horizontal=True))
fusion(ID + "_Or", "Or", orr)
fusion(ID + "_Blanc", "Blanc", blanc)
fusion(ID + "_Rouge", "Rouge", rouge)
fusion(ID + "_Agrafes", "OrFonce", orf)
fusion(ID + "_Cape", "Rouge", cape)
fusion(ID + "_Couronne", "OrFonce", couronne)
finir(ID)

# ---------------------------------------------------------------- Stands de boutique (stand_*)
# Kiosque centré en (0, 0), sol à Z 0, avant vers -Y. Comptoir en U (devant et côtés) à 3,6 de haut ; quatre
# poteaux blancs ; auvent bombé à rayures (« Rayures » = couleur de la famille, « Blanc ») et festons ; planche
# d'enseigne en bois avec un panneau blanc ; enseigne découpée posée dessus (« Enseigne_* », contour sombre).
COMPTOIR = 3.6


def enseigne_points(famille):
    if famille == "chaussures":
        return {
            "Bleu": [[(-1.7, 0.35), (1.75, 0.35), (1.8, 0.7), (1.2, 1.0), (0.45, 1.25), (-0.2, 1.95), (-1.05, 2.05),
                      (-1.55, 1.7), (-1.7, 1.0)]],
            "Blanc": [[(-1.75, 0.0), (1.85, 0.0), (1.85, 0.4), (-1.75, 0.4)],
                      [(-0.55, 1.35), (0.25, 1.15), (0.3, 1.3), (-0.5, 1.5)],
                      [(-0.25, 1.65), (0.5, 1.4), (0.55, 1.55), (-0.2, 1.8)]],
        }
    if famille == "propulseur":
        bouteille = lambda x0: [(x0, 0.5)] + [(x0 + 0.45 + 0.45 * math.cos(math.pi * (1 - i / 6)),
                                              1.9 + 0.35 * math.sin(math.pi * i / 6)) for i in range(7)] + [(x0 + 0.9, 0.5)]
        return {
            "Orange": [bouteille(-1.05), bouteille(0.15)],
            "Gris": [[(-0.95, 0.0), (-0.25, 0.0), (-0.35, 0.5), (-0.85, 0.5)],
                     [(0.25, 0.0), (0.95, 0.0), (0.85, 0.5), (0.35, 0.5)]],
        }
    if famille == "tenue":
        return {
            "Rouge": [[(-0.95, 0.0), (0.95, 0.0), (0.95, 1.3), (0.6, 1.6), (0.55, 2.05), (0.3, 2.05), (0.0, 1.7),
                       (-0.3, 2.05), (-0.55, 2.05), (-0.6, 1.6), (-0.95, 1.3)]],
            "Blanc": [[(-0.95, 0.15), (0.95, 0.15), (0.95, 0.32), (-0.95, 0.32)]],
        }
    return {  # matériel : haltère
        "Vert": [[(-1.75, 0.2), (-1.1, 0.2), (-1.1, 1.8), (-1.75, 1.8)], [(1.1, 0.2), (1.75, 0.2), (1.75, 1.8), (1.1, 1.8)],
                 [(-2.1, 0.5), (-1.75, 0.5), (-1.75, 1.5), (-2.1, 1.5)], [(1.75, 0.5), (2.1, 0.5), (2.1, 1.5), (1.75, 1.5)]],
        "Nuit": [[(-1.1, 0.82), (1.1, 0.82), (1.1, 1.18), (-1.1, 1.18)]],
    }


def gonfler(pts, d):
    # contour : polygone agrandi de d autour de son centre (assez pour des formes presque convexes)
    cx = sum(p[0] for p in pts) / len(pts)
    cz = sum(p[1] for p in pts) / len(pts)
    out = []
    for x, z in pts:
        v = Vector((x - cx, z - cz))
        n = v.length or 1
        out.append((x + v.x / n * d, z + v.y / n * d))
    return out


STANDS = (("stand_chaussures", "chaussures", "Bleu"), ("stand_propulseur", "propulseur", "Orange"),
          ("stand_tenue", "tenue", "Rouge"), ("stand_materiel", "materiel", "Vert"))
for ID, famille, teinte in STANDS:
    vider()
    bois = [boite(9.4, 1.2, COMPTOIR - 0.3, centre=(0, -2.3, (COMPTOIR - 0.3) / 2), biseau=0.12, segments=2)]
    bois += [boite(1.2, 3.4, COMPTOIR - 0.3, centre=(s * 4.1, -0.5, (COMPTOIR - 0.3) / 2), biseau=0.12, segments=2)
             for s in (-1, 1)]
    clair = [boite(9.9, 1.6, 0.3, centre=(0, -2.35, COMPTOIR - 0.15), biseau=0.1, segments=2)]
    clair += [boite(1.6, 3.6, 0.3, centre=(s * 4.15, -0.45, COMPTOIR - 0.15), biseau=0.1, segments=2) for s in (-1, 1)]
    # cadre clair en façade du comptoir
    clair += [boite(8.8, 0.1, 0.2, centre=(0, -2.92, z)) for z in (0.45, COMPTOIR - 0.6)]
    blanc = [cylindre(0.32, 0.32, 7.6, centre=(x, y, 3.8), seg=12) for x in (-4.5, 4.5) for y in (-3.0, 2.6)]
    blanc += [cylindre(0.42, 0.42, 0.3, centre=(x, y, 0.15), seg=12) for x in (-4.5, 4.5) for y in (-3.0, 2.6)]
    # auvent bombé : profil en arc (y, z), rayures le long de X
    prof = []
    for i in range(13):
        t = i / 12
        prof.append((-3.6 + 6.6 * t, 7.4 + 1.5 * math.sin(math.pi * t) - 0.35 * t))
    profil = prof + [(y, z + 0.25) for y, z in reversed(prof)]
    rayures = []
    n = 8
    larg = 10.6 / n
    for k in range(n):
        x = -5.3 + larg * (k + 0.5)
        liste = rayures if k % 2 == 0 else blanc
        liste.append(prisme_x(profil, larg + 0.01, x))
        # feston sous le bord avant, de la même couleur
        demi = [(x + 0.62 * math.cos(math.pi * j / 8), 7.45 - 0.62 * math.sin(math.pi * j / 8)) for j in range(9)]
        liste.append(prisme(demi, 0.22, -3.58))
    # planche d'enseigne sur l'auvent
    bois.append(boite(6.4, 0.5, 1.3, centre=(0, -1.2, 9.35), biseau=0.12, segments=2))
    blanc.append(boite(5.8, 0.52, 0.8, centre=(0, -1.22, 9.35), biseau=0.06, segments=1))
    # enseigne découpée, posée sur la planche, avec un contour sombre derrière
    formes = enseigne_points(famille)
    contour, couleurs = [], {}
    for coul, polys in formes.items():
        for pts in polys:
            pp = [(x, z + 9.9) for x, z in pts]
            couleurs.setdefault(coul, []).append(prisme(pp, 0.3, -1.45))
            contour.append(prisme(gonfler(pp, 0.12), 0.24, -1.33))
    fusion(ID + "_Bois", "Bois", bois)
    fusion(ID + "_BoisClair", "BoisClair", clair)
    fusion(ID + "_Blanc", "Blanc", blanc)
    fusion(ID + "_Rayures", teinte, rayures)
    fusion(ID + "_Enseigne_Contour", "Contour", contour)
    for coul, morceaux in couleurs.items():
        fusion(ID + "_Enseigne_" + coul, coul, morceaux)
    finir(ID)

if JOURNAL:
    open(JOURNAL, "w", encoding="utf-8").write("\n".join(lignes) + "\nFIN\n")
