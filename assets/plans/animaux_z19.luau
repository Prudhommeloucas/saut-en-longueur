--!nocheck
-- T-619 (partie animaux) : construit les 9 animaux de la zone 19 (Planètes).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 19 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 18) : vraies proportions et vrais pelages,
-- aux couleurs d'une planète chacun (Mars rouille, bandes de Jupiter, nuages jaunes de Vénus, anneaux de Saturne, bleu de Neptune,
-- traînée de comète), lueurs en Neon. Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés sur un socle de roche rouge de Mars couvert de poussière, avec un petit galet d'astéroïde, qui fait partie
-- du modèle. L'orque flotte au-dessus.
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 19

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

-- 1. Gerboise de Mars (Commun) : une gerboise couleur sable rouge, grands pieds, grandes oreilles, touffe de queue orange
do
	local C = { pelage = "#D8A878", clair = "#F0DCC0", rose = "#E0A8A0", orange = "#FFA040" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.sol },
		{ "Poussiere", 56, 48, 38, 62, 118, 3, C.poussiere },
		{ "Galet", 92, 8, 84, 8, 113, 5, C.galet },
		{ "Corps", 70, 20, 56, 24, 92, 20, C.pelage },
		{ "Ventre", 74, 12, 80, 2, 98, 12, C.clair },
		{ "Tete", 70, 20, 74, 18, 78, 18, C.pelage },
		{ "Museau", 75, 10, 92, 4, 88, 6, C.clair },
		{ "Nez", 78, 4, 96, 1, 89, 2, C.rose },
		{ "OreilleG", 68, 6, 78, 4, 58, 22, C.pelage },
		{ "OreilleGInt", 69, 4, 82, 1, 60, 18, C.rose },
		{ "OreilleD", 86, 6, 78, 4, 58, 22, C.pelage },
		{ "OreilleDInt", 87, 4, 82, 1, 60, 18, C.rose },
		{ "CuisseG", 64, 8, 58, 18, 98, 14, C.pelage },
		{ "CuisseD", 88, 8, 58, 18, 98, 14, C.pelage },
		{ "JambeG", 65, 4, 58, 4, 112, 4, C.pelage },
		{ "JambeD", 91, 4, 58, 4, 112, 4, C.pelage },
		{ "PiedG", 64, 6, 58, 26, 116, 2, C.clair },
		{ "PiedD", 90, 6, 58, 26, 116, 2, C.clair },
		{ "BrasG", 74, 4, 82, 4, 104, 6, C.clair },
		{ "BrasD", 82, 4, 82, 4, 104, 6, C.clair },
		{ "Queue", 78, 4, 20, 36, 102, 3, C.pelage },
		{ "QueueTouffe", 76, 8, 14, 8, 98, 8, C.orange, NEON },
	}
	yeux(l, 72, 84, 92, 82, 4)
	ANIMAUX.GerboiseDeMars = {
		rang = 1,
		rarete = "Commun",
		nom = "Gerboise de Mars",
		phrase = "Elle bondit sur le sable rouge",
		parties = l,
	}
end

-- 2. Escargot planète (Commun) : un escargot mauve pâle dont la coquille est une petite planète à bandes et à anneau
do
	local C = { peau = "#C8B8D8", claire = "#E0D4EC", coquille = "#D89858", bande = "#B86838", anneau = "#FFE0A0" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.sol },
		{ "Poussiere", 56, 48, 38, 62, 118, 3, C.poussiere },
		{ "Galet", 58, 8, 88, 8, 113, 5, C.galet },
		{ "Corps", 66, 28, 40, 56, 108, 10, C.peau },
		{ "Tete", 70, 20, 82, 16, 84, 24, C.peau },
		{ "CorneG", 72, 3, 92, 3, 68, 16, C.peau },
		{ "BoutCorneG", 71, 5, 91, 5, 64, 5, C.claire },
		{ "CorneD", 85, 3, 92, 3, 68, 16, C.peau },
		{ "BoutCorneD", 84, 5, 91, 5, 64, 5, C.claire },
		{ "Coquille", 62, 36, 38, 40, 66, 42, C.coquille },
		{ "Bande1", 61, 38, 37, 42, 78, 6, C.bande },
		{ "Bande2", 61, 38, 37, 42, 94, 5, C.bande },
		{ "Anneau", 54, 52, 46, 24, 85, 3, C.anneau, NEON },
	}
	yeux(l, 72, 84, 98, 90, 4)
	ANIMAUX.EscargotPlanete = {
		rang = 2,
		rarete = "Commun",
		nom = "Escargot planète",
		phrase = "Il porte sa planète sur le dos",
		parties = l,
	}
