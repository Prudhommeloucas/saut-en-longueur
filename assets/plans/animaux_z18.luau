--!nocheck
-- T-618 (partie animaux) : construit les 9 animaux de la zone 18 (Lune).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 18 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 17) : vraies proportions et vrais pelages,
-- de la Lune (gris lunaire et blanc, lueurs bleu pâle et poussière d'étoiles en Neon). Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés sur un socle de régolithe gris couvert de poussière, avec un petit cratère, qui fait partie du modèle.
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 18

local S = 1 / 20
local NEON = Enum.Material.Neon
local OEIL, REFLET = "#1B1B22", "#FFFFFF"

-- p = { nom, fx, fw, pz, pw, haut, h, couleur (hex), matiere? } ; pc = centre du corps en profil
local function partie(modele: Model, pc: number, p)
	local part = Instance.new("Part")
	part.Name = p[1]
	part.Size = Vector3.new(p[3] * S, p[7] * S, p[5] * S)
	part.CFrame = CFrame.new((p[2] + p[3] / 2 - 80) * S, (128 - (p[6] + p[7] / 2)) * S, -((p[4] + p[5] / 2) - pc) * S)
	part.Color = Color3.fromHex(p[8])
	part.Material = p[9] or Enum.Material.Plastic
	part.TopSurface = Enum.SurfaceType.Studs
	part.BottomSurface = Enum.SurfaceType.Inlet
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = p[3] * S > 0.3
	part.Parent = modele
	return part
end

-- Deux yeux carrés de « taille » px, posés au ras de l'avant de la tête (zAvant), et un petit reflet blanc
-- devant l'œil, en haut vers l'extérieur
local function yeux(l, fxG, fxD, zAvant, haut, t, couleur)
	local c = couleur or OEIL
	table.insert(l, { "OeilG", fxG, t, zAvant - t, t, haut, t, c })
	table.insert(l, { "OeilD", fxD, t, zAvant - t, t, haut, t, c })
	table.insert(l, { "RefletG", fxG + 1, 2, zAvant, 1, haut + 1, 2, REFLET, NEON })
	table.insert(l, { "RefletD", fxD + t - 3, 2, zAvant, 1, haut + 1, 2, REFLET, NEON })
end

local ANIMAUX = {}

-- 1. Tardigrade lunaire (Commun) : un gros tardigrade gris-bleu, plissé, à huit pattes courtes et taches qui luisent
do
	local C = { corps = "#B8C4D0", pli = "#8A96A4", bouche = "#5A6470", bleu = "#A0D8FF" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.sol },
		{ "Poussiere", 56, 48, 38, 62, 118, 3, C.poussiere },
		{ "Cratere", 58, 10, 50, 10, 117, 2, C.cratere },
		{ "Corps", 66, 28, 48, 40, 92, 22, C.corps },
		{ "Pli1", 65, 30, 58, 2, 91, 24, C.pli },
		{ "Pli2", 65, 30, 70, 2, 91, 24, C.pli },
		{ "Tete", 70, 20, 86, 10, 94, 16, C.corps },
		{ "Bouche", 76, 8, 96, 1, 100, 6, C.bouche },
		{ "PatteG1", 62, 6, 80, 6, 110, 8, C.corps },
		{ "PatteG2", 62, 6, 68, 6, 110, 8, C.corps },
		{ "PatteG3", 62, 6, 56, 6, 110, 8, C.corps },
		{ "PatteD1", 92, 6, 80, 6, 110, 8, C.corps },
		{ "PatteD2", 92, 6, 68, 6, 110, 8, C.corps },
		{ "PatteD3", 92, 6, 56, 6, 110, 8, C.corps },
		{ "PatteArG", 70, 6, 44, 6, 108, 10, C.corps },
		{ "PatteArD", 84, 6, 44, 6, 108, 10, C.corps },
		{ "Lueur1", 72, 4, 60, 4, 91, 2, C.bleu, NEON },
		{ "Lueur2", 84, 4, 76, 4, 91, 2, C.bleu, NEON },
	}
	yeux(l, 72, 85, 96, 97, 3)
	ANIMAUX.TardigradeLunaire = {
		rang = 1,
		rarete = "Commun",
		nom = "Tardigrade lunaire",
		phrase = "Il survit même dans l'espace",
		parties = l,
	}
end

