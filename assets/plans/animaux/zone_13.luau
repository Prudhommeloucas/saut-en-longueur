--!nocheck
-- Animaux de la zone 13 (Cristaux), anatomie naturelle, même style que zone_12.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les modèles de la zone 13 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52). Les cristaux sont
-- des blocs simples, lisses (A.DETAILS_CAS). Rangs 8 et 0 choisis par Claude (D-55) : Lion prisme (à la place de la
-- Panthère améthyste) et Hydre de cristal (à la place du Mammouth de cristal). Repère : x = côté, y = hauteur, f = avant.
-- Idées de départ des rangs 1 à 7 : assets/plans/animaux_z13.luau.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local AME, AME2, LILAS, QUARTZ, CYAN, ROSEQ = c("#9A5AE8"), c("#6A3AB8"), c("#C8A8F0"), c("#F0E8FF"), c("#7AE8F0"), c("#F8B8D8")
local ROCHE, ROCHE2 = c("#6A6070"), c("#4A4450")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Plaque de a à b (monde) dans le plan de normale nrm (membranes)
local function plat(an, nom, a, b, larg, ep, couleur, nrm)
	A.segment(an, nom, a, b, larg, ep, couleur, { cote = (b - a).Unit:Cross(nrm), cube = true })
end

-- Cristal : prisme de base (dans le support) vers dir, tourné d'un huitième de tour, et sa pointe plus fine. Le nom
-- doit commencer par « Cristal » (lisse). Blocs simples : pas d'arrondi.
local function cristal(an, nom, base, dir, long, larg, couleur, pointe)
	dir = dir.Unit
	local ref = math.abs(dir.Y) < 0.9 and Vector3.yAxis or Vector3.xAxis
	local x = dir:Cross(ref).Unit
	local cote = (x + dir:Cross(x)).Unit
	local bout = base + dir * long
	A.segment(an, nom, base, bout, larg, larg, couleur, { cote = cote, cube = true })
	A.segment(an, nom .. "Pointe", bout - dir * larg * 0.25, bout + dir * larg * 0.9, larg * 0.55, larg * 0.55, pointe or couleur, {
		cote = cote,
		cube = true,
	})
end

-- Spirale (corne de bélier) dans le plan (ua, ub), du rayon r0 au rayon r1 ; blocs simples, épaisseurs qui tournent
local GL = { 1, 1.13, 1.06 }
local function spirale(an, nom, centre, ua, ub, r0, r1, tours, n, larg, ep, couleurs)
	local nrm = ua:Cross(ub).Unit
	local pts = {}
	for i = 0, n do
		local t = i / n
		local th = t * tours * 2 * math.pi
		local r = r0 + (r1 - r0) * t
		table.insert(pts, centre + ua * (r * math.cos(th)) + ub * (r * math.sin(th)))
	end
	for i = 1, n do
		local a, b = pts[i], pts[i + 1]
		local d = (b - a).Unit
		local k = 1 - 0.45 * (i - 1) / n
		A.segment(an, nom .. i, a - d * ep * k * 0.3, b + d * ep * k * 0.3, larg * k * GL[i % 3 + 1], ep * k * GL[(i + 1) % 3 + 1], couleurs[(i - 1) % #couleurs + 1], {
			cote = nrm,
			cube = true,
		})
	end
	return pts
end

