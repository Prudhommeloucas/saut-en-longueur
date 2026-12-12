--!nocheck
-- Animaux de la zone 4 (Volcan), anatomie naturelle, même style que zone_02.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 4 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49) : la lave est un orange vif. Repère : x = côté,
-- y = hauteur, f = avant (voir 00_outils.luau).

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local NOIR, BLANC = A.NOIR, A.BLANC
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }
local LAVE, LAVE2, JAUNE = c("#FF7A2A"), c("#FFB03A"), c("#FFD34D")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Flamme en trois étages (rouge, orange, jaune) posée sur le point o (monde), hauteur h
local function flamme(an, nom, o, h)
	bloc(an, nom, o + v(0, h * 0.25, 0), h * 0.6, h * 0.5, h * 0.6, c("#FF5A2A"))
	bloc(an, nom .. "2", o + v(0, h * 0.6, 0), h * 0.42, h * 0.4, h * 0.42, LAVE, { rot = rot(0, 45) })
	bloc(an, nom .. "3", o + v(0, h * 0.9, 0), h * 0.22, h * 0.3, h * 0.22, JAUNE, { cube = true })
end

-- 1. Salamandre (Commun) : une petite flamme au bout de la queue
ajouter("Salamandre", 1, "Commun", function(an)
	local orange, fonce, ventre = c("#FF7A3D"), c("#E0602A"), c("#FFC08A")
	bloc(an, "Corps", v(0, 2.6, 0), 4.0, 2.6, 7.6, orange)
	bloc(an, "Ventre", v(0, 1.7, 0.2), 3.4, 0.8, 6.6, ventre)
	for i = 1, 3 do
		bloc(an, "Tache" .. i, v((i % 2 == 0) and 0.8 or -0.8, 3.95, 2.4 - i * 1.6), 1.2, 0.3, 1.2, JAUNE, { cube = true })
	end
	for _, s in COTES do
		for _, l in { { "Av", 2.6, 1 }, { "Ar", -2.4, -1 } } do
			chaine(an, "Patte" .. l[1] .. s[1], {
				v(s[2] * 1.8, 2.4, l[2]),
				v(s[2] * 3.2, 2.6, l[2] + l[3] * 0.3),
				v(s[2] * 3.6, 0.4, l[2] + l[3] * 0.8),
			}, { 1.0, 0.8, 0.7 }, { 1.0, 0.8, 0.7 }, orange)
			bloc(an, "Main" .. l[1] .. s[1], v(s[2] * 3.8, 0.2, l[2] + l[3] * 1.2), 1.5, 0.4, 1.5, fonce, { cube = true })
		end
	end
	-- queue qui s'enroule vers le haut, petite flamme au bout
	local q = A.courbe(v(0, 2.6, -3.6), v(0, 2.0, -7.6), v(0, 4.6, -9.6), v(0, 7.0, -7.4), 6)
	chaine(an, "Queue", q, A.degrade(2.2, 0.7, 6), A.degrade(1.8, 0.6, 6), orange)
	flamme(an, "Flamme", q[#q] + v(0, 0.2, 0.2), 2.6)
	chaine(an, "Cou", { v(0, 2.8, 3.6), v(0, 3.8, 5.0) }, { 2.8, 2.4 }, { 2.0, 1.8 }, orange)
	local T = A.repere(v(0, 4.4, 5.8), 8)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 2.4, 3.4, orange)
	dans(an, "Museau", T, 0, -0.3, 2.0, 2.8, 1.6, 1.2, orange)
	dans(an, "Bouche", T, 0, -0.85, 1.9, 2.4, 0.2, 1.4, c("#B8401A"), { cube = true })
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 1.45, -0.6, 1.6, 0.4, 0.5, 0.6, c("#FF9AB0"), { cube = true })
	end
	A.yeux(an, T, 1.55, 0.6, 1.3, 0.9)
end)