-- 2. Chinchilla des cratères (Commun) : un chinchilla gris tout doux, grandes oreilles rondes, poussière d'étoile
do
	local C = { gris = "#A8A8B0", clair = "#E8E8EC", rose = "#D8B0B8", etoile = "#FFF4C0" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.sol },
		{ "Poussiere", 56, 48, 38, 62, 118, 3, C.poussiere },
		{ "Cratere", 92, 10, 80, 10, 117, 2, C.cratere },
		{ "Corps", 64, 32, 50, 34, 90, 28, C.gris },
		{ "Ventre", 70, 20, 84, 2, 98, 18, C.clair },
		{ "Tete", 66, 28, 76, 20, 78, 24, C.gris },
		{ "Museau", 74, 12, 96, 4, 90, 8, C.clair },
		{ "Nez", 78, 4, 100, 1, 91, 3, C.rose },
		{ "OreilleG", 64, 12, 82, 4, 62, 18, C.gris },
		{ "OreilleGInt", 66, 8, 86, 1, 64, 14, C.rose },
		{ "OreilleD", 84, 12, 82, 4, 62, 18, C.gris },
		{ "OreilleDInt", 86, 8, 86, 1, 64, 14, C.rose },
		{ "MoustacheG", 66, 8, 98, 1, 94, 1, C.clair },
		{ "MoustacheD", 86, 8, 98, 1, 94, 1, C.clair },
		{ "PatteAvG", 70, 6, 86, 6, 112, 6, C.clair },
		{ "PatteAvD", 84, 6, 86, 6, 112, 6, C.clair },
		{ "PiedArG", 62, 8, 58, 18, 116, 2, C.gris },
		{ "PiedArD", 90, 8, 58, 18, 116, 2, C.gris },
		{ "Queue", 74, 12, 32, 18, 94, 14, C.gris },
		{ "Etoile1", 63, 1, 62, 3, 96, 3, C.etoile, NEON },
		{ "Etoile2", 96, 1, 70, 3, 100, 3, C.etoile, NEON },
	}
	yeux(l, 69, 85, 96, 84, 6)
	ANIMAUX.ChinchillaDesCrateres = {
		rang = 2,
		rarete = "Commun",
		nom = "Chinchilla des cratères",
		phrase = "Il saute de cratère en cratère",
		parties = l,
	}
end

-- 3. Kangourou lunaire (Peu commun) : un kangourou gris clair dressé sur ses grands pieds, des taches qui luisent
do
	local C = { pelage = "#C8C0B8", clair = "#E8E0D8", poche = "#D8C8B8", sombre = "#3A3430", rose = "#D8B0B8" }
	C.bleu, C.sol, C.poussiere, C.cratere = "#A0D8FF", "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Socle", 46, 68, 20, 110, 120, 8, C.sol },
		{ "Poussiere", 48, 64, 22, 106, 118, 3, C.poussiere },
		{ "Cratere", 54, 12, 104, 12, 117, 2, C.cratere },
		{ "Corps", 66, 28, 50, 30, 66, 36, C.pelage },
		{ "Ventre", 70, 20, 80, 2, 72, 26, C.clair },
		{ "Poche", 72, 16, 82, 2, 88, 12, C.poche },
		{ "Cou", 70, 20, 62, 14, 52, 18, C.pelage },
		{ "Tete", 70, 20, 66, 22, 34, 20, C.pelage },
		{ "Museau", 74, 12, 88, 10, 42, 10, C.pelage },
		{ "Nez", 77, 6, 98, 1, 43, 3, C.sombre },
		{ "OreilleG", 68, 6, 70, 6, 16, 20, C.pelage },
		{ "OreilleGInt", 69, 4, 76, 1, 18, 16, C.rose },
		{ "OreilleD", 86, 6, 70, 6, 16, 20, C.pelage },
		{ "OreilleDInt", 87, 4, 76, 1, 18, 16, C.rose },
		{ "BrasG", 64, 4, 76, 8, 72, 16, C.pelage },
		{ "BrasD", 92, 4, 76, 8, 72, 16, C.pelage },
		{ "CuisseG", 62, 10, 48, 30, 90, 22, C.pelage },
		{ "PiedG", 62, 10, 54, 40, 114, 4, C.pelage },
		{ "CuisseD", 88, 10, 48, 30, 90, 22, C.pelage },
		{ "PiedD", 88, 10, 54, 40, 114, 4, C.pelage },
		{ "Queue", 74, 12, 22, 30, 100, 10, C.pelage },
		{ "TacheG", 65, 1, 58, 6, 74, 6, C.bleu, NEON },
		{ "TacheD", 94, 1, 58, 6, 74, 6, C.bleu, NEON },
	}
	yeux(l, 72, 84, 88, 40, 4)
	ANIMAUX.KangourouLunaire = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Kangourou lunaire",
		phrase = "Il bondit loin sur la Lune",
		parties = l,
	}