-- 1. Taupe de quartz (Commun) : velours gris, nez en étoile rose, griffes de quartz, éclats de cristal sur le dos
ajouter("TaupeDeQuartz", 1, "Commun", function(an)
	local velours, rose = c("#5A5260"), c("#F0A0B0")
	bloc(an, "Corps", v(0, 1.4, 0), 2.6, 2.0, 3.6, velours)
	local T = A.repere(v(0, 1.5, 2.1), -5)
	dans(an, "Tete", T, 0, 0, 0, 1.8, 1.5, 1.4, velours)
	chaine(an, "Museau", { p(T, 0, -0.1, 0.5), p(T, 0, -0.25, 1.5) }, { 0.8, 0.5 }, { 0.7, 0.45 }, rose)
	dans(an, "NezEtoile", T, 0, -0.25, 1.55, 0.7, 0.7, 0.15, rose, { cube = true, rot = rot(0, 0, 45) })
	A.yeux(an, T, 0.55, 0.3, 0.75, 0.25)
	for _, s in COTES do
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.0, 1.2, 1.2), v(s[2] * 1.6, 0.6, 1.5) }, { 0.6, 0.55 }, { 0.6, 0.55 }, velours)
		bloc(an, "Main" .. s[1], v(s[2] * 1.7, 0.25, 1.6), 1.1, 0.5, 1.2, rose)
		for j = -1, 1 do
			cristal(an, "CristalGriffe" .. s[1] .. (j + 2), v(s[2] * 1.7 + j * 0.32, 0.25, 2.0), v(0, -0.1, 1), 0.35, 0.22, QUARTZ)
		end
		bloc(an, "PiedAr" .. s[1], v(s[2] * 0.9, 0.3, -1.4), 0.8, 0.6, 1.0, rose)
	end
	chaine(an, "Queue", { v(0, 1.1, -1.8), v(0, 0.9, -2.5) }, { 0.3, 0.2 }, { 0.3, 0.2 }, rose)
	for i, k in { { -0.5, 0.6, -15, AME }, { 0.4, 0.0, 10, QUARTZ }, { -0.2, -0.8, -5, LILAS }, { 0.6, -1.1, 20, AME } } do
		cristal(an, "CristalDos" .. i, v(k[1], 2.2, k[2]), v(math.sin(math.rad(k[3])), 1, -0.2), 0.7 + (i % 2) * 0.3, 0.4, k[4], QUARTZ)
	end
end)

-- 2. Hérisson cristal (Commun) : ses piquants sont des cristaux d'améthyste, de quartz et de cyan
ajouter("HerissonCristal", 2, "Commun", function(an)
	local brun, creme = c("#8A6A5A"), c("#F0D8C0")
	local cols = { AME, QUARTZ, LILAS, CYAN }
	bloc(an, "Corps", v(0, 1.6, -0.2), 2.8, 2.2, 3.2, brun)
	local T = A.repere(v(0, 1.4, 1.6), -5)
	dans(an, "Tete", T, 0, 0, 0, 1.6, 1.4, 1.2, creme)
	chaine(an, "Museau", { p(T, 0, -0.15, 0.5), p(T, 0, -0.3, 1.3) }, { 0.7, 0.4 }, { 0.6, 0.35 }, creme)
	dans(an, "Nez", T, 0, -0.3, 1.38, 0.35, 0.3, 0.2, A.NOIR, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 0.6, 0.7, -0.2, 0.35, 0.4, 0.2, creme)
		for k, f in { 0.9, -1.2 } do
			bloc(an, "Pied" .. s[1] .. k, v(s[2] * 0.9, 0.25, f), 0.6, 0.5, 0.7, creme)
		end
	end
	A.yeux(an, T, 0.5, 0.15, 0.62, 0.28)
	for r = 1, 4 do
		for k = -2, 2 do
			local f = 0.9 - r * 0.6
			local y = 2.6 - math.abs(k) * 0.25 - (r == 4 and 0.3 or 0)
			cristal(an, "Cristal" .. r .. (k + 3), v(k * 0.55, y, f), v(k * 0.4, 1, -(0.4 + r * 0.15)), 0.9 + ((r + k) % 2) * 0.3, 0.32, cols[(r + k) % 4 + 1], QUARTZ)
		end
	end
end)

