--!nocheck
-- Animaux de la zone 17 (Enfer), anatomie naturelle, même style que zone_14.luau (T-410, 2026-12-17). Après
-- 00_outils.luau. Remplace les modèles de la zone 17 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52).
-- Choix de Claude (D-55) : le Cerbère reste le Mythique, le Béhémoth de lave le Secret, posé comme un gorille géant
-- (poings au sol) pour ne ressembler à aucun autre colosse. Repère : x = côté, y = hauteur, f = avant.
-- Idées de départ : assets/plans/animaux_z17.luau.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local OBS, OBS2, LAVE, BRAISE, JAUNE, OS = c("#2E2436"), c("#4A3A54"), c("#FF5A1A"), c("#FFA42E"), c("#FFE45A"), c("#F2E4C8")
local FEU = { LAVE, BRAISE, JAUNE }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Fissure de lave sur un flanc : ligne brisée par les points { y, f } à la distance x de l'axe
local function fissure(an, nom, s, x, pts, larg, couleur)
	local q = {}
	for _, t in pts do
		table.insert(q, v(s * x, t[1], t[2]))
	end
	A.zigzag(an, "Fissure" .. nom .. (s < 0 and "G" or "D"), q, larg, 0.22, couleur or LAVE, Vector3.xAxis, larg * 0.55)
end

-- 1. Scarabée de braise (Commun) : élytres rouge braise fendus de lave, grande corne
ajouter("ScarabeeDeBraise", 1, "Commun", function(an)
	local elytre = c("#D8321E")
	bloc(an, "Corps", v(0, 2.0, -0.8), 3.4, 1.5, 4.2, OBS)
	bloc(an, "Thorax", v(0, 2.3, 1.7), 3.3, 1.8, 1.7, OBS2)
	for _, s in COTES do
		bloc(an, "Elytre" .. s[1], v(s[2] * 0.98, 3.0, -1.0), 1.7, 1.5, 4.2, elytre, { rot = rot(4, 0, s[2] * -6) })
		for i, f in { 0.3, -1.0, -2.2 } do
			bloc(an, "TacheBraise" .. s[1] .. i, v(s[2] * 1.1, 3.78 + (f + 1) * 0.07, f), 0.62, 0.26, 0.62, BRAISE, { cube = true, rot = rot(4, 45, 0) })
		end
		for k, f in { 1.6, 0, -1.8 } do
			chaine(an, "Patte" .. s[1] .. k, { v(s[2] * 1.3, 1.8, f), v(s[2] * 2.6, 2.1, f + (2 - k) * 0.4), v(s[2] * 3.1, 0.1, f + (2 - k) * 0.9) }, { 0.6, 0.5, 0.3 }, { 0.6, 0.5, 0.3 }, OBS)
		end
	end
	bloc(an, "Lueur", v(0, 3.45, -1.0), 0.3, 0.9, 4.1, LAVE, { cube = true, rot = rot(4) })
	local T = A.repere(v(0, 2.3, 2.9), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.2, 1.5, 1.4, OBS)
	chaine(an, "Corne", { p(T, 0, 0.4, 0.4), p(T, 0, 1.4, 1.7), p(T, 0, 3.0, 2.0) }, { 0.8, 0.65, 0.4 }, { 0.8, 0.65, 0.4 }, OBS2)
	A.segment(an, "CorneLueur", p(T, 0, 2.7, 1.96), p(T, 0, 3.7, 2.1), 0.5, 0.5, LAVE, { cube = true })
	for _, s in COTES do
		A.segment(an, "Mandibule" .. s[1], p(T, s[2] * 0.5, -0.3, 0.6), p(T, s[2] * 0.25, -0.35, 1.4), 0.4, 0.4, BRAISE, { cube = true })
	end
	A.yeux(an, T, 1.05, 0.15, 0.6, 0.6, JAUNE)
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.22, 0.15, 0.38, 0.12, 0.3, 0.26, A.NOIR, { cube = true })
	end
end)

-- 2. Rat des cendres (Commun) : dressé sur ses pattes, la queue brûle comme une bougie
ajouter("RatDesCendres", 2, "Commun", function(an)
	local poil, clair, rose = c("#6E6470"), c("#B4A8AE"), c("#FF8A7A")
	bloc(an, "Corps", v(0, 3.2, -0.3), 2.9, 3.8, 2.8, poil, { rot = rot(-10) })
	bloc(an, "Ventre", v(0, 2.9, 1.0), 2.2, 2.8, 0.7, clair, { rot = rot(-10) })
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.3, 1.4, 0), 1.1, 2.0, 2.2, poil)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.3, 0.25, 0.9), 0.9, 0.5, 2.2, rose)
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.3, 4.3, 0.6), v(s[2] * 1.5, 3.3, 1.5), v(s[2] * 0.7, 3.4, 2.1) }, { 0.7, 0.6, 0.5 }, { 0.7, 0.6, 0.5 }, poil)
		bloc(an, "Main" .. s[1], v(s[2] * 0.55, 3.5, 2.3), 0.6, 0.6, 0.6, rose)
	end
	-- un petit charbon ardent entre les mains
	bloc(an, "Charbon", v(0, 3.7, 2.4), 1.0, 0.9, 0.9, OBS, { cube = true, rot = rot(0, 20) })
	bloc(an, "LueurCharbon", v(0, 3.95, 2.45), 0.7, 0.7, 0.7, LAVE, { cube = true, rot = rot(0, 45) })
	local T = A.repere(v(0, 5.7, 0.9), -6)
	dans(an, "Tete", T, 0, 0, 0, 2.2, 2.0, 2.0, poil)
	chaine(an, "Museau", { p(T, 0, -0.2, 0.8), p(T, 0, -0.45, 2.1) }, { 1.5, 0.8 }, { 1.3, 0.7 }, clair)
	dans(an, "Nez", T, 0, -0.3, 2.2, 0.5, 0.45, 0.3, rose, { cube = true })
	dans(an, "Dents", T, 0, -0.95, 1.8, 0.4, 0.5, 0.2, A.BLANC, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.3, 1.1, -0.4, 1.4, 1.5, 0.4, poil, { rot = rot(0, 0, s[2] * -18) })
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.3, 1.1, -0.16, 0.9, 0.95, 0.16, rose, { cube = true, rot = rot(0, 0, s[2] * -18) })
		for k = 0, 1 do
			dans(an, "Moustache" .. s[1] .. k, T, s[2] * 0.95, -0.35 - k * 0.22, 1.5, 1.1, 0.07, 0.07, OS, { cube = true, rot = rot(0, 0, s[2] * (10 - k * 18)) })
		end
	end
	A.yeux(an, T, 1.05, 0.3, 0.85, 0.55, BRAISE)
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.2, 0.3, 0.65, 0.12, 0.28, 0.26, A.NOIR, { cube = true })
	end
	local q = A.courbe(v(0, 1.2, -1.2), v(0, 0.0, -3.8), v(0, 1.6, -5.2), v(0, 4.4, -3.8), 6)
	chaine(an, "Queue", q, A.degrade(0.6, 0.4, 6), A.degrade(0.6, 0.4, 6), rose)
	A.flamme(an, "Flamme", q[7], Vector3.new(0, 1, -0.1), 2.2, 1.1, FEU)