-- 2. Crabe des braises (Commun) : pinces chaudes, câlins tièdes
ajouter("CrabeDesBraises", 2, "Commun", function(an)
	local rouge, fonce, creme = c("#E2483A"), c("#B8302A"), c("#FFF2E0")
	bloc(an, "Corps", v(0, 3.2, 0), 8.4, 2.8, 6.4, rouge)
	bloc(an, "Dos", v(0, 4.6, -0.2), 7.0, 1.0, 5.2, fonce)
	-- fissures de braise sur la carapace
	bloc(an, "Braise1", v(-1.4, 5.15, 0.4), 2.4, 0.2, 0.5, LAVE, { cube = true, rot = rot(0, 25) })
	bloc(an, "Braise2", v(1.6, 5.15, -0.8), 2.0, 0.2, 0.5, LAVE2, { cube = true, rot = rot(0, -30) })
	bloc(an, "Ventre", v(0, 1.9, 0.4), 6.4, 0.6, 4.6, creme)
	for _, s in COTES do
		for i = 1, 3 do
			local f = 1.6 - (i - 1) * 1.6
			chaine(
				an,
				"Patte" .. s[1] .. i,
				{ v(s[2] * 4.0, 3.0, f), v(s[2] * 6.2, 3.6, f - 0.2), v(s[2] * 7.2, 0.25, f - 0.6) },
				{ 0.9, 0.7, 0.5 },
				{ 0.9, 0.7, 0.5 },
				fonce
			)
		end
		-- bras levés, grosses pinces ouvertes
		chaine(
			an,
			"Bras" .. s[1],
			{ v(s[2] * 3.4, 3.4, 2.8), v(s[2] * 5.2, 4.6, 4.2), v(s[2] * 5.0, 6.6, 5.0) },
			{ 1.4, 1.2, 1.2 },
			{ 1.4, 1.2, 1.2 },
			rouge
		)
		bloc(an, "Pince" .. s[1], v(s[2] * 5.0, 7.8, 5.2), 2.6, 2.4, 2.2, rouge)
		bloc(an, "PinceHaut" .. s[1], v(s[2] * 5.0, 9.6, 5.4), 1.2, 1.8, 1.0, fonce, { rot = rot(-15, 0, s[2] * 10) })
		bloc(an, "PinceBas" .. s[1], v(s[2] * 4.0, 9.2, 5.4), 0.9, 1.2, 0.9, fonce, { rot = rot(-10, 0, -s[2] * 20) })
		-- yeux sur pédoncules
		chaine(an, "Pedoncule" .. s[1], { v(s[2] * 1.2, 4.6, 2.6), v(s[2] * 1.4, 6.6, 3.0) }, { 0.5, 0.45 }, { 0.5, 0.45 }, rouge)
		bloc(an, "Globe" .. s[1], v(s[2] * 1.4, 7.1, 3.0), 1.4, 1.4, 1.4, creme)
	end
	local T = A.repere(v(0, 7.1, 3.7), 0)
	A.yeux(an, T, 1.4, 0.05, 0.05, 0.8)
	dans(an, "Bouche", T, 0, -4.2, -0.4, 1.6, 0.3, 0.3, c("#8A2018"), { cube = true })
end)

-- 3. Chauve-souris (Peu commun) : sa petite lanterne de lave
ajouter("ChauveSouris", 3, "PeuCommun", function(an)
	local violet, aile, ventre, rose = c("#6B4A8A"), c("#4A3466"), c("#9C7BB8"), c("#FF9AB8")
	local nervure, metal = c("#5F467D"), c("#3A2A2A")
	-- assise sur ses pattes, ailes à demi ouvertes
	bloc(an, "Corps", v(0, 5.2, 0), 4.2, 5.4, 3.8, violet)
	bloc(an, "Ventre", v(0, 4.8, 1.2), 3.2, 4.0, 1.8, ventre)
	for _, s in COTES do
		chaine(an, "Patte" .. s[1], { v(s[2] * 1.2, 2.8, 0), v(s[2] * 1.3, 0.4, 0.4) }, { 0.7, 0.5 }, { 0.7, 0.5 }, aile)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.3, 0.25, 0.9), 1.0, 0.5, 1.4, metal, { cube = true })
		-- bras de l'aile (os), doigts en éventail, membrane entre eux
		local epaule, coude = v(s[2] * 2.0, 6.6, 0), v(s[2] * 4.6, 7.6, -0.6)
		chaine(an, "Bras" .. s[1], { epaule, coude }, { 0.7, 0.6 }, { 0.7, 0.6 }, nervure)
		for i, d in { { 7.4, 9.6 }, { 8.2, 6.6 }, { 6.8, 3.8 } } do
			local bout = v(s[2] * d[1], d[2], -0.9)
			chaine(an, "Doigt" .. s[1] .. i, { coude, bout }, { 0.35, 0.3 }, { 0.35, 0.3 }, nervure)
			local base = (i == 3) and v(s[2] * 2.2, 3.8, -0.4) or v(s[2] * (2.4 + i * 0.5), 6.0 - i * 0.6, -0.5)
			local milieu = (coude + bout) / 2
			chaine(an, "Membrane" .. s[1] .. i, { (base + milieu) / 2 + v(0, 0.6, 0), milieu }, { 2.6, 2.0 }, { 0.25, 0.25 }, aile, {
				cote = Vector3.yAxis,
			})
		end
		bloc(an, "Membrane" .. s[1], v(s[2] * 3.8, 6.0, -0.6), 3.0, 3.6, 0.3, aile, { rot = rot(0, 0, s[2] * 15) })
	end
	local T = A.repere(v(0, 9.4, 0.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 4.0, 3.4, 3.4, violet)
	dans(an, "Museau", T, 0, -0.7, 1.9, 2.0, 1.4, 1.0, ventre)
	dans(an, "Nez", T, 0, -0.3, 2.45, 0.8, 0.5, 0.2, rose, { cube = true })
	for _, s in COTES do
		-- grandes oreilles pointues
		chaine(an, "Oreille" .. s[1], { p(T, s[2] * 1.2, 1.4, -0.3), p(T, s[2] * 2.2, 4.4, -0.6) }, { 1.8, 0.6 }, { 0.5, 0.4 }, violet)
		chaine(an, "OreilleInt" .. s[1], { p(T, s[2] * 1.25, 1.9, 0.0), p(T, s[2] * 2.0, 3.8, -0.3) }, { 1.0, 0.4 }, { 0.2, 0.2 }, rose)
		dans(an, "Croc" .. s[1], T, s[2] * 0.4, -1.5, 2.35, 0.3, 0.5, 0.2, BLANC, { cube = true })
	end
	A.yeux(an, T, 1.0, 0.4, 1.75, 0.9)
	-- petite lanterne de lave tenue au bout de l'aile droite
	local L = v(3.2, 3.0, 1.6)
	chaine(an, "Anse", { v(3.4, 6.0, -0.6), L + v(0, 1.4, 0) }, { 0.2, 0.2 }, { 0.2, 0.2 }, metal)
	bloc(an, "Lanterne", L, 1.4, 1.8, 1.4, LAVE2)
	bloc(an, "LanterneHaut", L + v(0, 1.1, 0), 1.6, 0.4, 1.6, metal, { cube = true })
	bloc(an, "LanterneBas", L + v(0, -1.1, 0), 1.6, 0.4, 1.6, metal, { cube = true })
	bloc(an, "LanterneCoeur", L, 0.7, 1.0, 1.5, JAUNE, { cube = true })
end)

