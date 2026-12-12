--!nocheck
-- Animaux de la zone 3 (Banquise), anatomie naturelle, même style que zone_02.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 3 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47). Repère : x = côté, y = hauteur, f = avant (voir 00_outils.luau).

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local NEON, METAL, NOIR, BLANC = A.NEON, A.METAL, A.NOIR, A.BLANC
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Tête de canidé (renard, loup) dans le repère T : crâne, joues, museau long, truffe
local function teteCanide(an, T, C, long)
	long = long or 1
	dans(an, "Tete", T, 0, 0, 0, 5.4, 4.6, 5.0, C.poil)
	dans(an, "Joues", T, 0, -1.0, 0.4, 6.2, 2.6, 3.4, C.ventre)
	dans(an, "Museau", T, 0, -1.2, 2.6 + long, 2.6, 2.0, 2.4 + long * 2, C.ventre)
	dans(an, "Nez", T, 0, -0.4, 3.85 + long * 2, 1.1, 0.8, 0.4, C.nez or NOIR, { cube = true })
	dans(an, "Bouche", T, 0, -2.25, 3.0 + long, 0.3, 0.3, 1.6 + long * 2, A.nuance(C.ventre, -0.4), { cube = true })
	A.yeux(an, T, 1.7, 0.7, 2.45, C.oeil or 1.1, C.yeux)
end

-- Flocon : croix de trois branches (Neon) dans le repère R, taille t
local function flocon(an, nom, R, x, y, f, t, couleur)
	for i = 0, 2 do
		dans(an, nom .. i, R, x, y, f, t * 0.22, t, t * 0.16, couleur, { matiere = NEON, cube = true, rot = rot(0, 0, i * 60) })
	end
end

-- 1. Manchot (Commun) : écharpe rayée, toujours frileux
ajouter("Manchot", 1, "Commun", function(an)
	local noir, plume, orange, rouge = c("#2B2F3A"), c("#EEF2F8"), c("#FF9A3C"), c("#E64545")
	bloc(an, "Corps", v(0, 4.8, 0), 6.4, 7.0, 5.6, noir)
	bloc(an, "Poitrine", v(0, 8.4, 0.1), 5.2, 2.6, 4.6, noir)
	bloc(an, "Ventre", v(0, 4.8, 2.0), 5.2, 6.2, 3.4, plume)
	for _, s in COTES do
		-- ailerons collés au corps, pointe vers l'arrière
		chaine(
			an,
			"Aile" .. s[1],
			{ v(s[2] * 3.0, 8.0, 0.2), v(s[2] * 3.5, 5.6, -0.4), v(s[2] * 3.4, 3.4, -1.2) },
			{ 0.7, 0.6, 0.5 },
			{ 2.4, 1.8, 1.0 },
			noir,
			{ cote = Vector3.xAxis }
		)
		-- pieds palmés orange posés devant
		bloc(an, "Pied" .. s[1], v(s[2] * 1.3, 0.8, 1.4), 1.8, 1.6, 2.8, orange)
	end
	chaine(an, "Queue", { v(0, 2.0, -2.2), v(0, 0.8, -3.6) }, { 2.0, 1.2 }, { 0.6, 0.5 }, noir, { cote = Vector3.xAxis })
	local T = A.repere(v(0, 11.0, 0.4), 4)
	dans(an, "Tete", T, 0, 0, 0, 4.8, 4.2, 4.4, noir)
	dans(an, "Visage", T, 0, -0.7, 1.6, 3.4, 2.2, 1.6, plume)
	chaine(an, "Bec", { p(T, 0, -0.3, 2.3), p(T, 0, -0.6, 4.4) }, { 1.3, 0.6 }, { 0.9, 0.5 }, orange)
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 1.3, -1.0, 2.5, 0.7, 0.5, 0.2, c("#FFB0B8"), { cube = true })
	end
	A.yeux(an, T, 1.0, 0.25, 2.75, 0.85)
	-- écharpe rouge à raies blanches, un pan qui pend devant
	bloc(an, "Echarpe", v(0, 9.0, 0.2), 6.2, 1.4, 5.4, rouge)
	for i = 1, 2 do
		bloc(an, "EcharpeRaie" .. i, v(0, 9.0, 0.2), 6.4, 0.3, 5.6, plume, { cube = true, rot = rot(0, (i - 1.5) * 50) })
	end
	chaine(
		an,
		"EcharpePan",
		{ v(1.4, 8.6, 2.8), v(1.8, 6.6, 3.2), v(1.9, 5.0, 3.0) },
		{ 1.4, 1.3, 1.3 },
		{ 0.35, 0.35, 0.35 },
		rouge
	)
	bloc(an, "EcharpeFrange", v(1.9, 4.6, 3.0), 1.4, 0.5, 0.4, plume, { cube = true })
