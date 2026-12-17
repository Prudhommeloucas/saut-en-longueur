--!nocheck
-- Animaux de la zone 12 (Bonbons), anatomie naturelle, même style que zone_11.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les modèles de la zone 12 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52).
-- Secret : Golem pièce montée (choix de Claude, D-55, à la place de l'Hippo glace).
-- Rang 8 : Dragon réglisse (choix de KHALDI, à la place du Dragon chocolat), qui ne doit pas ressembler au Dragon de
-- lave de la zone 4 : assis, trapu, ailes en roues de réglisse, queue ramenée sur le côté. Repère : x = côté, y = hauteur,
-- f = avant. Idées de départ : assets/plans/animaux_z12.luau.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Torsade (bâton de réglisse, sucre d'orge) : segments de couleurs alternées, tournés d'un cran l'un sur l'autre
local TORS = { Vector3.xAxis, Vector3.new(1, 1, 1).Unit }
local function torsade(an, nom, pts, l0, l1, couleurs)
	local n = #pts - 1
	for i = 1, n do
		local a, b = pts[i], pts[i + 1]
		local d = (b - a).Unit
		local l = l0 + (l1 - l0) * (i - 1) / math.max(n - 1, 1)
		if i % 2 == 0 then
			l *= 1.06
		end
		local a2 = i > 1 and a - d * l * 0.25 or a
		local b2 = i < n and b + d * l * 0.25 or b
		A.segment(
			an,
			i == 1 and nom or nom .. i,
			a2,
			b2,
			l,
			l,
			couleurs[(i - 1) % #couleurs + 1],
			{ cote = TORS[i % 2 + 1] }
		)
	end
end

-- Spirale plate (coquille, roue de réglisse) dans le plan (ua, ub) : du rayon r0 au rayon r1 en `tours` tours ;
-- larg = épaisseur de la roue, ep = largeur de la bande ; une couleur par groupe de `bande` segments.
-- Renvoie les points (le premier est le bout extérieur, à l'angle `phase`).
local GL = { 1, 1.13, 1.06 }
local function spirale(an, nom, centre, ua, ub, r0, r1, tours, n, larg, ep, couleurs, bande, phase)
	local nrm = ua:Cross(ub).Unit
	local pts = {}
	for i = 0, n do
		local t = i / n
		local th = (phase or 0) + t * tours * 2 * math.pi
		local r = r0 + (r1 - r0) * t
		table.insert(pts, centre + ua * (r * math.cos(th)) + ub * (r * math.sin(th)))
	end
	for i = 1, n do
		local a, b = pts[i], pts[i + 1]
		local d = (b - a).Unit
		local k = 1 - 0.35 * (i - 1) / n
		-- trois épaisseurs qui tournent : deux bandes voisines n'ont jamais de faces dans le même plan
		local g, h = GL[i % 3 + 1], GL[(i + 1) % 3 + 1]
		A.segment(
			an,
			nom .. i,
			a - d * ep * k * 0.3,
			b + d * ep * k * 0.3,
			larg * k * g,
			ep * k * h,
			couleurs[math.floor((i - 1) / (bande or 1)) % #couleurs + 1],
			{
				cote = nrm,
				cube = true, -- sans arrondi : les blocs d'arrondi de deux bandes voisines tombaient dans le même plan
			}
		)
	end
	return pts
end

-- 1. Ourson gélifié (Commun) : un ourson tout en gomme, assis, les bras tendus
ajouter("OursonGelifie", 1, "Commun", function(an)
	local gomme, clair, fonce = c("#E8343A"), c("#FF7A7A"), c("#A81E28")
	bloc(an, "Corps", v(0, 2.6, 0), 3.0, 3.0, 2.4, gomme)
	bloc(an, "Ventre", v(0, 2.4, 1.25), 2.0, 2.0, 0.2, clair)
	for _, s in COTES do
		bloc(an, "Jambe" .. s[1], v(s[2] * 0.85, 0.8, 0.9), 1.3, 1.6, 2.6, gomme)
		bloc(an, "Coussinet" .. s[1], v(s[2] * 0.85, 0.8, 2.25), 0.9, 1.0, 0.12, clair, { cube = true })
		chaine(
			an,
			"Bras" .. s[1],
			{ v(s[2] * 1.4, 3.6, 0.2), v(s[2] * 1.75, 2.6, 1.0) },
			{ 0.9, 0.8 },
			{ 0.9, 0.8 },
			gomme
		)
		bloc(an, "Main" .. s[1], v(s[2] * 1.75, 2.5, 1.15), 0.9, 0.9, 0.9, gomme)
	end
	local T = A.repere(v(0, 5.0, 0.1), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 2.4, 2.2, gomme)
	dans(an, "Museau", T, 0, -0.55, 1.2, 1.3, 1.0, 0.6, clair)
	dans(an, "Nez", T, 0, -0.25, 1.55, 0.5, 0.35, 0.15, fonce, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.05, 1.25, -0.1, 0.9, 0.9, 0.6, gomme)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.05, 1.25, 0.25, 0.5, 0.5, 0.1, fonce, { cube = true })
	end
	A.yeux(an, T, 0.6, 0.25, 1.25, 0.4)
end)

-- 2. Chaton guimauve (Commun) : assis, en guimauve rose torsadée de blanc
ajouter("ChatonGuimauve", 2, "Commun", function(an)
	local rose, blanc, roseF, nez = c("#FFB8D0"), c("#FFF6F8"), c("#F088B0"), c("#E86A98")
	bloc(an, "Corps", v(0, 2.4, -0.4), 2.4, 2.8, 2.8, rose)
	bloc(an, "Poitrine", v(0, 2.8, 0.9), 1.8, 2.4, 0.8, blanc)
	for _, s in COTES do
		chaine(
			an,
			"PatteAv" .. s[1],
			{ v(s[2] * 0.6, 2.4, 1.0), v(s[2] * 0.6, 0.4, 1.2) },
			{ 0.6, 0.55 },
			{ 0.6, 0.55 },
			blanc
		)
		bloc(an, "PiedAv" .. s[1], v(s[2] * 0.6, 0.2, 1.35), 0.7, 0.4, 0.8, blanc)
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.05, 1.1, -0.5), 0.8, 1.8, 2.2, rose)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 1.0, 0.2, 0.4), 0.7, 0.4, 1.0, blanc)
		-- torsade de la guimauve : bandes blanches en biais sur les flancs
		for i = 1, 3 do
			bloc(
				an,
				"Rayure" .. s[1] .. i,
				v(s[2] * 1.22, 1.7 + i * 0.6, -0.4),
				0.1,
				0.25,
				1.6,
				blanc,
				{ cube = true, rot = rot(20) }
			)
		end
	end
	local q = A.courbe(v(0, 1.4, -1.7), v(0, 0.3, -2.8), v(1.4, 0.3, -2.6), v(1.7, 0.3, -0.9), 5)
	chaine(an, "Queue", q, A.degrade(0.7, 0.5, 5), A.degrade(0.7, 0.5, 5), rose)
	bloc(an, "QueueBout", q[#q] + v(0.05, 0, 0.3), 0.55, 0.55, 0.7, blanc)
	local T = A.repere(v(0, 4.6, 0.5), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.6, 2.2, 2.0, rose)
	dans(an, "Museau", T, 0, -0.55, 1.05, 1.2, 0.7, 0.4, blanc)
	dans(an, "Nez", T, 0, -0.25, 1.28, 0.4, 0.25, 0.12, nez, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 0.8, 1.35, 0, 0.8, 0.9, 0.35, rose, { rot = rot(0, 0, -s[2] * 15) })
		dans(
			an,
			"OreilleInt" .. s[1],
			T,
			s[2] * 0.8,
			1.3,
			0.2,
			0.45,
			0.55,
			0.1,
			roseF,
			{ cube = true, rot = rot(0, 0, -s[2] * 15) }
		)
		for k = 1, 2 do
			A.segment(
				an,
				"Moustache" .. s[1] .. k,
				p(T, s[2] * 0.55, -0.5 - k * 0.12, 1.2),
				p(T, s[2] * 1.7, -0.3 - k * 0.3, 1.25),
				0.08,
				0.08,
				roseF,
				{ cube = true }
			)
		end
	end
	A.yeux(an, T, 0.55, 0.15, 1.12, 0.4)
end)

-- 3. Escargot sucre d'orge (Peu commun) : corps de gomme à la menthe, coquille en spirale de sucre d'orge
ajouter("EscargotSucreDOrge", 3, "PeuCommun", function(an)
	local menthe, mentheF, rouge, blanc = c("#9AE8C0"), c("#5AB890"), c("#E8283A"), c("#FFFFFF")
	bloc(an, "Corps", v(0, 0.6, 0.4), 1.8, 1.2, 6.0, menthe)
	chaine(an, "Cou", { v(0, 0.9, 2.8), v(0, 2.0, 3.6) }, { 1.6, 1.4 }, { 1.6, 1.4 }, menthe)
	local T = A.repere(v(0, 2.6, 3.8), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.6, 1.4, 1.4, menthe)
	dans(an, "Bouche", T, 0, -0.35, 0.72, 0.6, 0.1, 0.1, mentheF, { cube = true })
	for _, s in COTES do
		chaine(
			an,
			"Antenne" .. s[1],
			{ p(T, s[2] * 0.4, 0.6, 0), p(T, s[2] * 0.8, 2.0, 0.4) },
			{ 0.25, 0.25 },
			{ 0.25, 0.25 },
			menthe
		)
		dans(an, "AntenneBout" .. s[1], T, s[2] * 0.8, 2.1, 0.4, 0.45, 0.45, 0.45, rouge, { cube = true })
	end
	A.yeux(an, T, 0.4, 0.1, 0.82, 0.4)
	-- coquille : spirale dans le plan de côté, rayée rouge et blanc
	local centre = v(0, 3.4, -0.6)
	spirale(an, "Coquille", centre, -Vector3.yAxis, Vector3.zAxis, 2.8, 0.55, 2.2, 28, 2.0, 0.95, { rouge, blanc }, 2)
	bloc(an, "CoquilleCentre", centre, 1.5, 1.0, 1.0, blanc)
end)

-- 4. Grenouille réglisse (Peu commun) : noire et brillante, gorge rouge, petites perles de sucre sur la tête
ajouter("GrenouilleReglisse", 4, "PeuCommun", function(an)
	local noir, noir2, rouge = c("#221C22"), c("#3A3038"), c("#D8283A")
	local perles = { c("#FF8AC0"), c("#FFD83A"), c("#5AB8F0"), c("#FFFFFF") }
	bloc(an, "Corps", v(0, 2.1, -0.2), 3.0, 1.9, 3.2, noir, { rot = rot(25) })
	bloc(an, "Gorge", v(0, 2.2, 1.5), 2.4, 1.4, 0.8, rouge)
	for _, s in COTES do
		chaine(
			an,
			"PatteAv" .. s[1],
			{ v(s[2] * 1.2, 2.2, 1.2), v(s[2] * 1.4, 0.3, 1.8) },
			{ 0.6, 0.5 },
			{ 0.6, 0.5 },
			noir
		)
		bloc(an, "Main" .. s[1], v(s[2] * 1.45, 0.15, 2.1), 1.0, 0.3, 0.9, noir2)
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.55, 1.1, -0.8), 0.9, 1.4, 2.2, noir, { rot = rot(20) })
		bloc(an, "Pied" .. s[1], v(s[2] * 1.75, 0.2, 0.5), 1.0, 0.4, 2.2, noir2)
	end
	local T = A.repere(v(0, 3.4, 1.4), 5)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 1.5, 2.6, noir)
	dans(an, "Bouche", T, 0, -0.3, 1.32, 2.6, 0.12, 0.1, rouge, { cube = true })
	for _, s in COTES do
		dans(an, "Bosse" .. s[1], T, s[2] * 1.0, 0.85, 0.3, 1.1, 1.0, 1.1, noir)
		dans(an, "Narine" .. s[1], T, s[2] * 0.35, 0.3, 1.32, 0.2, 0.15, 0.08, noir2, { cube = true })
		-- noir sur noir, l'œil ne se voit pas : blanc de l'œil, pupille, reflet
		dans(an, "OeilBlanc" .. s[1], T, s[2] * 1.0, 0.95, 0.88, 0.9, 0.8, 0.1, A.BLANC, { cube = true })
		dans(an, "Pupille" .. s[1], T, s[2] * 1.05, 0.9, 0.96, 0.45, 0.55, 0.1, A.NOIR, { cube = true })
		dans(an, "Reflet" .. s[1], T, s[2] * 0.92, 1.08, 1.03, 0.16, 0.16, 0.06, A.BLANC, { cube = true })
	end
	for i, t in { { -0.3, -0.5 }, { 0.3, -0.9 }, { 0, 0 }, { -0.1, -1.1 } } do
		dans(an, "Tache" .. i, T, t[1], 0.78, t[2], 0.3, 0.1, 0.3, perles[i], { cube = true })
	end