end

-- 3. Tatou comète (Peu commun) : un tatou à carapace gris-bleu d'astéroïde, avec une traînée de comète qui luit
do
	local C = { carapace = "#8A8CA8", bande = "#6A6C88", peau = "#C8A890", sombre = "#3A3440", cyan = "#80F0FF" }
	C.blanc, C.sol, C.poussiere, C.galet = "#E0FAFF", "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Socle", 50, 60, 26, 84, 120, 8, C.sol },
		{ "Poussiere", 52, 56, 28, 80, 118, 3, C.poussiere },
		{ "Galet", 56, 8, 96, 8, 113, 5, C.galet },
		{ "Corps", 64, 32, 46, 44, 84, 26, C.carapace },
		{ "Bande1", 63, 34, 56, 3, 83, 27, C.bande },
		{ "Bande2", 63, 34, 66, 3, 83, 27, C.bande },
		{ "Bande3", 63, 34, 76, 3, 83, 27, C.bande },
		{ "Tete", 72, 16, 88, 14, 94, 12, C.peau },
		{ "Museau", 75, 10, 102, 6, 98, 7, C.peau },
		{ "Nez", 77, 6, 108, 1, 99, 3, C.sombre },
		{ "OreilleG", 72, 4, 92, 4, 88, 7, C.peau },
		{ "OreilleD", 84, 4, 92, 4, 88, 7, C.peau },
		{ "PatteAvG", 66, 6, 80, 6, 110, 8, C.peau },
		{ "PatteAvD", 88, 6, 80, 6, 110, 8, C.peau },
		{ "PatteArG", 66, 6, 50, 6, 110, 8, C.peau },
		{ "PatteArD", 88, 6, 50, 6, 110, 8, C.peau },
		{ "Queue", 76, 8, 34, 14, 100, 6, C.carapace },
		{ "Trainee1", 70, 20, 36, 14, 80, 10, C.cyan, NEON },
		{ "Trainee2", 73, 14, 22, 16, 76, 8, C.cyan, NEON },
		{ "Trainee3", 76, 8, 10, 14, 72, 6, C.blanc, NEON },
	}
	yeux(l, 73, 84, 102, 96, 3)
	ANIMAUX.TatouComete = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Tatou comète",
		phrase = "Il roule comme une comète",
		parties = l,
	}
end

-- 4. Chameau de Mars (Peu commun) : un chameau rouille à deux bosses, la poussière orange de Mars luit sur ses bosses
do
	local C = { pelage = "#B85A3A", clair = "#D88A68", sombre = "#5A2A1A", orange = "#FFA040" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Socle", 46, 68, 14, 112, 120, 8, C.sol },
		{ "Poussiere", 48, 64, 16, 108, 118, 3, C.poussiere },
		{ "Galet", 100, 8, 110, 8, 113, 5, C.galet },
		{ "Corps", 64, 32, 40, 52, 62, 26, C.pelage },
		{ "BosseAv", 68, 24, 70, 16, 50, 14, C.pelage },
		{ "BosseAr", 68, 24, 44, 16, 50, 14, C.pelage },
		{ "LueurAv", 74, 12, 74, 8, 49, 2, C.orange, NEON },
		{ "LueurAr", 74, 12, 48, 8, 49, 2, C.orange, NEON },
		{ "Cou", 72, 16, 86, 14, 46, 26, C.pelage },
		{ "Tete", 70, 20, 92, 18, 34, 16, C.pelage },
		{ "Museau", 72, 16, 110, 8, 40, 10, C.clair },
		{ "Nez", 76, 8, 118, 1, 42, 2, C.sombre },
		{ "OreilleG", 70, 4, 94, 4, 30, 6, C.pelage },
		{ "OreilleD", 86, 4, 94, 4, 30, 6, C.pelage },
		{ "PatteAvG", 66, 8, 82, 8, 88, 30, C.pelage },
		{ "PatteAvD", 86, 8, 82, 8, 88, 30, C.pelage },
		{ "PatteArG", 66, 8, 44, 8, 88, 30, C.pelage },
		{ "PatteArD", 86, 8, 44, 8, 88, 30, C.pelage },
		{ "SabotAvG", 65, 10, 81, 10, 114, 4, C.sombre },
		{ "SabotAvD", 85, 10, 81, 10, 114, 4, C.sombre },
		{ "SabotArG", 65, 10, 43, 10, 114, 4, C.sombre },
		{ "SabotArD", 85, 10, 43, 10, 114, 4, C.sombre },
		{ "Queue", 78, 4, 34, 6, 66, 18, C.pelage },
		{ "QueueTouffe", 77, 6, 33, 7, 82, 6, C.sombre },
	}
	yeux(l, 71, 85, 110, 38, 4)
	ANIMAUX.ChameauDeMars = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Chameau de Mars",
		phrase = "Ses bosses gardent l'eau de Mars",
		parties = l,
	}
