--!nocheck
-- Animaux de la zone 2 (Désert), anatomie naturelle, même style que zone_01.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 2 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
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

-- Spirale (monde) autour de (cx, cf) : tours, rayon de r0 à r1, hauteur de y0 à y1, n points
local function spirale(cx, cf, tours, r0, r1, y0, y1, n, depart)
	local pts = {}
	for i = 0, n do
		local t = i / n
		local a = (depart or 0) + t * tours * 2 * math.pi
		local r = r0 + (r1 - r0) * t
		table.insert(pts, v(cx + math.cos(a) * r, y0 + (y1 - y0) * t, cf + math.sin(a) * r))
	end
	return pts
end

-- Tête de petit carnivore (fennec, caracal) dans le repère T : crâne, museau, truffe, joues ; renvoie rien
local function teteCarnivore(an, T, C)
	dans(an, "Tete", T, 0, 0, 0, 5.6, 4.8, 5.2, C.poil)
	dans(an, "Joues", T, 0, -1.0, 0.6, 6.4, 2.6, 3.6, C.ventre)
	dans(an, "Museau", T, 0, -1.2, 3.1, 2.8, 2.2, 2.4, C.ventre)
	dans(an, "Nez", T, 0, -0.5, 4.35, 1.1, 0.8, 0.4, C.nez or NOIR, { cube = true })
	dans(an, "Bouche", T, 0, -2.2, 4.0, 0.3, 0.9, 0.4, A.nuance(C.ventre, -0.4), { cube = true })
	A.yeux(an, T, 1.75, 0.5, 2.55, 1.15, C.yeux)
end

-- 1. Gerboise (Commun) : saute plus loin que toi
ajouter("Gerboise", 1, "Commun", function(an)
	local sable, creme, rose, sombre = c("#E8C38A"), c("#FFF3DC"), c("#FFB3A7"), c("#3A2C24")
	bloc(an, "Corps", v(0, 5.6, -0.6), 5.2, 5.4, 6.2, sable, { rot = rot(28) })
	bloc(an, "Ventre", v(0, 5.0, 0.9), 4.2, 4.2, 4.2, creme, { rot = rot(28) })
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 2.5, 3.6, -1.6), 1.8, 4.2, 4.6, sable, { rot = rot(18) })
		chaine(
			an,
			"PatteAr" .. s[1],
			{ v(s[2] * 2.5, 2.4, -2.6), v(s[2] * 2.5, 0.5, -1.2) },
			{ 1.0, 0.8 },
			{ 1.0, 0.8 },
			sable
		)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 2.5, 0.35, 1.0), 1.2, 0.7, 5.2, creme)
		chaine(
			an,
			"PatteAv" .. s[1],
			{ v(s[2] * 1.4, 6.2, 2.4), v(s[2] * 1.3, 4.6, 3.6) },
			{ 0.6, 0.5 },
			{ 0.6, 0.5 },
			creme
		)
	end
	-- longue queue qui traîne et remonte, terminée par une houppe noir et blanc
	local q = A.courbe(v(0, 3.6, -3.6), v(0, 0.6, -8), v(0, 0.6, -13), v(0, 3.2, -16), 4)
	chaine(an, "Queue", q, A.degrade(0.9, 0.5, 4), A.degrade(0.9, 0.5, 4), sable)
	bloc(an, "Houppe", v(0, 3.6, -16.6), 1.3, 1.9, 1.6, sombre, { rot = rot(-30) })
	bloc(an, "HouppeBout", v(0, 4.3, -17.2), 1.1, 1.1, 1.0, BLANC, { rot = rot(-30), cube = true })
	local T = A.repere(v(0, 9.6, 2.2), 2)
	dans(an, "Tete", T, 0, 0, 0, 4.2, 3.8, 4.4, sable)
	dans(an, "Museau", T, 0, -0.6, 2.5, 2.4, 2.0, 1.6, creme)
	dans(an, "Nez", T, 0, -0.1, 3.4, 0.8, 0.6, 0.3, rose, { cube = true })
	for _, s in COTES do
		-- très grandes oreilles rondes
		dans(an, "Oreille" .. s[1], T, s[2] * 1.7, 3.6, -0.8, 0.6, 4.2, 2.8, sable, { rot = rot(-10, 0, s[2] * 18) })
		dans(
			an,
			"OreilleInt" .. s[1],
			T,
			s[2] * 1.95,
			3.6,
			-0.7,
			0.2,
			3.2,
			2.0,
			rose,
			{ rot = rot(-10, 0, s[2] * 18), cube = true }
		)
		for i = 1, 2 do
			dans(
				an,
				"Moustache" .. s[1] .. i,
				T,
				s[2] * 2.2,
				-0.5 - i * 0.4,
				2.6,
				2.2,
				0.12,
				0.12,
				c("#B89A78"),
				{ cube = true, rot = rot(0, 0, s[2] * (i * 12 - 18)) }
			)
		end
	end
	A.yeux(an, T, 1.85, 0.5, 1.5, 1.25)