end)

-- 2. Phoque (Commun) : une balle toujours en équilibre
ajouter("Phoque", 2, "Commun", function(an)
	local gris, clair, tache, rouge = c("#D9DEE6"), c("#F2F5F9"), c("#AEB6C2"), c("#E64545")
	bloc(an, "Corps", v(0, 3.0, 0), 6.0, 5.0, 8.4, gris)
	bloc(an, "Poitrail", v(0, 4.6, 3.6), 5.2, 5.6, 4.0, clair, { rot = rot(25) })
	-- arrière qui s'affine jusqu'aux nageoires
	chaine(an, "Arriere", { v(0, 2.6, -3.6), v(0, 1.8, -7.0), v(0, 1.0, -9.6) }, { 5.2, 3.6, 2.0 }, { 4.2, 2.8, 1.4 }, gris)
	for _, s in COTES do
		bloc(an, "QueueNag" .. s[1], v(s[2] * 1.3, 0.6, -10.8), 2.4, 0.6, 2.4, tache, { rot = rot(0, s[2] * 30) })
		chaine(
			an,
			"NageoireAv" .. s[1],
			{ v(s[2] * 2.8, 3.0, 3.0), v(s[2] * 4.0, 1.0, 4.0), v(s[2] * 4.4, 0.3, 5.0) },
			{ 2.0, 1.6, 1.2 },
			{ 0.8, 0.6, 0.5 },
			tache,
			{ cote = Vector3.zAxis }
		)
		bloc(an, "Tache" .. s[1], v(s[2] * 2.95, 3.6, -1.2), 0.3, 1.2, 1.6, tache, { cube = true })
	end
	bloc(an, "TacheDos", v(0, 5.55, -1.0), 1.8, 0.3, 1.4, tache, { cube = true })
	-- tête levée vers la balle
	local T = A.repere(v(0, 8.4, 5.4), 28)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 4.0, 4.2, gris)
	dans(an, "Museau", T, 0, -0.7, 2.45, 3.1, 2.0, 1.6, clair)
	dans(an, "Nez", T, 0, 0.2, 3.25, 1.0, 0.7, 0.3, NOIR, { cube = true })
	for _, s in COTES do
		for i = 1, 2 do
			dans(
				an,
				"Moustache" .. s[1] .. i,
				T,
				s[2] * 2.0,
				-0.4 - i * 0.4,
				2.6,
				2.0,
				0.12,
				0.12,
				c("#9AA3AF"),
				{ cube = true, rot = rot(0, 0, s[2] * (i * 12 - 18)) }
			)
		end
	end
	A.yeux(an, T, 1.55, 0.6, 1.4, 1.2)
	-- balle de plage rouge, blanche et bleue en équilibre sur le nez
	local B = A.repere(p(T, 0, 0.4, 3.0), 0)
	dans(an, "Balle", B, 0, 1.4, 0, 2.8, 2.8, 2.8, rouge)
	dans(an, "BalleRaie", B, 0, 1.4, 0, 2.9, 2.9, 0.8, BLANC, { cube = true })
	dans(an, "BalleRaie2", B, 0, 1.4, 0, 0.8, 2.9, 2.9, c("#4FA3FF"), { cube = true })
	dans(an, "BalleHaut", B, 0, 2.85, 0, 0.9, 0.3, 0.9, c("#FFD84A"), { cube = true })
end)

