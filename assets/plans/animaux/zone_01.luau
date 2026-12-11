--!nocheck
-- Animaux de la zone 1 (Plaine), anatomie naturelle (demande de KHALDI, 2026-12-10). Après 00_outils.luau.
-- Remplace les 9 modèles de la zone 1 dans ReplicatedStorage.Assets.Animaux (ou range-les dans _G.AnimVers).
-- Repère : x = côté, y = hauteur, f = avant (voir 00_outils.luau). Unités libres : la hauteur finale vient du rang.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local NEON, METAL, NOIR, BLANC = A.NEON, A.METAL, A.NOIR, A.BLANC
local c = A.c

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Lapin assis (lapin et lapin cornu) : grosses cuisses, longs pieds à plat, dos arrondi, tête haute
local function lapinAssis(an, C)
	bloc(an, "Corps", v(0, 7.5, -1.5), 7.6, 8.6, 10, C.poil, { rot = rot(22) })
	bloc(an, "Croupe", v(0, 5.4, -4.2), 8.8, 8.2, 8.2, C.poil)
	bloc(an, "Poitrine", v(0, 9.6, 2.4), 6.6, 7.6, 5.6, C.ventre, { rot = rot(18) })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 3.7, 4.4, -3.4), 2.6, 6.0, 7.0, C.poil, { rot = rot(20) })
		bloc(an, "PiedAr" .. s[1], v(s[2] * 3.4, 0.75, -0.6), 2.3, 1.5, 7.8, C.pied)
		chaine(
			an,
			"PatteAv" .. s[1],
			{ v(s[2] * 1.7, 7.6, 3.2), v(s[2] * 1.7, 3.6, 4.2), v(s[2] * 1.7, 0.9, 4.8) },
			{ 1.9, 1.5, 1.4 },
			{ 2.1, 1.6, 1.4 },
			C.poil
		)
		bloc(an, "PiedAv" .. s[1], v(s[2] * 1.7, 0.55, 5.3), 1.6, 1.1, 2.4, C.pied)
	end
	bloc(an, "Queue", v(0, 5.2, -9.4), 3.1, 3.1, 2.4, C.queue, C.queueMat and { matiere = C.queueMat } or nil)
	local T = A.repere(v(0, 14.6, 5.2), -8)
	dans(an, "Tete", T, 0, 0, 0, 6.2, 5.8, 6.6, C.poil)
	dans(an, "Museau", T, 0, -1.4, 3.3, 4.6, 3.4, 2.6, C.poil)
	dans(
		an,
		"Nez",
		T,
		0,
		-0.4,
		4.75,
		1.3,
		0.9,
		0.5,
		C.nez,
		C.nezMat and { matiere = C.nezMat, cube = true } or { cube = true }
	)
	dans(an, "Bouche", T, 0, -2.2, 4.7, 0.4, 1.2, 0.4, A.nuance(C.poil, -0.35), { cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		-- oreilles dressées, un peu écartées et couchées vers l'arrière
		local base, haut = p(T, s[2] * 1.5, 2.4, -1.6), p(T, s[2] * 2.3, 11, -3.6)
		chaine(
			an,
			"Oreille" .. s[1],
			{ base, (base + haut) / 2 + v(s[2] * 0.2, 0, 0), haut },
			{ 2.2, 2.4, 1.6 },
			{ 1.0, 0.9, 0.8 },
			C.poil
		)
		chaine(
			an,
			"OreilleInt" .. s[1],
			{ p(T, s[2] * 1.55, 3.4, -1.3), p(T, s[2] * 2.2, 9.6, -2.95) },
			{ 1.1, 0.8 },
			{ 0.5, 0.4 },
			C.oreille,
			C.oreilleMat and { matiere = C.oreilleMat } or nil
		)
		for i = 1, 2 do
			dans(
				an,
				"Moustache" .. s[1] .. i,
				T,
				s[2] * 3.2,
				-1.6 - i * 0.5,
				3.8,
				2.4,
				0.14,
				0.14,
				C.moustache,
				{ cube = true, matiere = C.moustacheMat, rot = rot(0, 0, s[2] * (i * 12 - 18)) }
			)
		end
	end
	A.yeux(an, T, 3.1, 0.9, 1.6, 1.35, C.yeux)
	return T
end

-- 1. Poussin (Commun) : à peine sorti de sa coquille, qui traîne à côté de lui
ajouter("Poussin", 1, "Commun", function(an)
	local j, o, bec = c("#FFD84A"), c("#F2B92E"), c("#FF9A3C")
	bloc(an, "Corps", v(0, 4.4, -0.2), 5.6, 5, 6.6, j, { rot = rot(14) })
	bloc(an, "Ventre", v(0, 3.6, 1.2), 4.6, 3.6, 4.4, c("#FFEC96"), { rot = rot(14) })
	bloc(an, "QueuePlumes", v(0, 5, -3.6), 2.2, 1.4, 1.6, o, { rot = rot(35) })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		bloc(an, "Aile" .. s[1], v(s[2] * 2.85, 4.7, -0.6), 0.9, 2.6, 3.6, o, { rot = rot(-18) })
		bloc(an, "AilePointe" .. s[1], v(s[2] * 2.8, 4.1, -2.4), 0.7, 1.4, 1.6, o, { rot = rot(-30) })
		chaine(
			an,
			"Patte" .. s[1],
			{ v(s[2] * 1.2, 2.5, 0.4), v(s[2] * 1.2, 0.35, 0.6) },
			{ 0.5, 0.45 },
			{ 0.5, 0.45 },
			bec
		)
		for i, a in { -28, 0, 28 } do
			bloc(
				an,
				"Orteil" .. s[1] .. i,
				v(s[2] * 1.2 + math.sin(math.rad(a)) * 0.6, 0.2, 1.15),
				0.32,
				0.4,
				1.3,
				bec,
				{ rot = rot(0, -a), cube = true }
			)
		end
		bloc(an, "Ergot" .. s[1], v(s[2] * 1.2, 0.2, -0.05), 0.3, 0.4, 0.7, bec, { cube = true })
	end
	local T = A.repere(v(0, 8.2, 1.9), 4)
	dans(an, "Tete", T, 0, 0, 0, 4.2, 3.9, 4.2, j)
	dans(an, "Bec", T, 0, -0.25, 2.55, 1.2, 0.7, 1.2, bec, { cube = true })
	dans(an, "BecBas", T, 0, -0.75, 2.4, 1.0, 0.45, 0.95, c("#E67828"), { cube = true })
	dans(an, "Duvet", T, 0, 2.15, -0.2, 0.5, 0.9, 0.5, j, { rot = rot(-15), cube = true })
	dans(an, "Duvet2", T, 0.35, 2.05, -0.6, 0.4, 0.7, 0.4, o, { rot = rot(-25, 0, 20), cube = true })
	A.yeux(an, T, 1.95, 0.45, 1.25, 0.8)
	-- Coquille cassée, posée à côté (coupe en cubes, bord dentelé)
	local cq, ombre = c("#FFF8E7"), c("#EBDCC3")
	local O = v(-4.6, 0, -1.6)
	bloc(an, "Coquille", O + v(0, 0.55, 0), 2.9, 1.1, 2.9, cq)
	bloc(an, "CoquilleBordG", O + v(-1.55, 1.25, 0), 0.32, 1.5, 2.6, cq, { cube = true })
	bloc(an, "CoquilleBordD", O + v(1.55, 1.05, 0), 0.32, 1.1, 2.6, cq, { cube = true })
	bloc(an, "CoquilleBordAv", O + v(0, 1.15, 1.55), 2.6, 1.3, 0.32, cq, { cube = true })
	bloc(an, "CoquilleBordAr", O + v(0, 1.4, -1.55), 2.6, 1.8, 0.32, cq, { cube = true })
	bloc(an, "CoquilleDent1", O + v(-0.6, 2.45, -1.55), 0.7, 0.6, 0.3, cq, { cube = true })
	bloc(an, "CoquilleDent2", O + v(-1.55, 2.15, 0.6), 0.3, 0.5, 0.7, cq, { cube = true })
	bloc(an, "CoquilleTache", O + v(1.72, 0.9, -0.4), 0.06, 0.4, 0.5, ombre, { cube = true })
	bloc(an, "CoquilleEclat", v(-2.8, 0.12, 0.9), 0.7, 0.24, 0.5, cq, { cube = true, rot = rot(0, 30) })
end)

-- 2. Lapin (Commun) : ne lâche jamais sa carotte
ajouter("Lapin", 2, "Commun", function(an)
	local T = lapinAssis(an, {
		poil = c("#F7F3EE"),
		ventre = c("#FFFFFF"),
		pied = c("#E6DED3"),
		queue = c("#FFFFFF"),
		nez = c("#FF8FAB"),
		oreille = c("#FFB6C8"),
		moustache = c("#BEB4AA"),
	})
	-- La carotte tenue en travers de la bouche, fanes du côté gauche
	local a, b = p(T, 3.6, -2.6, 4.9), p(T, -1.4, -2.3, 4.4)
	chaine(
		an,
		"Carotte",
		{ a, (a + b) / 2, b },
		{ 0.7, 1.1, 1.3 },
		{ 0.7, 1.1, 1.3 },
		c("#FF8A2B"),
		{ cote = Vector3.yAxis }
	)
	chaine(
		an,
		"Fanes",
		{ b, p(T, -3.2, -1.2, 4.6) },
		{ 0.9, 1.4 },
		{ 0.5, 0.4 },
		c("#5DBB3F"),
		{ cote = Vector3.yAxis }
	)
	chaine(
		an,
		"Fanes2",
		{ b, p(T, -2.8, -3.2, 5.6) },
		{ 0.8, 1.2 },
		{ 0.5, 0.4 },
		c("#82D25A"),
		{ cote = Vector3.yAxis }
	)
end)

-- 3. Mouton (Peu commun) : un nuage de laine avec une fleur
ajouter("Mouton", 3, "PeuCommun", function(an)
	local laine, ombre, face, patte = c("#FFFDF6"), c("#F0ECE2"), c("#E2C29E"), c("#55556A")
	bloc(an, "Corps", v(0, 11.2, 0), 10.4, 8.8, 15, laine)
	-- bosses de laine : le dos et les flancs en nuage
	local bosses = {
		{ 0, 15.6, 3.6, 7.4, 2.4, 5 },
		{ 0, 15.9, -2.4, 7.8, 2.8, 5.4 },
		{ -4.9, 12.6, 1.8, 2.4, 5, 6 },
		{ 4.9, 12.2, -1.2, 2.4, 5.4, 6.4 },
		{ -4.7, 10.6, -4.6, 2.6, 4.6, 4.4 },
		{ 4.8, 10.8, 4.4, 2.2, 4.2, 4.2 },
		{ 0, 12, -7.6, 7, 6, 2.2 },
		{ 0, 7.6, 0, 8.8, 2, 11 },
	}
	for i, b in bosses do
		bloc(an, "Laine" .. i, v(b[1], b[2], b[3]), b[4], b[5], b[6], i % 3 == 0 and ombre or laine)
	end
	for _, s in { { "G", -1 }, { "D", 1 } } do
		A.patteAv(
			an,
			"PatteAv" .. s[1],
			s[2] * 2.8,
			8.6,
			4.8,
			patte,
			{ ep = 1.5, sabot = true, couleurPied = c("#37374A") }
		)
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 2.8,
			9,
			-4.8,
			patte,
			{ ep = 1.6, cuisse = 1.1, sabot = true, couleurPied = c("#37374A") }
		)
	end
	bloc(an, "Queue", v(0, 12.6, -8.8), 2.4, 3.4, 1.8, laine, { rot = rot(-25) })
	chaine(an, "Cou", { v(0, 12.6, 6), v(0, 13.6, 9.4) }, { 4.6, 3.8 }, { 5.2, 4.4 }, face)
	local T = A.repere(v(0, 14, 10.4), -28)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 4.6, 5, face)
	dans(an, "Museau", T, 0, -1.1, 2.9, 3.4, 3.2, 2.8, face)
	dans(an, "Nez", T, 0, -0.3, 4.35, 1.4, 0.8, 0.3, c("#8C6E62"), { cube = true })
	dans(an, "Bouche", T, 0, -2.1, 4.3, 0.3, 1, 0.3, c("#8C6E62"), { cube = true })
	dans(an, "Toupet", T, 0, 2.35, -0.6, 5, 1.6, 4.2, laine)
	dans(an, "Toupet2", T, 0, 3.1, 0.6, 3.4, 1.2, 2.2, ombre) -- 3,1 et pas 2,9 : sinon sa face du dessus tombe dans le plan de celle de Toupet (faces superposées)
	for _, s in { { "G", -1 }, { "D", 1 } } do
		dans(
			an,
			"Oreille" .. s[1],
			T,
			s[2] * 3.0,
			0.9,
			-0.6,
			2.6,
			0.9,
			1.5,
			c("#D4A97E"),
			{ rot = rot(0, 0, s[2] * -22) }
		)
	end
	A.yeux(an, T, 2.2, 0.55, 1.35, 1.0)
	-- La fleur piquée dans le toupet
	dans(an, "Fleur", T, 1.4, 3.65, 0.4, 1.6, 0.5, 1.6, c("#FF8FB1"))
	dans(an, "FleurCoeur", T, 1.4, 3.95, 0.4, 0.7, 0.3, 0.7, c("#FFDC5A"), { cube = true })
	dans(an, "FleurFeuille", T, 2.3, 3.6, -0.3, 1.1, 0.25, 0.6, c("#5DBB3F"), { cube = true, rot = rot(0, 30) })
end)