-- 3. Lézard améthyste (Peu commun) : dressé sur ses pattes, tête levée, crête de cristaux, queue enroulée
ajouter("LezardAmethyste", 3, "PeuCommun", function(an)
	local jaune = c("#FFD83A")
	bloc(an, "Corps", v(0, 1.6, 0), 1.8, 1.2, 3.6, AME)
	bloc(an, "Ventre", v(0, 1.05, 0), 1.4, 0.2, 3.0, LILAS)
	local cou = { v(0, 1.9, 1.5), v(0, 2.9, 2.4), v(0, 3.5, 2.8) }
	chaine(an, "Cou", cou, { 1.1, 0.9, 0.8 }, { 1.0, 0.85, 0.75 }, AME)
	local T = A.repere(v(0, 3.8, 3.1), 5)
	dans(an, "Tete", T, 0, 0, 0, 1.3, 0.9, 1.8, AME)
	dans(an, "Bouche", T, 0, -0.3, 0.92, 1.0, 0.08, 0.1, AME2, { cube = true })
	A.yeux(an, T, 0.67, 0.15, 0.2, 0.35, jaune)
	cristal(an, "CristalTete", p(T, 0, 0.3, -0.3), T.UpVector - T.LookVector * 0.5, 0.6, 0.3, CYAN, QUARTZ)
	for _, s in COTES do
		for _, k in { { "Av", 1.1 }, { "Ar", -1.1 } } do
			local f = k[2]
			chaine(an, "Patte" .. k[1] .. s[1], { v(s[2] * 0.8, 1.5, f), v(s[2] * 1.6, 1.3, f + 0.2), v(s[2] * 1.7, 0.25, f + 0.4) }, { 0.45, 0.4, 0.35 }, { 0.45, 0.4, 0.35 }, AME)
			bloc(an, "Pied" .. k[1] .. s[1], v(s[2] * 1.75, 0.12, f + 0.6), 0.7, 0.25, 0.8, AME)
		end
	end
	local q = A.courbe(v(0, 1.5, -1.7), v(0, 1.0, -3.8), v(2.2, 0.5, -4.6), v(2.6, 0.4, -2.8), 6)
	chaine(an, "Queue", q, A.degrade(0.9, 0.3, 6), A.degrade(0.8, 0.25, 6), AME)
	for i = 1, 5 do
		cristal(an, "CristalDos" .. i, v(0, 1.85, 1.3 - i * 0.6), v(0, 1, -0.35), 0.5 + (i % 2) * 0.3, 0.32, i % 2 == 0 and QUARTZ or CYAN, QUARTZ)
	end
	cristal(an, "CristalCou", cou[2] + v(0, 0.3, -0.2), v(0, 1, -0.5), 0.5, 0.28, CYAN, QUARTZ)
end)