end)

-- 3. Iguane d'obsidienne (Peu commun) : tête haute, crête d'éclats d'obsidienne, fanon de lave
ajouter("IguaneDObsidienne", 3, "PeuCommun", function(an)
	local C = { plaque = c("#6A5478") }
	chaine(an, "Corps", { v(0, 2.2, -2.2), v(0, 2.6, 0), v(0, 3.4, 2.2) }, { 2.2, 2.9, 2.4 }, { 1.9, 2.3, 2.0 }, OBS2)
	bloc(an, "Ventre", v(0, 1.5, -0.4), 1.8, 0.8, 3.4, LAVE)
	for _, s in COTES do
		for k, f in { 1.5, -1.9 } do
			chaine(an, "Patte" .. s[1] .. k, { v(s[2] * 1.1, 2.4, f), v(s[2] * 2.6, 2.2, f - 0.3), v(s[2] * 2.7, 0.4, f + 0.5) }, { 1.1, 0.9, 0.7 }, { 1.1, 0.9, 0.7 }, OBS)
			for j = -1, 1 do
				A.segment(an, "Griffe" .. s[1] .. k .. (j + 2), v(s[2] * 2.7, 0.3, f + 0.5), v(s[2] * 2.7 + j * 0.5, 0.14, f + 1.6), 0.34, 0.28, BRAISE, { cube = true })
			end
		end
		fissure(an, "Flanc", s[2], 1.5, { { 3.3, 1.2 }, { 2.7, 0.6 }, { 3.0, -0.2 }, { 2.3, -0.9 }, { 2.6, -1.6 } }, 0.28)
	end
	-- queue enroulée sur le côté
	local q = A.courbe(v(0, 2.2, -1.7), v(0, 1.0, -6.2), v(4.2, 0.3, -6.8), v(4.4, 0.5, -3.2), 7)
	chaine(an, "Queue", q, A.degrade(1.7, 0.4, 7), A.degrade(1.5, 0.4, 7), OBS2)
	chaine(an, "Cou", { v(0, 3.6, 2.4), v(0, 5.0, 3.6) }, { 2.0, 1.7 }, { 2.0, 1.7 }, OBS2)
	local T = A.repere(v(0, 5.6, 4.2), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.1, 1.7, 2.2, OBS2)
	chaine(an, "Museau", { p(T, 0, -0.15, 0.9), p(T, 0, -0.25, 2.2) }, { 1.7, 1.2 }, { 1.2, 0.9 }, C.plaque)
	dans(an, "Bouche", T, 0, -0.55, 1.25, 1.6, 0.14, 1.7, LAVE, { cube = true })
	A.segment(an, "Fanon", p(T, 0, -0.6, 0.6), p(T, 0, -2.7, -0.1), 0.4, 1.7, LAVE, { cube = true })
	A.segment(an, "LueurFanon", p(T, 0, -0.9, 0.5), p(T, 0, -2.2, 0.05), 0.5, 0.9, BRAISE, { cube = true })
	A.yeux(an, T, 1.05, 0.3, 0.75, 0.62, JAUNE)
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.23, 0.3, 0.45, 0.12, 0.5, 0.16, A.NOIR, { cube = true })
		dans(an, "Ecaille" .. s[1], T, s[2] * 1.05, -0.45, -0.1, 0.3, 0.8, 0.8, C.plaque, { cube = true })
	end
	-- crête : éclats d'obsidienne à pointe de lave, du crâne à la queue
	for i, k in { { 6.4, 3.8, 1.2 }, { 5.9, 2.9, 1.5 }, { 5.0, 2.1, 1.7 }, { 4.5, 1.1, 1.9 }, { 4.0, 0, 1.9 }, { 3.7, -1.1, 1.6 }, { 3.2, -2.2, 1.3 }, { 2.6, -3.3, 1.0 } } do
		local o = v(0, k[1] - 0.2, k[2])
		local b = o + v(0, k[3], -k[3] * 0.45)
		A.segment(an, "Crete" .. i, o, b, 0.4 + (i % 2) * 0.08, 0.85, OBS, { cube = true })
		A.segment(an, "LueurCrete" .. i, o:Lerp(b, 0.75), o:Lerp(b, 1.2), 0.3 + (i % 2) * 0.06, 0.5, i % 2 == 0 and BRAISE or LAVE, { cube = true })
	end
end)