-- 3. Lièvre arctique (Peu commun) : bonnet tricoté à pompon
ajouter("LievreArctique", 3, "PeuCommun", function(an)
	local blanc, ombre, rose, noir = c("#F0F5FB"), c("#DDE5EF"), c("#FFB6C8"), c("#3A3F4A")
	local bleu, bleuF = c("#4FA3FF"), c("#2F7FD9")
	bloc(an, "Corps", v(0, 5.2, -0.4), 5.4, 5.6, 7.0, blanc, { rot = rot(20) })
	bloc(an, "Ventre", v(0, 4.6, 1.6), 4.4, 4.4, 3.2, ombre, { rot = rot(20) })
	for _, s in COTES do
		-- grosses cuisses, très grands pieds arrière à plat
		bloc(an, "Cuisse" .. s[1], v(s[2] * 2.6, 3.4, -1.8), 1.8, 4.4, 5.0, blanc, { rot = rot(15) })
		bloc(an, "PiedAr" .. s[1], v(s[2] * 2.6, 0.4, 0.2), 1.6, 0.8, 5.6, ombre)
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.4, 4.4, 2.6, blanc, { ep = 1.0, couleurPied = ombre })
	end
	bloc(an, "Queue", v(0, 4.4, -4.4), 1.8, 1.8, 1.6, BLANC)
	local T = A.repere(v(0, 9.4, 2.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 4.2, 3.8, 4.4, blanc)
	dans(an, "Museau", T, 0, -0.7, 2.4, 2.6, 1.8, 1.4, ombre)
	dans(an, "Nez", T, 0, -0.1, 3.2, 0.8, 0.6, 0.3, rose, { cube = true })
	dans(an, "Dents", T, 0, -1.7, 3.0, 0.8, 0.6, 0.2, BLANC, { cube = true })
	for _, s in COTES do
		-- longues oreilles qui traversent le bonnet, bout noir
		local base, haut = p(T, s[2] * 1.0, 1.6, -0.8), p(T, s[2] * 1.8, 7.0, -1.8)
		chaine(an, "Oreille" .. s[1], { base, haut }, { 1.6, 1.3 }, { 0.6, 0.5 }, blanc)
		chaine(
			an,
			"OreilleInt" .. s[1],
			{ p(T, s[2] * 1.05, 3.0, -0.75), p(T, s[2] * 1.7, 6.0, -1.5) },
			{ 0.9, 0.7 },
			{ 0.25, 0.25 },
			rose
		)
		bloc(an, "OreilleBout" .. s[1], haut + v(s[2] * 0.1, 0.4, -0.1), 1.3, 1.0, 0.6, noir, { rot = rot(-12, 0, -s[2] * 8) })
		for i = 1, 2 do
			dans(
				an,
				"Moustache" .. s[1] .. i,
				T,
				s[2] * 2.0,
				-0.5 - i * 0.35,
				2.5,
				1.8,
				0.12,
				0.12,
				c("#BEC8D4"),
				{ cube = true, rot = rot(0, 0, s[2] * (i * 12 - 18)) }
			)
		end
	end
	A.yeux(an, T, 1.75, 0.5, 1.5, 1.15)
	-- bonnet tricoté bleu, bord retourné, flocon, pompon
	dans(an, "Bonnet", T, 0, 2.3, -0.3, 4.0, 1.6, 4.0, bleu)
	dans(an, "BonnetBord", T, 0, 1.6, -0.3, 4.5, 0.8, 4.5, bleuF)
	dans(an, "Pompon", T, 0, 3.6, -0.3, 1.6, 1.6, 1.6, BLANC)
	flocon(an, "BonnetFlocon", T, 0, 2.4, 1.72, 1.0, BLANC)
end)

-- 4. Renard polaire (Peu commun) : une barrette flocon de neige
ajouter("RenardPolaire", 4, "PeuCommun", function(an)
	local C = { poil = c("#F4F7FB"), ventre = c("#FFFFFF"), nez = c("#2B2B33"), oeil = 0.8 }
	local ombre, rose, cyan = c("#DCE3EE"), c("#FFC7D6"), c("#6EE7FF")
	bloc(an, "Corps", v(0, 6.4, 0), 5.0, 4.6, 9.0, C.poil)
	bloc(an, "Poitrine", v(0, 6.4, 3.6), 4.6, 5.0, 3.0, C.ventre)
	bloc(an, "OmbreDos", v(0, 8.65, -0.4), 3.6, 0.4, 6.0, ombre, { cube = true })
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.7, 5.2, 3.4, C.poil, { ep = 1.2, couleurPied = ombre })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.8, 5.8, -3.2, C.poil, { ep = 1.3, cuisse = 1.5, couleurPied = ombre })
	end
	-- grosse queue touffue qui s'enroule sur le côté
	local q = A.courbe(v(0, 7.2, -4.4), v(1.0, 6.6, -9.0), v(4.6, 3.6, -9.6), v(5.6, 2.2, -5.0), 5)
	chaine(an, "Queue", q, { 2.0, 3.2, 3.8, 3.8, 3.2, 2.4 }, { 2.0, 3.0, 3.4, 3.4, 3.0, 2.2 }, C.poil)
	bloc(an, "QueueBout", v(5.6, 2.0, -4.6), 2.2, 2.0, 1.6, ombre)
	chaine(an, "Cou", { v(0, 7.4, 3.8), v(0, 8.8, 5.0) }, { 3.4, 3.0 }, { 3.2, 2.8 }, C.poil)
	local T = A.repere(v(0, 10.4, 5.8), -4)
	teteCanide(an, T, C, 0.5)
	for _, s in COTES do
		-- petites oreilles rondes (gardent la chaleur)
		dans(an, "Oreille" .. s[1], T, s[2] * 1.7, 2.9, -0.8, 1.8, 1.8, 0.8, C.poil, { rot = rot(-10, 0, s[2] * 15) })
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.7, 2.8, -0.3, 1.1, 1.1, 0.2, rose, { rot = rot(-10, 0, s[2] * 15), cube = true })
		dans(an, "TouffeJoue" .. s[1], T, s[2] * 3.2, -1.4, 0.0, 0.8, 1.6, 1.8, C.poil, { rot = rot(0, 0, s[2] * 25) })
	end
	-- barrette flocon cyan sur l'oreille droite
	flocon(an, "Barrette", T, 2.0, 2.7, -0.4, 1.5, cyan)
	dans(an, "BarretteCoeur", T, 2.0, 2.7, -0.25, 0.45, 0.45, 0.2, BLANC, { matiere = NEON, cube = true })