-- 4. Bélier de cendre (Peu commun) : laine de cendre, cornes de braise
ajouter("BelierDeCendre", 4, "PeuCommun", function(an)
	local laine, laineC, visage, sabot = c("#8E8A88"), c("#A8A4A2"), c("#3A3434"), c("#2A2424")
	bloc(an, "Corps", v(0, 8.0, 0), 7.4, 6.4, 11.0, laine)
	-- touffes de laine qui débordent
	for i, t in { { -2.6, 10.8, 3.0 }, { 2.4, 11.0, 0.6 }, { -2.2, 11.0, -2.6 }, { 2.6, 10.6, -3.6 }, { 0, 11.4, -0.8 } } do
		bloc(an, "Touffe" .. i, v(t[1], t[2], t[3]), 3.0, 1.6, 3.0, laineC)
	end
	for i, t in { { -3.8, 8.6, 2.0 }, { 3.8, 8.0, -1.4 }, { -3.8, 7.4, -3.4 }, { 3.8, 7.6, 2.6 } } do
		bloc(an, "Flanc" .. i, v(t[1], t[2], t[3]), 0.8, 2.4, 2.6, laineC, { cube = true })
	end
	-- braises dans la laine
	bloc(an, "Braise1", v(-1.8, 11.6, 2.2), 0.6, 0.3, 0.6, LAVE, { cube = true })
	bloc(an, "Braise2", v(1.8, 11.85, -2.2), 0.6, 0.3, 0.6, LAVE2, { cube = true })
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.4, 6.0, 4.0, visage, { ep = 1.4, pied = 0.9, couleurPied = sabot, sabot = true })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 2.4,
			6.6,
			-4.0,
			visage,
			{ ep = 1.5, cuisse = 1.2, pied = 0.9, couleurPied = sabot, sabot = true }
		)
	end
	bloc(an, "Queue", v(0, 9.0, -5.9), 1.8, 2.0, 1.4, laineC)
	chaine(an, "Cou", { v(0, 9.0, 5.0), v(0, 10.8, 6.6) }, { 3.4, 3.0 }, { 3.2, 2.8 }, laine)
	local T = A.repere(v(0, 11.8, 7.6), -18)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.6, 4.0, visage)
	dans(an, "Museau", T, 0, -0.8, 2.6, 2.6, 2.2, 1.8, c("#5A5050"))
	dans(an, "Nez", T, 0, -0.4, 3.55, 1.2, 0.4, 0.2, NOIR, { cube = true })
	dans(an, "Frange", T, 0, 1.9, 0.6, 3.2, 1.2, 2.4, laineC)
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.2, 0.2, -0.4, 1.6, 0.6, 1.0, visage, { rot = rot(0, 0, -s[2] * 20) })
		-- corne qui s'enroule en spirale de braise autour de l'oreille
		local pts = {}
		for i = 0, 6 do
			local a = i / 6 * math.pi * 1.6
			local r = 1.9 - i * 0.12
			table.insert(pts, p(T, s[2] * (1.6 + i * 0.12), 1.4 + math.cos(a) * r - 0.6, -0.8 - math.sin(a) * r + 0.4))
		end
		chaine(an, "Corne" .. s[1], pts, A.degrade(1.4, 0.6, 6), A.degrade(1.4, 0.6, 6), LAVE)
		dans(an, "CorneBout" .. s[1], A.repere(pts[#pts], 0), 0, 0, 0, 0.5, 0.5, 0.5, JAUNE, { cube = true })
	end
	A.yeux(an, T, 1.85, 0.4, 1.3, 0.8)
end)

-- 5. Tortue volcanique (Rare) : un petit volcan sur le dos
ajouter("TortueVolcanique", 5, "Rare", function(an)
	local peau, peauF, carap, bord = c("#6E8A5A"), c("#587048"), c("#4A3A36"), c("#6A5650")
	bloc(an, "Corps", v(0, 4.0, 0), 8.0, 3.4, 10.0, peau)
	-- carapace en dôme bas, bord clair, plaques
	bloc(an, "Carapace", v(0, 6.0, 0), 10.0, 3.0, 11.4, carap)
	bloc(an, "CarapaceHaut", v(0, 7.8, 0), 7.6, 1.6, 8.6, carap)
	bloc(an, "Bord", v(0, 4.6, 0), 10.6, 0.8, 12.0, bord)
	-- le petit volcan, avec sa lave qui coule
	bloc(an, "Volcan", v(0, 9.6, -0.4), 4.6, 2.4, 4.6, c("#5A4A44"))
	bloc(an, "VolcanHaut", v(0, 11.2, -0.4), 3.0, 1.4, 3.0, c("#6A5850"))
	bloc(an, "Cratere", v(0, 11.95, -0.4), 2.0, 0.2, 2.0, LAVE, { cube = true })
	bloc(an, "Coulee1", v(1.2, 10.6, 1.0), 0.6, 2.4, 0.6, LAVE, { cube = true, rot = rot(0, 0, -25) })
	bloc(an, "Coulee2", v(-1.3, 10.4, -1.7), 0.6, 2.0, 0.6, LAVE2, { cube = true, rot = rot(0, 0, 25) })
	bloc(an, "Fumee", v(0.3, 12.6, -0.4), 1.6, 1.2, 1.6, c("#B8B0AC"))
	bloc(an, "Fumee2", v(-0.4, 13.6, -0.8), 1.2, 1.0, 1.2, c("#D0CAC6"))
	for _, s in COTES do
		-- pattes trapues d'éléphant, un peu écartées
		for _, l in { { "Av", 3.2 }, { "Ar", -3.4 } } do
			chaine(an, "Patte" .. l[1] .. s[1], { v(s[2] * 3.4, 4.0, l[2]), v(s[2] * 4.2, 0.8, l[2] + 0.4) }, { 2.4, 2.2 }, { 2.4, 2.2 }, peau)
			bloc(an, "Pied" .. l[1] .. s[1], v(s[2] * 4.3, 0.5, l[2] + 0.6), 2.6, 1.0, 2.8, peauF)
		end
	end
	bloc(an, "Queue", v(0, 3.4, -5.6), 1.2, 1.0, 1.6, peau, { rot = rot(-20) })
	chaine(an, "Cou", { v(0, 4.4, 5.4), v(0, 6.0, 7.6) }, { 2.8, 2.4 }, { 2.6, 2.2 }, peau)
	local T = A.repere(v(0, 6.8, 8.8), 6)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.0, 3.8, peau)
	dans(an, "Bec", T, 0, -0.6, 2.0, 2.6, 1.6, 1.0, peauF)
	dans(an, "Bouche", T, 0, -1.0, 1.9, 2.8, 0.2, 1.2, c("#3A4A30"), { cube = true })
	A.yeux(an, T, 1.6, 0.5, 1.4, 0.85)
end)

-- 6. Lion de magma (Rare) : une crinière de lave qui coule
ajouter("LionDeMagma", 6, "Rare", function(an)
	local fauve, creme, nez = c("#D9894A"), c("#F2C089"), c("#6A3A2A")
	bloc(an, "Corps", v(0, 9.4, -0.6), 6.6, 5.8, 13.0, fauve)
	bloc(an, "Poitrine", v(0, 9.2, 4.8), 6.2, 6.4, 3.6, fauve)
	bloc(an, "Ventre", v(0, 7.0, -0.4), 5.2, 1.6, 10.0, creme)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.1, 8.2, 5.0, fauve, { ep = 1.8, couleurPied = creme })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 2.2, 9.4, -5.4, fauve, { ep = 2.0, cuisse = 1.5, couleurPied = creme })
	end
	local q = A.courbe(v(0, 11.0, -7.0), v(0, 10.0, -10.0), v(0, 6.8, -11.0), v(0, 7.6, -13.6), 4)
	chaine(an, "Queue", q, A.degrade(1.2, 0.8, 4), A.degrade(1.2, 0.8, 4), fauve)
	flamme(an, "QueueFlamme", q[#q] + v(0, -0.4, -0.4), 2.2)
	chaine(an, "Cou", { v(0, 10.6, 5.4), v(0, 12.6, 6.8) }, { 4.2, 3.8 }, { 4.0, 3.6 }, fauve)
	local T = A.repere(v(0, 14.2, 7.8), -4)
	-- crinière de lave : couronne de blocs orange et jaunes, gouttes qui coulent
	dans(an, "Criniere", T, 0, 0, -1.0, 9.0, 8.4, 3.6, LAVE)
	dans(an, "Criniere2", T, 0, 0.2, -1.6, 7.4, 7.0, 3.2, c("#FF5A2A"))
	for i, g in { { -3.6, -3.4 }, { 3.4, -3.8 }, { -1.6, -4.4 }, { 1.8, -4.6 }, { 0, -4.0 } } do
		dans(an, "Goutte" .. i, T, g[1], g[2] - 0.6, -0.4, 1.0, 2.0, 1.0, i % 2 == 0 and JAUNE or LAVE2)
	end
	for i, g in { { -3.2, 3.6 }, { 3.0, 3.8 }, { 0, 4.4 } } do
		dans(an, "Meche" .. i, T, g[1], g[2], -0.8, 1.6, 1.4, 1.6, JAUNE)
	end
	dans(an, "Tete", T, 0, 0, 0.6, 5.2, 4.8, 4.8, fauve)
	dans(an, "Museau", T, 0, -1.2, 3.2, 3.2, 2.4, 2.0, creme)
	dans(an, "Nez", T, 0, -0.2, 4.25, 1.4, 0.9, 0.4, nez, { cube = true })
	dans(an, "Bouche", T, 0, -2.0, 4.15, 1.6, 0.3, 0.3, nez, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.0, 2.6, 0.2, 1.4, 1.4, 0.8, fauve)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 2.0, 2.5, 0.65, 0.8, 0.8, 0.2, c("#FFB4A0"), { cube = true })
	end
	A.yeux(an, T, 1.45, 0.6, 3.0, 0.95)
end)