-- 4. Vipère de magma (Peu commun) : lovée, la tête dressée, anneaux d'obsidienne séparés par la lave
ajouter("VipereDeMagma", 4, "PeuCommun", function(an)
	local pts = {}
	for i = 0, 20 do
		local a = i * math.pi / 5.5
		local r = 3.3 - i * 0.085
		table.insert(pts, v(r * math.sin(a), 0.75 + i * 0.1, r * math.cos(a) - 0.4))
	end
	-- la queue sort derrière, le cou se redresse au centre
	table.insert(pts, 1, v(-1.4, 0.6, 4.2))
	table.insert(pts, 1, v(-2.4, 0.9, 5.2))
	table.insert(pts, v(0.2, 3.4, -1.4))
	table.insert(pts, v(0, 4.8, -0.8))
	table.insert(pts, v(0, 6.2, 0.2))
	table.insert(pts, v(0, 7.4, 1.4))
	local n = #pts
	for i = 1, n - 1 do
		local t = i / n
		local l = t < 0.25 and 0.5 + t * 4 or (t > 0.85 and 1.6 - (t - 0.85) * 2 or 1.6)
		l = l * (1 + (i % 2) * 0.07)
		local a, b = pts[i], pts[i + 1]
		A.segment(an, i == 8 and "Corps" or "Anneau" .. i, a, b, l, l, i % 2 == 0 and OBS or OBS2, { rab = 0.05 })
		local d = (b - a).Unit
		A.segment(an, "LueurJoint" .. i, b - d * 0.2, b + d * 0.2, l * 0.86, l * 0.86, i % 3 == 0 and BRAISE or LAVE, { cube = true })
	end
	for i = 1, 3 do
		bloc(an, "Lueur" .. i, v(0, 4.0 + i * 1.0, -0.3 + i * 0.72), 1.0, 0.5, 0.7, BRAISE, { cube = true, rot = rot(-45) })
	end
	local T = A.repere(v(0, 8.0, 2.2), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.6, 1.4, 2.4, OBS2)
	dans(an, "Museau", T, 0, 0, 1.6, 1.9, 1.1, 1.4, OBS)
	dans(an, "BoucheFond", T, 0, -0.8, 0.9, 1.7, 0.5, 2.0, LAVE, { cube = true })
	dans(an, "Machoire", T, 0, -1.25, 0.9, 1.9, 0.5, 2.5, OBS2, { rot = rot(-14) })
	for _, s in COTES do
		dans(an, "Croc" .. s[1], T, s[2] * 0.65, -0.95, 2.0, 0.26, 1.0, 0.26, A.BLANC, { cube = true })
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.05, 0.75, 0.6, 0.7, 0.36, 1.5, OBS, { cube = true, rot = rot(-16) })
		A.segment(an, "Corne" .. s[1], p(T, s[2] * 0.9, 0.5, -0.6), p(T, s[2] * 1.4, 1.5, -1.8), 0.5, 0.5, BRAISE, { cube = true })
	end
	chaine(an, "Langue", { p(T, 0, -0.75, 1.6), p(T, 0, -0.9, 3.1) }, { 0.36, 0.3 }, { 0.16, 0.14 }, JAUNE, { cube = true })
	for _, s in COTES do
		A.segment(an, "LangueBout" .. s[1], p(T, 0, -0.9, 3.0), p(T, s[2] * 0.5, -0.7, 3.8), 0.2, 0.16 + s[2] * 0.03, JAUNE, { cube = true })
	end
	A.yeux(an, T, 1.3, 0.25, 1.1, 0.62, JAUNE)
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.48, 0.25, 0.8, 0.12, 0.5, 0.16, A.NOIR, { cube = true })
	end
end)

-- 5. Loup des enfers (Rare) : il hurle, la crinière et la queue en flammes
ajouter("LoupDesEnfers", 5, "Rare", function(an)
	local poil, poil2 = c("#4A2A34"), c("#6E3C40")
	bloc(an, "Corps", v(0, 5.9, -0.8), 3.2, 3.0, 6.4, poil)
	bloc(an, "Poitrail", v(0, 6.4, 2.2), 3.4, 4.0, 3.0, poil2)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.15, 5.0, 2.4, poil, { ep = 1.1, couleurPied = OBS })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.2, 5.7, -3.1, poil, { ep = 1.15, cuisse = 1.6, couleurPied = OBS })
		for j = -1, 1 do
			bloc(an, "Griffe" .. s[1] .. (j + 2), v(s[2] * 1.15 + j * 0.3, 0.18, 3.15), 0.2, 0.3, 0.3, BRAISE, { cube = true })
		end
		fissure(an, "Flanc", s[2], 1.64, { { 7.0, 0.4 }, { 6.2, -0.4 }, { 6.6, -1.3 }, { 5.6, -2.0 }, { 5.9, -2.9 } }, 0.4)
		fissure(an, "Epaule", s[2], 1.74, { { 7.6, 2.6 }, { 6.7, 2.0 }, { 6.5, 2.7 }, { 5.4, 2.1 } }, 0.4, BRAISE)
	end
	chaine(an, "Cou", { v(0, 7.4, 2.8), v(0, 9.4, 3.8) }, { 2.6, 2.2 }, { 2.8, 2.4 }, poil)
	-- tête levée : le museau pointe vers le ciel, gueule ouverte
	local T = A.repere(v(0, 10.4, 4.2), 48)
	dans(an, "Tete", T, 0, 0, 0, 2.7, 2.4, 2.4, poil)
	chaine(an, "Museau", { p(T, 0, 0.1, 1.0), p(T, 0, 0.1, 3.1) }, { 1.7, 1.2 }, { 1.2, 0.9 }, poil2)
	dans(an, "Nez", T, 0, 0.35, 3.15, 0.7, 0.5, 0.4, OBS, { cube = true })
	dans(an, "Machoire", T, 0, -1.05, 1.7, 1.3, 0.5, 2.2, poil2, { rot = rot(-20) })
	dans(an, "BoucheFond", T, 0, -0.6, 1.5, 1.1, 0.6, 1.7, LAVE, { cube = true })
	for _, s in COTES do
		dans(an, "Croc" .. s[1], T, s[2] * 0.48, -0.55, 2.7, 0.22, 0.6, 0.22, A.BLANC, { cube = true })
		A.oreille(an, s, T, 0.9, 0.9, -0.7, 1.8, 1.2, poil, LAVE)
	end
	A.yeux(an, T, 1.25, 0.4, 1.2, 0.6, JAUNE)
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.42, 0.4, 1.0, 0.12, 0.28, 0.28, A.NOIR, { cube = true })
	end
	-- crinière de flammes : du front au dos
	for i, q in {
		{ 0, 11.0, 2.9, 0, 0.9, -0.7, 2.8, 1.4 },
		{ -0.8, 10.0, 2.5, -0.5, 0.9, -0.9, 2.8, 1.4 },
		{ 0.8, 9.8, 2.4, 0.5, 0.8, -0.9, 2.8, 1.4 },
		{ 0, 9.0, 1.7, 0, 0.9, -0.9, 3.2, 1.6 },
		{ -0.7, 8.0, 0.8, -0.4, 0.9, -0.8, 2.6, 1.3 },
		{ 0.7, 7.9, 0.6, 0.4, 0.9, -0.8, 2.6, 1.3 },
		{ 0, 7.4, -0.8, 0, 0.9, -0.8, 2.2, 1.2 },
	} do
		A.flamme(an, "FlammeCri" .. i, v(q[1], q[2], q[3]), v(q[4], q[5], q[6]), q[7], q[8], FEU)
	end
	chaine(an, "Queue", { v(0, 6.8, -3.8), v(0, 7.0, -5.4) }, { 1.0, 1.1 }, { 1.0, 1.1 }, poil)
	A.flamme(an, "FlammeQueue1", v(0, 7.0, -5.0), v(0, 0.35, -1), 4.2, 1.7, FEU)
	A.flamme(an, "FlammeQueue2", v(0.4, 7.2, -5.2), v(0.2, 1, -0.9), 2.6, 1.1, { BRAISE, JAUNE, JAUNE })
