# T-306 : icônes des dix compagnons, en versions Normal, Argent et Or, rendues depuis leurs .blend.
# Lancer sans fenêtre : blender-launcher.exe -b --factory-startup --python lanceur_blender.py -- <journal> t306_rendus.py
# Sortie : assets/images/compagnons/<identifiant>_<Version>.png, 512 × 512, fond transparent, vue de trois quarts.
# Les versions reprennent la recette de Assets.Versions (Contrats) : couleur mêlée à 60 % à chaque mesh,
# aspect métal, meshes « Garder » (yeux, pupilles, iris, verres, étoiles, bouche) laissés tels quels.
import bpy, math, os, sys
from mathutils import Vector

RACINE = r"C:\Users\prudh\Desktop\projet roblox\saut en longueur"
SOURCE = os.path.join(RACINE, "assets", "modeles", "source")
SORTIE = os.path.join(RACINE, "assets", "images", "compagnons")
JOURNAL = sys.argv[sys.argv.index("--") + 1]
TAILLE = 512

ESPECES = {
    "compagnon_grenouille": "planche_style_t010.blend",
    "compagnon_lapin": "compagnon_lapin.blend",
    "compagnon_sauterelle": "compagnon_sauterelle.blend",
    "compagnon_kangourou": "compagnon_kangourou.blend",
    "compagnon_puce": "compagnon_puce.blend",
    "compagnon_lievre": "compagnon_lievre.blend",
    "compagnon_ecureuil": "compagnon_ecureuil.blend",
    "compagnon_gazelle": "compagnon_gazelle.blend",
    "compagnon_dauphin": "compagnon_dauphin.blend",
    "compagnon_puma": "compagnon_puma.blend",
}

# Couleur, part mêlée, métal, rugosité (à garder proches des recettes de Studio)
VERSIONS = {
    "Normal": None,
    # Argent : plus froid et plus métallique que la recette de Studio (#E4EAF2), sinon un compagnon
    # déjà blanc (lapin) ne se distingue pas de sa version Normale sur une icône.
    "Argent": ("#B8C6D9", 0.65, 0.6, 0.25),
    "Or": ("#FFC21A", 0.7, 0.4, 0.3),
}
GARDER = ("Yeux", "Pupille", "Iris", "Verre", "Etoile", "Bouche", "Neon")

lignes = []


def lineaire(h):
    h = h.lstrip("#")
    return [(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)]


def moteur(scene):
    for nom in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            scene.render.engine = nom
            return
        except TypeError:
            pass