end)

-- 5. Morse (Rare) : moustache de grand-père
ajouter("Morse", 5, "Rare", function(an)
	local brun, fonce, ventre = c("#B98A6E"), c("#93664D"), c("#CFA58A")
	local moust, defense = c("#E3C3A4"), c("#FFF6DC")
	bloc(an, "Corps", v(0, 5.2, -1.0), 10.0, 8.4, 11.0, brun)
	bloc(an, "Poitrail", v(0, 6.4, 4.0), 9.0, 9.6, 5.0, brun)
	bloc(an, "Ventre", v(0, 2.2, 0.8), 8.6, 2.4, 11.0, ventre)
	for i = 1, 3 do
		bloc(an, "Pli" .. i, v(0, 9.4 - i * 0.2, 1.4 - i * 2.4), 8.0 - i * 0.6, 0.5, 0.6, fonce, { cube = true })
	end
	chaine(an, "Arriere", { v(0, 4.2, -6.0), v(0, 2.6, -9.6) }, { 7.6, 4.6 }, { 6.2, 3.4 }, brun)
	for _, s in COTES do
		-- nageoires avant en appui, nageoires arrière tournées vers l'avant
		chaine(
			an,
			"NageoireAv" .. s[1],
			{ v(s[2] * 4.4, 5.0, 4.4), v(s[2] * 5.8, 2.0, 5.6), v(s[2] * 6.4, 0.4, 6.8) },
			{ 3.0, 2.6, 2.2 },
			{ 1.4, 1.1, 0.9 },
			fonce,
			{ cote = Vector3.zAxis }
		)
		bloc(an, "NageoireAr" .. s[1], v(s[2] * 2.0, 1.0, -10.0), 3.0, 1.0, 3.4, fonce, { rot = rot(0, s[2] * 35) })
	end
	local T = A.repere(v(0, 12.0, 6.6), -6)
	dans(an, "Tete", T, 0, 0, 0, 7.4, 5.8, 5.6, brun)
	dans(an, "Front", T, 0, 2.2, -0.4, 5.8, 1.8, 4.6, brun)
	-- grosse moustache blanche de grand-père, picots foncés
	dans(an, "Moustache", T, 0, -1.8, 3.2, 7.4, 2.4, 2.4, moust)
	for _, s in COTES do
		dans(an, "MoustacheBout" .. s[1], T, s[2] * 4.1, -2.5, 3.0, 1.6, 1.6, 1.8, moust, { rot = rot(0, 0, s[2] * 25) })
		for i = 1, 2 do
			dans(an, "Point" .. s[1] .. i, T, s[2] * (0.9 + i * 1.0), -1.5 - i * 0.4, 4.42, 0.3, 0.3, 0.2, fonce, { cube = true })
		end
		-- défenses qui descendent sous la moustache
		chaine(
			an,
			"Defense" .. s[1],
			{ p(T, s[2] * 1.6, -2.6, 3.4), p(T, s[2] * 1.8, -6.6, 4.0), p(T, s[2] * 1.7, -8.2, 4.8) },
			{ 1.0, 0.8, 0.5 },
			{ 1.0, 0.8, 0.5 },
			defense
		)
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.6, 1.85, 2.85, 1.8, 0.5, 0.4, moust, { cube = true, rot = rot(0, 0, -s[2] * 12) })
	end
	dans(an, "Nez", T, 0, -0.8, 4.4, 2.0, 0.8, 0.4, c("#5A3A2A"), { cube = true })
	A.yeux(an, T, 1.6, 1.15, 2.95, 0.85)
	-- petites lunettes rondes dorées sur le bout du nez
	local or_ = c("#E8C04A")
	for _, s in COTES do
		dans(an, "Lunette" .. s[1], T, s[2] * 1.6, 0.1, 2.85, 1.5, 0.9, 0.15, or_, { cube = true, matiere = METAL })
		dans(an, "Verre" .. s[1], T, s[2] * 1.6, 0.1, 2.9, 1.1, 0.55, 0.12, c("#CFEFFF"), { cube = true, matiere = NEON })
	end
	dans(an, "LunettePont", T, 0, 0.25, 2.85, 1.8, 0.2, 0.15, or_, { cube = true, matiere = METAL })