end)

-- 6. Taureau de lave (Rare) : il charge tête basse, cornes de lave, garrot en feu
ajouter("TaureauDeLave", 6, "Rare", function(an)
	local robe, robe2 = c("#5A2420"), c("#38181C")
	bloc(an, "Corps", v(0, 7.0, -1.4), 4.8, 4.8, 7.6, robe)
	bloc(an, "Garrot", v(0, 8.1, 2.2), 5.4, 6.6, 4.6, robe)
	bloc(an, "Ventre", v(0, 4.7, -1.2), 3.8, 0.7, 6.0, LAVE)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.7, 5.4, 2.4, robe2, { ep = 1.5, sabot = true, couleurPied = LAVE })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.65, 6.6, -3.9, robe2, { ep = 1.1, cuisse = 2.0, sabot = true, couleurPied = LAVE })
		fissure(an, "Flanc", s[2], 2.45, { { 9.0, 0.2 }, { 7.8, -0.8 }, { 8.2, -2.0 }, { 6.6, -2.8 }, { 7.0, -4.2 } }, 0.55)
		fissure(an, "Garrot", s[2], 2.75, { { 10.2, 3.2 }, { 8.8, 2.2 }, { 8.6, 3.4 }, { 6.8, 2.4 }, { 6.6, 3.2 }, { 5.6, 2.6 } }, 0.6, BRAISE)
	end
	chaine(an, "Cou", { v(0, 8.4, 3.8), v(0, 7.8, 5.8) }, { 4.2, 3.6 }, { 4.4, 3.6 }, robe)
	local T = A.repere(v(0, 7.2, 6.8), -28)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 3.2, 3.0, robe)
	chaine(an, "Museau", { p(T, 0, -0.2, 1.2), p(T, 0, -0.4, 3.2) }, { 2.6, 2.3 }, { 2.4, 2.0 }, robe2)
	dans(an, "Chanfrein", T, 0, 1.3, 0.7, 2.2, 1.2, 2.2, robe2)
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.65, -0.2, 3.3, 0.6, 0.55, 0.5, LAVE, { cube = true })
		A.segment(an, "Oreille" .. s[1], p(T, s[2] * 1.5, 0.5, -0.8), p(T, s[2] * 3.2, 0.1, -1.2), 1.1, 0.45, robe, { cote = T.UpVector })
		local q = { p(T, s[2] * 1.1, 1.4, 0.2), p(T, s[2] * 3.0, 1.9, 0.5), p(T, s[2] * 4.0, 3.0, 1.6), p(T, s[2] * 3.8, 4.2, 3.2) }
		chaine(an, "Corne" .. s[1], q, { 1.3, 1.1, 0.85, 0.6 }, { 1.3, 1.1, 0.85, 0.6 }, OBS)
		A.segment(an, "LueurCorne" .. s[1], q[3]:Lerp(q[4], 0.6), q[4] + (q[4] - q[3]).Unit * 1.0, 0.62, 0.62, LAVE, { cube = true })
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.45, 0.95, 1.1, 0.8, 0.4, 1.4, OBS, { cube = true, rot = rot(-18) })
	end
	-- anneau de nez
	dans(an, "Anneau", T, 0, -1.2, 3.6, 1.2, 0.24, 0.24, BRAISE, { cube = true })
	for _, s in COTES do
		dans(an, "Anneau" .. s[1], T, s[2] * 0.55, -0.85, 3.58, 0.24, 0.8, 0.28, BRAISE, { cube = true })
	end
	A.yeux(an, T, 1.68, 0.35, 1.5, 0.75, JAUNE)
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.88, 0.35, 1.25, 0.14, 0.36, 0.34, A.NOIR, { cube = true })
	end
	for i, q in { { 0, 11.2, 3.2, 3.4, 1.8 }, { -1.3, 10.9, 2.2, 2.8, 1.5 }, { 1.3, 10.9, 2.0, 2.8, 1.5 }, { 0, 11.0, 0.9, 2.8, 1.5 }, { 0, 9.2, -1.2, 2.2, 1.2 }, { 0, 9.2, -3.0, 1.9, 1.1 } } do
		A.flamme(an, "FlammeDos" .. i, v(q[1], q[2] - 0.2, q[3]), v(q[1] * 0.2, 1, -0.8), q[4], q[5], FEU)
	end
	local q = A.courbe(v(0, 8.3, -4.6), v(0, 9.6, -7.6), v(0, 6.0, -7.4), v(0, 6.4, -9.6), 5)
	chaine(an, "Queue", q, A.degrade(0.8, 0.5, 5), A.degrade(0.8, 0.5, 5), robe2)
	A.flamme(an, "FlammeQueue", q[6], v(0, 0.6, -1), 3.0, 1.4, FEU)