end

-- 5. Caméléon de Jupiter (Rare) : un caméléon crème à bandes orange et brunes, la grande tache rouge sur les flancs
do
	local C = { creme = "#F0D8B0", orange = "#D88848", brun = "#A05A30", rouge = "#C83A2A", oeil = "#E8B060" }
	C.sombre, C.vif, C.sol, C.poussiere, C.galet = "#2A1A14", "#FF9A40", "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Socle", 50, 60, 26, 84, 120, 8, C.sol },
		{ "Poussiere", 52, 56, 28, 80, 118, 3, C.poussiere },
		{ "Galet", 98, 8, 98, 8, 113, 5, C.galet },
		{ "Corps", 66, 28, 46, 48, 80, 26, C.creme },
		{ "Bande1", 65, 30, 45, 50, 86, 4, C.orange },
		{ "Bande2", 65, 30, 45, 50, 96, 4, C.brun },
		{ "Crete", 76, 8, 48, 44, 76, 5, C.vif, NEON },
		{ "TacheG", 64, 1, 64, 10, 89, 6, C.rouge },
		{ "TacheD", 95, 1, 64, 10, 89, 6, C.rouge },
		{ "Tete", 68, 24, 92, 22, 78, 22, C.creme },
		{ "Casque", 72, 16, 90, 16, 70, 10, C.orange },
		{ "Bouche", 70, 20, 114, 1, 94, 2, C.sombre },
		{ "PatteAvG", 64, 6, 84, 6, 104, 14, C.creme },
		{ "PatteAvD", 90, 6, 84, 6, 104, 14, C.creme },
		{ "PatteArG", 64, 6, 50, 6, 104, 14, C.creme },
		{ "PatteArD", 90, 6, 50, 6, 104, 14, C.creme },
		{ "Queue1", 76, 8, 34, 14, 96, 6, C.creme },
		{ "Queue2", 76, 8, 26, 8, 96, 18, C.orange },
		{ "Queue3", 76, 8, 34, 6, 108, 6, C.brun },
	}
	yeux(l, 66, 86, 110, 82, 8, C.oeil)
	ANIMAUX.CameleonDeJupiter = {
		rang = 5,
		rarete = "Rare",
		nom = "Caméléon de Jupiter",
		phrase = "Il a la tempête de Jupiter sur le dos",
		parties = l,
	}
end