-- 4. Cochon (Peu commun) : bandana de pirate noué au cou
ajouter("Cochon", 4, "PeuCommun", function(an)
	local rose, fonce, clair, sabot = c("#FFB3C6"), c("#F28AA5"), c("#FFD6E0"), c("#965069")
	bloc(an, "Corps", v(0, 9, 0), 10, 8.8, 17, rose)
	bloc(an, "Croupe", v(0, 9.3, -5.4), 10.6, 9.4, 7.4, rose)
	bloc(an, "Poitrine", v(0, 8.7, 5.2), 9.6, 9.6, 6.6, rose)
	bloc(an, "Ventre", v(0, 5.4, 0), 8.4, 2.4, 13, clair)
	for _, s in { { "G", -1 }, { "D", 1 } } do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 3, 6.2, 5.8, rose, { ep = 2.2, sabot = true, couleurPied = sabot })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 3.1,
			6.8,
			-5.6,
			rose,
			{ ep = 2.3, cuisse = 1.35, sabot = true, couleurPied = sabot }
		)
	end
	-- Queue en tire-bouchon
	chaine(an, "Queue", {
		v(0, 11.6, -8.9),
		v(0, 12.6, -9.9),
		v(0.8, 13.2, -9.5),
		v(0.9, 12.4, -9),
		v(0.1, 12.1, -9.6),
	}, { 0.8, 0.7, 0.6, 0.55, 0.5 }, { 0.8, 0.7, 0.6, 0.55, 0.5 }, fonce)
	local T = A.repere(v(0, 9.6, 10.4), -8)
	dans(an, "Tete", T, 0, 0, 0, 7.2, 6.6, 5.8, rose)
	dans(an, "Bajoues", T, 0, -2, 1.4, 6.6, 2.6, 3.4, rose)
	dans(an, "Groin", T, 0, -1.1, 3.6, 3.4, 2.8, 2.2, clair)
	dans(an, "GroinDisque", T, 0, -1.1, 4.8, 3.0, 2.4, 0.3, fonce, { cube = true })
	dans(an, "NarineG", T, -0.7, -1.1, 4.95, 0.55, 0.9, 0.12, c("#963C5A"), { cube = true })
	dans(an, "NarineD", T, 0.7, -1.1, 4.95, 0.55, 0.9, 0.12, c("#963C5A"), { cube = true })
	dans(an, "Bouche", T, 0, -3.1, 2.9, 3.0, 0.3, 0.3, c("#963C5A"), { cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		-- oreilles tombantes vers l'avant, au-dessus des yeux
		dans(an, "Oreille" .. s[1], T, s[2] * 2.6, 3.0, 2.0, 2.6, 0.7, 3.0, fonce, { rot = rot(-42, 0, s[2] * 16) })
	end
	A.yeux(an, T, 3.3, 1.1, 1.9, 0.95)
	-- Bandana rouge noué au cou, la pointe sur le poitrail
	local rouge = c("#E64545")
	bloc(an, "Bandana", v(0, 9.3, 7.9), 9.4, 8.2, 1.4, rouge)
	bloc(an, "BandanaPointe", v(0, 4.9, 8.2), 3.4, 2.2, 0.9, rouge, { rot = rot(-10) })
	bloc(an, "BandanaPointe2", v(0, 3.6, 8.4), 1.6, 1.2, 0.8, rouge, { rot = rot(-10), cube = true })
	for i = 1, 3 do
		bloc(
			an,
			"BandanaPois" .. i,
			v((i - 2) * 2.6, 9.6 + (i % 2) * 1.5, 8.65),
			0.6,
			0.6,
			0.12,
			BLANC,
			{ cube = true }
		)
	end
end)

-- 5. Vache (Rare) : on l'entend arriver de loin (cloche au cou)
ajouter("Vache", 5, "Rare", function(an)
	local blanc, noir, rose, corne, sabot = c("#FFFFFF"), c("#2B2B33"), c("#FFC1D0"), c("#FFF1C9"), c("#5A5050")
	bloc(an, "Corps", v(0, 19.5, 0), 10, 11, 22, blanc)
	bloc(an, "Poitrine", v(0, 19, 8), 9.4, 12.6, 9, blanc)
	bloc(an, "Croupe", v(0, 20.2, -8.4), 9.8, 11, 8, blanc)
	bloc(an, "Ventre", v(0, 15, -0.5), 9, 3.6, 14, blanc)
	-- Taches noires sur les flancs et le dos
	local taches = {
		{ 1, 21, 4, 6, 5 },
		{ 1, 17.5, -5, 5, 6.5 },
		{ -1, 20.5, -2, 7, 6 },
		{ -1, 17, 7.5, 4, 4.5 },
	}
	for i, t in taches do
		bloc(an, "Tache" .. i, v(t[1] * 5.1, t[2], t[3]), 0.4, t[4], t[5], noir, { cube = true })
	end
	bloc(an, "TacheDos", v(0, 25.15, -3), 5, 0.4, 6, noir, { cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 3.1, 18, 8.2, blanc, { ep = 3, sabot = true, couleurPied = sabot })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 3.2,
			19,
			-8.6,
			blanc,
			{ ep = 3.3, cuisse = 1.35, sabot = true, couleurPied = sabot }
		)
	end
	-- Pis
	bloc(an, "Pis", v(0, 12.6, -5.2), 4.4, 2.6, 4.4, rose)
	for i, q in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		bloc(an, "Trayon" .. i, v(q[1] * 1.1, 10.9, -5.2 + q[2] * 1.1), 0.5, 1, 0.5, rose, { cube = true })
	end
	-- Queue fine et son toupet
	local q = A.courbe(v(0, 25, -12.2), v(0, 25.6, -14), v(0, 18, -13.8), v(0, 11, -13.4), 4)
	chaine(an, "Queue", q, { 1, 0.9, 0.8, 0.7, 0.6 }, { 1, 0.9, 0.8, 0.7, 0.6 }, blanc)
	bloc(an, "QueueToupet", v(0, 10, -13.4), 1.5, 2.6, 1.5, noir)
	-- Cou, fanon, tête
	chaine(an, "Cou", { v(0, 21.5, 10), v(0, 22.4, 14.5), v(0, 21.4, 17.4) }, { 7, 6, 5.2 }, { 9.4, 7.8, 6.4 }, blanc)
	chaine(an, "Fanon", { v(0, 15.4, 11), v(0, 16.6, 15.2) }, { 2.4, 1.8 }, { 3, 2 }, blanc)
	local T = A.repere(v(0, 21, 19.2), -38)
	dans(an, "Tete", T, 0, 0, 0, 5.8, 5.4, 6.2, blanc)
	dans(an, "Masque", T, 0, 0.6, -0.9, 6.2, 4.4, 4.2, noir)
	dans(an, "Museau", T, 0, -1.1, 4.3, 5, 4, 3.6, rose)
	dans(an, "NarineG", T, -1.1, -0.6, 6.15, 0.7, 0.9, 0.14, c("#C06A82"), { cube = true })
	dans(an, "NarineD", T, 1.1, -0.6, 6.15, 0.7, 0.9, 0.14, c("#C06A82"), { cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		dans(
			an,
			"Oreille" .. s[1],
			T,
			s[2] * 4.0,
			1.4,
			-1.6,
			2.8,
			1.0,
			1.6,
			noir,
			{ rot = rot(0, s[2] * 10, s[2] * 10) }
		)
		dans(
			an,
			"OreilleInt" .. s[1],
			T,
			s[2] * 4.1,
			1.4,
			-1.0,
			2.0,
			0.6,
			0.5,
			rose,
			{ cube = true, rot = rot(0, s[2] * 10, s[2] * 10) }
		)
		chaine(
			an,
			"Corne" .. s[1],
			{ p(T, s[2] * 2.2, 2.6, -2.4), p(T, s[2] * 3.6, 3.6, -2.4), p(T, s[2] * 4.0, 5.0, -1.9) },
			{ 1, 0.8, 0.5 },
			{ 1, 0.8, 0.5 },
			corne
		)
	end
	A.yeux(an, T, 3.05, 1.2, 1.9, 1.2)
	-- Collier bleu et cloche
	A.segment(
		an,
		"Collier",
		p(T, 0, 0, 0) + v(0, 0.8, -3.6),
		p(T, 0, 0, 0) + v(0, 0.4, -2.6),
		6.4,
		8.4,
		c("#3D6FE0"),
		{ cote = Vector3.xAxis }
	)
	bloc(an, "Cloche", v(0, 16.0, 16.4), 2.8, 2.8, 2.8, c("#FFD23F"), { matiere = METAL })
	bloc(an, "ClocheBord", v(0, 14.8, 16.4), 3.3, 0.5, 3.3, c("#E1AF2D"), { matiere = METAL, cube = true })
	bloc(an, "ClocheBattant", v(0, 14.2, 16.4), 0.8, 0.8, 0.8, c("#C89628"), { matiere = METAL, cube = true })
end)

-- 6. Âne (Rare) : chapeau de paille, jamais pressé
ajouter("Ane", 6, "Rare", function(an)
	local gris, clair, fonce, sabot = c("#A3A3B0"), c("#E6E6EC"), c("#55556A"), c("#46414B")
	-- Plus trapu qu'un cheval : pattes courtes et solides, grosse tête, longues oreilles
	local d = -2.8
	bloc(an, "Corps", v(0, 18.2 + d, 0), 7.8, 9, 17, gris)
	bloc(an, "Poitrine", v(0, 18.2 + d, 6.2), 7.4, 10.2, 6.4, gris)
	bloc(an, "Croupe", v(0, 18.8 + d, -6.2), 8.2, 9.4, 6.4, gris)
	bloc(an, "Ventre", v(0, 14.2 + d, 0), 6.8, 1.6, 12, clair)
	bloc(an, "Raie", v(0, 22.85 + d, -0.5), 1.2, 0.5, 13, fonce, { cube = true })
	bloc(an, "Croix", v(0, 23.55 + d, 5.4), 8.2, 0.5, 1.2, fonce, { cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.3, 17 + d, 6.6, gris, { ep = 2.4, sabot = true, couleurPied = sabot })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 2.4,
			18 + d,
			-6.6,
			gris,
			{ ep = 2.6, cuisse = 1.45, sabot = true, couleurPied = sabot }
		)
	end
	local q = A.courbe(v(0, 22 + d, -9.4), v(0, 22.4 + d, -11), v(0, 17 + d, -11), v(0, 12.5 + d, -10.6), 3)
	chaine(an, "Queue", q, { 0.9, 0.8, 0.7, 0.6 }, { 0.9, 0.8, 0.7, 0.6 }, gris)
	bloc(an, "QueueToupet", v(0, 11.6 + d, -10.6), 1.4, 2.4, 1.4, fonce)
	-- Cou épais, crinière courte et dressée
	chaine(
		an,
		"Cou",
		{ v(0, 20.5 + d, 7), v(0, 25 + d, 10.4), v(0, 27.8 + d, 11.6) },
		{ 5.4, 4.6, 4.2 },
		{ 7.8, 5.8, 5 },
		gris
	)
	chaine(
		an,
		"Criniere",
		{ v(0, 23.2 + d, 5.6), v(0, 27.6 + d, 8.8), v(0, 30.6 + d, 10.2) },
		{ 1.2, 1.1, 1 },
		{ 2.4, 2.2, 1.8 },
		fonce
	)
	local T = A.repere(v(0, 28.8 + d, 13.2), -46)
	dans(an, "Tete", T, 0, 0, 0, 5.2, 5.4, 5.6, gris)
	dans(an, "Chanfrein", T, 0, -0.3, 4.6, 4.4, 4.5, 5.2, gris)
	dans(an, "Museau", T, 0, -0.6, 7.9, 4.8, 4.8, 2.6, clair)
	dans(an, "NarineG", T, -1.1, -0.1, 9.25, 0.6, 0.9, 0.12, fonce, { cube = true })
	dans(an, "NarineD", T, 1.1, -0.1, 9.25, 0.6, 0.9, 0.12, fonce, { cube = true })
	dans(an, "TourOeilG", T, -2.66, 0.9, 0.8, 0.14, 2.2, 2.4, clair, { cube = true })
	dans(an, "TourOeilD", T, 2.66, 0.9, 0.8, 0.14, 2.2, 2.4, clair, { cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		local base, haut = p(T, s[2] * 1.6, 2.7, -2.0), p(T, s[2] * 3.4, 4.2, -9.0)
		chaine(an, "Oreille" .. s[1], { base, (base + haut) / 2, haut }, { 1.7, 2.0, 1.3 }, { 1.2, 1.1, 0.9 }, gris)
		A.segment(
			an,
			"OreilleBout" .. s[1],
			haut - (haut - base).Unit * 1.3,
			haut + (haut - base).Unit * 0.3,
			1.45,
			1.0,
			fonce
		)
		dans(
			an,
			"OreilleInt" .. s[1],
			T,
			s[2] * 2.4,
			3.6,
			-5.3,
			1.0,
			0.7,
			3.8,
			c("#F0C8D2"),
			{ cube = true, rot = rot(-12, 0, 0) }
		)
	end
	A.yeux(an, T, 2.7, 0.9, 1.8, 1.25)
	-- Chapeau de paille entre les oreilles, posé à plat
	local paille, ruban = c("#F4D47C"), c("#E64545")
	local H = p(T, 0, 3.2, -0.4)
	bloc(an, "ChapeauBord", H + v(0, 0.3, 0), 8, 0.6, 8, paille)
	bloc(an, "ChapeauHaut", H + v(0, 1.55, 0), 4.4, 2.2, 4.4, paille)
	bloc(an, "ChapeauRuban", H + v(0, 0.95, 0), 4.6, 0.7, 4.6, ruban, { cube = true })
	bloc(an, "ChapeauPaille", H + v(4.1, 0.3, 1.9), 1.1, 0.24, 0.36, paille, { cube = true, rot = rot(0, 20) })
	bloc(an, "ChapeauPaille2", H + v(-4.0, 0.3, -2.6), 1.0, 0.24, 0.36, paille, { cube = true, rot = rot(0, -30) })
	bloc(an, "Fleur", H + v(2.3, 1.2, 1.5), 1.3, 1.3, 0.5, c("#FF8FB1"), { cube = true })
	bloc(an, "FleurCoeur", H + v(2.3, 1.2, 1.8), 0.55, 0.55, 0.24, c("#FFDC5A"), { cube = true })
end)

-- 7. Cheval (Épique), version badass (2026-12-11) : bai sombre musclé, jambes noires ferrées d'acier, plastron
-- et chanfrein riveté à courte pointe, yeux rouges sous des sourcils froncés, crinière noire en mèches à bouts de braise.
-- L'acier est en Plastic gris : en Metal, il renvoie le bleu du ciel.
ajouter("Cheval", 7, "Epique", function(an)
	local robe, ombre, crin = c("#6B3A22"), c("#4A2716"), c("#1E1715")
	local sabot, acier, rivet, braise = c("#1A1414"), c("#5E6168"), c("#B9BEC6"), c("#FF6A1A")
	-- corps massif : poitrail profond, croupe haute, ventre plus sombre
	bloc(an, "Corps", v(0, 21, 0), 9.4, 12, 21, robe)
	bloc(an, "Poitrine", v(0, 20.6, 8.4), 9, 13, 8.4, robe)
	bloc(an, "Croupe", v(0, 22.2, -8.6), 9.8, 12, 8.6, robe)
	bloc(an, "Ventre", v(0, 15.4, 0), 8, 1.6, 16, ombre, { cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.9, 19, 9, robe, { ep = 3.1, sabot = true, couleurPied = sabot })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 3.0,
			20.5,
			-9,
			robe,
			{ ep = 3.3, cuisse = 1.65, sabot = true, couleurPied = sabot }
		)
		-- bas des jambes noirs (bai) et fers
		bloc(an, "BasAv" .. s[1], v(s[2] * 2.9, 4.4, 9.1), 2.05, 5.2, 2.05, crin, { cube = true })
		bloc(an, "BasAr" .. s[1], v(s[2] * 3.0, 4.4, -10.3), 2.1, 5.2, 2.1, crin, { cube = true })
		bloc(an, "FerAv" .. s[1], v(s[2] * 2.9, 0.25, 9.25), 2.45, 0.5, 2.7, acier, { cube = true })
		bloc(an, "FerAr" .. s[1], v(s[2] * 3.0, 0.25, -10.15), 2.5, 0.5, 2.8, acier, { cube = true })
	end
	-- plastron riveté
	bloc(an, "Plastron", v(0, 21.2, 12.75), 9.6, 9, 0.8, acier, { cube = true })
	bloc(an, "PlastronHaut", v(0, 26.2, 12.2), 7.4, 1.6, 1.4, acier, { cube = true })
	for i, x in { -3.4, 0, 3.4 } do
		bloc(an, "Rivet" .. i, v(x, 23.6, 13.25), 0.7, 0.7, 0.3, rivet, { cube = true })
	end
	-- cou épais et arqué, tête basse
	chaine(an, "Cou", { v(0, 23.5, 9.6), v(0, 29.4, 13.2), v(0, 33.4, 15.2) }, { 7, 5.6, 4.8 }, { 9.6, 7, 5.8 }, robe)
	local T = A.repere(v(0, 34.2, 16.8), -50)
	dans(an, "Tete", T, 0, 0, 0, 4.8, 5, 5.2, robe)
	dans(an, "Chanfrein", T, 0, -0.3, 4.4, 4, 4.2, 5.2, robe)
	dans(an, "Museau", T, 0, -0.6, 7.6, 4.2, 4.3, 2.4, c("#2A1A14"))
	dans(an, "Machoire", T, 0, -1.9, 1.2, 4.4, 2.4, 3.6, ombre)
	dans(an, "NarineG", T, -1.0, -0.2, 8.85, 0.6, 0.9, 0.12, NOIR, { cube = true })
	dans(an, "NarineD", T, 1.0, -0.2, 8.85, 0.6, 0.9, 0.12, NOIR, { cube = true })
	-- chanfrein d'acier et sa pointe
	dans(an, "Masque", T, 0, 2.05, 3.8, 3.2, 0.5, 7.2, acier, { cube = true })
	dans(an, "MasqueG", T, -2.1, 0.9, 3.4, 0.4, 2.0, 4.6, acier, { cube = true })
	dans(an, "MasqueD", T, 2.1, 0.9, 3.4, 0.4, 2.0, 4.6, acier, { cube = true })
	dans(an, "CornePointe", T, 0, 2.9, 1.6, 0.9, 1.6, 0.9, rivet, { cube = true, rot = rot(35) })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		chaine(
			an,
			"Oreille" .. s[1],
			{ p(T, s[2] * 1.4, 2.3, -1.8), p(T, s[2] * 1.8, 3.6, -4.4) },
			{ 1.2, 0.6 },
			{ 1.0, 0.5 },
			robe
		)
		-- sourcil froncé : plus bas vers le nez
		dans(an, "Sourcil" .. s[1], T, s[2] * 2.35, 1.45, 1.0, 0.7, 0.55, 2.4, NOIR, { cube = true, rot = rot(-18) })
	end
	A.yeux(an, T, 2.45, 0.7, 1.2, 0.9, c("#FF2A14"))
	-- crinière noire, mèches couchées vers l'arrière à bouts de braise
	local n = { v(0, 27.4, 7.8), v(0, 32, 11.4), v(0, 36.2, 14.2), p(T, 0, 2.6, -2.4) }
	chaine(an, "Criniere", n, { 1.6, 1.7, 1.6, 1.3 }, { 2.6, 2.8, 2.4, 2 }, crin)
	for i = 1, 5 do
		local a = n[1]:Lerp(n[3], (i - 0.5) / 5)
		local b = a + v(0, 1.5, -3.0)
		A.segment(an, "Meche" .. i, a, b, 1.4 - i * 0.06, 1.4 - i * 0.06, crin, { cube = true })
		A.segment(an, "MecheBraise" .. i, b, b + v(0, 0.5, -1.1), 0.9, 0.9, braise, { matiere = NEON })
	end
	-- queue noire qui fouette, bout de braise
	local q = A.courbe(v(0, 26.4, -12.8), v(0, 27.4, -17), v(0, 18, -17), v(0, 11, -15), 4)
	chaine(an, "Queue", q, { 1.7, 2.6, 2.6, 2.3, 1.6 }, { 1.7, 2.6, 2.6, 2.3, 1.6 }, crin)
	A.segment(an, "QueueBraise", q[5], q[5] + v(0, -2.4, 0.3), 1.4, 1.4, braise, { matiere = NEON })
end)

-- 8. Cerf (Légendaire) : bois d'or en fleurs
ajouter("Cerf", 8, "Legendaire", function(an)
	local fauve, creme, sombre, sabot = c("#C98B52"), c("#F5DEB9"), c("#965F32"), c("#4A2E16")
	local or_, rose, jaune = c("#FFD34D"), c("#FF8FB1"), c("#FFF08C")
	bloc(an, "Corps", v(0, 22.4, 0), 7.2, 8.8, 19, fauve)
	bloc(an, "Poitrine", v(0, 22.4, 7), 6.8, 10, 7, fauve)
	bloc(an, "Croupe", v(0, 23.2, -7), 7.4, 9.4, 7, fauve)
	bloc(an, "Ventre", v(0, 18, -0.5), 6.2, 1.4, 13, creme)
	bloc(an, "Miroir", v(0, 23.4, -10.6), 5, 5.4, 0.6, creme, { cube = true })
	bloc(an, "Queue", v(0, 26.4, -10.8), 1.8, 3, 1.2, fauve, { rot = rot(-20) })
	bloc(an, "QueueDessous", v(0, 26.2, -10.2), 1.4, 2.6, 0.4, BLANC, { rot = rot(-20), cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.2, 21, 7.6, fauve, { ep = 1.9, sabot = true, couleurPied = sabot })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 2.3,
			22,
			-7.4,
			fauve,
			{ ep = 2.1, cuisse = 1.6, jarret = 0.4, sabot = true, couleurPied = sabot }
		)
	end
	-- Cou dressé, gorge claire
	chaine(an, "Cou", { v(0, 24.8, 7.6), v(0, 30.8, 10.8), v(0, 35, 12) }, { 5, 3.8, 3.3 }, { 6.6, 4.6, 3.9 }, fauve)
	chaine(an, "Gorge", { v(0, 23.4, 9.6), v(0, 30, 12.2) }, { 2.6, 2 }, { 1.1, 0.9 }, creme)
	local T = A.repere(v(0, 35.8, 13.6), -24)
	dans(an, "Tete", T, 0, 0, 0, 4, 4.2, 4.6, fauve)
	dans(an, "Museau", T, 0, -0.9, 3.6, 2.8, 2.8, 3.6, fauve)
	dans(an, "MuseauBlanc", T, 0, -1.6, 3.8, 2.9, 1.2, 3.2, creme, { cube = true })
	dans(an, "Nez", T, 0, -0.5, 5.45, 1.6, 1.0, 0.3, NOIR, { cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.7, 1.8, -1.3, 1.1, 3.0, 1.7, fauve, { rot = rot(0, 0, s[2] * 48) })
		dans(
			an,
			"OreilleInt" .. s[1],
			T,
			s[2] * 2.75,
			1.85,
			-0.85,
			0.6,
			2.2,
			0.4,
			creme,
			{ cube = true, rot = rot(0, 0, s[2] * 48) }
		)
		-- Bois d'or : merrain qui monte en s'écartant vers l'arrière, quatre andouillers, fleurs au bout
		local b0 = p(T, s[2] * 1.2, 2.0, -1.0)
		local b1 = b0 + v(s[2] * 2.2, 3.2, -1.0)
		local b2 = b1 + v(s[2] * 2.4, 3.0, -0.4)
		local b3 = b2 + v(s[2] * 0.8, 3.2, 1.2)
		chaine(
			an,
			"Bois" .. s[1],
			{ b0, b1, b2, b3 },
			{ 1.0, 0.9, 0.75, 0.6 },
			{ 1.0, 0.9, 0.75, 0.6 },
			or_,
			{ matiere = NEON }
		)
		local pointes = {
			{ b0:Lerp(b1, 0.5), v(s[2] * 0.4, 0.8, 2.4) },
			{ b1, v(s[2] * 0.2, 2.6, 1.4) },
			{ b2, v(-s[2] * 1.2, 2.6, 0.6) },
			{ b2, v(s[2] * 2.4, 1.2, -0.6) },
		}
		for i, pt in pointes do
			A.segment(an, "Andouiller" .. s[1] .. i, pt[1], pt[1] + pt[2], 0.55, 0.55, or_, { matiere = NEON })
		end
		for i, f in { b3, pointes[2][1] + pointes[2][2], pointes[4][1] + pointes[4][2] } do
			bloc(
				an,
				"Fleur" .. s[1] .. i,
				f,
				1.2,
				1.2,
				1.2,
				i == 2 and jaune or rose,
				{ cube = true, rot = rot(0, 45) }
			)
		end
	end
	A.yeux(an, T, 2.05, 0.7, 1.0, 0.9)
end)

-- 9. Lapin cornu (Secret) : fait de ciel étoilé, petits bois de lumière
ajouter("LapinCornu", 0, "Secret", function(an)
	local nuit, bleu, cyan = c("#272C63"), c("#6E7BFF"), c("#6EE7FF")
	local T = lapinAssis(an, {
		poil = nuit,
		ventre = c("#2E2F5A"),
		pied = c("#2E2F5A"),
		queue = cyan,
		queueMat = NEON,
		nez = bleu,
		nezMat = NEON,
		oreille = bleu,
		oreilleMat = NEON,
		moustache = cyan,
		moustacheMat = NEON,
		yeux = cyan,
	})
	for _, s in { { "G", -1 }, { "D", 1 } } do
		local b0 = p(T, s[2] * 1.0, 2.8, 0.6)
		local b1 = b0 + v(s[2] * 0.6, 1.8, 0.3)
		chaine(
			an,
			"Corne" .. s[1],
			{ b0, b1, b1 + v(s[2] * 0.4, 1.2, -0.4) },
			{ 0.55, 0.45, 0.35 },
			{ 0.55, 0.45, 0.35 },
			cyan,
			{ matiere = NEON }
		)
		A.segment(an, "CorneBranche" .. s[1], b1, b1 + v(s[2] * 1.0, 0.5, 0.5), 0.35, 0.35, cyan, { matiere = NEON })
	end
	-- Étoiles et nébuleuse dans le pelage
	local etoiles = {
		{ 3.95, 8, -2 },
		{ -4.45, 5, -4 },
		{ 4.45, 3.4, -5.6 },
		{ -3.95, 9.4, 0.6 },
		{ 0, 12.2, -3.4 },
		{ 1.6, 11.6, 0.2 },
		{ -2.2, 6.6, -8.4 },
	}
	for i, e in etoiles do
		bloc(
			an,
			"Etoile" .. i,
			v(e[1], e[2], e[3]),
			0.45,
			0.45,
			0.45,
			i % 3 == 0 and cyan or BLANC,
			{ matiere = NEON, cube = true }
		)
	end
	bloc(an, "Nebuleuse", v(4.45, 6.2, -3), 0.3, 3, 4.4, c("#3C2D78"), { cube = true })
	bloc(an, "NebuleuseG", v(-4.45, 7, -1.4), 0.3, 2.4, 3.4, c("#3C2D78"), { cube = true })
	dans(an, "Lune", T, 0, 2.95, 1.4, 1.1, 0.12, 1.1, c("#FFE678"), { matiere = NEON, cube = true })
end)

if _G.AnimVers then
	return A.zone(1, ANIMAUX, _G.AnimVers)
end
return A.zone(1, ANIMAUX)
