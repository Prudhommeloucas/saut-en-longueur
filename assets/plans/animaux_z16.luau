--!nocheck
-- T-616 (partie animaux) : construit les 9 animaux de la zone 16 (Royaume des géants).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 16 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 15) : vraies proportions et vrais pelages,
-- du royaume des géants (armures d'acier, bannières rouges, couronnes et bordures d'or). Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés directement au sol, sans socle (choix de Loucas, 2026-12-09).
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 16

local S = 1 / 20
local NEON = Enum.Material.Neon
local OEIL, REFLET = "#1B1B22", "#FFFFFF"

-- p = { nom, fx, fw, pz, pw, haut, h, couleur (hex), matiere? } ; pc = centre du corps en profil
-- Arêtes arrondies en escalier (demande de KHALDI, 2026-12-09, comme la zone 1) : un bloc d'au moins 6 px
-- d'épaisseur devient trois blocs croisés (arêtes coupées de r) et un quatrième en retrait de r / 2, pour qu'une grande
-- taille (Colossal, Titan) ne montre pas un gros pavé. Le cœur garde le nom et toute la hauteur ; le Neon reste un cube.
-- inclinaison (p[10], radians, facultative) penche le haut du bloc vers l'avant (cous penchés, voir incline).
local function partie(modele: Model, pc: number, p)
	local w, h, d = p[3], p[7], p[5]
	local cf = CFrame.new((p[2] + w / 2 - 80) * S, (128 - (p[6] + h / 2)) * S, -((p[4] + d / 2) - pc) * S)
		* CFrame.Angles(-(p[10] or 0), 0, 0)
	local function bloc(nom, x, y, z)
		local part = Instance.new("Part")
		part.Name = nom
		part.Size = Vector3.new(x, y, z) * S
		part.CFrame = cf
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
	local m = math.min(w, h, d)
	local r = math.floor(m * 0.22 + 0.5)
	if p[9] == Enum.Material.Neon or m < 6 or r < 1 then
		return bloc(p[1], w, h, d)
	end
	local coeur = bloc(p[1], w - 2 * r, h, d - 2 * r)
	bloc(p[1] .. "_X", w, h - 2 * r, d - 2 * r)
	bloc(p[1] .. "_Z", w - 2 * r, h - 2 * r, d)
	if r >= 2 then
		bloc(p[1] .. "_R", w - r, h - r, d - r)
	end
	return coeur
end

-- Bloc penché le long d'un axe de profil A -> B ({ pz, hauteur au-dessus du sol }, en px de planche) : un cou en pente
-- au lieu d'une colonne ou d'un escalier de cubes. ep = épaisseur perpendiculaire à l'axe ; decal = décalage
-- perpendiculaire (+ vers la gorge, - vers la nuque) ; s0..s1 = portion de l'axe couverte (tout l'axe par défaut).
local function incline(liste, nom, fx, fw, A, B, ep, decal, s0, s1, couleur, matiere)
	local df, du = B[1] - A[1], B[2] - A[2]
	local long = math.sqrt(df * df + du * du)
	df, du = df / long, du / long
	s0, s1 = s0 or 0, s1 or long
	local s = (s0 + s1) / 2
	local f, u = A[1] + df * s + du * decal, A[2] + du * s - df * decal
	local L = s1 - s0
	table.insert(liste, { nom, fx, fw, f - ep / 2, ep, 128 - u - L / 2, L, couleur, matiere, math.atan2(df, du) })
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