end

-- 4. Chien de l'espace (Peu commun) : un chien en combinaison blanche, sac à dos et antenne qui clignote
do
	local C = { pelage = "#C89A60", clair = "#F0E0C8", combi = "#F0F0F4", gris = "#8A8A90", nez = "#2A2020" }
	C.bande, C.bleu, C.sol, C.poussiere, C.cratere = "#3A6AC8", "#A0D8FF", "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Socle", 46, 68, 20, 110, 120, 8, C.sol },
		{ "Poussiere", 48, 64, 22, 106, 118, 3, C.poussiere },
		{ "Cratere", 96, 12, 104, 12, 117, 2, C.cratere },
		{ "Corps", 66, 28, 44, 46, 76, 24, C.combi },
		{ "Bande", 65, 30, 60, 4, 75, 26, C.bande },
		{ "EcussonG", 65, 1, 70, 8, 82, 8, C.bleu, NEON },
		{ "EcussonD", 94, 1, 70, 8, 82, 8, C.bleu, NEON },
		{ "Cou", 70, 20, 84, 10, 62, 18, C.pelage },
		{ "Col", 68, 24, 82, 14, 70, 6, C.gris },
		{ "Tete", 69, 22, 88, 18, 52, 20, C.pelage },
		{ "Museau", 73, 14, 106, 10, 62, 10, C.clair },
		{ "Nez", 76, 8, 116, 1, 62, 4, C.nez },
		{ "OreilleG", 64, 6, 90, 6, 56, 18, C.pelage },
		{ "OreilleD", 90, 6, 90, 6, 56, 18, C.pelage },
		{ "SacDos", 68, 24, 48, 22, 68, 10, C.gris },
		{ "Antenne", 78, 2, 52, 2, 52, 16, C.gris },
		{ "AntenneBout", 77, 4, 51, 4, 48, 4, C.bleu, NEON },
		{ "PatteAvG", 68, 6, 82, 6, 100, 14, C.combi },
		{ "BotteAvG", 67, 8, 82, 8, 114, 4, C.gris },
		{ "PatteAvD", 86, 6, 82, 6, 100, 14, C.combi },
		{ "BotteAvD", 85, 8, 82, 8, 114, 4, C.gris },
		{ "PatteArG", 68, 6, 48, 6, 100, 14, C.combi },
		{ "BotteArG", 67, 8, 48, 8, 114, 4, C.gris },
		{ "PatteArD", 86, 6, 48, 6, 100, 14, C.combi },
		{ "BotteArD", 85, 8, 48, 8, 114, 4, C.gris },
		{ "Queue", 77, 6, 36, 8, 74, 6, C.pelage },
		{ "QueueBout", 77, 6, 32, 4, 70, 6, C.clair },
	}
	yeux(l, 71, 85, 106, 58, 4)
	ANIMAUX.ChienDeLEspace = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Chien de l'espace",
		phrase = "Le premier chien sur la Lune",
		parties = l,
	}
end