end)

-- 7. Rhinocéros d'obsidienne (Épique) : plaques d'obsidienne, lave entre les joints, deux cornes de cristal de feu
ajouter("RhinocerosDObsidienne", 7, "Epique", function(an)
	local peau = c("#5C4A66")
	bloc(an, "Corps", v(0, 7.4, -0.8), 6.4, 5.8, 9.6, LAVE, { cube = true })
	for i, q in { { 3.0, 7.0, 6.6, 3.0, 7.6 }, { -0.1, 7.3, 6.9, 2.8, 7.5 }, { -3.1, 7.1, 6.5, 2.8, 7.3 }, { -5.5, 6.4, 5.6, 1.5, 7.0 } } do
		bloc(an, "Plaque" .. i, v(0, q[5] + 0.1, q[1]), q[2], q[3], q[4], i % 2 == 0 and OBS2 or OBS)
	end
	bloc(an, "Ventre", v(0, 4.3, -1.2), 5.0, 0.9, 8.0, peau)
	for _, s in COTES do
		for _, l in { { "Av", 2.8 }, { "Ar", -4.0 } } do
			chaine(an, "Patte" .. l[1] .. s[1], { v(s[2] * 2.1, 5.4, l[2]), v(s[2] * 2.2, 3.0, l[2] + 0.2), v(s[2] * 2.2, 0.8, l[2]) }, { 2.7, 2.3, 2.1 }, { 2.9, 2.4, 2.2 }, peau)
			bloc(an, "LueurCheville" .. l[1] .. s[1], v(s[2] * 2.2, 1.5, l[2] + 0.05), 2.5, 0.4, 2.6, LAVE, { cube = true })
			bloc(an, "Pied" .. l[1] .. s[1], v(s[2] * 2.2, 0.55, l[2] + 0.15), 2.5, 1.1, 2.7, OBS)
			for j = -1, 1 do
				bloc(an, "Ongle" .. l[1] .. s[1] .. (j + 2), v(s[2] * 2.2 + j * 0.75, 0.4, l[2] + 1.6), 0.55, 0.6, 0.3, BRAISE, { cube = true })
			end
		end
		fissure(an, "Plaque", s[2], 3.7, { { 9.8, 0.6 }, { 8.6, -0.2 }, { 8.2, 0.7 }, { 6.6, -0.4 }, { 5.6, 0.2 } }, 0.5, BRAISE)
		-- éclats d'obsidienne sur l'échine
		for i, q in { { 10.6, 3.4, 1.7 }, { 10.8, 1.0, 2.0 }, { 10.6, -1.6, 1.9 }, { 10.2, -3.6, 1.5 } } do
			A.cristal(an, "Eclat" .. s[1] .. i, v(s[2] * 1.5, q[1], q[2]), v(s[2] * 0.45, 1, -0.35), q[3], 0.95, OBS2, i % 2 == 0 and LAVE or BRAISE)
		end
	end
	chaine(an, "Queue", { v(0, 8.0, -6.0), v(0, 6.4, -7.2), v(0, 4.6, -7.2) }, { 0.9, 0.7, 0.6 }, { 0.9, 0.7, 0.6 }, peau)
	bloc(an, "QueueBout", v(0, 4.2, -7.2), 0.95, 1.2, 0.95, OBS)
	chaine(an, "Cou", { v(0, 8.0, 3.8), v(0, 7.8, 6.2) }, { 4.8, 4.2 }, { 4.8, 4.0 }, peau)
	bloc(an, "Collier", v(0, 8.0, 5.0), 5.3, 5.2, 1.4, OBS)
	local T = A.repere(v(0, 7.6, 7.6), -16)
	dans(an, "Tete", T, 0, 0, 0, 3.8, 3.4, 3.6, peau)
	chaine(an, "Museau", { p(T, 0, -0.3, 1.4), p(T, 0, -0.5, 4.2) }, { 3.2, 2.7 }, { 2.8, 2.5 }, peau)
	dans(an, "Front", T, 0, 1.5, 0.6, 3.4, 1.0, 3.2, OBS)
	dans(an, "PlaqueNez", T, 0, 0.9, 3.4, 2.5, 0.8, 2.2, OBS2)
	dans(an, "Bouche", T, 0, -1.15, 3.6, 2.8, 0.22, 2.6, OBS, { cube = true })
	chaine(an, "Corne", { p(T, 0, 1.0, 3.7), p(T, 0, 3.2, 4.6), p(T, 0, 5.8, 4.6) }, { 1.8, 1.4, 0.8 }, { 1.8, 1.4, 0.8 }, LAVE)
	A.segment(an, "LueurCorne", p(T, 0, 5.0, 4.6), p(T, 0, 7.2, 4.5), 0.8, 0.8, JAUNE, { cube = true })
	chaine(an, "Corne2n", { p(T, 0, 1.6, 1.4), p(T, 0, 3.6, 1.7) }, { 1.3, 0.8 }, { 1.3, 0.8 }, LAVE)
	A.segment(an, "LueurCorne2", p(T, 0, 3.3, 1.65), p(T, 0, 4.4, 1.8), 0.6, 0.6, JAUNE, { cube = true })
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 1.4, -0.2, 3.85, 0.3, 0.6, 0.7, OBS, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 1.6, 2.2, -1.2, 1.1, 1.8, 0.7, peau, { rot = rot(0, 0, s[2] * -14) })
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.6, 2.25, -0.82, 0.6, 1.1, 0.16, LAVE, { cube = true, rot = rot(0, 0, s[2] * -14) })
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.75, 0.95, 1.4, 0.7, 0.44, 1.6, OBS, { cube = true, rot = rot(-14) })
	end
	A.yeux(an, T, 1.85, 0.35, 1.8, 0.8, JAUNE)
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 2.06, 0.35, 1.55, 0.14, 0.42, 0.36, A.NOIR, { cube = true })
	end