-- 1. Pigeon messager (Commun) : un pigeon gris à gorge irisée, un message roulé attaché à la patte
do
	local C = { gris = "#8A90A0", gorge = "#5A8A7A", aile = "#A8B0C0", bande = "#3A3A48", bec = "#3A3A40" }
	C.cire, C.patte, C.papier, C.rouge, C.oeil = "#E8E0D8", "#D06070", "#F0E0C0", "#C83030", "#E87830"
	C.pierre, C.herbe = "#8A8A84", "#6AA84A"
	local l = {
		{ "Corps", 68, 24, 50, 32, 102, 22, C.gris },
		{ "Poitrail", 70, 20, 82, 2, 102, 16, C.gorge },
		{ "Cou", 71, 18, 72, 12, 92, 14, C.gorge },
		{ "Tete", 72, 16, 74, 14, 80, 14, C.gris },
		{ "Bec", 78, 4, 88, 6, 87, 3, C.bec },
		{ "Cire", 77, 6, 88, 3, 85, 2, C.cire },
		{ "AileG", 64, 4, 46, 30, 102, 16, C.aile },
		{ "BandeG1", 63, 1, 52, 3, 106, 10, C.bande },
		{ "BandeG2", 63, 1, 58, 3, 106, 10, C.bande },
		{ "AileD", 92, 4, 46, 30, 102, 16, C.aile },
		{ "BandeD1", 96, 1, 52, 3, 106, 10, C.bande },
		{ "BandeD2", 96, 1, 58, 3, 106, 10, C.bande },
		{ "Queue", 72, 16, 34, 18, 108, 6, C.gris },
		{ "QueueBout", 71, 18, 32, 4, 107, 8, C.bande },
		{ "PatteG", 73, 3, 64, 3, 124, 4, C.patte },
		{ "PatteD", 84, 3, 64, 3, 124, 4, C.patte },
		{ "Rouleau", 71, 7, 62, 6, 118, 5, C.papier },
		{ "Ruban", 70, 9, 64, 2, 119, 3, C.rouge },
	}
	yeux(l, 73, 83, 88, 84, 4, C.oeil)
	ANIMAUX.PigeonMessager = {
		rang = 1,
		rarete = "Commun",
		nom = "Pigeon messager",
		phrase = "Il porte les lettres du roi",
		parties = l,
	}
end

-- 2. Lapin écuyer (Commun) : un lapin assis, un casque d'acier trop grand et une petite cape rouge
do
	local C = { brun = "#A08060", clair = "#E0D0B8", rose = "#E8A0A8", acier = "#B8C0C8", rouge = "#C83030" }
	C.pierre, C.herbe = "#8A8A84", "#6AA84A"
	local l = {
		{ "Corps", 66, 28, 52, 30, 98, 30, C.brun },
		{ "Ventre", 70, 20, 82, 2, 104, 20, C.clair },
		{ "Cape", 64, 32, 50, 4, 96, 24, C.rouge },
		{ "Tete", 68, 24, 70, 20, 76, 22, C.brun },
		{ "Museau", 74, 12, 90, 4, 86, 8, C.clair },
		{ "Nez", 78, 4, 94, 1, 87, 3, C.rose },
		{ "Casque", 66, 28, 68, 24, 70, 12, C.acier },
		{ "Nasal", 78, 4, 92, 1, 76, 9, C.acier },
		{ "Plume", 77, 6, 76, 10, 56, 14, C.rouge },
		{ "OreilleG", 70, 6, 76, 4, 50, 21, C.brun },
		{ "OreilleGInt", 71, 4, 80, 1, 52, 16, C.rose },
		{ "OreilleD", 84, 6, 76, 4, 50, 21, C.brun },
		{ "OreilleDInt", 85, 4, 80, 1, 52, 16, C.rose },
		{ "PatteAvG", 72, 6, 80, 6, 122, 6, C.clair },
		{ "PatteAvD", 82, 6, 80, 6, 122, 6, C.clair },
		{ "CuisseG", 62, 8, 54, 20, 114, 14, C.brun },
		{ "PiedG", 61, 10, 62, 18, 126, 2, C.clair },
		{ "CuisseD", 90, 8, 54, 20, 114, 14, C.brun },
		{ "PiedD", 89, 10, 62, 18, 126, 2, C.clair },
		{ "Queue", 76, 8, 46, 5, 108, 8, C.clair },
	}
	yeux(l, 71, 85, 90, 82, 4)
	ANIMAUX.LapinEcuyer = {
		rang = 2,
		rarete = "Commun",
		nom = "Lapin écuyer",
		phrase = "Son casque est bien trop grand",
		parties = l,
	}
end