end)

-- 6. Loup blanc (Rare) : pendentif lune autour du cou
ajouter("LoupBlanc", 6, "Rare", function(an)
	local C = { poil = c("#E6EBF2"), ventre = c("#F8FAFD"), nez = c("#2B2B33"), oeil = 0.8 }
	local gris, rose, lune = c("#B8C2CF"), c("#FFC7D6"), c("#FFE58A")
	bloc(an, "Corps", v(0, 10.0, -0.4), 6.4, 5.6, 13.0, C.poil)
	bloc(an, "Poitrine", v(0, 10.0, 5.2), 6.0, 6.8, 4.0, C.ventre)
	bloc(an, "Dos", v(0, 12.9, -1.2), 4.6, 0.6, 8.4, gris)
	-- collerette de fourrure autour du cou
	bloc(an, "Collerette", v(0, 11.6, 6.0), 7.2, 5.6, 3.6, C.poil, { rot = rot(-20) })
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.0, 8.6, 5.4, C.poil, { ep = 1.7, couleurPied = gris })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 2.1, 9.6, -5.0, C.poil, { ep = 1.8, cuisse = 1.6, couleurPied = gris })
		bloc(an, "CollerettePointe" .. s[1], v(s[2] * 3.4, 10.0, 6.2), 1.2, 2.6, 2.0, C.poil, { rot = rot(0, 0, s[2] * 20) })
	end
	-- queue touffue tenue basse
	local q = A.courbe(v(0, 11.6, -6.8), v(0, 10.4, -9.4), v(0, 7.8, -10.8), v(0, 5.6, -11.6), 4)
	chaine(an, "Queue", q, { 1.8, 2.8, 3.2, 3.0, 2.4 }, { 1.8, 2.8, 3.2, 3.0, 2.4 }, C.poil)
	bloc(an, "QueueBout", v(0, 4.8, -11.9), 2.0, 1.6, 1.8, gris)
	chaine(an, "Cou", { v(0, 11.6, 6.0), v(0, 14.2, 7.8) }, { 4.2, 3.6 }, { 4.0, 3.4 }, C.poil)
	local T = A.repere(v(0, 16.0, 8.8), -6)
	teteCanide(an, T, C, 1.0)
	for _, s in COTES do
		-- oreilles pointues dressées
		local base, haut = p(T, s[2] * 1.7, 2.0, -0.8), p(T, s[2] * 2.3, 4.6, -1.1)
		chaine(an, "Oreille" .. s[1], { base, (base + haut) / 2, haut }, { 3.0, 1.8, 0.5 }, { 0.9, 0.8, 0.6 }, C.poil)
		chaine(
			an,
			"OreilleInt" .. s[1],
			{ p(T, s[2] * 1.7, 2.4, -0.3), p(T, s[2] * 2.0, 3.8, -0.65) },
			{ 1.8, 0.5 },
			{ 0.3, 0.3 },
			rose
		)
		dans(an, "TacheYeux" .. s[1], T, s[2] * 1.75, 1.35, 2.5, 1.4, 0.3, 0.3, gris, { cube = true })
	end
	-- collier fin et pendentif en croissant de lune qui luit
	bloc(an, "Collier", v(0, 12.6, 7.4), 4.6, 0.5, 3.6, c("#4F6A8F"), { rot = rot(-35) })
	bloc(an, "Pendentif", v(0, 10.7, 8.85), 1.6, 1.8, 0.4, lune, { matiere = NEON, cube = true })
	bloc(an, "PendentifCreux", v(0.45, 11.0, 8.95), 1.0, 1.4, 0.45, C.ventre, { cube = true })