end)

-- 8. Cerbère (Mythique) : trois têtes aux humeurs différentes, colliers à pointes, queue-serpent
ajouter("Cerbere", 8, "Mythique", function(an)
	local poil, poil2, feu = c("#3C2838"), c("#5C3A48"), c("#A82A20")
	bloc(an, "Corps", v(0, 7.6, -1.8), 5.0, 5.0, 8.6, poil)
	bloc(an, "Poitrail", v(0, 8.4, 2.6), 7.0, 6.4, 4.0, poil)
	bloc(an, "Ventre", v(0, 5.3, -1.6), 3.8, 0.8, 6.6, feu)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.3, 6.8, 2.8, poil, { ep = 2.0, couleurPied = poil2 })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.9, 7.3, -4.7, poil, { ep = 1.5, cuisse = 1.65, couleurPied = poil2 })
		for j = -1, 1 do
			bloc(an, "GriffeAv" .. s[1] .. (j + 2), v(s[2] * 2.3 + j * 0.5, 0.25, 4.1), 0.32, 0.42, 0.5, OS, { cube = true })
			bloc(an, "GriffeAr" .. s[1] .. (j + 2), v(s[2] * 1.9 + j * 0.3, 0.2, -4.3), 0.24, 0.34, 0.4, OS, { cube = true })
		end
		fissure(an, "Flanc", s[2], 2.55, { { 9.4, 0 }, { 8.2, -1.0 }, { 8.6, -2.4 }, { 7.0, -3.2 }, { 7.4, -4.8 } }, 0.6)
		fissure(an, "Epaule", s[2], 3.55, { { 10.6, 3.2 }, { 9.2, 2.2 }, { 9.0, 3.4 }, { 7.2, 2.2 }, { 6.8, 3.0 } }, 0.6, BRAISE)
	end
	-- trois cous et trois têtes : gauche qui gronde, milieu gueule ouverte, droite tournée vers l'extérieur
	for i, h in { { "G", -2.7, 11.0, 5.2, 34, -6, 0.9 }, { "M", 0, 13.4, 5.6, 0, -2, 1.1 }, { "D", 2.7, 11.2, 5.3, -34, 2, 0.9 } } do
		local n, x, y, f, lacet, tang, k = h[1], h[2], h[3], h[4], h[5], h[6], h[7]
		local base = v(x * 0.75, i == 2 and 10.4 or 9.2, 3.0)
		chaine(an, "Cou" .. n, { base, base:Lerp(v(x, y, f), 0.55) + v(0, 0.4, 0), v(x, y - 0.3, f - 0.6) }, { 3.2 * k, 2.8 * k, 2.5 * k }, { 3.2 * k, 2.8 * k, 2.5 * k }, poil)
		local R = A.repere(v(x, y - 1.1, f - 0.9), -38, lacet)
		dans(an, "Collier" .. n, R, 0, 0, 0, 3.4 * k, 3.4 * k, 0.9 * k, feu, { cube = true })
		for j = 0, 7 do
			local a = j * math.pi / 4
			local d = R:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a), 0))
			local m = math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			local o = R.Position + d * (1.7 * k / m)
			A.segment(an, "PointeCollier" .. n .. j, o - d * 0.3, o + d * 0.9 * k, 0.46 * k, 0.46 * k, OS, { cube = true })
		end
		local T = A.repere(v(x, y + 0.5, f + 0.5), tang, lacet)
		local function D(nom, a, b, e, lx, ly, lf, coul, o)
			dans(an, nom .. n, T, a * k, b * k, e * k, lx * k, ly * k, lf * k, coul, o)
		end
		D("Tete", 0, 0, 0, 3.2, 2.9, 3.0, poil)
		D("Museau", 0, -0.25, 2.3, 2.0, 1.3, 2.4, poil2)
		D("Nez", 0, 0.25, 3.5, 0.9, 0.6, 0.4, OBS, { cube = true })
		D("BoucheFond", 0, -1.05, 2.0, 1.5, 0.6, 2.1, LAVE, { cube = true })
		D("Machoire", 0, i == 2 and -1.75 or -1.45, 1.8, 1.8, 0.6, 2.6, poil2, { rot = rot(i == 2 and -16 or -6) })
		D("Langue", 0, i == 2 and -1.4 or -1.15, 2.4, 0.8, 0.2, 1.6, BRAISE, { cube = true, rot = rot(-14) })
		for _, s in COTES do
			D("Croc" .. s[1], s[2] * 0.75, -1.05, 3.1, 0.3, 0.8, 0.3, A.BLANC, { cube = true })
			D("CrocBas" .. s[1], s[2] * 0.6, -1.15, 2.7, 0.26, 0.6, 0.26, A.BLANC, { cube = true })
			D("Oeil" .. s[1], s[2] * 1.2, 0.45, 1.5, 0.85, 0.6, 0.3, JAUNE, { cube = true })
			D("Pupille" .. s[1], s[2] * 1.1, 0.45, 1.64, 0.22, 0.46, 0.14, A.NOIR, { cube = true })
			D("Sourcil" .. s[1], s[2] * 1.1, 0.95, 1.55, 1.3, 0.38, 0.5, OBS, { cube = true, rot = rot(0, 0, s[2] * 20) })
			local a, b = p(T, s[2] * 1.1 * k, 1.1 * k, -0.6 * k), p(T, s[2] * 1.6 * k, 3.1 * k, -1.1 * k)
			chaine(an, "Oreille" .. n .. s[1], { a, (a + b) / 2, b }, { 1.2 * k, 0.9 * k, 0.4 * k }, { 0.6 * k, 0.5 * k, 0.34 * k }, poil)
		end
	end
	-- flammes le long de l'échine
	for i, q in { { 0, 11.4, 1.4, 3.6, 1.9 }, { -1.5, 11.0, 0.8, 2.8, 1.5 }, { 1.5, 11.0, 0.6, 2.8, 1.5 }, { 0, 10.0, -1.0, 3.0, 1.6 }, { 0, 9.9, -3.0, 2.6, 1.4 }, { 0, 9.8, -4.8, 2.1, 1.2 } } do
		A.flamme(an, "FlammeDos" .. i, v(q[1], q[2] - 0.2, q[3]), v(q[1] * 0.2, 1, -0.9), q[4], q[5], FEU)
	end
	-- queue-serpent dressée
	local q = A.courbe(v(0, 9.0, -5.8), v(0, 7.6, -11.0), v(0, 13.6, -11.6), v(0, 14.6, -8.6), 8)
	for i = 1, 8 do
		local l = (1.5 - i * 0.05) * (1 + (i % 2) * 0.08)
		A.segment(an, "Queue" .. i, q[i], q[i + 1], l, l, i % 2 == 0 and feu or poil2, { rab = 0.12 })
	end
	local S = A.repere(q[9] + v(0, 0.1, 0.5), -10)
	dans(an, "Serpent", S, 0, 0, 0.2, 1.9, 1.2, 2.2, feu)
	dans(an, "BoucheSerpent", S, 0, -0.25, 1.35, 1.3, 0.16, 0.12, OBS, { cube = true })
	dans(an, "LangueSerpent", S, 0, -0.3, 1.9, 0.26, 0.12, 1.2, JAUNE, { cube = true })
	for _, s in COTES do
		dans(an, "OeilSerpent" .. s[1], S, s[2] * 0.95, 0.25, 0.7, 0.2, 0.46, 0.46, JAUNE, { cube = true })
		dans(an, "PupilleSerpent" .. s[1], S, s[2] * 1.04, 0.25, 0.76, 0.14, 0.34, 0.14, A.NOIR, { cube = true })
	end