-- 6. Flamant de Vénus (Rare) : un flamant rose orangé sur une patte, le bout des ailes jaune comme les nuages de Vénus
do
	local C = { rose = "#F0A0A8", fonce = "#E07888", bec = "#F0E0D0", noir = "#2A2028", jaune = "#FFE080" }
	C.patte, C.sol, C.poussiere, C.galet = "#E89098", "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Socle", 50, 60, 26, 84, 120, 8, C.sol },
		{ "Poussiere", 52, 56, 28, 80, 118, 3, C.poussiere },
		{ "Galet", 56, 8, 40, 8, 113, 5, C.galet },
		{ "Corps", 64, 32, 50, 40, 58, 22, C.rose },
		{ "AileG", 62, 4, 52, 34, 60, 16, C.fonce },
		{ "AileD", 94, 4, 52, 34, 60, 16, C.fonce },
		{ "PlumeG", 61, 4, 50, 8, 62, 10, C.jaune, NEON },
		{ "PlumeD", 95, 4, 50, 8, 62, 10, C.jaune, NEON },
		{ "Queue", 70, 20, 42, 10, 60, 10, C.fonce },
		{ "Cou1", 76, 8, 84, 8, 40, 22, C.rose },
		{ "Cou2", 76, 8, 90, 8, 26, 16, C.rose },
		{ "Tete", 74, 12, 90, 16, 16, 12, C.rose },
		{ "Bec", 76, 8, 106, 8, 20, 6, C.bec },
		{ "BoutBec", 76, 8, 110, 5, 25, 6, C.noir },
		{ "Jambe", 78, 4, 68, 4, 80, 38, C.patte },
		{ "PatteRepliee", 82, 4, 60, 12, 92, 4, C.patte },
		{ "Pied", 76, 8, 66, 10, 116, 2, C.patte },
	}
	yeux(l, 74, 83, 106, 19, 3)
	ANIMAUX.FlamantDeVenus = {
		rang = 6,
		rarete = "Rare",
		nom = "Flamant de Vénus",
		phrase = "Il dort sur une patte dans les nuages de Vénus",
		parties = l,
	}
end

-- 7. Lémurien des anneaux (Épique) : un maki gris au masque noir, sa longue queue dressée a les anneaux de Saturne
do
	local C = { gris = "#9A9AA8", clair = "#E8E8F0", noir = "#2A2A34", oeil = "#FFA020", anneau = "#FFD870" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Socle", 50, 60, 26, 84, 120, 8, C.sol },
		{ "Poussiere", 52, 56, 28, 80, 118, 3, C.poussiere },
		{ "Galet", 98, 8, 40, 8, 113, 5, C.galet },
		{ "Corps", 66, 28, 52, 34, 76, 28, C.gris },
		{ "Ventre", 70, 20, 86, 2, 82, 20, C.clair },
		{ "Tete", 68, 24, 76, 22, 54, 22, C.gris },
		{ "Visage", 70, 20, 98, 1, 58, 16, C.clair },
		{ "MasqueG", 70, 9, 99, 1, 60, 8, C.noir },
		{ "MasqueD", 81, 9, 99, 1, 60, 8, C.noir },
		{ "Museau", 75, 10, 98, 8, 66, 8, C.clair },
		{ "Nez", 77, 6, 106, 1, 67, 3, C.noir },
		{ "OreilleG", 66, 6, 80, 4, 48, 10, C.gris },
		{ "OreilleD", 92, 6, 80, 4, 48, 10, C.gris },
		{ "BrasG", 66, 6, 80, 6, 84, 22, C.gris },
		{ "BrasD", 88, 6, 80, 6, 84, 22, C.gris },
		{ "PiedG", 66, 8, 74, 16, 112, 6, C.gris },
		{ "PiedD", 86, 8, 74, 16, 112, 6, C.gris },
		{ "QueueBase", 76, 8, 40, 14, 96, 8, C.gris },
		{ "Queue1", 76, 8, 34, 8, 88, 10, C.noir },
		{ "Queue2", 76, 8, 34, 8, 78, 10, C.clair },
		{ "Queue3", 76, 8, 34, 8, 68, 10, C.noir },
		{ "Queue4", 76, 8, 34, 8, 58, 10, C.clair },
		{ "Queue5", 76, 8, 34, 8, 48, 10, C.noir },
		{ "Queue6", 76, 8, 34, 8, 38, 10, C.clair },
		{ "QueueBout", 76, 8, 38, 10, 30, 8, C.noir },
		{ "Anneau1", 74, 12, 32, 12, 70, 2, C.anneau, NEON },
		{ "Anneau2", 74, 12, 32, 12, 50, 2, C.anneau, NEON },
	}
	yeux(l, 72, 83, 101, 62, 5, C.oeil)
	ANIMAUX.LemurienDesAnneaux = {
		rang = 7,
		rarete = "Epique",
		nom = "Lémurien des anneaux",
		phrase = "Sa queue a les anneaux de Saturne",
		parties = l,
	}
end