end)

-- 7. Ours polaire (Épique) : jamais sans son chocolat chaud
ajouter("OursPolaire", 7, "Epique", function(an)
	local blanc, ombre, nez, rouge = c("#F6F9FC"), c("#DDE5EE"), c("#2B2B33"), c("#E64545")
	local choco, tasse = c("#6B3E26"), c("#FFFFFF")
	-- assis sur son derrière, la tasse tenue à deux pattes contre le ventre
	bloc(an, "Corps", v(0, 8.4, -0.6), 10.0, 11.0, 9.0, blanc, { rot = rot(-8) })
	bloc(an, "Ventre", v(0, 7.4, 3.2), 7.6, 8.0, 2.4, ombre, { rot = rot(-8) })
	bloc(an, "Assise", v(0, 3.0, -0.4), 11.0, 4.4, 10.0, blanc)
	for _, s in COTES do
		-- jambes allongées devant, plantes de pied vers l'avant
		chaine(an, "Jambe" .. s[1], { v(s[2] * 3.4, 3.0, 1.0), v(s[2] * 3.6, 2.2, 6.0) }, { 4.0, 3.4 }, { 4.2, 3.6 }, blanc)
		bloc(an, "Pied" .. s[1], v(s[2] * 3.6, 2.6, 6.6), 3.4, 4.4, 1.6, blanc)
		bloc(an, "Coussinet" .. s[1], v(s[2] * 3.6, 2.4, 7.45), 2.2, 2.2, 0.3, nez, { cube = true })
		for i = 1, 3 do
			bloc(
				an,
				"Griffe" .. s[1] .. i,
				v(s[2] * (2.6 + i * 0.5), 4.4, 7.45),
				0.4,
				0.6,
				0.3,
				c("#9696A5"),
				{ cube = true }
			)
		end
		-- bras qui ramènent les pattes autour de la tasse
		chaine(
			an,
			"Bras" .. s[1],
			{ v(s[2] * 4.6, 11.6, 0.6), v(s[2] * 4.4, 8.4, 3.4), v(s[2] * 2.0, 8.6, 5.4) },
			{ 3.0, 2.6, 2.4 },
			{ 3.2, 2.8, 2.4 },
			blanc
		)
	end
	-- tasse rouge à cœur blanc, chocolat et guimauves
	bloc(an, "Tasse", v(0, 9.0, 6.0), 3.0, 3.2, 3.0, rouge)
	bloc(an, "TasseRaie", v(0, 10.3, 6.0), 3.15, 0.4, 3.15, tasse, { cube = true })
	bloc(an, "TasseCoeur", v(0, 8.7, 7.55), 1.0, 1.0, 0.2, tasse, { cube = true, rot = rot(0, 0, 45) })
	bloc(an, "Chocolat", v(0, 10.55, 6.0), 2.6, 0.3, 2.6, choco, { cube = true })
	bloc(an, "Guimauve", v(-0.5, 10.95, 5.6), 0.9, 0.7, 0.9, c("#FFE4EC"), { cube = true })
	bloc(an, "Guimauve2", v(0.6, 10.9, 6.4), 0.8, 0.6, 0.8, BLANC, { cube = true })
	local T = A.repere(v(0, 16.2, 0.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 6.6, 5.6, 5.8, blanc)
	dans(an, "Museau", T, 0, -1.2, 3.4, 3.4, 2.6, 2.4, ombre)
	dans(an, "Nez", T, 0, -0.3, 4.65, 1.6, 1.0, 0.4, nez, { cube = true })
	dans(an, "Bouche", T, 0, -2.2, 4.4, 1.4, 0.3, 0.6, nez, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.6, 3.0, -0.6, 1.8, 1.6, 1.2, blanc)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 2.6, 2.9, 0.1, 1.0, 0.9, 0.2, c("#FFC7D6"), { cube = true })
	end
	A.yeux(an, T, 1.9, 0.6, 2.95, 1.1)
	-- écharpe rouge
	bloc(an, "Echarpe", v(0, 13.6, 0.4), 8.6, 1.6, 7.6, rouge, { rot = rot(-8) })
	bloc(an, "EcharpeRaie", v(0, 13.6, 0.4), 8.8, 0.4, 7.8, BLANC, { rot = rot(-8), cube = true })
	chaine(
		an,
		"EcharpePan",
		{ v(-2.4, 13.0, 4.2), v(-3.0, 10.6, 4.6), v(-3.2, 8.4, 4.4) },
		{ 1.8, 1.7, 1.7 },
		{ 0.45, 0.45, 0.45 },
		rouge
	)
	bloc(an, "Queue", v(0, 2.6, -5.6), 1.8, 1.6, 1.0, blanc)
end)