end)

-- 9. Béhémoth de lave (Secret) : colosse aux bras énormes, poings au sol, cornes de bélier, coulées de lave et crête de
-- cristaux de feu
ajouter("BehemothDeLave", 0, "Secret", function(an)
	local roche, roche2, roche3 = c("#4A3844"), c("#33262F"), c("#6C5260")
	-- buste incliné, épaules massives, bassin étroit
	chaine(an, "Corps", { v(0, 6.6, -4.4), v(0, 9.2, -1.2), v(0, 12.4, 1.8) }, { 5.4, 6.8, 9.0 }, { 5.0, 6.0, 6.6 }, roche)
	bloc(an, "Poitrine", v(0, 11.0, 3.6), 7.4, 5.6, 3.2, roche2)
	bloc(an, "LueurCoeur", v(0, 11.4, 5.3), 2.4, 2.4, 0.6, LAVE, { cube = true, rot = rot(0, 0, 45) })
	bloc(an, "LueurCoeur2", v(0, 11.4, 5.55), 1.3, 1.3, 0.5, JAUNE, { cube = true, rot = rot(0, 0, 45) })
	for _, s in COTES do
		local x = s[2]
		bloc(an, "Epaule" .. s[1], v(x * 5.4, 13.2, 2.0), 4.8, 4.8, 5.0, roche2)
		chaine(an, "Bras" .. s[1], { v(x * 6.0, 12.4, 2.2), v(x * 7.2, 7.8, 2.6), v(x * 6.8, 3.0, 4.6) }, { 4.0, 3.6, 3.8 }, { 4.2, 3.6, 3.8 }, roche)
		bloc(an, "AvantBras" .. s[1], v(x * 6.9, 4.6, 4.0), 4.6, 3.6, 4.6, roche2, { rot = rot(-20) })
		bloc(an, "LueurPoignet" .. s[1], v(x * 6.8, 2.7, 4.7), 4.2, 0.7, 4.2, LAVE, { cube = true, rot = rot(-20) })
		bloc(an, "Poing" .. s[1], v(x * 6.8, 1.4, 5.1), 4.4, 2.8, 4.0, roche3)
		for j = 0, 3 do
			bloc(an, "Phalange" .. s[1] .. j, v(x * 6.8 + (j - 1.5) * 1.05, 1.1, 7.2), 0.9, 1.9, 1.0 + (j % 2) * 0.14, roche2)
		end
		-- jambes courtes
		chaine(an, "Cuisse" .. s[1], { v(x * 2.2, 6.4, -4.4), v(x * 3.4, 3.8, -3.0), v(x * 3.2, 1.2, -4.4) }, { 3.2, 2.8, 2.6 }, { 3.2, 2.8, 2.6 }, roche)
		bloc(an, "Pied" .. s[1], v(x * 3.2, 0.7, -3.7), 3.2, 1.4, 4.2, roche2)
		for j = -1, 1 do
			bloc(an, "Griffe" .. s[1] .. (j + 2), v(x * 3.2 + j * 0.95, 0.45, -1.4), 0.6, 0.8, 0.8, BRAISE, { cube = true })
		end
		-- coulées de lave : épaule, bras, flanc
		A.zigzag(an, "FissureBras" .. s[1], { v(x * 7.95, 14.8, 2.6), v(x * 7.95, 12.6, 1.4), v(x * 8.2, 12.0, 3.0), v(x * 9.1, 9.0, 2.0), v(x * 9.2, 8.0, 3.2), v(x * 9.25, 5.8, 2.6) }, 1.0, 0.7, LAVE, Vector3.xAxis, 0.7)
		A.zigzag(an, "FissureFlanc" .. s[1], { v(x * 3.65, 11.4, -0.6), v(x * 3.5, 9.6, -1.4), v(x * 3.4, 9.2, -0.2), v(x * 3.2, 7.2, -2.0), v(x * 3.0, 6.0, -1.8) }, 0.8, 0.6, BRAISE, Vector3.xAxis, 0.5)
	end
	-- tête basse entre les épaules
	local T = A.repere(v(0, 14.2, 6.6), -10)
	chaine(an, "Cou", { v(0, 13.2, 3.4), v(0, 14.0, 6.0) }, { 5.0, 4.4 }, { 5.0, 4.4 }, roche)
	dans(an, "Tete", T, 0, 0, 0, 5.0, 4.6, 4.2, roche)
	dans(an, "Front", T, 0, 1.7, 1.2, 5.3, 1.5, 2.8, roche2)
	dans(an, "Museau", T, 0, -0.9, 2.6, 3.8, 2.0, 2.2, roche3)
	dans(an, "BoucheFond", T, 0, -2.2, 2.2, 3.4, 1.0, 2.2, LAVE, { cube = true })
	dans(an, "Machoire", T, 0, -3.0, 2.1, 4.2, 1.1, 3.2, roche2, { rot = rot(-8) })
	for _, s in COTES do
		local x = s[2]
		dans(an, "Narine" .. s[1], T, x * 0.7, -0.5, 3.72, 0.6, 0.5, 0.16, LAVE, { cube = true })
		dans(an, "Croc" .. s[1], T, x * 1.5, -1.9, 3.5, 0.6, 1.5, 0.6, OS, { cube = true })
		dans(an, "Croc" .. s[1] .. "2", T, x * 0.6, -2.1, 3.5, 0.44, 1.0, 0.44, OS, { cube = true })
		chaine(an, "Defense" .. s[1], { p(T, x * 1.8, -2.6, 3.0), p(T, x * 2.4, -1.6, 4.2), p(T, x * 2.4, 0.2, 4.6) }, { 0.9, 0.8, 0.45 }, { 0.9, 0.8, 0.45 }, OS)
		dans(an, "Oeil" .. s[1], T, x * 1.5, 0.55, 2.1, 1.4, 0.9, 0.5, JAUNE, { cube = true })
		dans(an, "Pupille" .. s[1], T, x * 1.35, 0.55, 2.38, 0.5, 0.6, 0.18, A.NOIR, { cube = true })
		dans(an, "Sourcil" .. s[1], T, x * 1.5, 1.3, 2.55, 2.1, 0.6, 0.6, OBS, { cube = true, rot = rot(0, 0, x * 18) })
		-- cornes de bélier
		local h = { p(T, x * 2.2, 1.6, 0), p(T, x * 4.2, 3.4, -0.8), p(T, x * 5.8, 2.4, -0.4), p(T, x * 6.0, 0.2, 1.2), p(T, x * 5.0, -0.6, 3.2), p(T, x * 4.6, 0.6, 4.8) }
		chaine(an, "Corne" .. s[1], h, { 2.2, 2.0, 1.8, 1.5, 1.1, 0.6 }, { 2.2, 2.0, 1.8, 1.5, 1.1, 0.6 }, OS)
		for i = 2, 4 do
			local d = (h[i + 1] - h[i]).Unit
			local m = h[i]:Lerp(h[i + 1], 0.45)
			local l = ({ 0, 2.25, 2.0, 1.65 })[i]
			A.segment(an, "LueurCorne" .. s[1] .. i, m - d * 0.25, m + d * 0.25, l, l, LAVE, { cube = true })
		end
	end
	-- crête de cristaux de feu sur la nuque et le dos
	for i, q in {
		{ 0, 16.0, 4.0, 0, 1, -0.2, 3.4, 1.8 },
		{ -2.0, 14.5, 1.9, -0.4, 1, -0.4, 3.4, 1.7 },
		{ 2.0, 14.5, 1.7, 0.4, 1, -0.4, 3.6, 1.7 },
		{ 0, 15.2, 1.0, 0, 1, -0.6, 4.4, 2.0 },
		{ -1.6, 13.2, -0.8, -0.4, 1, -0.9, 3.2, 1.5 },
		{ 1.6, 13.2, -1.0, 0.4, 1, -0.9, 3.0, 1.5 },
		{ 0, 11.8, -2.6, 0, 1, -1.1, 3.2, 1.6 },
		{ 0, 9.4, -4.6, 0, 0.9, -1.2, 2.4, 1.3 },
	} do
		A.cristal(an, "Cristal" .. i, v(q[1], q[2] - 0.4, q[3]), v(q[4], q[5], q[6]), q[7], q[8], i % 2 == 0 and BRAISE or LAVE, JAUNE)
	end
	for _, s in COTES do
		A.flamme(an, "FlammeEpaule" .. s[1], v(s[2] * 5.6, 15.4, 1.6), v(s[2] * 0.3, 1, -0.5), 4.0, 2.2, FEU)
	end
	chaine(an, "Queue", { v(0, 6.6, -4.4), v(0, 4.4, -8.2), v(0, 3.6, -10.4) }, { 2.4, 1.8, 1.2 }, { 2.4, 1.8, 1.2 }, roche)
	A.cristal(an, "CristalQueue", v(0, 3.6, -10.0), v(0, 0.35, -1), 1.8, 1.4, LAVE, JAUNE)
end)

if _G.AnimVers then
	return A.zone(17, ANIMAUX, _G.AnimVers)
end
return A.zone(17, ANIMAUX)