-- 8. Orque de Neptune (Mythique) : une orque bleu nuit et blanche qui flotte, ceinte d'un anneau de glace qui luit
do
	local C = { bleu = "#1E2E6A", blanc = "#F0F4FF", cyan = "#80E8FF" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Socle", 42, 76, 14, 122, 120, 8, C.sol },
		{ "Poussiere", 44, 72, 16, 118, 118, 3, C.poussiere },
		{ "Galet", 100, 10, 120, 10, 113, 5, C.galet },
		{ "Corps", 62, 36, 36, 72, 62, 30, C.bleu },
		{ "Ventre", 68, 24, 50, 60, 91, 2, C.blanc },
		{ "Tete", 64, 32, 108, 18, 66, 24, C.bleu },
		{ "Machoire", 66, 28, 108, 20, 86, 6, C.blanc },
		{ "TacheOeilG", 63, 1, 110, 10, 70, 5, C.blanc },
		{ "TacheOeilD", 96, 1, 110, 10, 70, 5, C.blanc },
		{ "Aileron", 78, 4, 70, 14, 38, 26, C.bleu },
		{ "AileronHaut", 78, 4, 66, 8, 30, 10, C.bleu },
		{ "NageoireG", 54, 10, 88, 14, 84, 5, C.bleu },
		{ "NageoireD", 96, 10, 88, 14, 84, 5, C.bleu },
		{ "Queue", 70, 20, 18, 20, 70, 14, C.bleu },
		{ "Caudale", 56, 48, 10, 10, 72, 5, C.bleu },
		{ "AnneauGlace", 61, 38, 76, 3, 61, 32, C.cyan, NEON },
		{ "Cristal1", 76, 8, 58, 6, 60, 3, C.cyan, NEON },
		{ "Cristal2", 76, 8, 90, 6, 60, 3, C.cyan, NEON },
	}
	yeux(l, 66, 90, 126, 74, 4)
	ANIMAUX.OrqueDeNeptune = {
		rang = 8,
		rarete = "Mythique",
		nom = "Orque de Neptune",
		phrase = "Elle nage dans les vents glacés de Neptune",
		parties = l,
	}
end

-- 9. Pieuvre de Saturne (Secret) : une pieuvre géante couleur sable à bandes, un anneau qui luit autour de la tête
-- et une petite lune qui tourne autour
do
	local C = { peau = "#D8A860", bande = "#B8783A", clair = "#F0D8A8", anneau = "#FFE8A0", ventouse = "#F0C8A0" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Socle", 42, 76, 14, 122, 120, 8, C.sol },
		{ "Poussiere", 44, 72, 16, 118, 118, 3, C.poussiere },
		{ "Galet", 50, 10, 20, 10, 113, 5, C.galet },
		{ "Corps", 58, 44, 52, 44, 40, 44, C.peau },
		{ "Sommet", 64, 32, 58, 32, 32, 9, C.peau },
		{ "Bande1", 57, 46, 51, 46, 52, 6, C.bande },
		{ "Bande2", 57, 46, 51, 46, 66, 5, C.bande },
		{ "Anneau", 34, 92, 46, 56, 60, 3, C.anneau, NEON },
		{ "Lune", 108, 8, 80, 8, 44, 8, C.clair, NEON },
		{ "Jupe", 60, 40, 56, 36, 84, 26, C.peau },
		{ "TentAvG", 60, 8, 90, 30, 110, 7, C.peau },
		{ "TentAvD", 92, 8, 90, 30, 110, 7, C.peau },
		{ "BoutAvG", 60, 8, 118, 6, 102, 8, C.peau },
		{ "BoutAvD", 92, 8, 118, 6, 102, 8, C.peau },
		{ "VentouseG", 61, 6, 124, 1, 104, 4, C.ventouse },
		{ "VentouseD", 93, 6, 124, 1, 104, 4, C.ventouse },
		{ "TentLatG", 44, 20, 70, 8, 110, 7, C.peau },
		{ "TentLatD", 96, 20, 70, 8, 110, 7, C.peau },
		{ "TentArG", 58, 10, 26, 30, 110, 7, C.peau },
		{ "TentArD", 92, 10, 26, 30, 110, 7, C.peau },
	}
	yeux(l, 64, 88, 98, 70, 8)
	ANIMAUX.PieuvreDeSaturne = {
		rang = 0,
		rarete = "Secret",
		nom = "Pieuvre de Saturne",
		phrase = "Ses huit bras tournent autour de Saturne",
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