end)

-- 5. Poney sucette (Rare) : petit poney trapu, crinière et queue torsadées aux couleurs des sucettes
ajouter("PoneySucette", 5, "Rare", function(an)
	local robe, sabot, museau = c("#FFF0F6"), c("#FF7AB0"), c("#FFE0EC")
	local sucre = { c("#FF6AA8"), c("#FFD83A"), c("#6AD0F0"), c("#9AE87A") }
	bloc(an, "Corps", v(0, 4.6, -0.2), 3.6, 3.4, 6.0, robe)
	bloc(an, "Poitrine", v(0, 4.6, 2.8), 3.2, 3.6, 1.4, robe)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.05, 3.3, 2.4, robe, { ep = 1.1, sabot = true, couleurPied = sabot })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 1.15,
			3.5,
			-2.4,
			robe,
			{ ep = 1.2, cuisse = 1.4, sabot = true, couleurPied = sabot }
		)
	end
	chaine(an, "Cou", { v(0, 5.6, 2.8), v(0, 7.4, 4.6) }, { 2.4, 2.0 }, { 2.6, 2.2 }, robe)
	-- crinière : torsade le long de la nuque, jusqu'au toupet
	local crin = {}
	for i = 0, 4 do
		local t = i / 4
		table.insert(crin, v(0, 6.1 + 2.0 * t, 1.9 + 1.9 * t))
	end
	table.insert(crin, v(0, 8.8, 5.2))
	torsade(an, "Criniere", crin, 1.0, 0.8, sucre)
	local q = A.courbe(v(0, 5.6, -3.1), v(0, 5.8, -4.4), v(0, 3.6, -4.8), v(0, 1.6, -4.2), 5)
	torsade(an, "Queue", q, 1.0, 0.7, sucre)
	local T = A.repere(v(0, 8.0, 5.4), -30)
	dans(an, "Tete", T, 0, 0, 0.4, 2.4, 2.4, 2.6, robe)
	dans(an, "Museau", T, 0, -0.3, 2.2, 2.0, 1.7, 1.4, museau)
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.5, -0.2, 2.92, 0.3, 0.35, 0.1, sabot, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 0.65, 1.5, -0.3, 0.55, 1.0, 0.45, robe)
	end
	A.yeux(an, T, 1.2, 0.35, 1.3, 0.6)