-- 4. Tortue géode (Peu commun) : carapace de roche ouverte sur le dessus, pleine de cristaux
ajouter("TortueGeode", 4, "PeuCommun", function(an)
	local peau, plastron = c("#7A8A6A"), c("#C8B898")
	bloc(an, "Corps", v(0, 2.2, 0), 4.0, 2.0, 4.6, ROCHE)
	bloc(an, "Dome", v(0, 3.4, 0), 3.2, 1.0, 3.6, ROCHE2)
	bloc(an, "Geode", v(0, 3.95, 0), 2.2, 0.2, 2.6, AME, { cube = true })
	bloc(an, "Plastron", v(0, 1.0, 0), 3.4, 0.6, 4.0, plastron)
	for i, k in { { 0, 0, 0, 1.6, AME }, { -0.6, 0.5, -20, 1.1, LILAS }, { 0.6, -0.4, 25, 1.2, CYAN }, { 0.5, 0.7, 15, 0.9, QUARTZ }, { -0.5, -0.7, -15, 1.0, AME } } do
		cristal(an, "Cristal" .. i, v(k[1], 3.8, k[2]), v(math.sin(math.rad(k[3])), 1, k[2] * 0.3), k[4], 0.45, k[5], QUARTZ)
	end
	for _, s in COTES do
		for k, f in { 1.5, -1.5 } do
			bloc(an, "Patte" .. s[1] .. k, v(s[2] * 1.7, 0.7, f), 1.0, 1.4, 1.0, peau)
		end
	end
	chaine(an, "Cou", { v(0, 1.6, 2.0), v(0, 2.0, 2.9) }, { 0.9, 0.8 }, { 0.9, 0.8 }, peau)
	local T = A.repere(v(0, 2.2, 3.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.2, 1.0, 1.4, peau)
	dans(an, "Bouche", T, 0, -0.25, 0.72, 0.8, 0.08, 0.1, c("#4A5A3A"), { cube = true })
	A.yeux(an, T, 0.6, 0.15, 0.5, 0.3)
	chaine(an, "Queue", { v(0, 1.5, -1.9), v(0, 1.0, -2.9) }, { 0.4, 0.2 }, { 0.4, 0.2 }, peau)
end)

-- 5. Chauve-souris prisme (Rare) : au sol, ailes déployées en membranes lilas, doigts cyan
ajouter("ChauveSourisPrisme", 5, "Rare", function(an)
	local fourrure, ventre, membrane, membrane2 = c("#5A4A6A"), c("#8A7A9A"), LILAS, c("#B898E8")
	bloc(an, "Corps", v(0, 2.0, 0), 1.8, 2.2, 1.6, fourrure)
	bloc(an, "Ventre", v(0, 1.9, 0.82), 1.3, 1.6, 0.1, ventre, { cube = true })
	local T = A.repere(v(0, 3.6, 0.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.6, 1.4, 1.4, fourrure)
	dans(an, "Museau", T, 0, -0.3, 0.85, 0.8, 0.6, 0.4, fourrure)
	dans(an, "Nez", T, 0, -0.15, 1.07, 0.35, 0.2, 0.1, ROSEQ, { cube = true })
	A.yeux(an, T, 0.5, 0.2, 0.75, 0.35)
	for _, s in COTES do
		chaine(an, "Oreille" .. s[1], { p(T, s[2] * 0.5, 0.5, 0), p(T, s[2] * 1.1, 1.4, -0.1) }, { 0.7, 0.25 }, { 0.25, 0.15 }, fourrure)
		dans(an, "Croc" .. s[1], T, s[2] * 0.2, -0.65, 1.0, 0.12, 0.25, 0.1, A.BLANC, { cube = true })
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.5, 1.2, 0), v(s[2] * 0.6, 0.6, 0.2), v(s[2] * 0.6, 0.2, 0.3) }, { 0.35, 0.3, 0.25 }, { 0.35, 0.3, 0.25 }, fourrure)
		bloc(an, "Pied" .. s[1], v(s[2] * 0.6, 0.1, 0.5), 0.5, 0.2, 0.6, fourrure)
		-- aile : bras jusqu'au poignet, trois doigts, membranes en éventail
		local epaule, poignet = v(s[2] * 0.85, 2.6, 0), v(s[2] * 3.0, 4.4, -0.2)
		chaine(an, "AileBras" .. s[1], { epaule, poignet }, { 0.4, 0.3 }, { 0.4, 0.3 }, fourrure)
		local bouts = { v(s[2] * 5.6, 4.2, -0.4), v(s[2] * 5.4, 2.2, -0.4), v(s[2] * 3.8, 0.8, -0.3) }
		for i, b in bouts do
			chaine(an, "AileDoigt" .. s[1] .. i, { poignet, b }, { 0.2, 0.12 }, { 0.2, 0.12 }, CYAN)
		end
		local bords = { bouts[1], bouts[2], bouts[3], v(s[2] * 0.9, 1.4, -0.1) }
		for i = 1, 3 do
			local a, b = bords[i], bords[i + 1]
			local m = (a + b) / 2
			local larg = (a - b).Magnitude
			local nrm = (a - poignet):Cross(b - poignet).Unit
			local base, mil = poignet + (m - poignet) * 0.08, poignet + (m - poignet) * 0.55
			local cote = (a - b).Unit
			local col = i % 2 == 0 and membrane2 or membrane
			A.segment(an, "AileToile" .. s[1] .. i, base, mil, larg * 0.32, 0.15, col, { cote = cote, cube = true })
			A.segment(an, "AileToileBord" .. s[1] .. i, mil - (m - poignet).Unit * 0.3, m - (m - poignet).Unit * 0.3, larg * 0.78, 0.13, col, { cote = cote, cube = true })
			plat(an, "Veine" .. s[1] .. i, base, m - (m - poignet).Unit * 0.4, 0.12, 0.2, CYAN, nrm)
		end
	end