end)

-- 2. Scorpion (Commun) : pinces en avant, cœur tendre
ajouter("Scorpion", 2, "Commun", function(an)
	local ambre, fonce, clair = c("#D9902F"), c("#8A4F1C"), c("#F2B25C")
	bloc(an, "Corps", v(0, 2.2, 0), 5.6, 1.8, 7.4, ambre)
	bloc(an, "Dos", v(0, 3.2, -0.4), 4.6, 0.8, 6.0, fonce)
	for i = 1, 3 do
		bloc(an, "Plaque" .. i, v(0, 3.7, 2.2 - i * 1.8), 3.8, 0.4, 1.2, clair, { cube = true })
	end
	bloc(an, "Tete", v(0, 2.4, 4.4), 4.2, 1.6, 2.4, ambre)
	-- quatre paires de pattes en deux segments, écartées
	for _, s in COTES do
		for i = 1, 4 do
			local f = 2.4 - (i - 1) * 1.6
			chaine(
				an,
				"Patte" .. s[1] .. i,
				{ v(s[2] * 2.6, 2.2, f), v(s[2] * 4.8, 2.8, f + 0.3 - i * 0.3), v(s[2] * 6.0, 0.25, f - i * 0.4) },
				{ 0.6, 0.5, 0.4 },
				{ 0.6, 0.5, 0.4 },
				fonce
			)
		end
		-- bras et pince
		chaine(
			an,
			"Bras" .. s[1],
			{ v(s[2] * 1.8, 2.4, 5.0), v(s[2] * 4.0, 2.8, 6.6), v(s[2] * 3.4, 2.6, 9.0) },
			{ 1.0, 0.9, 0.9 },
			{ 0.9, 0.8, 0.8 },
			ambre
		)
		bloc(an, "Pince" .. s[1], v(s[2] * 3.2, 2.6, 10.4), 2.0, 1.4, 2.4, ambre)
		bloc(an, "PinceDoigtExt" .. s[1], v(s[2] * 3.8, 2.6, 12.2), 0.7, 0.9, 1.8, fonce, { rot = rot(0, s[2] * 12) })
		bloc(an, "PinceDoigtInt" .. s[1], v(s[2] * 2.6, 2.6, 11.9), 0.6, 0.8, 1.4, fonce, { rot = rot(0, -s[2] * 18) })
	end
	-- queue qui monte en arc au-dessus du dos, dard au bout
	local q = A.courbe(v(0, 2.8, -3.8), v(0, 6.5, -8.5), v(0, 12.5, -5.5), v(0, 11.5, -0.5), 6)
	chaine(an, "Queue", q, A.degrade(1.5, 1.0, 6), A.degrade(1.5, 1.0, 6), ambre, { cote = Vector3.xAxis })
	bloc(an, "Dard", v(0, 10.4, 0.3), 0.6, 1.6, 0.6, fonce, { rot = rot(40), cube = true })
	-- le cœur tendre : un petit cœur rose qui luit sur le dard
	bloc(an, "CoeurG", v(-0.32, 12.6, -0.5), 0.6, 0.7, 0.5, c("#FF6FA0"), { matiere = NEON, cube = true })
	bloc(an, "CoeurD", v(0.32, 12.6, -0.5), 0.6, 0.7, 0.5, c("#FF6FA0"), { matiere = NEON, cube = true })
	bloc(
		an,
		"CoeurBas",
		v(0, 12.1, -0.5),
		0.6,
		0.6,
		0.45,
		c("#FF6FA0"),
		{ matiere = NEON, cube = true, rot = rot(0, 0, 45) }
	)
	local T = A.repere(v(0, 2.4, 5.6), 0)
	A.yeux(an, T, 0.9, 1.0, 0.1, 0.7)
end)