-- 5. Grue lunaire (Rare) : une grue blanche au cou noir, une couronne bleu pâle qui brille
do
	local C = { blanc = "#F0F0F4", gris = "#8A8A90", noir = "#2A2A30", bec = "#C8C0A0", bleu = "#A0D8FF" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Socle", 46, 68, 20, 110, 120, 8, C.sol },
		{ "Poussiere", 48, 64, 22, 106, 118, 3, C.poussiere },
		{ "Cratere", 54, 12, 104, 12, 117, 2, C.cratere },
		{ "Corps", 68, 24, 48, 40, 58, 22, C.blanc },
		{ "AileG", 66, 3, 46, 38, 60, 16, C.gris },
		{ "AileD", 91, 3, 46, 38, 60, 16, C.gris },
		{ "Queue", 70, 20, 36, 14, 60, 14, C.noir },
		{ "Cou1", 74, 12, 84, 8, 34, 26, C.blanc },
		{ "Cou2", 75, 10, 88, 8, 24, 12, C.noir },
		{ "Tete", 74, 12, 90, 14, 14, 12, C.noir },
		{ "Couronne", 75, 10, 92, 8, 12, 3, C.bleu, NEON },
		{ "JoueG", 73, 1, 96, 6, 18, 6, C.blanc },
		{ "JoueD", 86, 1, 96, 6, 18, 6, C.blanc },
		{ "Bec", 78, 4, 104, 12, 19, 4, C.bec },
		{ "PatteG", 73, 3, 66, 3, 80, 38, C.noir },
		{ "PiedG", 71, 7, 64, 8, 116, 2, C.noir },
		{ "PatteD", 84, 3, 66, 3, 80, 38, C.noir },
		{ "PiedD", 82, 7, 64, 8, 116, 2, C.noir },
	}
	yeux(l, 74, 83, 104, 16, 3, C.bleu)
	ANIMAUX.GrueLunaire = {
		rang = 5,
		rarete = "Rare",
		nom = "Grue lunaire",
		phrase = "Elle danse sous la Terre",
		parties = l,
	}
end

-- 6. Lama des étoiles (Rare) : un lama blanc laineux, une couverture bleue semée d'étoiles qui brillent
do
	local C = { blanc = "#F0ECE4", museau = "#E0D8CC", nez = "#3A3430", bleu = "#5A7AC8", etoile = "#FFF4C0" }
	C.lueur, C.sol, C.poussiere, C.cratere = "#A0D8FF", "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Socle", 46, 68, 20, 110, 120, 8, C.sol },
		{ "Poussiere", 48, 64, 22, 106, 118, 3, C.poussiere },
		{ "Cratere", 96, 12, 30, 12, 117, 2, C.cratere },
		{ "Corps", 64, 32, 46, 44, 64, 30, C.blanc },
		{ "Couverture", 63, 34, 58, 22, 62, 16, C.bleu },
		{ "Bordure", 62, 36, 57, 24, 77, 3, C.lueur, NEON },
		{ "Etoile1", 62, 1, 62, 3, 66, 3, C.etoile, NEON },
		{ "Etoile2", 62, 1, 72, 3, 70, 3, C.etoile, NEON },
		{ "Etoile3", 97, 1, 62, 3, 66, 3, C.etoile, NEON },
		{ "Etoile4", 97, 1, 72, 3, 70, 3, C.etoile, NEON },
		{ "Cou", 70, 20, 86, 12, 30, 40, C.blanc },
		{ "Tete", 70, 20, 88, 18, 22, 16, C.blanc },
		{ "Museau", 73, 14, 106, 8, 28, 10, C.museau },
		{ "Nez", 76, 8, 114, 1, 30, 4, C.nez },
		{ "OreilleG", 70, 5, 92, 4, 10, 14, C.blanc },
		{ "OreilleD", 85, 5, 92, 4, 10, 14, C.blanc },
		{ "PatteAvG", 66, 8, 80, 8, 94, 22, C.blanc },
		{ "PiedAvG", 66, 8, 80, 9, 116, 4, C.nez },
		{ "PatteAvD", 86, 8, 80, 8, 94, 22, C.blanc },
		{ "PiedAvD", 86, 8, 80, 9, 116, 4, C.nez },
		{ "PatteArG", 66, 8, 48, 8, 94, 22, C.blanc },
		{ "PiedArG", 66, 8, 48, 9, 116, 4, C.nez },
		{ "PatteArD", 86, 8, 48, 8, 94, 22, C.blanc },
		{ "PiedArD", 86, 8, 48, 9, 116, 4, C.nez },
		{ "Queue", 76, 8, 40, 6, 62, 10, C.blanc },
	}
	yeux(l, 71, 85, 106, 26, 4)
	ANIMAUX.LamaDesEtoiles = {
		rang = 6,
		rarete = "Rare",
		nom = "Lama des étoiles",
		phrase = "Il porte les étoiles sur son dos",
		parties = l,
	}
end