end)

-- 6. Bélier améthyste (Rare) : toison lilas pailletée, visage sombre, cornes enroulées en améthyste
ajouter("BelierAmethyste", 6, "Rare", function(an)
	local laine, visage, sabot = c("#D8C8F0"), c("#5A5068"), c("#3A3444")
	bloc(an, "Corps", v(0, 5.2, -0.2), 4.4, 3.6, 6.0, laine)
	for i, b in { { 0, 7.0, 1.2, 3.4, 1.0, 2.4 }, { 0, 7.1, -1.4, 3.6, 1.0, 2.6 }, { 0, 5.4, -3.2, 3.0, 2.4, 1.0 } } do
		bloc(an, "Laine" .. i, v(b[1], b[2], b[3]), b[4], b[5], b[6], laine)
	end
	for _, s in COTES do
		bloc(an, "LaineFlanc" .. s[1], v(s[2] * 2.3, 5.4, 0.3), 1.0, 2.4, 3.0, laine)
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.2, 3.8, 2.0, visage, { ep = 0.9, sabot = true, couleurPied = sabot })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.2, 4.0, -2.2, visage, { ep = 1.0, sabot = true, couleurPied = sabot })
	end
	for i, t in { { -1.0, 7.52, 1.6 }, { 0.8, 7.52, 0.8 }, { -0.4, 7.62, -1.0 }, { 1.2, 7.62, -2.0 }, { 0.2, 7.52, 1.9 }, { -1.3, 7.62, -1.8 } } do
		bloc(an, "Paillette" .. i, v(t[1], t[2], t[3]), 0.3, 0.1, 0.3, ({ CYAN, QUARTZ, AME })[i % 3 + 1], { cube = true, rot = rot(0, 45) })
	end
	chaine(an, "Cou", { v(0, 6.0, 2.6), v(0, 7.0, 3.4) }, { 2.0, 1.6 }, { 2.0, 1.6 }, laine)
	local T = A.repere(v(0, 7.4, 4.0), -20)
	dans(an, "Tete", T, 0, 0, 0, 1.8, 1.8, 2.4, visage)
	dans(an, "Museau", T, 0, -0.4, 1.4, 1.4, 1.1, 0.9, visage)
	dans(an, "Toupet", T, 0, 1.0, -0.3, 1.6, 0.6, 1.4, laine)
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.35, -0.2, 1.87, 0.25, 0.2, 0.1, sabot, { cube = true })
		-- corne enroulée : vers le haut, l'arrière, le bas, puis vers l'avant à côté de la joue
		spirale(an, "Corne" .. s[1], p(T, s[2] * 1.1, -0.4, -0.5), Vector3.yAxis, Vector3.zAxis, 1.3, 0.35, 1.15, 14, 0.8, 0.75, { AME, LILAS })
	end
	A.yeux(an, T, 0.92, 0.25, 0.9, 0.4, CYAN)
end)