-- 3. Lézard (Peu commun) : lunettes de soleil sur le front
ajouter("Lezard", 3, "PeuCommun", function(an)
	local peau, raie, ventre = c("#D99A4E"), c("#9C5E2A"), c("#F4D8A8")
	bloc(an, "Corps", v(0, 2.8, 0), 4.4, 2.6, 9.0, peau)
	bloc(an, "Ventre", v(0, 1.9, 0), 3.8, 1.0, 8.0, ventre)
	for i = 1, 4 do
		bloc(an, "Raie" .. i, v(0, 4.15, 3.2 - i * 2), 3.0, 0.3, 0.8, raie, { cube = true })
	end
	for _, s in COTES do
		for _, l in { { "Av", 3.2, 1 }, { "Ar", -3.0, -1 } } do
			-- pattes écartées sur le côté, coude vers le haut, doigts au sol
			chaine(an, "Patte" .. l[1] .. s[1], {
				v(s[2] * 2.0, 2.6, l[2]),
				v(s[2] * 3.8, 3.0, l[2] + l[3] * 0.4),
				v(s[2] * 4.4, 0.4, l[2] + l[3] * 1.0),
			}, { 1.0, 0.8, 0.7 }, { 1.0, 0.8, 0.7 }, peau)
			bloc(
				an,
				"Main" .. l[1] .. s[1],
				v(s[2] * 4.6, 0.2, l[2] + l[3] * 1.4),
				1.6,
				0.4,
				1.6,
				peau,
				{ cube = true }
			)
		end
	end
	-- queue enroulée sur le côté et tête dressée : le modèle est mis à la hauteur du rang, un lézard à plat serait
	-- immense en longueur
	local q = A.courbe(v(0, 2.6, -4.2), v(2.5, 1.6, -7.5), v(6.5, 0.8, -7.0), v(7.0, 0.5, -3.0), 6)
	chaine(an, "Queue", q, A.degrade(2.2, 0.5, 6), A.degrade(1.6, 0.4, 6), peau)
	chaine(an, "Cou", { v(0, 3.0, 4.2), v(0, 5.2, 6.2) }, { 3.2, 2.8 }, { 2.4, 2.2 }, peau)
	local T = A.repere(v(0, 6.0, 7.4), 10)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 2.4, 3.8, peau)
	dans(an, "Museau", T, 0, -0.3, 2.4, 2.4, 1.6, 1.6, peau)
	dans(an, "Bouche", T, 0, -0.9, 2.2, 2.6, 0.2, 2.2, raie, { cube = true })
	A.yeux(an, T, 1.55, 0.5, 1.4, 0.9)
	-- lunettes de soleil relevées sur le front
	local verre = c("#1E1E28")
	for _, s in COTES do
		dans(an, "Verre" .. s[1], T, s[2] * 0.85, 1.45, 0.6, 1.3, 0.9, 0.25, verre, { cube = true, rot = rot(-35) })
		dans(
			an,
			"Eclat" .. s[1],
			T,
			s[2] * 0.6,
			1.62,
			0.8,
			0.35,
			0.2,
			0.1,
			BLANC,
			{ matiere = NEON, cube = true, rot = rot(-35) }
		)
		dans(
			an,
			"Branche" .. s[1],
			T,
			s[2] * 1.72,
			1.35,
			-0.4,
			0.15,
			0.2,
			2.2,
			c("#E8C04A"),
			{ cube = true, matiere = METAL }
		)
	end
	dans(an, "Pont", T, 0, 1.55, 0.62, 0.5, 0.18, 0.18, c("#E8C04A"), { cube = true, matiere = METAL })
end)