def preparer_scene(espece):
    scene = bpy.context.scene
    # Ne garder visibles que les meshes de l'espèce
    meshes = []
    for o in scene.objects:
        if o.type == "MESH" and o.name.startswith(espece + "_"):
            meshes.append(o)
        elif o.type in ("MESH", "LIGHT", "CAMERA", "CURVE"):
            o.hide_render = True
    moteur(scene)
    scene.render.resolution_x = TAILLE
    scene.render.resolution_y = TAILLE
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    monde = scene.world or bpy.data.worlds.new("Monde")
    scene.world = monde
    monde.use_nodes = True
    fond = monde.node_tree.nodes.get("Background")
    fond.inputs[0].default_value = (0.75, 0.78, 0.85, 1)
    fond.inputs[1].default_value = 0.55

    # Boîte englobante des meshes
    pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
    mini = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    maxi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    centre = (mini + maxi) / 2
    rayon = (maxi - mini).length / 2

    # Caméra de trois quarts : l'avant est vers -Y, un peu de côté et au-dessus
    cam_data = bpy.data.cameras.new("IconeCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = rayon * 2.05
    cam = bpy.data.objects.new("IconeCam", cam_data)
    scene.collection.objects.link(cam)
    direction = Vector((0.55, -1.0, 0.45)).normalized()
    cam.location = centre + direction * rayon * 4
    cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam

    # Cadrage sur la silhouette vue par la caméra : marge de 13 % (l'icône se pose à 80 % dans le cadre
    # de rareté) ; une silhouette très haute et fine (lièvre) remplit plus la hauteur pour ne pas paraître petite.
    bpy.context.view_layer.update()
    inv = cam.matrix_world.inverted()
    xs, ys = [], []
    for o in meshes:
        for v in o.data.vertices:
            p = inv @ (o.matrix_world @ v.co)
            xs.append(p.x)
            ys.append(p.y)
    cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    cam.location = cam.matrix_world @ Vector((cx, cy, 0))
    larg, haut = max(xs) - min(xs), max(ys) - min(ys)
    cam_data.ortho_scale = haut * 1.12 if haut > 1.8 * larg else max(larg, haut) * 1.26

    # Contour sombre (coque inversée), pour lire l'icône en petit
    trait = bpy.data.materials.new("Contour")
    trait.use_nodes = True
    nt = trait.node_tree
    nt.nodes.clear()
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[0].default_value = (0.02, 0.02, 0.035, 1)
    sortie = nt.nodes.new("ShaderNodeOutputMaterial")
    nt.links.new(em.outputs[0], sortie.inputs[0])
    trait.use_backface_culling = True
    epaisseur = cam_data.ortho_scale * 0.012
    for o in meshes:
        o.data.materials.append(trait)
        s = o.modifiers.new("Contour", "SOLIDIFY")
        s.thickness = epaisseur
        s.offset = 1
        s.use_flip_normals = True
        s.use_rim = False
        s.material_offset = len(o.data.materials) - 1

    def lampe(nom, energie, rot, couleur=(1, 1, 1)):
        d = bpy.data.lights.new(nom, "SUN")
        d.energy = energie
        d.color = couleur
        o = bpy.data.objects.new(nom, d)
        o.rotation_euler = [math.radians(a) for a in rot]
        scene.collection.objects.link(o)

    lampe("Cle", 2.6, (50, 0, 30))
    lampe("Remplissage", 0.7, (60, 0, -110), (0.85, 0.9, 1))
    lampe("Contour", 1.4, (-120, 0, 160), (1, 0.95, 0.85))
    return meshes


def bsdf(o):
    m = o.active_material
    if not m or not m.use_nodes:
        return None
    for n in m.node_tree.nodes:
        if n.type == "BSDF_PRINCIPLED":
            return n
    return None


def appliquer(meshes, origines, version):
    for o in meshes:
        b = bsdf(o)
        if not b:
            continue
        base, metal, rugo = origines[o.name]
        recette = VERSIONS[version]
        garde = any(g in o.name for g in GARDER)
        if recette is None or garde:
            b.inputs["Base Color"].default_value = base
            b.inputs["Metallic"].default_value = metal
            b.inputs["Roughness"].default_value = rugo
            continue
        cible, part, m, r = recette
        c = lineaire(cible)
        b.inputs["Base Color"].default_value = [base[i] * (1 - part) + c[i] * part for i in range(3)] + [1]
        b.inputs["Metallic"].default_value = m
        b.inputs["Roughness"].default_value = r


def rendre(espece, fichier):
    bpy.ops.wm.open_mainfile(filepath=os.path.join(SOURCE, fichier))
    meshes = preparer_scene(espece)
    if not meshes:
        lignes.append(f"{espece} : aucun mesh")
        return
    # Les matières sont propres à chaque mesh : on les copie pour ne rien toucher d'autre
    for o in meshes:
        if o.active_material:
            o.active_material = o.active_material.copy()
    origines = {}
    for o in meshes:
        b = bsdf(o)
        if b:
            origines[o.name] = (list(b.inputs["Base Color"].default_value),
                                b.inputs["Metallic"].default_value, b.inputs["Roughness"].default_value)
    for version in VERSIONS:
        appliquer(meshes, origines, version)
        chemin = os.path.join(SORTIE, f"{espece}_{version}.png")
        bpy.context.scene.render.filepath = chemin
        bpy.ops.render.render(write_still=True)
        lignes.append(f"{espece}_{version} : {len(meshes)} meshes")


os.makedirs(SORTIE, exist_ok=True)
seule = os.environ.get("T306_ESPECE")
for espece, fichier in ESPECES.items():
    if seule and espece != seule:
        continue
    rendre(espece, fichier)
open(JOURNAL, "w", encoding="utf-8").write("\n".join(lignes) + "\nFIN\n")