-- 7. Cerf de cristal (Épique) : pelage lilas tacheté de quartz, bois garnis de cristaux
ajouter("CerfDeCristal", 7, "Epique", function(an)
	local robe, ventre, sabot = c("#D8C8F0"), c("#F4EEFF"), c("#5A5068")
	bloc(an, "Corps", v(0, 7.4, -0.3), 3.0, 3.0, 6.6, robe)
	bloc(an, "Poitrine", v(0, 7.4, 3.0), 2.6, 3.2, 1.4, robe)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.0, 6.2, 2.8, robe, { ep = 0.9, sabot = true, couleurPied = sabot })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.05, 6.6, -2.9, robe, { ep = 1.0, cuisse = 1.4, sabot = true, couleurPied = sabot })
		for i, t in { { 7.8, 1.6 }, { 7.0, 0.6 }, { 7.9, -0.4 }, { 7.1, -1.4 }, { 7.7, -2.3 } } do
			bloc(an, "Tache" .. s[1] .. i, v(s[2] * 1.52, t[1], t[2]), 0.1, 0.45, 0.45, QUARTZ, { cube = true })
		end
	end
	chaine(an, "Queue", { v(0, 8.4, -3.6), v(0, 7.8, -4.2) }, { 0.6, 0.4 }, { 0.6, 0.4 }, ventre)
	chaine(an, "Cou", { v(0, 8.4, 3.2), v(0, 10.6, 4.4) }, { 1.6, 1.3 }, { 1.8, 1.4 }, robe)
	local T = A.repere(v(0, 11.2, 4.8), -30)
	dans(an, "Tete", T, 0, 0, 0, 1.6, 1.6, 2.2, robe)
	dans(an, "Museau", T, 0, -0.2, 1.6, 1.2, 1.1, 1.2, robe)
	dans(an, "Nez", T, 0, 0.05, 2.22, 0.5, 0.35, 0.1, sabot, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 0.95, 0.6, -0.4, 0.9, 0.4, 0.3, robe, { rot = rot(0, 0, s[2] * 20) })
		local bois = { p(T, s[2] * 0.5, 0.8, -0.4), p(T, s[2] * 1.3, 2.4, -0.9), p(T, s[2] * 1.9, 3.8, -0.6), p(T, s[2] * 2.1, 5.0, 0.2) }
		chaine(an, "Bois" .. s[1], bois, { 0.45, 0.4, 0.35, 0.3 }, { 0.45, 0.4, 0.35, 0.3 }, ventre)
		for k, d in { { 2, v(s[2] * 0.2, 1, 0.8), CYAN }, { 3, v(s[2] * 0.6, 1, -0.4), AME }, { 4, v(s[2] * 0.1, 1, 0.3), QUARTZ } } do
			cristal(an, "CristalBois" .. s[1] .. k, bois[d[1]], d[2], 1.0 + (k == 3 and 0.3 or 0), 0.32, d[3], QUARTZ)
		end
	end
	A.yeux(an, T, 0.8, 0.25, 0.9, 0.4)
end)