-- 4. Fennec (Peu commun) : oreilles géantes, foulard au vent
ajouter("Fennec", 4, "PeuCommun", function(an)
	local C = { poil = c("#F2D3A0"), ventre = c("#FFF4E0"), nez = NOIR }
	local rose, bout = c("#FFC2B0"), c("#B07A45")
	bloc(an, "Corps", v(0, 6.6, 0), 4.8, 4.4, 8.6, C.poil)
	bloc(an, "Poitrine", v(0, 6.4, 3.4), 4.2, 4.6, 3.2, C.ventre)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.6, 5.4, 3.4, C.poil, { ep = 1.2, couleurPied = C.ventre })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 1.7,
			6.0,
			-3.0,
			C.poil,
			{ ep = 1.2, cuisse = 1.6, couleurPied = C.ventre }
		)
	end
	local q = A.courbe(v(0, 7.4, -4.2), v(0, 6.6, -7.6), v(0, 4.4, -9.2), v(0, 3.2, -11.4), 4)
	chaine(an, "Queue", q, { 1.6, 2.4, 2.8, 2.6, 2.0 }, { 1.6, 2.4, 2.8, 2.6, 2.0 }, C.poil)
	bloc(an, "QueueBout", v(0, 2.9, -12.4), 1.6, 1.6, 1.4, bout)
	chaine(an, "Cou", { v(0, 7.6, 3.6), v(0, 9.0, 4.8) }, { 3.2, 2.8 }, { 3.0, 2.6 }, C.poil)
	local T = A.repere(v(0, 10.6, 5.6), -6)
	teteCarnivore(an, T, C)
	for _, s in COTES do
		-- oreilles géantes, plus hautes que la tête
		local base, haut = p(T, s[2] * 1.8, 2.0, -0.6), p(T, s[2] * 4.6, 9.0, -1.4)
		chaine(an, "Oreille" .. s[1], { base, (base + haut) / 2, haut }, { 3.2, 3.4, 1.4 }, { 0.8, 0.7, 0.6 }, C.poil)
		chaine(
			an,
			"OreilleInt" .. s[1],
			{ p(T, s[2] * 1.9, 2.8, -0.15), p(T, s[2] * 4.1, 8.0, -0.95) },
			{ 2.0, 1.0 },
			{ 0.3, 0.3 },
			rose
		)
	end
	-- foulard rouge noué au cou, un pan qui flotte en arrière
	local rouge, rougeF = c("#E8443A"), c("#B8302A")
	bloc(an, "Foulard", v(0, 8.4, 4.0), 3.8, 1.2, 3.6, rouge, { rot = rot(-25) })
	bloc(an, "Noeud", v(0, 7.6, 5.7), 1.2, 1.0, 0.8, rougeF, { cube = true })
	chaine(
		an,
		"Pan",
		{ v(1.6, 8.6, 2.6), v(2.6, 9.4, 0.4), v(3.4, 9.0, -1.8) },
		{ 1.6, 1.4, 1.2 },
		{ 0.3, 0.3, 0.3 },
		rouge,
		{ cote = Vector3.yAxis }
	)
end)