-- 3. Chèvre des remparts (Peu commun) : une chèvre blanche à cornes courbes, une couverture rouge bordée d'or
do
	local C = { blanc = "#E8E4DC", gris = "#B8B4AC", corne = "#8A7A60", sabot = "#3A3430", rouge = "#C83030" }
	C.dore, C.oeil, C.pierre, C.herbe = "#E8B830", "#C8A040", "#8A8A84", "#6AA84A"
	local l = {
		{ "Corps", 66, 28, 40, 50, 80, 24, C.blanc },
		{ "Couverture", 65, 30, 52, 24, 78, 18, C.rouge },
		{ "Bord", 64, 32, 51, 26, 94, 3, C.dore },
		{ "Cou", 70, 20, 84, 12, 64, 24, C.blanc },
		{ "Tete", 71, 18, 90, 14, 52, 16, C.blanc },
		{ "Museau", 73, 14, 104, 8, 58, 10, C.gris },
		{ "Nez", 75, 10, 112, 1, 59, 3, C.sabot },
		{ "Barbe", 76, 8, 104, 6, 68, 10, C.gris },
		{ "CorneG", 68, 5, 86, 6, 38, 16, C.corne },
		{ "CorneGBout", 66, 4, 80, 8, 36, 6, C.corne },
		{ "CorneD", 87, 5, 86, 6, 38, 16, C.corne },
		{ "CorneDBout", 90, 4, 80, 8, 36, 6, C.corne },
		{ "OreilleG", 62, 9, 94, 4, 54, 5, C.blanc },
		{ "OreilleD", 89, 9, 94, 4, 54, 5, C.blanc },
		{ "PatteAvG", 68, 6, 82, 6, 104, 20, C.blanc },
		{ "SabotAvG", 68, 6, 82, 7, 124, 4, C.sabot },
		{ "PatteAvD", 86, 6, 82, 6, 104, 20, C.blanc },
		{ "SabotAvD", 86, 6, 82, 7, 124, 4, C.sabot },
		{ "CuisseArG", 65, 9, 42, 14, 88, 20, C.blanc },
		{ "PatteArG", 68, 6, 44, 6, 104, 20, C.blanc },
		{ "SabotArG", 68, 6, 44, 7, 124, 4, C.sabot },
		{ "CuisseArD", 86, 9, 42, 14, 88, 20, C.blanc },
		{ "PatteArD", 86, 6, 44, 6, 104, 20, C.blanc },
		{ "SabotArD", 86, 6, 44, 7, 124, 4, C.sabot },
		{ "Queue", 76, 8, 36, 5, 78, 6, C.blanc },
	}
	yeux(l, 71, 85, 104, 54, 4, C.oeil)
	ANIMAUX.ChevreDesRemparts = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Chèvre des remparts",
		phrase = "Elle grimpe sur les remparts",
		parties = l,
	}
end

-- 4. Faucon royal (Peu commun) : un faucon perché sur un créneau, coiffé d'un chaperon rouge à plume d'or
do
	local C = { dos = "#5A5A64", creme = "#E8DCC8", barre = "#4A4038", bec = "#3A3A40", cire = "#E8C040" }
	C.rouge, C.dore, C.pierre, C.pierreF, C.herbe = "#C83030", "#E8B830", "#8A8A84", "#A8A8A0", "#6AA84A"
	local l = {
		{ "Creneau", 64, 32, 48, 34, 110, 18, C.pierreF },
		{ "CreneauHaut", 62, 36, 46, 38, 108, 3, C.pierre },
		{ "Corps", 70, 20, 56, 22, 76, 30, C.dos },
		{ "Poitrail", 72, 16, 78, 2, 80, 24, C.creme },
		{ "Barre1", 72, 16, 80, 1, 86, 2, C.barre },
		{ "Barre2", 72, 16, 80, 1, 94, 2, C.barre },
		{ "Tete", 71, 18, 68, 16, 58, 18, C.dos },
		{ "Chaperon", 70, 20, 67, 18, 54, 8, C.rouge },
		{ "PlumeChaperon", 78, 4, 74, 4, 46, 8, C.dore },
		{ "JoueG", 70, 1, 76, 6, 66, 8, C.creme },
		{ "JoueD", 89, 1, 76, 6, 66, 8, C.creme },
		{ "Bec", 77, 6, 84, 5, 66, 6, C.bec },
		{ "Cire", 76, 8, 84, 3, 64, 3, C.cire },
		{ "AileG", 66, 4, 50, 30, 74, 30, C.dos },
		{ "PointeAileG", 67, 2, 46, 8, 100, 10, C.barre },
		{ "AileD", 90, 4, 50, 30, 74, 30, C.dos },
		{ "PointeAileD", 91, 2, 46, 8, 100, 10, C.barre },
		{ "Queue", 74, 12, 40, 16, 98, 10, C.dos },
		{ "SerreG", 72, 6, 70, 8, 106, 2, C.cire },
		{ "SerreD", 82, 6, 70, 8, 106, 2, C.cire },
	}
	yeux(l, 72, 84, 84, 62, 4)
	ANIMAUX.FauconRoyal = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Faucon royal",
		phrase = "Il chasse pour le roi",
		parties = l,
	}