-- 8. Orque (Mythique) : couronne de glace
ajouter("Orque", 8, "Mythique", function(an)
	local noir, blanc, gris = c("#232838"), c("#F2F6FA"), c("#5E6678")
	local glace, cyan = c("#DFF3FF"), c("#6EE7FF")
	-- couchée sur le ventre, la queue relevée en arc
	bloc(an, "Corps", v(0, 5.0, 0), 9.0, 8.0, 12.0, noir)
	bloc(an, "Ventre", v(0, 1.8, 1.6), 7.4, 2.4, 12.0, blanc)
	bloc(an, "Selle", v(0, 9.05, -3.0), 5.0, 0.3, 4.0, gris, { cube = true })
	chaine(an, "Avant", { v(0, 5.0, 5.0), v(0, 4.4, 9.4), v(0, 3.6, 12.0) }, { 8.4, 7.0, 5.0 }, { 7.6, 6.4, 4.6 }, noir)
	bloc(an, "Menton", v(0, 1.8, 9.4), 6.0, 1.8, 5.4, blanc)
	local q = A.courbe(v(0, 5.0, -5.0), v(0, 4.0, -10.0), v(0, 5.0, -14.0), v(0, 9.0, -16.0), 5)
	chaine(an, "Queue", q, A.degrade(8.0, 2.4, 5), A.degrade(7.0, 2.0, 5), noir)
	for _, s in COTES do
		bloc(an, "NageoireQueue" .. s[1], v(s[2] * 2.6, 9.4, -16.0), 5.0, 0.8, 2.8, noir, { rot = rot(-30, s[2] * 20, s[2] * 10) })
		-- grandes nageoires pectorales arrondies, posées au sol
		bloc(an, "Nageoire" .. s[1], v(s[2] * 6.0, 1.0, 4.0), 5.0, 0.9, 4.0, noir, { rot = rot(0, s[2] * 30, -s[2] * 10) })
		-- tache blanche derrière l'œil et sur le flanc
		bloc(an, "Tache" .. s[1], v(s[2] * 3.7, 6.4, 8.0), 0.6, 1.8, 3.2, blanc, { cube = true, rot = rot(15) })
		bloc(an, "TacheFlanc" .. s[1], v(s[2] * 4.55, 3.4, -4.4), 0.3, 2.6, 4.0, blanc, { cube = true, rot = rot(-15) })
		bloc(an, "Joue" .. s[1], v(s[2] * 3.25, 3.2, 11.0), 0.3, 0.8, 1.2, c("#FF8FAB"), { cube = true })
	end
	-- grande dorsale
	chaine(an, "Dorsale", { v(0, 8.6, -0.4), v(0, 13.0, -2.2), v(0, 16.0, -3.8) }, { 1.0, 0.8, 0.5 }, { 4.6, 2.6, 1.0 }, noir)
	local T = A.repere(v(0, 4.6, 10.0), 0)
	A.yeux(an, T, 3.05, 1.2, 0.6, 1.0)
	dans(an, "Sourire", T, 0, -1.4, 2.2, 4.4, 0.3, 1.6, gris, { cube = true })
	-- couronne de glace sur le front, pointes et gemmes qui luisent
	local K = A.repere(v(0, 8.6, 7.0), -8)
	dans(an, "Couronne", K, 0, 0, 0, 5.0, 1.2, 4.0, glace, { cube = true })
	for i = -2, 2 do
		local h = 2.4 - math.abs(i) * 0.5
		dans(an, "CouronnePointe" .. (i + 3), K, i * 1.0, 0.6 + h / 2, 1.6, 0.7, h, 0.7, cyan, { matiere = NEON, cube = true })
	end
	dans(an, "CouronneGemme", K, 0, 0.1, 2.05, 0.9, 0.9, 0.2, c("#FF8FAB"), { matiere = NEON, cube = true, rot = rot(0, 0, 45) })
end)