-- 5. Tatou (Rare) : roulé en boule au moindre bruit (là, il est déroulé)
ajouter("Tatou", 5, "Rare", function(an)
	local peau, bande, bandeF, rose = c("#E3B9A0"), c("#A88C78"), c("#8E7462"), c("#F2A9A0")
	bloc(an, "Corps", v(0, 5.4, 0), 6.4, 5.0, 10.0, peau)
	-- carapace en bandes, qui alternent de teinte
	bloc(an, "Bouclier", v(0, 7.2, 3.4), 7.4, 4.4, 3.6, bande)
	for i = 1, 5 do
		bloc(
			an,
			"Bande" .. i,
			v(0, 8.0 - math.abs(i - 3) * 0.25, 1.6 - (i - 1) * 1.15),
			7.6 - math.abs(i - 3) * 0.3,
			3.6,
			1.0,
			i % 2 == 0 and bandeF or bande
		)
	end
	bloc(an, "Croupe", v(0, 6.8, -4.6), 7.2, 4.6, 3.2, bande)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.4, 4.4, 3.2, peau, { ep = 1.3, couleurPied = c("#6A5446") })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 2.4,
			4.6,
			-3.4,
			peau,
			{ ep = 1.4, cuisse = 1.2, couleurPied = c("#6A5446") }
		) -- cuisse 1.2 : à 1.3 le bas des pattes se superpose
	end
	local q = A.courbe(v(0, 5.6, -6.0), v(0, 4.6, -8.6), v(0, 2.4, -10.4), v(0, 1.0, -12.4), 5)
	chaine(an, "Queue", q, A.degrade(1.8, 0.6, 5), A.degrade(1.8, 0.6, 5), bande)
	local T = A.repere(v(0, 6.2, 6.4), -14)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.2, 3.4, peau)
	dans(an, "Casque", T, 0, 1.4, 0.2, 3.2, 0.8, 3.4, bande)
	chaine(an, "Museau", { p(T, 0, -0.4, 1.5), p(T, 0, -0.9, 5.2) }, { 1.8, 1.0 }, { 1.6, 0.9 }, peau)
	dans(an, "Nez", T, 0, -0.9, 5.4, 0.9, 0.7, 0.4, rose, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.3, 2.2, -0.9, 0.9, 2.0, 1.4, peau, { rot = rot(-15, 0, s[2] * 15) })
	end
	A.yeux(an, T, 1.5, 0.3, 1.0, 0.8)
end)

-- 6. Serpent à sonnette (Rare) : sa queue fait des maracas
ajouter("SerpentASonnette", 6, "Rare", function(an)
	local ecaille, losange, ventre = c("#C9A36A"), c("#7A5A34"), c("#EBD9B0")
	-- corps enroulé en spirale qui monte, puis cou dressé
	local pts = spirale(0, 0, 2.2, 6.0, 3.4, 1.5, 5.0, 14, math.pi / 2)
	local fin = pts[#pts]
	table.insert(pts, fin + v(-0.6, 3.6, 1.6))
	table.insert(pts, fin + v(-0.4, 7.6, 3.4))
	local n = #pts
	chaine(an, "Corps", pts, A.degrade(3.2, 2.0, n - 1), A.degrade(3.0, 1.9, n - 1), ecaille, { cote = Vector3.yAxis })
	-- losanges foncés sur le dos, un sur deux
	for i = 2, n - 2, 2 do
		local a, b = pts[i], pts[i + 1]
		local m = (a + b) / 2
		bloc(
			an,
			"Losange" .. i,
			m + v(0, 1.25, 0),
			1.2,
			0.6,
			1.2,
			losange,
			{ cube = true, rot = CFrame.lookAt(Vector3.zero, b - a).Rotation * rot(0, 45) }
		)
	end
	-- queue : départ de la spirale, sonnette en anneaux qui se lève comme une maraca
	local d = pts[1]
	chaine(
		an,
		"Queue",
		{ d, d + v(2.6, 0.2, 1.6), d + v(4.0, 2.4, 2.4) },
		{ 1.8, 1.2, 1.0 },
		{ 1.8, 1.2, 1.0 },
		ecaille
	)
	for i = 1, 4 do
		bloc(
			an,
			"Sonnette" .. i,
			d + v(4.2, 2.4 + i * 0.85, 2.5),
			1.5 - i * 0.12,
			0.7,
			1.5 - i * 0.12,
			i % 2 == 0 and ventre or c("#D8C49A")
		)
	end
	-- deux petites maracas de fête accrochées à la sonnette
	bloc(an, "Maraca", d + v(4.2, 6.9, 2.5), 1.4, 1.4, 1.4, c("#FF5A4A"))
	bloc(an, "MaracaRaie", d + v(4.2, 6.9, 2.5), 1.5, 0.35, 1.5, c("#FFD84A"), { cube = true })
	local T = A.repere(pts[n] + v(0, 0.6, 1.2), 4)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 2.2, 4.0, ecaille)
	dans(an, "Machoire", T, 0, -0.9, 0.6, 3.0, 0.8, 3.4, ventre)
	dans(an, "Front", T, 0, 1.2, -0.2, 2.6, 0.4, 2.6, losange, { cube = true })
	chaine(an, "Langue", { p(T, 0, -0.7, 2.2), p(T, 0, -0.9, 3.6) }, { 0.3, 0.25 }, { 0.12, 0.12 }, c("#E2384A"))
	for _, s in COTES do
		dans(
			an,
			"LangueBout" .. s[1],
			T,
			s[2] * 0.2,
			-0.95,
			3.95,
			0.18,
			0.12,
			0.6,
			c("#E2384A"),
			{ cube = true, rot = rot(0, s[2] * 25) }
		)
	end
	A.yeux(an, T, 1.55, 0.4, 1.2, 0.9)
end)