end

-- 5. Ours porte-bannière (Rare) : un ours brun assis qui tient la bannière rouge du royaume
do
	local C = { brun = "#6A4A32", clair = "#9A7A58", museau = "#B89A78", nez = "#2A2020", bois = "#7A5A3A" }
	C.rouge, C.dore, C.pierre, C.herbe = "#C83030", "#E8B830", "#8A8A84", "#6AA84A"
	local l = {
		{ "Corps", 62, 36, 48, 36, 88, 40, C.brun },
		{ "Ventre", 68, 24, 84, 2, 96, 26, C.clair },
		{ "Tete", 64, 32, 64, 26, 60, 30, C.brun },
		{ "Museau", 72, 16, 90, 8, 74, 12, C.museau },
		{ "Nez", 76, 8, 98, 1, 74, 4, C.nez },
		{ "OreilleG", 62, 10, 70, 6, 54, 10, C.brun },
		{ "OreilleGInt", 64, 6, 76, 1, 56, 6, C.clair },
		{ "OreilleD", 88, 10, 70, 6, 54, 10, C.brun },
		{ "OreilleDInt", 90, 6, 76, 1, 56, 6, C.clair },
		{ "BrasG", 58, 8, 72, 12, 94, 22, C.brun },
		{ "BrasD", 94, 10, 72, 12, 90, 20, C.brun },
		{ "PatteArG", 60, 14, 78, 20, 116, 12, C.brun },
		{ "PlanteG", 61, 12, 98, 1, 118, 8, C.clair },
		{ "PatteArD", 86, 14, 78, 20, 116, 12, C.brun },
		{ "PlanteD", 87, 12, 98, 1, 118, 8, C.clair },
		{ "Hampe", 104, 4, 80, 4, 30, 98, C.bois },
		{ "MainD", 100, 9, 78, 8, 92, 8, C.brun },
		{ "Pointe", 105, 2, 81, 2, 24, 6, C.dore },
		{ "Traverse", 96, 24, 81, 2, 32, 3, C.bois },
		{ "Banniere", 98, 20, 79, 2, 35, 30, C.rouge },
		{ "Embleme", 104, 8, 83, 1, 42, 10, C.dore },
	}
	yeux(l, 68, 84, 90, 68, 5)
	ANIMAUX.OursPorteBanniere = {
		rang = 5,
		rarete = "Rare",
		nom = "Ours porte-bannière",
		phrase = "Il porte la bannière du roi",
		parties = l,
	}
end