-- 7. Golem de lave (Épique) : un cœur de lave qui bat
ajouter("GolemDeLave", 7, "Epique", function(an)
	local roche, rocheF, rocheC = c("#7A6862"), c("#64544E"), c("#8C7870")
	-- debout, massif, grands bras jusqu'au sol
	bloc(an, "Corps", v(0, 11.6, 0), 11.0, 9.0, 7.6, roche)
	bloc(an, "Epaules", v(0, 16.2, -0.2), 14.0, 3.4, 7.0, rocheC)
	bloc(an, "Bassin", v(0, 7.0, 0), 8.6, 2.8, 6.4, rocheF)
	-- cœur de lave au milieu du torse, fissures qui en partent
	bloc(an, "Coeur", v(0, 12.4, 3.8), 3.0, 3.0, 0.4, LAVE, { cube = true, rot = rot(0, 0, 45) })
	bloc(an, "CoeurMilieu", v(0, 12.4, 3.9), 1.6, 1.6, 0.4, JAUNE, { cube = true, rot = rot(0, 0, 45) })
	for i, f in { { -3.2, 14.4, 30 }, { 3.0, 10.0, 35 }, { -3.0, 9.4, -30 }, { 3.4, 14.6, -25 } } do
		bloc(an, "Fissure" .. i, v(f[1], f[2], 3.82), 2.4, 0.35, 0.2, LAVE2, { cube = true, rot = rot(0, 0, f[3]) })
	end
	for _, s in COTES do
		chaine(an, "Jambe" .. s[1], { v(s[2] * 2.8, 6.6, 0), v(s[2] * 3.0, 3.2, 0.4), v(s[2] * 3.0, 1.2, 0.4) }, { 3.8, 3.4, 3.4 }, { 3.8, 3.4, 3.4 }, roche)
		bloc(an, "Pied" .. s[1], v(s[2] * 3.0, 0.7, 1.2), 4.0, 1.4, 5.2, rocheF)
		chaine(
			an,
			"Bras" .. s[1],
			{ v(s[2] * 7.0, 16.2, 0), v(s[2] * 8.2, 11.0, 0.8), v(s[2] * 8.0, 5.8, 2.0) },
			{ 3.6, 3.2, 3.4 },
			{ 3.6, 3.2, 3.4 },
			roche
		)
		bloc(an, "Poing" .. s[1], v(s[2] * 8.0, 4.0, 2.4), 4.2, 3.6, 4.2, rocheC)
		bloc(an, "PoingLave" .. s[1], v(s[2] * 8.0, 4.0, 4.55), 2.4, 0.35, 0.2, LAVE, { cube = true })
		bloc(an, "Rocher" .. s[1], v(s[2] * 5.4, 18.4, -0.6), 2.6, 1.6, 2.8, rocheF)
	end
	local T = A.repere(v(0, 20.0, 0.6), 0)
	dans(an, "Tete", T, 0, 0, 0, 5.4, 4.4, 5.0, roche)
	dans(an, "Front", T, 0, 1.6, 0.6, 5.8, 1.4, 4.2, rocheF)
	dans(an, "Bouche", T, 0, -1.2, 2.55, 2.4, 0.4, 0.2, LAVE, { cube = true })
	A.yeux(an, T, 1.3, 0.2, 2.65, 0.9, JAUNE)
end)