-- 7. Dromadaire (Épique) : tapis brodé sur sa bosse
ajouter("Dromadaire", 7, "Epique", function(an)
	local robe, ombre, sabot = c("#D7A866"), c("#B9874A"), c("#5A4636")
	bloc(an, "Corps", v(0, 15.2, 0), 7.6, 6.6, 15.0, robe)
	bloc(an, "Poitrine", v(0, 14.6, 5.6), 6.8, 6.6, 4.6, robe)
	bloc(an, "Bosse", v(0, 19.6, -0.6), 6.0, 4.4, 7.0, robe)
	bloc(an, "BosseHaut", v(0, 21.6, -0.6), 4.4, 1.6, 4.8, robe)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.4, 12.4, 5.4, robe, { ep = 1.7, pied = 1.0, couleurPied = sabot })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 2.5,
			13.2,
			-5.2,
			robe,
			{ ep = 1.8, cuisse = 1.5, pied = 1.0, couleurPied = sabot }
		)
		bloc(an, "Genou" .. s[1], v(s[2] * 2.4, 6.4, 5.0), 1.6, 1.4, 1.6, ombre)
	end
	bloc(an, "Queue", v(0, 14.4, -7.9), 0.8, 4.6, 0.8, robe, { rot = rot(-10) })
	bloc(an, "QueueTouffe", v(0, 11.8, -8.3), 1.2, 1.6, 1.2, ombre)
	-- cou en col de cygne : descend vers l'avant puis remonte
	local cou = A.courbe(v(0, 15.6, 7.0), v(0, 13.8, 11.0), v(0, 17.6, 13.4), v(0, 21.6, 13.0), 4)
	chaine(an, "Cou", cou, { 3.6, 3.0, 2.6, 2.4, 2.4 }, { 4.0, 3.2, 2.8, 2.6, 2.6 }, robe)
	local T = A.repere(v(0, 23.0, 14.0), -12)
	dans(an, "Tete", T, 0, 0, 0, 3.2, 3.2, 4.0, robe)
	dans(an, "Museau", T, 0, -0.6, 3.0, 2.8, 2.4, 2.8, ombre)
	dans(an, "Levre", T, 0, -1.6, 3.6, 2.6, 0.8, 1.8, A.nuance(ombre, -0.15))
	dans(an, "Narine", T, 0, -0.2, 4.45, 1.6, 0.3, 0.2, sabot, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.3, 1.9, -1.2, 0.7, 1.2, 0.8, robe, { rot = rot(-20, 0, s[2] * 20) })
		dans(an, "Cil" .. s[1], T, s[2] * 1.7, 0.95, 1.0, 0.2, 0.15, 0.9, NOIR, { cube = true })
	end
	A.yeux(an, T, 1.5, 0.3, 1.45, 0.9)
	-- tapis brodé rouge, bordure dorée, motif en losanges et pompons aux coins
	local tapis, or_, bleu = c("#B8283A"), c("#F2C230"), c("#2A5FB8")
	bloc(an, "Tapis", v(0, 18.7, -0.6), 8.4, 0.6, 8.0, tapis, { cube = true })
	for _, s in COTES do
		bloc(an, "TapisPan" .. s[1], v(s[2] * 4.05, 16.4, -0.6), 0.5, 4.6, 8.0, tapis, { cube = true })
		bloc(an, "Bordure" .. s[1], v(s[2] * 4.15, 14.0, -0.6), 0.5, 0.5, 8.2, or_, { cube = true })
		bloc(an, "Motif" .. s[1], v(s[2] * 4.38, 16.6, -0.6), 0.2, 1.8, 1.8, bleu, { cube = true, rot = rot(45) })
		bloc(an, "MotifCoeur" .. s[1], v(s[2] * 4.45, 16.6, -0.6), 0.15, 0.7, 0.7, or_, { cube = true, rot = rot(45) })
		for _, f in { -4.4, 3.2 } do
			bloc(
				an,
				"Pompon" .. s[1] .. (f > 0 and "Av" or "Ar"),
				v(s[2] * 4.2, 13.2, f),
				0.8,
				0.9,
				0.8,
				or_,
				{ cube = true }
			)
		end
	end
	bloc(an, "BordureAv", v(0, 19.05, 3.35), 8.6, 0.25, 0.4, or_, { cube = true })
	bloc(an, "BordureAr", v(0, 19.05, -4.55), 8.6, 0.25, 0.4, or_, { cube = true })