-- 7. Méduse de lune (Épique) : une grande méduse bleu pâle qui flotte au-dessus d'un cratère, tentacules lumineux
do
	local C = { cloche = "#B8E0F8", dome = "#D8F0FF", bleu = "#A0D8FF", bras = "#D8C8F8", etoile = "#FFF4C0" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.sol },
		{ "Poussiere", 56, 48, 38, 62, 118, 3, C.poussiere },
		{ "Cratere", 70, 20, 60, 20, 117, 2, C.cratere },
		{ "Corps", 56, 48, 50, 40, 30, 26, C.cloche },
		{ "Dome", 62, 36, 56, 28, 22, 8, C.dome },
		{ "Bord", 54, 52, 48, 44, 54, 4, C.bleu, NEON },
		{ "Point1", 58, 4, 90, 1, 38, 4, C.etoile, NEON },
		{ "Point2", 98, 4, 90, 1, 38, 4, C.etoile, NEON },
		{ "Tentacule1", 60, 3, 58, 3, 58, 34, C.bleu, NEON },
		{ "Tentacule2", 68, 3, 72, 3, 58, 44, C.bleu, NEON },
		{ "Tentacule3", 77, 3, 62, 3, 58, 50, C.bleu, NEON },
		{ "Tentacule4", 86, 3, 76, 3, 58, 44, C.bleu, NEON },
		{ "Tentacule5", 95, 3, 64, 3, 58, 34, C.bleu, NEON },
		{ "Bras1", 72, 6, 66, 6, 58, 22, C.bras },
		{ "Bras2", 82, 6, 70, 6, 58, 26, C.bras },
	}
	yeux(l, 70, 86, 90, 40, 4)
	ANIMAUX.MeduseDeLune = {
		rang = 7,
		rarete = "Epique",
		nom = "Méduse de lune",
		phrase = "Elle flotte sans eau",
		parties = l,
	}
end

-- 8. Chat de l'éclipse (Mythique) : un chat noir assis, un croissant de lune argenté au front, des yeux bleu pâle
do
	local C = { noir = "#22222A", gris = "#3A3A44", nez = "#8A8AA0", oreille = "#5A5A70", argent = "#C0C8D8" }
	C.lune, C.bleu, C.oeil = "#E0F0FF", "#A0D8FF", "#80D0FF"
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Socle", 46, 68, 20, 110, 120, 8, C.sol },
		{ "Poussiere", 48, 64, 22, 106, 118, 3, C.poussiere },
		{ "Cratere", 96, 12, 100, 12, 117, 2, C.cratere },
		{ "Corps", 66, 28, 52, 30, 82, 36, C.noir },
		{ "Poitrail", 70, 20, 80, 4, 86, 24, C.gris },
		{ "Collier", 68, 24, 78, 10, 78, 4, C.argent },
		{ "Pendentif", 78, 4, 88, 2, 82, 6, C.lune, NEON },
		{ "Tete", 66, 28, 66, 22, 56, 26, C.noir },
		{ "Museau", 74, 12, 88, 4, 70, 8, C.gris },
		{ "Nez", 78, 4, 92, 1, 70, 3, C.nez },
		{ "Croissant", 76, 8, 88, 1, 58, 6, C.lune, NEON },
		{ "OreilleG", 66, 8, 72, 6, 46, 12, C.noir },
		{ "OreilleGInt", 68, 4, 78, 1, 48, 8, C.oreille },
		{ "OreilleD", 86, 8, 72, 6, 46, 12, C.noir },
		{ "OreilleDInt", 88, 4, 78, 1, 48, 8, C.oreille },
		{ "PatteAvG", 70, 6, 76, 6, 108, 10, C.noir },
		{ "PatteAvD", 84, 6, 76, 6, 108, 10, C.noir },
		{ "CuisseG", 62, 8, 54, 20, 98, 20, C.noir },
		{ "CuisseD", 90, 8, 54, 20, 98, 20, C.noir },
		{ "Queue1", 76, 8, 40, 14, 108, 6, C.noir },
		{ "Queue2", 76, 8, 36, 6, 84, 24, C.noir },
		{ "QueueEtoile1", 75, 10, 37, 4, 96, 3, C.bleu, NEON },
		{ "QueueEtoile2", 75, 10, 37, 4, 88, 3, C.bleu, NEON },
	}
	yeux(l, 70, 84, 88, 64, 6, C.oeil)
	ANIMAUX.ChatDeLEclipse = {
		rang = 8,
		rarete = "Mythique",
		nom = "Chat de l'éclipse",
		phrase = "Il avale la lumière de la Lune",
		parties = l,
	}