-- 6. Sanglier cuirassé (Rare) : un sanglier aux défenses blanches, une armure d'acier rivetée d'or sur le dos
do
	local C = { poil = "#5A4234", poilF = "#3E2E24", groin = "#C89080", defense = "#F0E8D8", acier = "#B8C0C8" }
	C.rouge, C.dore, C.sabot, C.pierre, C.herbe = "#C83030", "#E8B830", "#2A2018", "#8A8A84", "#6AA84A"
	local l = {
		{ "Corps", 64, 32, 40, 52, 78, 30, C.poil },
		{ "Criniere", 75, 10, 46, 44, 70, 8, C.poilF },
		{ "Housse", 62, 36, 54, 26, 88, 8, C.rouge },
		{ "Armure", 63, 34, 52, 30, 74, 15, C.acier },
		{ "RivetG1", 62, 1, 58, 3, 80, 3, C.dore },
		{ "RivetG2", 62, 1, 74, 3, 80, 3, C.dore },
		{ "RivetD1", 97, 1, 58, 3, 80, 3, C.dore },
		{ "RivetD2", 97, 1, 74, 3, 80, 3, C.dore },
		{ "Tete", 68, 24, 88, 18, 76, 24, C.poil },
		{ "Chanfrein", 72, 16, 90, 14, 72, 6, C.acier },
		{ "Pique", 78, 4, 98, 4, 66, 6, C.acier },
		{ "Groin", 72, 16, 106, 8, 88, 10, C.groin },
		{ "NarineG", 74, 4, 114, 1, 91, 4, C.poilF },
		{ "NarineD", 82, 4, 114, 1, 91, 4, C.poilF },
		{ "DefenseG", 69, 3, 108, 3, 82, 9, C.defense },
		{ "DefenseD", 88, 3, 108, 3, 82, 9, C.defense },
		{ "OreilleG", 64, 8, 92, 4, 70, 8, C.poil },
		{ "OreilleD", 88, 8, 92, 4, 70, 8, C.poil },
		{ "PatteAvG", 68, 8, 82, 8, 108, 16, C.poil },
		{ "SabotAvG", 68, 8, 82, 9, 124, 4, C.sabot },
		{ "PatteAvD", 84, 8, 82, 8, 108, 16, C.poil },
		{ "SabotAvD", 84, 8, 82, 9, 124, 4, C.sabot },
		{ "PatteArG", 68, 8, 44, 8, 108, 16, C.poil },
		{ "SabotArG", 68, 8, 44, 9, 124, 4, C.sabot },
		{ "PatteArD", 84, 8, 44, 8, 108, 16, C.poil },
		{ "SabotArD", 84, 8, 44, 9, 124, 4, C.sabot },
		{ "Queue", 78, 4, 36, 4, 80, 10, C.poilF },
	}
	yeux(l, 70, 86, 106, 82, 3)
	ANIMAUX.SanglierCuirasse = {
		rang = 6,
		rarete = "Rare",
		nom = "Sanglier cuirassé",
		phrase = "Son armure sonne quand il court",
		parties = l,
	}
end

-- 7. Cheval de joute (Épique) : un cheval bai sous un caparaçon rouge bordé d'or, chanfrein d'acier et plumet
do
	local C = { robe = "#7A4A2A", criniere = "#2A1C14", sabot = "#2A2420", selle = "#5A3A22", acier = "#B8C0C8" }
	C.rouge, C.dore, C.pierre, C.herbe = "#C83030", "#E8B830", "#8A8A84", "#6AA84A"
	local l = {
		{ "Corps", 64, 32, 36, 60, 70, 30, C.robe },
		{ "Caparacon", 62, 36, 38, 56, 74, 34, C.rouge },
		{ "Bord", 61, 38, 37, 58, 106, 3, C.dore },
		{ "EcuG", 60, 2, 60, 14, 80, 16, C.dore },
		{ "EcuD", 98, 2, 60, 14, 80, 16, C.dore },
		{ "Selle", 68, 24, 56, 18, 66, 6, C.selle },
		{ "Tete", 71, 18, 94, 16, 38, 16, C.robe },
		{ "Museau", 72, 16, 110, 14, 44, 12, C.robe },
		{ "Naseaux", 74, 12, 124, 1, 48, 4, C.criniere },
		{ "Chanfrein", 70, 20, 96, 16, 36, 6, C.acier },
		{ "Plumet", 77, 6, 98, 6, 20, 16, C.rouge },
		{ "PlumetBout", 76, 8, 97, 8, 16, 6, C.dore },
		{ "OreilleG", 70, 6, 98, 4, 30, 8, C.robe },
		{ "OreilleD", 88, 6, 98, 4, 30, 8, C.robe },
		{ "PatteAvG", 66, 8, 84, 8, 108, 16, C.robe },
		{ "SabotAvG", 66, 8, 84, 9, 124, 4, C.sabot },
		{ "PatteAvD", 86, 8, 84, 8, 108, 16, C.robe },
		{ "SabotAvD", 86, 8, 84, 9, 124, 4, C.sabot },
		{ "PatteArG", 66, 8, 40, 8, 108, 16, C.robe },
		{ "SabotArG", 66, 8, 40, 9, 124, 4, C.sabot },
		{ "PatteArD", 86, 8, 40, 8, 108, 16, C.robe },
		{ "SabotArD", 86, 8, 40, 9, 124, 4, C.sabot },
		{ "Queue", 74, 12, 30, 8, 72, 30, C.criniere },
	}
	yeux(l, 70, 86, 110, 46, 4)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 86, 52 }, { 102, 82 }
	incline(l, "Cou", 70, 20, A, B, 16, 0, nil, nil, C.robe)
	incline(l, "CouBase", 69, 22, A, B, 20, 0, 0, 10, C.robe)
	incline(l, "Criniere", 74, 12, A, B, 8, -11, 0, 38, C.criniere)
	ANIMAUX.ChevalDeJoute = {
		rang = 7,
		rarete = "Epique",
		nom = "Cheval de joute",
		phrase = "Il charge comme un chevalier",
		parties = l,
	}