end)

-- 8. Caracal (Légendaire) : pompons d'or au bout des oreilles
ajouter("Caracal", 8, "Legendaire", function(an)
	local C = { poil = c("#C98E55"), ventre = c("#F6E3C8"), nez = c("#B0605A") }
	local noir = c("#2A1E1A")
	bloc(an, "Corps", v(0, 9.2, 0), 6.0, 5.4, 12.6, C.poil)
	bloc(an, "Poitrine", v(0, 9.0, 5.0), 5.4, 5.8, 3.8, C.ventre)
	bloc(an, "Croupe", v(0, 9.6, -4.6), 6.2, 5.6, 4.2, C.poil)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.9, 8.0, 5.2, C.poil, { ep = 1.6, couleurPied = C.ventre })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 2.0,
			9.0,
			-4.6,
			C.poil,
			{ ep = 1.7, cuisse = 1.6, couleurPied = C.ventre }
		)
	end
	local q = A.courbe(v(0, 10.6, -6.6), v(0, 9.6, -9.0), v(0, 7.6, -10.0), v(0, 6.6, -11.4), 3)
	chaine(an, "Queue", q, A.degrade(1.4, 1.2, 3), A.degrade(1.4, 1.2, 3), C.poil)
	bloc(an, "QueueBout", v(0, 6.2, -12.0), 1.2, 1.2, 1.0, noir)
	chaine(an, "Cou", { v(0, 10.4, 5.6), v(0, 12.4, 7.0) }, { 3.8, 3.4 }, { 3.6, 3.2 }, C.poil)
	local T = A.repere(v(0, 14.0, 8.0), -4)
	teteCarnivore(an, T, C)
	-- masque : larmes noires sous les yeux, trait noir au-dessus
	for _, s in COTES do
		dans(
			an,
			"Larme" .. s[1],
			T,
			s[2] * 1.2,
			-0.6,
			2.62,
			0.3,
			1.2,
			0.3,
			noir,
			{ cube = true, rot = rot(0, 0, s[2] * 12) }
		)
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.5, 1.45, 2.62, 1.0, 0.25, 0.25, noir, { cube = true })
		-- oreilles triangulaires dos noir, longs pinceaux noirs, pompons d'or au bout
		local base, haut = p(T, s[2] * 1.7, 2.2, -0.8), p(T, s[2] * 2.2, 5.4, -1.2)
		chaine(an, "Oreille" .. s[1], { base, haut }, { 2.4, 1.2 }, { 0.8, 0.6 }, noir)
		chaine(
			an,
			"OreilleInt" .. s[1],
			{ p(T, s[2] * 1.7, 2.6, -0.35), p(T, s[2] * 2.1, 4.6, -0.8) },
			{ 1.6, 0.6 },
			{ 0.3, 0.3 },
			C.ventre
		)
		chaine(an, "Pinceau" .. s[1], { haut, haut + v(s[2] * 0.2, 1.4, -0.2) }, { 0.4, 0.3 }, { 0.4, 0.3 }, noir)
		bloc(
			an,
			"Pompon" .. s[1],
			haut + v(s[2] * 0.25, 1.8, -0.25),
			0.8,
			0.8,
			0.8,
			c("#FFC83A"),
			{ matiere = NEON, cube = true }
		)
	end
	-- collier d'or d'un félin de légende
	bloc(an, "Collier", v(0, 11.2, 6.0), 4.4, 0.8, 4.0, c("#E8B830"), { matiere = METAL, rot = rot(-30) })
	bloc(an, "Medaille", v(0, 10.0, 8.1), 1.0, 1.0, 0.3, c("#FFC83A"), { matiere = NEON, cube = true })