end

-- 9. Axolotl cosmique (Secret) : un axolotl géant blanc rosé, branchies bleu pâle lumineuses, taches d'étoiles
do
	local C = { peau = "#F0E8F8", crete = "#D8C8F0", bouche = "#C890C0", bleu = "#A0D8FF", etoile = "#FFF4C0" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Socle", 42, 76, 14, 122, 120, 8, C.sol },
		{ "Poussiere", 44, 72, 16, 118, 118, 3, C.poussiere },
		{ "Cratere", 98, 14, 112, 14, 117, 2, C.cratere },
		{ "Corps", 60, 40, 40, 60, 90, 26, C.peau },
		{ "Crete", 74, 12, 44, 52, 86, 5, C.crete },
		{ "Tete", 56, 48, 96, 28, 82, 30, C.peau },
		{ "Bouche", 64, 32, 124, 1, 102, 2, C.bouche },
		{ "BrancheG1", 48, 8, 104, 6, 74, 6, C.bleu, NEON },
		{ "BrancheG2", 46, 10, 104, 6, 84, 6, C.bleu, NEON },
		{ "BrancheG3", 48, 8, 104, 6, 94, 6, C.bleu, NEON },
		{ "BrancheD1", 104, 8, 104, 6, 74, 6, C.bleu, NEON },
		{ "BrancheD2", 104, 10, 104, 6, 84, 6, C.bleu, NEON },
		{ "BrancheD3", 104, 8, 104, 6, 94, 6, C.bleu, NEON },
		{ "Queue", 72, 16, 18, 24, 94, 18, C.peau },
		{ "QueueNageoire", 74, 12, 16, 26, 86, 8, C.crete },
		{ "PatteAvG", 54, 8, 90, 8, 108, 10, C.peau },
		{ "PatteAvD", 98, 8, 90, 8, 108, 10, C.peau },
		{ "PatteArG", 54, 8, 48, 8, 108, 10, C.peau },
		{ "PatteArD", 98, 8, 48, 8, 108, 10, C.peau },
		{ "Tache1", 59, 1, 56, 4, 96, 4, C.etoile, NEON },
		{ "Tache2", 59, 1, 74, 4, 100, 4, C.etoile, NEON },
		{ "Tache3", 100, 1, 60, 4, 98, 4, C.etoile, NEON },
		{ "Tache4", 100, 1, 78, 4, 96, 4, C.etoile, NEON },
	}
	yeux(l, 62, 92, 124, 90, 6)
	ANIMAUX.AxolotlCosmique = {
		rang = 0,
		rarete = "Secret",
		nom = "Axolotl cosmique",
		phrase = "Il sourit à toutes les étoiles",
		parties = l,
	}
end

-- Construction
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local dossier
if AJOUTER then
	local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
	assets.Name = "Assets"
	assets.Parent = RS
	dossier = assets:FindFirstChild("Animaux")
	if not dossier then
		dossier = Instance.new("Folder")
		dossier.Name = "Animaux"
		dossier.Parent = assets
	end
else
	dossier = SS:FindFirstChild("AnimauxApercu")
	if not dossier then
		dossier = Instance.new("Folder")
		dossier.Name = "AnimauxApercu"
		dossier.Parent = SS
	end
end

local bilan = {}
for id, a in ANIMAUX do
	local ancien = dossier:FindFirstChild(id)
	if ancien then
		ancien:Destroy()
	end
	-- Centre du corps en profil : l'origine du modèle en Z
	local pc
	for _, p in a.parties do
		if p[1] == "Corps" then
			pc = p[4] + p[5] / 2
		end
	end
	local m = Instance.new("Model")
	m.Name = id
	local corps
	for _, p in a.parties do
		local part = partie(m, pc, p)
		if p[1] == "Corps" then
			corps = part
		end
	end
	m.PrimaryPart = corps
	-- Pivot du modèle au sol, sous le centre du corps : PivotTo pose l'animal sur ses pattes
	corps.PivotOffset = corps.CFrame:Inverse() * CFrame.new(corps.Position.X, 0, corps.Position.Z)
	m:SetAttribute("Espece", id)
	m:SetAttribute("Zone", ZONE)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