end)

-- 6. Écureuil caramel (Rare) : assis, il serre une praline dorée, grande queue de caramel au bout crème
ajouter("EcureuilCaramel", 6, "Rare", function(an)
	local caramel, clair, fonce, praline, noisette =
		c("#C87A30"), c("#F2D2A0"), c("#8A4A1A"), c("#E0A040"), c("#7A4A24")
	bloc(an, "Corps", v(0, 3.4, -0.2), 2.6, 3.6, 2.4, caramel, { rot = rot(10) })
	local R = CFrame.new(v(0, 3.2, -0.2)) * rot(10)
	dans(an, "Ventre", R, 0, 0, 1.25, 1.6, 2.6, 0.2, clair)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.1, 1.2, 0), 1.0, 1.8, 2.2, caramel)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.0, 0.25, 1.0), 0.8, 0.5, 1.6, caramel)
		chaine(
			an,
			"Bras" .. s[1],
			{ v(s[2] * 1.1, 4.4, 0.6), v(s[2] * 0.6, 3.6, 1.7) },
			{ 0.55, 0.5 },
			{ 0.55, 0.5 },
			caramel
		)
	end
	bloc(an, "Praline", v(0, 3.6, 2.0), 1.1, 1.1, 1.1, praline)
	bloc(an, "Noisette", v(0, 4.2, 2.0), 0.5, 0.25, 0.5, noisette, { cube = true })
	local q = A.courbe(v(0, 2.2, -0.8), v(0, 0.8, -4.2), v(0, 7.4, -4.6), v(0, 7.6, -2.2), 6)
	chaine(an, "Queue", q, { 1.4, 2.0, 2.4, 2.6, 2.6, 2.4, 2.0 }, { 1.4, 2.0, 2.4, 2.6, 2.6, 2.4, 2.0 }, caramel)
	bloc(an, "QueueBout", q[#q] + v(0, 0.2, 0.3), 1.8, 1.4, 1.4, clair)
	local T = A.repere(v(0, 5.9, 0.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.0, 1.8, 1.9, caramel)
	dans(an, "Museau", T, 0, -0.4, 1.05, 1.0, 0.8, 0.5, clair)
	dans(an, "Nez", T, 0, -0.15, 1.33, 0.35, 0.25, 0.1, fonce, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 0.7, 1.15, -0.2, 0.5, 0.9, 0.4, caramel)
		chaine(
			an,
			"Touffe" .. s[1],
			{ p(T, s[2] * 0.7, 1.5, -0.2), p(T, s[2] * 0.8, 2.1, -0.4) },
			{ 0.3, 0.15 },
			{ 0.3, 0.15 },
			fonce
		)
	end
	A.yeux(an, T, 0.65, 0.25, 1.05, 0.45)
end)

-- 7. Licorne barbe à papa (Épique) : crinière et queue en bouffées de barbe à papa, corne torsadée dorée
ajouter("LicorneBarbeAPapa", 7, "Epique", function(an)
	local robe, sabot, gris, or_, or2 = c("#FFF6FA"), c("#C8A8E8"), c("#A8A0B0"), c("#FFD23A"), c("#FFF0A0")
	local barbe = { c("#FFB0D8"), c("#B8D8FF"), c("#E0C0FF") }
	bloc(an, "Corps", v(0, 8.6, -0.4), 4.0, 4.0, 9.0, robe)
	bloc(an, "Poitrine", v(0, 8.4, 4.4), 3.6, 4.4, 2.0, robe)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.3, 7.0, 4.2, robe, { ep = 1.3, sabot = true, couleurPied = sabot })
		A.patteAr(
			an,
			"PatteAr" .. s[1],
			s[2] * 1.4,
			7.4,
			-4.0,
			robe,
			{ ep = 1.5, cuisse = 1.4, sabot = true, couleurPied = sabot }
		)
	end
	chaine(an, "Cou", { v(0, 9.4, 4.6), v(0, 12.4, 6.4) }, { 3.0, 2.2 }, { 3.4, 2.4 }, robe)
	-- crinière : bouffées le long de la nuque, alternées de part et d'autre
	for i = 0, 4 do
		local t = i / 4
		bloc(
			an,
			"Touffe" .. (i + 1),
			v((i % 2 == 0 and -0.5 or 0.5), 10.1 + 3.0 * t, 3.5 + 1.8 * t),
			1.8,
			1.7,
			1.7,
			barbe[i % 3 + 1]
		)
	end
	-- queue : bouffées qui tombent en cascade
	for i, b in { { 9.4, -5.4, 1.8 }, { 8.0, -6.2, 2.1 }, { 6.4, -6.4, 2.2 }, { 4.8, -6.2, 2.0 }, { 3.5, -5.8, 1.7 } } do
		bloc(
			an,
			"QueueTouffe" .. i,
			v((i % 2 == 0) and 0.2 or -0.2, b[1], b[2]),
			b[3],
			b[3] * 0.95,
			b[3] * 0.9,
			barbe[(i + 1) % 3 + 1]
		)
	end
	local T = A.repere(v(0, 13.0, 7.0), -40)
	dans(an, "Tete", T, 0, 0, 0.6, 2.2, 2.2, 2.8, robe)
	dans(an, "Museau", T, 0, -0.2, 2.6, 1.8, 1.8, 1.6, robe)
	dans(an, "Toupet", T, 0, 1.3, 0.2, 1.5, 1.0, 1.4, barbe[1])
	torsade(
		an,
		"Corne",
		{ p(T, 0, 1.5, 1.1), p(T, 0, 2.6, 1.5), p(T, 0, 3.6, 1.9), p(T, 0, 4.5, 2.3) },
		0.7,
		0.3,
		{ or_, or2 }
	)
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.5, -0.1, 3.42, 0.3, 0.4, 0.1, gris, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 0.7, 1.3, -0.4, 0.5, 1.0, 0.4, robe)
	end
	A.yeux(an, T, 1.1, 0.4, 1.2, 0.5)
end)