end)

-- 9. Sphinx (Secret) : garde le secret des dunes
ajouter("Sphinx", 0, "Secret", function(an)
	local pierre, ombre, or_, bleu = c("#E2C17F"), c("#C29E5E"), c("#FFC83A"), c("#2848A8")
	-- couché, pattes avant allongées devant lui
	bloc(an, "Corps", v(0, 4.6, -2.0), 8.4, 6.4, 15.0, pierre)
	bloc(an, "Croupe", v(0, 5.2, -7.6), 8.8, 6.6, 5.0, pierre)
	bloc(an, "Poitrine", v(0, 7.0, 4.6), 7.4, 8.0, 4.8, pierre)
	for _, s in COTES do
		bloc(an, "PatteAv" .. s[1], v(s[2] * 2.6, 1.5, 9.0), 2.6, 3.0, 9.6, pierre)
		bloc(an, "PatteAvPied" .. s[1], v(s[2] * 2.6, 1.0, 14.6), 2.8, 2.0, 2.0, ombre)
		bloc(an, "Cuisse" .. s[1], v(s[2] * 4.1, 4.4, -6.6), 1.6, 6.0, 7.0, pierre)
		bloc(an, "PatteArPied" .. s[1], v(s[2] * 3.4, 1.0, -2.4), 2.4, 2.0, 3.4, ombre)
		-- hiéroglyphes dorés sur les flancs
		bloc(an, "Glyphe" .. s[1], v(s[2] * 4.25, 5.6, -2.0), 0.2, 1.6, 1.0, or_, { matiere = NEON, cube = true })
		bloc(an, "GlypheOeil" .. s[1], v(s[2] * 4.25, 4.6, 0.4), 0.2, 0.8, 1.8, bleu, { matiere = NEON, cube = true })
	end
	local q = A.courbe(v(0, 3.6, -10.2), v(3.6, 1.4, -11.8), v(5.6, 0.8, -8.0), v(5.4, 0.8, -4.2), 4)
	chaine(an, "Queue", q, A.degrade(1.2, 0.9, 4), A.degrade(1.2, 0.9, 4), pierre)
	local T = A.repere(v(0, 13.4, 5.6), 0)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 5.2, 4.4, pierre)
	dans(an, "Nez", T, 0, -0.4, 2.45, 0.9, 1.6, 0.7, ombre, { cube = true })
	dans(an, "Bouche", T, 0, -1.6, 2.3, 1.6, 0.3, 0.3, ombre, { cube = true })
	dans(an, "Barbe", T, 0, -3.6, 1.4, 1.2, 2.4, 1.0, bleu)
	A.yeux(an, T, 1.2, 0.5, 2.5, 0.8, c("#5AE0FF"))
	-- coiffe rayée bleu et or qui tombe sur les épaules
	dans(an, "Coiffe", T, 0, 1.6, -0.6, 5.8, 3.2, 5.4, or_)
	for i = 1, 3 do
		dans(an, "CoiffeRaie" .. i, T, 0, 0.4 + i * 0.85, -0.6, 6.0, 0.35, 5.6, bleu, { cube = true })
	end
	for _, s in COTES do
		dans(an, "Pan" .. s[1], T, s[2] * 3.1, -2.6, -0.4, 1.4, 6.8, 3.6, or_)
		for i = 1, 3 do
			dans(an, "PanRaie" .. s[1] .. i, T, s[2] * 3.1, -4.6 + i * 1.5, -0.4, 1.5, 0.35, 3.7, bleu, { cube = true })
		end
	end
	dans(an, "Uraeus", T, 0, 3.6, 2.3, 0.8, 1.6, 0.6, or_, { matiere = NEON, cube = true })
end)

if _G.AnimVers then
	return A.zone(2, ANIMAUX, _G.AnimVers)
end
return A.zone(2, ANIMAUX)