-- 9. Yéti (Secret) : fait de neige d'étoiles
ajouter("Yeti", 0, "Secret", function(an)
	local indigo, indigoC, visage = c("#3A3F8A"), c("#4A50A8"), c("#BFD0FF")
	local cyan, cyanC, violet = c("#6EE7FF"), c("#BFF6FF"), c("#B98CF0")
	bloc(an, "Corps", v(0, 12.4, 0), 11.0, 11.0, 7.6, indigo)
	bloc(an, "Ventre", v(0, 11.6, 3.0), 7.6, 8.0, 2.4, indigoC)
	bloc(an, "Epaules", v(0, 16.4, -0.4), 13.0, 3.6, 7.0, indigo)
	for _, s in COTES do
		-- jambes courtes et larges
		chaine(an, "Jambe" .. s[1], { v(s[2] * 3.0, 8.0, 0), v(s[2] * 3.2, 4.0, 0.8), v(s[2] * 3.2, 1.6, 0.4) }, { 4.0, 3.4, 3.0 }, { 4.2, 3.6, 3.2 }, indigo)
		bloc(an, "Pied" .. s[1], v(s[2] * 3.2, 0.8, 1.4), 3.6, 1.6, 5.2, indigoC)
		for i = 1, 2 do
			bloc(an, "Griffe" .. s[1] .. i, v(s[2] * (2.2 + i * 1.2), 0.5, 4.2), 0.6, 0.5, 0.8, cyanC, { cube = true })
		end
		-- longs bras qui pendent jusqu'aux genoux
		chaine(
			an,
			"Bras" .. s[1],
			{ v(s[2] * 6.4, 16.4, 0), v(s[2] * 7.6, 11.2, 0.8), v(s[2] * 7.4, 6.4, 2.0) },
			{ 3.4, 3.0, 2.6 },
			{ 3.6, 3.2, 2.8 },
			indigo
		)
		bloc(an, "Main" .. s[1], v(s[2] * 7.4, 5.0, 2.4), 3.0, 2.8, 3.0, visage)
	end
	local T = A.repere(v(0, 21.0, 0.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 7.2, 6.0, 6.4, indigo)
	dans(an, "Toupet", T, 0, 3.4, 0.2, 4.4, 1.6, 4.4, indigoC)
	dans(an, "Visage", T, 0, -0.6, 2.6, 5.4, 4.0, 1.6, visage)
	dans(an, "Nez", T, 0, 0.0, 3.55, 1.2, 0.9, 0.4, violet, { cube = true })
	dans(an, "Bouche", T, 0, -1.7, 3.45, 3.0, 0.5, 0.2, indigo, { cube = true })
	for _, s in COTES do
		dans(an, "Croc" .. s[1], T, s[2] * 1.0, -1.25, 3.5, 0.5, 0.5, 0.2, BLANC, { cube = true })
		-- cornes de glace qui remontent
		chaine(
			an,
			"Corne" .. s[1],
			{ p(T, s[2] * 3.2, 2.0, -0.4), p(T, s[2] * 5.0, 3.4, -0.6), p(T, s[2] * 5.4, 6.0, -0.8) },
			{ 1.4, 1.0, 0.5 },
			{ 1.4, 1.0, 0.5 },
			cyanC
		)
		dans(an, "Joue" .. s[1], T, s[2] * 1.9, -1.0, 3.45, 0.9, 0.5, 0.2, violet, { cube = true })
	end
	A.yeux(an, T, 1.3, 0.6, 3.45, 1.0, cyan)
	-- neige d'étoiles : petites étoiles qui luisent partout sur la fourrure
	local etoiles = {
		{ -4.2, 14.0, 3.82 },
		{ 3.6, 9.6, 3.82 },
		{ 1.2, 15.2, 3.82 },
		{ -2.4, 8.4, 4.22 },
		{ 5.52, 13.0, -1.0 },
		{ -5.52, 10.4, 1.4 },
		{ 5.0, 18.22, -2.0 },
		{ -5.0, 18.22, 1.6 },
	}
	for i, e in etoiles do
		bloc(an, "Etoile" .. i, v(e[1], e[2], e[3]), 0.7, 0.7, 0.7, i % 3 == 0 and violet or cyan, {
			matiere = NEON,
			cube = true,
			rot = rot(0, 0, 45),
		})
	end
	bloc(an, "CoeurVentre", v(0, 11.2, 4.25), 1.2, 1.2, 0.2, cyanC, { matiere = NEON, cube = true, rot = rot(0, 0, 45) })
end)

if _G.AnimVers then
	return A.zone(3, ANIMAUX, _G.AnimVers)
end
return A.zone(3, ANIMAUX)