-- 8. Dragon réglisse (Mythique, choix de KHALDI ; nouveau modèle le 2026-12-17) : petit dragon rond assis, ailes en rouleaux de
-- réglisse, ventre en tranches de bonbon anglais, crête de bonbons à trois étages
ajouter("DragonReglisse", 8, "Mythique", function(an)
	local prune, clair, rose, blanc, rouge = c("#43304C"), c("#6A4E76"), c("#FF7DB4"), c("#FFF4F8"), c("#F0344E")
	local jaune, bleu, orange = c("#FFD23A"), c("#4FB8F5"), c("#FF9A2E")
	an.e = 0.08
	bloc(an, "Corps", v(0, 5.6, -0.8), 8.0, 8.4, 7.2, prune, { rot = rot(-6) })
	bloc(an, "Epaules", v(0, 9.3, -0.4), 6.4, 4.0, 5.6, prune)
	-- ventre : tranches roses et blanches, plus large en bas
	for i, t in { { 9.4, 4.0, 2.75 }, { 7.6, 4.9, 3.2 }, { 5.8, 5.4, 3.35 }, { 4.0, 5.4, 3.5 }, { 2.4, 4.8, 3.6 } } do
		bloc(an, "Ventre" .. i, v(0, t[1], t[3]), t[2], 1.95, 0.9 + 0.1 * (i % 2), i % 2 == 1 and rose or blanc)
	end
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		bloc(an, ar, v(x * 3.6, 2.9, 0.4), 3.0, 4.8, 5.4, prune)
		bloc(an, ar .. "Pied", v(x * 3.7, 0.9, 3.6), 2.9, 1.8, 3.4, clair)
		for i = -1, 1 do
			bloc(an, ar .. "Griffe" .. (i + 2), v(x * 3.7 + i * 0.9, 0.55, 5.4), 0.62, 0.8, 0.7, blanc, { cube = true })
		end
		A.jambe(an, av, 0, { { 9.4, 0.8, 2.2, 2.3, x = x * 3.4 }, { 7.2, 2.6, 1.8, 1.9, x = x * 4.6 }, { 6.6, 4.8, x = x * 3.6 } }, prune)
		bloc(an, av .. "Main", v(x * 3.5, 6.5, 5.0), 1.9, 1.7, 1.6, clair)
		-- aile : un bras court et un gros rouleau, tranches concentriques
		local R = CFrame.new(v(x * 6.6, 11.8, -3.2)) * rot(0, x * -28) * CFrame.Angles(0, 0, math.rad(90))
		A.segment(an, "Aile" .. s[1], v(x * 2.6, 9.8, -1.8), v(x * 6.2, 11.6, -3.2), 1.6, 1.6, prune)
		for i, t in { { 4.3, 1.3, prune }, { 3.5, 1.6, rouge }, { 2.7, 1.9, prune }, { 1.9, 2.2, rouge }, { 1.1, 2.5, rose } } do
			A.disque(an, "Aile" .. s[1] .. "Rouleau" .. i, R, t[1], t[2], t[3])
		end
	end
	-- queue ramenée sur le côté, un bonbon bleu au bout
	local q = A.courbe(v(0, 1.8, -3.8), v(0, 1.2, -8.2), v(-7.4, 1.0, -8.0), v(-7.2, 1.2, -1.4), 6)
	chaine(an, "Queue", q, A.degrade(3.2, 1.5, 6), A.degrade(3.0, 1.5, 6), prune)
	bloc(an, "QueueBonbon", q[7] + v(0, 0.5, 1.0), 2.6, 2.6, 2.6, bleu)
	bloc(an, "QueueBonbonCoeur", q[7] + v(0, 0.5, 1.0), 1.3, 2.9, 2.9, rose, { cube = true })
	-- grosse tête ronde
	local T = A.repere(v(0, 14.0, 1.2), -2)
	dans(an, "Tete", T, 0, 0, 0, 7.2, 6.0, 6.0, prune)
	dans(an, "Museau", T, 0, -1.2, 3.6, 4.8, 2.9, 2.6, clair)
	dans(an, "Bouche", T, 0, -2.0, 4.94, 2.8, 0.3, 0.2, prune, { cube = true })
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "OeilContour" .. n, T, x * 1.95, 0.95, 2.98, 1.9, 2.3, 0.4, blanc, { cube = true })
		dans(an, "Pupille" .. n, T, x * 1.75, 0.85, 3.16, 1.15, 1.6, 0.3, A.NOIR, { cube = true })
		dans(an, "Reflet" .. n, T, x * 1.75 + 0.2, 1.3, 3.3, 0.5, 0.5, 0.24, A.BLANC, { cube = true })
		dans(an, "Narine" .. n, T, x * 1.1, -0.5, 4.94, 0.8, 0.6, 0.24, rose, { cube = true })
		dans(an, "BoucheCoin" .. n, T, x * 1.5, -1.7, 4.94, 0.34, 0.8, 0.22, prune, { cube = true })
		dans(an, "Joue" .. n, T, x * 2.9, -0.7, 2.98, 1.2, 0.8, 0.34, rose, { cube = true })
		dans(an, "Oreille" .. n, T, x * 4.0, 0.6, -0.6, 1.6, 2.2, 1.0, clair, { rot = rot(0, 0, -x * 35) })
		-- cornes torsadées rouge et blanc
		local k = A.courbe(p(T, x * 1.9, 2.6, -0.6), p(T, x * 2.8, 4.6, -0.8), p(T, x * 3.8, 5.4, -1.2), p(T, x * 3.4, 7.8, -0.6), 5)
		for i = 1, 5 do
			local u = (k[i + 1] - k[i]).Unit
			A.os(an, "Corne" .. n .. i, k[i] - u * 0.2, k[i + 1] + u * 0.15, 1.6 - 0.17 * i, 1.6 - 0.17 * i, i % 2 == 1 and rouge or blanc)
		end
	end
	-- crête : bonbons anglais à trois étages, du front au bas du dos
	for i, t in { { 17.4, 0.6, 1.7, -6, jaune }, { 15.4, -2.0, 2.0, -70, rose }, { 12.2, -2.3, 2.2, -70, orange }, { 9.2, -4.5, 2.4, -80, bleu }, { 5.8, -4.9, 2.2, -90, jaune } } do
		local R = CFrame.new(v(0, t[1], t[2])) * rot(-t[4])
		local l = t[3]
		dans(an, "Bonbon" .. i .. "a", R, 0, 0, 0, l, l * 0.42, l, t[5], { cube = true })
		dans(an, "Bonbon" .. i .. "b", R, 0, l * 0.36, 0, l * 0.94, l * 0.34, l * 0.94, prune, { cube = true })
		dans(an, "Bonbon" .. i .. "c", R, 0, l * 0.72, 0, l, l * 0.42, l, t[5], { cube = true })
	end