end

-- 8. Aigle à deux têtes (Mythique) : l'aigle noir des blasons, deux têtes couronnées d'or et un écu rouge sur la poitrine
do
	local C = { plume = "#3A3030", poitrail = "#5A4A40", dore = "#E8B830", rouge = "#C83030", serre = "#3A3A40" }
	C.joyau, C.oeil, C.pierre, C.herbe = "#E83040", "#E8A020", "#8A8A84", "#6AA84A"
	local l = {
		{ "Corps", 66, 28, 56, 26, 72, 34, C.plume },
		{ "Poitrail", 68, 24, 82, 2, 76, 26, C.poitrail },
		{ "Ecu", 74, 12, 84, 1, 80, 14, C.rouge },
		{ "EcuBande", 78, 4, 85, 1, 82, 10, C.dore },
		{ "CouG", 64, 10, 62, 12, 58, 16, C.plume },
		{ "TeteG", 58, 14, 62, 18, 46, 14, C.plume },
		{ "BecG", 60, 6, 80, 6, 52, 5, C.dore },
		{ "CouronneG", 58, 14, 64, 14, 40, 6, C.dore },
		{ "CouronneGP1", 58, 4, 64, 14, 36, 4, C.dore },
		{ "CouronneGP2", 68, 4, 64, 14, 36, 4, C.dore },
		{ "JoyauG", 63, 4, 78, 1, 41, 4, C.joyau, NEON },
		{ "OeilGG", 59, 3, 78, 3, 50, 3, C.oeil },
		{ "OeilGD", 68, 3, 78, 3, 50, 3, C.oeil },
		{ "CouD", 86, 10, 62, 12, 58, 16, C.plume },
		{ "TeteD", 88, 14, 62, 18, 46, 14, C.plume },
		{ "BecD", 94, 6, 80, 6, 52, 5, C.dore },
		{ "CouronneD", 88, 14, 64, 14, 40, 6, C.dore },
		{ "CouronneDP1", 98, 4, 64, 14, 36, 4, C.dore },
		{ "CouronneDP2", 88, 4, 64, 14, 36, 4, C.dore },
		{ "JoyauD", 93, 4, 78, 1, 41, 4, C.joyau, NEON },
		{ "OeilDG", 89, 3, 78, 3, 50, 3, C.oeil },
		{ "OeilDD", 98, 3, 78, 3, 50, 3, C.oeil },
		{ "AileG1", 48, 18, 58, 22, 62, 14, C.plume },
		{ "AileG2", 38, 22, 56, 22, 50, 14, C.plume },
		{ "AileG3", 32, 18, 54, 20, 38, 14, C.plume },
		{ "AileGBord", 31, 20, 53, 22, 36, 3, C.dore },
		{ "AileD1", 94, 18, 58, 22, 62, 14, C.plume },
		{ "AileD2", 100, 22, 56, 22, 50, 14, C.plume },
		{ "AileD3", 110, 18, 54, 20, 38, 14, C.plume },
		{ "AileDBord", 109, 20, 53, 22, 36, 3, C.dore },
		{ "PatteG", 70, 6, 70, 6, 106, 20, C.dore },
		{ "SerreG", 68, 10, 70, 10, 126, 2, C.serre },
		{ "PatteD", 84, 6, 70, 6, 106, 20, C.dore },
		{ "SerreD", 82, 10, 70, 10, 126, 2, C.serre },
		{ "Queue", 72, 16, 44, 14, 98, 16, C.plume },
		{ "QueueBout", 71, 18, 42, 4, 110, 8, C.dore },
	}
	ANIMAUX.AigleADeuxTetes = {
		rang = 8,
		rarete = "Mythique",
		nom = "Aigle à deux têtes",
		phrase = "Deux têtes pour garder le royaume",
		parties = l,
	}