-- 8. Lion prisme (Mythique, choix de Claude, D-55) : pelage de nacre, crinière en couronne d'éclats de cristal aux
-- couleurs de l'arc-en-ciel, gemme au front, yeux cyan, touffe de cristaux au bout de la queue
ajouter("LionPrisme", 8, "Mythique", function(an)
	local robe, ventre, griffe, violet = c("#EEE8F8"), c("#FFFFFF"), c("#C8C0D8"), c("#5A3A8A")
	local prisme = { c("#FF5A6A"), c("#FF9A3A"), c("#FFE04A"), c("#6AE87A"), c("#4AC8FF"), c("#6A7AFF"), c("#C86AFF") }
	bloc(an, "Corps", v(0, 5.6, -0.4), 3.8, 3.4, 7.4, robe)
	bloc(an, "Poitrine", v(0, 5.6, 3.2), 3.4, 3.8, 1.6, robe)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.25, 4.6, 2.8, robe, { ep = 1.3, pied = 0.8 })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.3, 5.0, -3.2, robe, { ep = 1.4, cuisse = 1.5 })
		for j = -1, 1 do
			bloc(an, "Griffe" .. s[1] .. (j + 2), v(s[2] * 1.25 + j * 0.35, 0.15, 3.62), 0.2, 0.25, 0.15, griffe, { cube = true })
		end
	end
	local q = A.courbe(v(0, 6.6, -4.0), v(0, 7.6, -6.0), v(0, 4.0, -7.0), v(0, 3.0, -6.4), 5)
	chaine(an, "Queue", q, A.degrade(0.6, 0.4, 5), A.degrade(0.6, 0.4, 5), robe)
	for i, d in { v(0, -1, -0.4), v(0.5, -0.8, -0.6), v(-0.5, -0.8, -0.6) } do
		cristal(an, "CristalQueue" .. i, q[#q], d, 0.9, 0.45, prisme[i * 2], QUARTZ)
	end
	chaine(an, "Cou", { v(0, 6.6, 3.4), v(0, 8.0, 4.4) }, { 2.6, 2.2 }, { 2.6, 2.2 }, robe)
	local T = A.repere(v(0, 8.6, 4.8), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 2.6, 2.6, robe)
	dans(an, "Museau", T, 0, -0.6, 1.55, 1.8, 1.3, 1.0, ventre)
	dans(an, "Nez", T, 0, -0.15, 2.08, 0.8, 0.5, 0.15, violet, { cube = true })
	dans(an, "Bouche", T, 0, -1.0, 2.07, 1.0, 0.12, 0.1, violet, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.0, 1.35, -0.2, 0.7, 0.6, 0.4, robe)
	end
	dans(an, "CristalFront", T, 0, 0.85, 1.32, 0.5, 0.5, 0.15, CYAN, { cube = true, rot = rot(0, 0, 45) })
	A.yeux(an, T, 0.85, 0.25, 1.4, 0.5, CYAN)
	-- crinière : deux couronnes d'éclats autour de la tête, plus courts sous le menton
	local centre = p(T, 0, 0, -0.7)
	local droite, haut, avant = T.RightVector, T.UpVector, T.LookVector
	for i = 1, 16 do
		local a = (i - 0.5) / 16 * 2 * math.pi
		local d = droite * math.cos(a) + haut * math.sin(a)
		local long = i % 2 == 0 and 2.6 or 1.8
		if math.sin(a) < -0.6 then
			long *= 0.6
		end
		cristal(an, "CristalCriniere" .. i, centre + d * 1.0, d - avant * 0.35, long, 0.75, prisme[(i - 1) % 7 + 1], QUARTZ)
	end
	for i = 1, 10 do
		local a = i / 10 * 2 * math.pi
		local d = droite * math.cos(a) + haut * math.sin(a)
		cristal(an, "CristalCriniereB" .. i, centre + d * 0.8 - avant * 0.3, d - avant * 0.8, 1.6, 0.6, prisme[(i + 3) % 7 + 1], QUARTZ)
	end
end)

-- 9. Hydre de cristal (Secret, choix de Claude, D-55) : un corps de géode ouverte sur un amas de cristaux, quatre
-- pattes de roche, trois longs cous d'améthyste crêtés de cristaux, têtes cornues aux yeux cyan
ajouter("HydreDeCristal", 0, "Secret", function(an)
	bloc(an, "Corps", v(0, 4.2, -0.5), 8.0, 5.0, 9.0, ROCHE)
	for i, b in { { -3.2, 6.0, 2.0, 2.4, 1.6, 2.6 }, { 3.0, 5.8, -2.6, 2.6, 1.8, 2.8 }, { -2.6, 6.2, -3.0, 2.2, 1.4, 2.4 }, { 3.4, 3.4, 2.6, 1.6, 2.0, 2.4 }, { -3.6, 3.2, -1.0, 1.6, 2.2, 3.0 } } do
		bloc(an, "Roche" .. i, v(b[1], b[2], b[3]), b[4], b[5], b[6], ROCHE2)
	end
	bloc(an, "Geode", v(0, 6.75, -0.5), 5.4, 0.2, 6.4, AME, { cube = true })
	for i, k in {
		{ 0, -0.5, 0, 0, 3.2, CYAN },
		{ -1.4, 0.6, -0.4, 0.2, 2.4, AME },
		{ 1.3, -1.6, 0.3, -0.3, 2.6, LILAS },
		{ 1.6, 1.2, 0.4, 0.3, 2.0, QUARTZ },
		{ -1.2, -2.0, -0.3, -0.4, 2.2, ROSEQ },
		{ 0.4, 2.0, 0.1, 0.5, 1.8, AME },
		{ -0.6, -3.0, -0.1, -0.5, 1.6, CYAN },
	} do
		cristal(an, "CristalGeode" .. i, v(k[1], 6.5, k[2]), v(k[3], 1, k[4]), k[5], 0.9 + (i % 2) * 0.2, k[6], QUARTZ)
	end
	for _, s in COTES do
		for k, f in { 2.6, -3.4 } do
			chaine(an, "Patte" .. s[1] .. k, { v(s[2] * 3.2, 3.0, f), v(s[2] * 4.0, 1.6, f + 0.3), v(s[2] * 3.9, 0.4, f + 0.5) }, { 2.0, 1.8, 1.6 }, { 2.0, 1.8, 1.6 }, ROCHE)
			bloc(an, "Pied" .. s[1] .. k, v(s[2] * 3.9, 0.3, f + 0.9), 2.2, 0.6, 2.4, ROCHE2)
			for j = -1, 1 do
				cristal(an, "CristalGriffe" .. s[1] .. k .. (j + 2), v(s[2] * 3.9 + j * 0.6, 0.3, f + 1.9), v(0, -0.1, 1), 0.5, 0.3, QUARTZ)
			end
		end
	end
	-- trois cous : celui du milieu plus haut, ceux des côtés penchés vers l'extérieur
	for k, dx in { -1, 0, 1 } do
		local base = v(dx * 2.4, 6.0, 2.2)
		local tete = v(dx * 7.0, dx == 0 and 16.5 or 12.8, 5.2 - math.abs(dx) * 0.8)
		local pts = A.courbe(base, base + v(dx * 1.6, 4.0, 2.4), tete + v(-dx * 1.2, -3.6, -2.0), tete, 7)
		chaine(an, "Cou" .. k, pts, A.degrade(2.4, 1.5, 7), A.degrade(2.4, 1.5, 7), AME)
		for j = 2, 6 do
			local d = (pts[j + 1] - pts[j]).Unit
			local n = (Vector3.zAxis - d * d.Z).Unit
			cristal(an, "CristalCou" .. k .. j, pts[j] + n * 0.6, n + Vector3.yAxis * 0.3, 1.2 - j * 0.08, 0.55, j % 2 == 0 and QUARTZ or CYAN, QUARTZ)
		end
		local T = A.repere(tete, -10, -dx * 30)
		dans(an, "Tete" .. k, T, 0, 0, 0, 2.4, 2.0, 3.0, AME2)
		dans(an, "Museau" .. k, T, 0, -0.35, 2.1, 1.8, 1.3, 1.6, AME2)
		dans(an, "Machoire" .. k, T, 0, -1.0, 1.8, 1.6, 0.4, 2.0, AME)
		for _, s in COTES do
			cristal(an, "CristalCorne" .. k .. s[1], p(T, s[2] * 0.7, 0.8, -0.6), T.UpVector - T.LookVector * 0.9 + T.RightVector * s[2] * 0.3, 1.6, 0.45, QUARTZ, CYAN)
			dans(an, "Croc" .. k .. s[1], T, s[2] * 0.6, -0.95, 2.6, 0.2, 0.4, 0.2, A.BLANC, { cube = true })
		end
		A.yeux(an, T, 1.0, 0.3, 1.0, 0.5, CYAN)
	end
	local q = A.courbe(v(0, 3.4, -4.6), v(0, 2.4, -8.0), v(3.0, 1.0, -10.0), v(5.0, 0.8, -8.6), 6)
	chaine(an, "Queue", q, A.degrade(2.2, 0.7, 6), A.degrade(2.2, 0.7, 6), ROCHE)
	for j = 2, 5 do
		cristal(an, "CristalQueue" .. j, q[j] + Vector3.yAxis * 0.4, Vector3.yAxis + Vector3.zAxis * 0.3, 1.0, 0.5, j % 2 == 0 and AME or CYAN, QUARTZ)
	end
end)

if _G.AnimVers then
	return A.zone(13, ANIMAUX, _G.AnimVers)
end
return A.zone(13, ANIMAUX)