end)

-- 9. Golem pièce montée (Secret, choix de Claude, D-55 ; nouveau modèle le 2026-12-17) : trois étages ronds nappés de crème,
-- jambes en macarons, bras de biscuit et poings en fraise, la tête est le dernier étage
ajouter("GolemPieceMontee", 0, "Secret", function(an)
	local rose, rose2, creme, biscuit, rouge = c("#FF9CC6"), c("#FFC4DC"), c("#FFF8EE"), c("#E3A553"), c("#F0344E")
	local menthe, vert, choco, jaune = c("#8FE0C4"), c("#4FB84A"), c("#6B3E2A"), c("#FFD84A")
	an.e = 0.12
	local function rond(nom, y, r, h, couleur)
		A.disque(an, nom, CFrame.new(v(0, y, 0)), r, h, couleur)
	end
	-- nappage : un plateau de crème et des coulures inégales tout autour
	local function nappage(nom, y, r, coulures)
		rond(nom, y, r + 0.35, 1.2, creme)
		for i, h in coulures do
			local a = 2 * math.pi * (i - 0.5) / #coulures
			-- le disque en escalier : sur les diagonales le bord est un peu plus près
			local R = CFrame.Angles(0, a, 0) * CFrame.new(0, y - h / 2, -(r - (math.abs(math.sin(2 * a)) > 0.7 and 0.15 or 0) + 0.1))
			bloc(an, nom .. "Coulure" .. i, R.Position, 1.5, h, 0.8, creme, { cube = true, rot = R.Rotation })
		end
	end
	bloc(an, "Corps", v(0, 8.0, 0), 8.0, 4.6, 8.0, rose)
	rond("Etage1", 7.6, 6.2, 5.4, rose)
	rond("Ruban", 5.5, 6.4, 1.1, choco)
	nappage("Nappe1", 10.4, 6.2, { 2.4, 3.6, 1.9, 3.0, 2.2, 3.8, 2.0, 3.2, 2.6, 1.8, 3.4, 2.2 })
	rond("Etage2", 12.8, 4.9, 4.4, jaune)
	nappage("Nappe2", 15.0, 4.9, { 1.8, 2.8, 1.5, 2.4, 1.9, 3.0, 1.6, 2.6, 2.0, 2.4 })
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		-- jambes : un macaron par jambe, la crème au milieu
		local J = CFrame.new(v(x * 3.1, 0, 0.2))
		A.disque(an, ar .. "Macaron1", J * CFrame.new(0, 1.0, 0), 2.7, 2.0, menthe)
		A.disque(an, ar .. "Creme", J * CFrame.new(0, 2.4, 0), 2.35, 1.0, creme)
		A.disque(an, ar .. "Macaron2", J * CFrame.new(0, 3.9, 0), 2.7, 2.2, menthe)
		-- bras de biscuit, poing en fraise
		A.jambe(an, av, 0, { { 13.6, 0.0, 2.7, 2.7, x = x * 4.4 }, { 11.0, 0.8, 2.4, 2.4, x = x * 8.4 }, { 7.2, 2.0, x = x * 9.0 } }, biscuit)
		local M = CFrame.new(v(x * 9.0, 5.2, 2.2))
		A.disque(an, av .. "Feuille", M * CFrame.new(0, 2.1, 0), 2.1, 0.7, vert)
		dans(an, av .. "Fraise", M, 0, 0, 0, 4.4, 3.8, 4.4, rouge)
		dans(an, av .. "FraiseBout", M, 0, -2.2, 0, 2.8, 1.5, 2.8, rouge)
		for i, t in { { -1.1, 0.7 }, { 0.9, 0.9 }, { 0.0, -0.5 }, { -1.3, -1.0 }, { 1.3, -0.9 } } do
			dans(an, av .. "Graine" .. i, M, t[1], t[2], 2.2, 0.36, 0.56, 0.24, jaune, { cube = true })
			dans(an, av .. "GraineC" .. i, M, x * 2.2, t[2], t[1], 0.24, 0.56, 0.36, jaune, { cube = true })
		end
	end
	-- une cerise devant, une derrière, sur le bord du premier étage (loin des bras)
	for i, a in { 0, 180 } do
		local R = CFrame.Angles(0, math.rad(a), 0) * CFrame.new(0, 11.6, -5.6)
		bloc(an, "Cerise" .. i, R.Position, 2.2, 2.0, 2.2, rouge)
	end
	-- la tête : dernier étage, avec le visage
	local T = A.repere(v(0, 17.9, 0.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 5.8, 4.8, 5.8, rose2)
	A.disque(an, "TeteEtage", T, 3.7, 4.6, rose2)
	A.disque(an, "TeteNappe", T * CFrame.new(0, 2.6, 0), 4.0, 1.2, creme)
	for i, h in { 1.6, 0.9, 2.0, 1.1, 1.8, 1.0, 1.5, 2.1 } do
		local a = math.rad(45 * (i - 0.5))
		local R = T * CFrame.Angles(0, a, 0) * CFrame.new(0, 2.6 - h / 2, -3.65)
		-- la coulure du milieu du front reste courte pour ne pas cacher les yeux
		bloc(an, "TeteCoulure" .. i, R.Position, 1.3, h, 0.7, creme, { cube = true, rot = R.Rotation })
	end
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Oeil" .. n, T, x * 1.2, -0.1, 3.72, 1.0, 1.5, 0.4, choco, { cube = true })
		dans(an, "Reflet" .. n, T, x * 1.2 + 0.18, 0.3, 3.9, 0.42, 0.42, 0.26, A.BLANC, { cube = true })
		dans(an, "Joue" .. n, T, x * 2.15, -1.05, 3.3, 1.0, 0.6, 0.6, rouge, { cube = true })
		dans(an, "BoucheCoin" .. n, T, x * 0.7, -1.0, 3.72, 0.34, 0.6, 0.34, choco, { cube = true })
	end
	dans(an, "Bouche", T, 0, -1.3, 3.72, 1.4, 0.36, 0.34, choco, { cube = true })
	-- une grosse cerise entourée de bougies
	bloc(an, "CeriseTete", p(T, 0, 4.0, 0), 2.4, 2.2, 2.4, rouge)
	A.segment(an, "CeriseQueue", p(T, 0, 4.8, 0), p(T, 0.7, 6.6, -0.4), 0.4, 0.4, vert, { cube = true })
	for i, t in { { -2.2, 0.9, c("#6EC6FF") }, { 2.2, 0.9, c("#6EC6FF") }, { -1.4, -2.2, jaune }, { 1.4, -2.2, jaune } } do
		dans(an, "Bougie" .. i, T, t[1], 4.4, t[2], 0.9, 2.8, 0.9, t[3], { cube = true })
		dans(an, "BougieFlamme" .. i, T, t[1], 6.3, t[2], 0.8, 1.1, 0.8, c("#FF9A2E"), { cube = true })
		dans(an, "BougieFlammeVive" .. i, T, t[1], 6.9, t[2], 0.45, 1.0, 0.45, jaune, { cube = true })
	end
end)

if _G.AnimVers then
	return A.zone(12, ANIMAUX, _G.AnimVers)
end
return A.zone(12, ANIMAUX)