-- Plume plate de a à b (monde), à plat dans le plan de normale nrm : largeur dans ce plan, épaisseur ep le long de nrm
local function plume(an, nom, a, b, larg, ep, couleur, nrm)
	A.segment(an, nom, a, b, larg, ep, couleur, { cote = (b - a).Unit:Cross(nrm) })
end

-- Aile en éventail de plumes (côté s) : bras de l'épaule e au poignet w puis à la pointe t ; n plumes du bras vers
-- la pointe, de « vers le bas et dehors » à « vers le haut et dehors » ; un rang de couvertures plus courtes devant.
local function aileDePlumes(an, nom, s, e, w, t, n, longueur, couleurs, couverture)
	chaine(an, nom, { e, w, t }, { 2.4, 1.8, 1.0 }, { 1.0, 0.8, 0.6 }, couleurs[1])
	for k = 0, n - 1 do
		local u = k / (n - 1)
		local racine = u < 0.5 and e:Lerp(w, u * 2) or w:Lerp(t, (u - 0.5) * 2)
		local ang = math.rad(-40 + 105 * u)
		local dir = v(s * math.cos(ang), math.sin(ang), -0.35).Unit
		local L = longueur * (0.75 + 0.45 * u)
		plume(an, nom .. "Plume" .. k, racine, racine + dir * L, 1.5, 0.35, couleurs[(k % #couleurs) + 1], Vector3.zAxis)
		plume(an, nom .. "Bout" .. k, racine + dir * (L - 0.2), racine + dir * (L + 1.0), 1.0, 0.3, couleurs[#couleurs], Vector3.zAxis)
		if k % 2 == 0 then
			plume(an, nom .. "Couv" .. k, racine + v(0, 0, 0.35), racine + v(0, 0, 0.35) + dir * L * 0.5, 1.7, 0.3, couverture, Vector3.zAxis)
		end
	end
end

-- 8. Phénix (Mythique) : renaît de ses cendres en souriant
ajouter("Phenix", 8, "Mythique", function(an)
	local rouge, orange, ambre, pale, patte = c("#FF5A2A"), c("#FF7A2A"), c("#FFB03A"), c("#FFE58A"), c("#C8401A")
	-- oiseau debout, corps penché, plumage en écailles sur la poitrine
	bloc(an, "Corps", v(0, 10.0, 0), 5.6, 6.4, 8.0, rouge, { rot = rot(30) })
	bloc(an, "Ventre", v(0, 9.4, 1.6), 4.4, 5.0, 4.0, ambre, { rot = rot(30) })
	for i = 1, 3 do
		for j = -1, 1 do
			bloc(an, "Ecaille" .. i .. (j + 2), v(j * 1.3, 12.2 - i * 1.4, 3.6 - i * 0.7), 1.4, 1.0, 0.5, i % 2 == 0 and pale or ambre, {
				rot = rot(30, 0, j * 8),
				cube = true,
			})
		end
	end
	-- collerette de plumes au bas du cou
	for i = 0, 5 do
		local a = i / 5 * math.pi
		local o = v(math.cos(a) * 2.2, 13.0, 2.0 - math.sin(a) * 0.4)
		plume(an, "Collerette" .. i, o, o + v(math.cos(a) * 1.4, -1.8, 0.8), 1.2, 0.3, i % 2 == 0 and orange or ambre, Vector3.zAxis)
	end
	for _, s in COTES do
		chaine(an, "Patte" .. s[1], { v(s[2] * 1.4, 7.6, -0.4), v(s[2] * 1.5, 4.4, -1.4), v(s[2] * 1.5, 0.6, 0.0) }, { 1.6, 0.7, 0.6 }, { 1.6, 0.7, 0.6 }, patte)
		for i = -1, 1 do
			bloc(an, "Doigt" .. s[1] .. (i + 2), v(s[2] * 1.5 + i * 0.6, 0.25, 0.9), 0.4, 0.5, 2.0, patte, { cube = true, rot = rot(0, -i * 25) })
		end
		-- plumes de cuisse
		plume(an, "Culotte" .. s[1], v(s[2] * 1.8, 9.0, -0.6), v(s[2] * 2.0, 6.6, -1.4), 2.0, 0.5, orange, Vector3.xAxis)
		-- aile levée en éventail, du rouge au jaune
		aileDePlumes(
			an,
			"Aile" .. s[1],
			s[2],
			v(s[2] * 2.6, 12.4, 0.4),
			v(s[2] * 6.0, 15.6, -0.6),
			v(s[2] * 8.6, 19.4, -1.6),
			9,
			6.0,
			{ rouge, orange, ambre, pale },
			ambre
		)
	end
	-- traîne de cinq grandes plumes en éventail, bout clair
	for i = -2, 2 do
		local dy = (i % 2) * 0.3 -- plumes voisines décalées : pas de faces superposées
		local q = A.courbe(
			v(i * 0.6, 8.4 + dy, -3.6),
			v(i * 1.4, 5.6 + dy, -8.0),
			v(i * 2.4, 4.4 + dy, -12.0),
			v(i * 3.0, 5.6 - math.abs(i) * 0.6 + dy, -15.0),
			5
		)
		chaine(an, "Traine" .. (i + 3), q, A.degrade(1.4 - (i % 2) * 0.15, 2.0 - (i % 2) * 0.2, 5), A.degrade(0.5, 0.4, 5), i % 2 == 0 and rouge or orange, { cote = Vector3.xAxis })
		bloc(an, "TraineBout" .. (i + 3), q[#q] + v(0, 0.2, -0.6), 2.2, 0.5, 1.8, pale, { cube = true })
		bloc(an, "TraineOeil" .. (i + 3), q[#q] + v(0, 0.5, -0.6), 1.0, 0.2, 0.9, rouge, { cube = true })
	end
	chaine(an, "Cou", { v(0, 12.6, 2.4), v(0, 15.2, 3.2) }, { 3.0, 2.6 }, { 3.0, 2.6 }, rouge)
	local T = A.repere(v(0, 16.6, 3.6), 0)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.4, 3.8, rouge)
	chaine(an, "Bec", { p(T, 0, -0.2, 1.8), p(T, 0, -0.9, 3.6) }, { 1.2, 0.4 }, { 1.0, 0.4 }, ambre)
	dans(an, "Sourire", T, 0, -0.9, 1.9, 1.6, 0.2, 0.3, c("#8A2018"), { cube = true })
	-- huppe de cinq plumes de feu
	for i = -2, 2 do
		local a, b = p(T, i * 0.5, 1.4, -0.4), p(T, i * 1.2, 4.6 - math.abs(i) * 0.7, -1.8)
		plume(an, "Huppe" .. (i + 3), a, b, 0.9, 0.3, i == 0 and JAUNE or (i % 2 == 0 and orange or ambre), Vector3.zAxis)
	end
	A.yeux(an, T, 1.5, 0.4, 1.4, 0.85)
end)

-- 9. Dragon de lave (Secret) : né d'une étoile tombée dans le volcan
ajouter("DragonDeLave", 0, "Secret", function(an)
	local nuit, nuitC, aileC, aileL, corne = c("#24182E"), c("#2E2040"), c("#3A2648"), c("#5A3060"), c("#FFB03A")
	local cyan, cyanC = c("#6EE7FF"), c("#BFF6FF")
	bloc(an, "Corps", v(0, 10.0, -0.6), 8.0, 7.0, 14.0, nuit)
	bloc(an, "Poitrine", v(0, 9.8, 5.2), 7.2, 7.6, 4.4, nuit)
	-- ventre de lave en plaques
	for i = 1, 4 do
		bloc(an, "Plaque" .. i, v(0, 6.35, 4.6 - i * 2.6), 5.6 - math.abs(i - 2.5) * 0.4, 0.4, 2.2, i % 2 == 0 and LAVE2 or LAVE, { cube = true })
	end
	-- crête dorsale
	for i = 1, 5 do
		bloc(an, "Crete" .. i, v(0, 13.9, 5.4 - i * 2.4), 0.6, 1.8 - math.abs(i - 3) * 0.3, 1.4, corne, { rot = rot(-20), cube = true })
	end
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.8, 8.6, 5.4, nuit, { ep = 2.2, couleurPied = nuitC })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 3.0, 9.8, -5.4, nuit, { ep = 2.4, cuisse = 1.5, couleurPied = nuitC })
		for i = 1, 2 do
			bloc(an, "Griffe" .. s[1] .. i, v(s[2] * (2.4 + i * 0.6), 0.35, 6.2), 0.4, 0.7, 0.6, corne, { cube = true })
		end
		-- grandes ailes déployées : bras jusqu'au poignet, quatre doigts en éventail, membrane entre chaque doigt
		local epaule = v(s[2] * 3.6, 13.0, 1.6)
		local poignet = v(s[2] * 9.0, 20.0, -0.6)
		chaine(an, "AileBras" .. s[1], { epaule, (epaule + poignet) / 2 + v(0, 0.6, 0), poignet }, { 1.6, 1.3, 1.0 }, { 1.6, 1.3, 1.0 }, nuitC)
		bloc(an, "AileGriffe" .. s[1], poignet + v(0, 0.9, 0.4), 0.6, 1.4, 0.6, corne, { cube = true, rot = rot(20) })
		local bouts = {
			v(s[2] * 17.0, 18.6, -2.4),
			v(s[2] * 16.4, 12.6, -4.6),
			v(s[2] * 13.0, 8.6, -6.6),
			v(s[2] * 8.4, 8.0, -7.6),
		}
		for i, b in bouts do
			chaine(an, "AileDoigt" .. s[1] .. i, { poignet, (poignet + b) / 2, b }, { 0.7, 0.55, 0.35 }, { 0.7, 0.55, 0.35 }, corne)
		end
		-- membranes : un éventail par paire de doigts (étroit au poignet, large au bord), la dernière jusqu'au flanc
		local bords = { bouts[1], bouts[2], bouts[3], bouts[4], epaule + v(0, -2.4, -4.4) }
		for i = 1, 4 do
			local a, b = bords[i], bords[i + 1]
			local m = (a + b) / 2
			local larg = (a - b).Magnitude
			local nrm = (a - poignet):Cross(b - poignet).Unit
			local base = poignet + (m - poignet) * 0.08
			local mil = poignet + (m - poignet) * 0.55
			local cote = (a - b).Unit
			A.segment(an, "AileToile" .. s[1] .. i, base, mil, larg * 0.32, 0.3, i % 2 == 0 and aileL or aileC, { cote = cote, cube = true })
			A.segment(an, "AileToileBord" .. s[1] .. i, mil - (m - poignet).Unit * 0.3, m - (m - poignet).Unit * 0.4, larg * 0.78, 0.26, i % 2 == 0 and aileL or aileC, {
				cote = cote,
				cube = true,
			})
		end
	end
	local q = A.courbe(v(0, 10.4, -7.4), v(0, 8.0, -12.0), v(4.0, 3.0, -14.0), v(7.0, 1.6, -10.0), 6)
	chaine(an, "Queue", q, A.degrade(3.6, 1.0, 6), A.degrade(3.4, 0.9, 6), nuit)
	bloc(an, "QueuePointe", q[#q] + v(0.6, 0, 0.8), 1.6, 1.0, 2.2, corne, { rot = rot(0, -40) })
	chaine(an, "Cou", { v(0, 11.6, 6.4), v(0, 14.6, 8.8), v(0, 17.0, 9.8) }, { 4.4, 3.8, 3.4 }, { 4.4, 3.8, 3.4 }, nuit)
	local T = A.repere(v(0, 18.4, 11.0), -10)
	dans(an, "Tete", T, 0, 0, 0, 5.0, 4.2, 5.4, nuit)
	dans(an, "Museau", T, 0, -0.8, 3.6, 3.6, 2.4, 3.4, nuitC)
	dans(an, "Machoire", T, 0, -1.9, 3.0, 3.2, 0.6, 3.6, LAVE)
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.9, -0.1, 5.35, 0.5, 0.4, 0.2, LAVE2, { cube = true })
		chaine(an, "Corne" .. s[1], { p(T, s[2] * 1.6, 1.8, -1.6), p(T, s[2] * 2.4, 3.6, -3.6), p(T, s[2] * 2.6, 4.2, -5.6) }, { 1.0, 0.7, 0.3 }, { 1.0, 0.7, 0.3 }, corne)
		dans(an, "Croc" .. s[1], T, s[2] * 1.2, -2.4, 4.6, 0.4, 0.7, 0.4, BLANC, { cube = true })
	end
	A.yeux(an, T, 1.85, 0.6, 2.2, 1.0, c("#FFD34D"))
	-- l'étoile tombée : sur le front, en cyan
	dans(an, "Etoile", T, 0, 1.4, 2.55, 1.4, 1.4, 0.3, cyan, { cube = true, rot = rot(0, 0, 45) })
	dans(an, "EtoileCoeur", T, 0, 1.4, 2.65, 0.7, 0.7, 0.3, cyanC, { cube = true, rot = rot(0, 0, 45) })
end)

if _G.AnimVers then
	return A.zone(4, ANIMAUX, _G.AnimVers)
end
return A.zone(4, ANIMAUX)