end

-- 9. Éléphant de guerre (Secret) : un éléphant géant sous un caparaçon rouge, une tour de pierre crénelée sur le dos
do
	local C = { peau = "#8A8A8C", peauF = "#6A6A6E", defense = "#F0E8D8", rose = "#C89A9A", rouge = "#C83030" }
	C.dore, C.bois, C.tour, C.sombre = "#E8B830", "#7A5A3A", "#A8A49C", "#3A3230"
	C.pierre, C.herbe = "#8A8A84", "#6AA84A"
	local l = {
		{ "Corps", 52, 56, 36, 62, 66, 42, C.peau },
		{ "Caparacon", 50, 60, 40, 54, 70, 26, C.rouge },
		{ "Bord", 49, 62, 39, 56, 94, 4, C.dore },
		{ "Tete", 58, 44, 94, 20, 54, 34, C.peau },
		{ "OreilleG", 40, 14, 92, 6, 54, 32, C.peau },
		{ "OreilleGInt", 41, 12, 98, 1, 58, 24, C.rose },
		{ "OreilleD", 106, 14, 92, 6, 54, 32, C.peau },
		{ "OreilleDInt", 107, 12, 98, 1, 58, 24, C.rose },
		{ "Trompe1", 72, 16, 114, 10, 80, 20, C.peau },
		{ "Trompe2", 74, 12, 118, 8, 100, 20, C.peau },
		{ "Trompe3", 75, 10, 120, 8, 120, 6, C.peauF },
		{ "DefenseG", 64, 4, 112, 14, 90, 4, C.defense },
		{ "DefenseGBout", 64, 4, 124, 4, 84, 6, C.defense },
		{ "DefenseD", 92, 4, 112, 14, 90, 4, C.defense },
		{ "DefenseDBout", 92, 4, 124, 4, 84, 6, C.defense },
		{ "TourBase", 56, 48, 46, 42, 56, 12, C.bois },
		{ "Tour", 58, 44, 48, 38, 30, 26, C.tour },
		{ "Creneau1", 56, 8, 46, 42, 24, 6, C.tour },
		{ "Creneau2", 76, 8, 46, 42, 24, 6, C.tour },
		{ "Creneau3", 96, 8, 46, 42, 24, 6, C.tour },
		{ "Fenetre", 74, 12, 86, 1, 38, 10, C.sombre },
		{ "Mat", 79, 2, 66, 2, 12, 12, C.bois },
		{ "Drapeau", 81, 14, 66, 1, 12, 8, C.rouge },
		{ "PatteAvG", 56, 14, 84, 14, 108, 20, C.peau },
		{ "OngleAvG", 56, 14, 98, 1, 124, 4, C.defense },
		{ "PatteAvD", 90, 14, 84, 14, 108, 20, C.peau },
		{ "OngleAvD", 90, 14, 98, 1, 124, 4, C.defense },
		{ "PatteArG", 56, 14, 40, 14, 108, 20, C.peau },
		{ "PatteArD", 90, 14, 40, 14, 108, 20, C.peau },
		{ "Queue", 78, 4, 32, 4, 74, 24, C.peauF },
	}
	yeux(l, 64, 90, 114, 68, 5)
	ANIMAUX.ElephantDeGuerre = {
		rang = 0,
		rarete = "Secret",
		nom = "Éléphant de guerre",
		phrase = "Il porte une tour sur son dos",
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
