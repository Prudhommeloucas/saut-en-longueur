--!nocheck
-- Animaux de la zone 17 (Enfer), anatomie naturelle (T-410). Modèles redessinés un par un le 2026-12-17 : la lave coule du dos,
-- brûle à la queue ou luit entre les plaques, plus aucune fissure collée. Après 00_outils.luau. Remplace les 9 modèles de la
-- zone 17 dans ReplicatedStorage.Assets.Animaux (ou range-les dans _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49).
-- Choix de Claude (D-55) : le Cerbère reste le Mythique, le Béhémoth de lave le Secret. Ses trois têtes n'ont pas de bloc
-- « Tete » : celles du Cerbère ne tournent pas dans l'enclos. Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local CUBE, NOIR = A.CUBE, A.NOIR
local COTES = { { "G", -1 }, { "D", 1 } }
local Z = Vector3.zAxis
local OBS, OBS2, LAVE, BRAISE, JAUNE, OS = c("#2C2434"), c("#51425F"), c("#FF5A1A"), c("#FFA42E"), c("#FFE45A"), c("#F2E4C8")
local FEU = { LAVE, LAVE, BRAISE, JAUNE }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Coulée de lave sur un dos de surface S : bandes voisines { f, l, y0 } qui descendent plus ou moins bas
local function coulee(an, nom, S, bandes, couleur, k)
	for i, b in bandes do
		A.bague(an, nom .. i, S, b[1], b[2], couleur, b[3], 0, (k or 1.6) + (i % 2) * 0.3)
	end
end

-- 1. Scarabée de braise (Commun) : scarabée hercule, élytres rougeoyants, deux cornes en pince
ajouter("ScarabeeDeBraise", 1, "Commun", function(an)
	an.e = 0.1
	bloc(an, "Corps", v(0, 2.7, -1.5), 5.0, 2.7, 5.0, LAVE)
	bloc(an, "ElytreHaut", v(0, 4.0, -1.6), 3.7, 0.9, 3.6, LAVE)
	bloc(an, "Suture", v(0, 2.8, -1.5), 0.5, 2.7, 5.25, OBS, CUBE)
	bloc(an, "SutureHaut", v(0, 4.08, -1.6), 0.42, 0.95, 3.8, OBS, CUBE)
	bloc(an, "Dessous", v(0, 1.3, -0.9), 4.0, 1.0, 5.4, OBS)
	bloc(an, "Thorax", v(0, 2.5, 1.9), 4.3, 2.7, 2.3, OBS2)
	local T = A.repere(v(0, 1.9, 3.6), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.7, 1.9, 1.7, OBS2)
	A.regard(an, T, 1.25, 0.3, 0.75, 1.0, JAUNE)
	-- corne de la tête vers le haut, corne du thorax par-dessus : la pince du scarabée hercule
	chaine(an, "Corne", { p(T, 0, 0.3, 0.6), p(T, 0, 0.9, 2.2), p(T, 0, 2.2, 3.1) }, { 1.2, 1.0, 0.7 }, { 1.2, 1.0, 0.7 }, OBS)
	A.segment(an, "CorneBout", p(T, 0, 2.0, 3.0), p(T, 0, 3.4, 3.0), 0.7, 0.7, BRAISE)
	chaine(an, "GrandeCorne", { v(0, 3.4, 1.9), v(0, 5.2, 3.4), v(0, 6.2, 5.2) }, { 1.6, 1.2, 0.9 }, { 1.5, 1.2, 0.9 }, OBS)
	A.segment(an, "GrandeCorneBout", v(0, 6.1, 5.0), v(0, 5.9, 6.6), 0.8, 0.8, BRAISE)
	for _, s in COTES do
		local x = s[2]
		for _, l in { { "Av", 2.2, 1.4 }, { "Mil", -0.6, 0.0 }, { "Ar", -2.8, -1.5 } } do
			chaine(an, "Patte" .. l[1] .. s[1], { v(x * 1.8, 1.5, l[2]), v(x * 3.3, 2.1, l[2] + l[3] * 0.5), v(x * 4.0, 0.2, l[2] + l[3]) }, { 0.75, 0.7, 0.55 }, { 0.75, 0.7, 0.55 }, OBS)
		end
	end
end)

-- 2. Rat des cendres (Commun) : il se réchauffe les mains sur une braise, la queue brûle comme une bougie
ajouter("RatDesCendres", 2, "Commun", function(an)
	an.e = 0.1
	local gris, clair, rose = c("#857884"), c("#D8CCD0"), c("#F29A92")
	bloc(an, "Corps", v(0, 2.9, -0.5), 3.8, 4.5, 3.6, gris, { rot = rot(-6) })
	bloc(an, "Epaules", v(0, 4.9, 0.1), 3.0, 2.5, 2.7, gris)
	bloc(an, "Ventre", v(0, 3.0, 1.3), 2.6, 3.6, 0.8, clair)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		bloc(an, ar, v(x * 1.65, 1.5, 0.1), 1.4, 2.7, 2.8, gris)
		bloc(an, ar .. "Pied", v(x * 1.75, 0.3, 1.7), 1.1, 0.6, 2.8, rose)
		A.jambe(an, av, x * 1.6, { { 5.1, 0.4, 1.0, 1.1 }, { 4.0, 1.4, 0.85, 0.85, x = x * 1.95 }, { 4.0, 2.7, x = x * 1.2 } }, gris)
		bloc(an, av .. "Main", v(x * 1.1, 3.95, 2.8), 0.7, 0.8, 0.8, rose)
	end
	bloc(an, "Braise", v(0, 4.0, 2.8), 1.6, 1.4, 1.3, LAVE)
	bloc(an, "BraiseLueur", v(0, 4.1, 3.4), 0.9, 0.7, 0.3, JAUNE, CUBE)
	chaine(an, "Queue", { v(0, 0.9, -2.0), v(0, 0.6, -4.2), v(0, 2.0, -5.9), v(0, 4.4, -5.8) }, { 0.95, 0.85, 0.75, 0.65 }, { 0.95, 0.85, 0.75, 0.65 }, rose)
	A.langue(an, "QueueFlamme", v(0, 4.0, -5.8), v(0, 1, 0), v(0, 0.2, -0.9), 4.0, 1.9, 1.7, FEU)
	local T = A.repere(v(0, 7.1, 0.8), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.2, 2.7, 3.0, gris)
	chaine(an, "Museau", { p(T, 0, -0.4, 1.1), p(T, 0, -0.55, 2.4), p(T, 0, -0.6, 3.2) }, { 2.0, 1.4, 0.9 }, { 1.7, 1.2, 0.85 }, clair)
	dans(an, "Nez", T, 0, -0.45, 3.3, 0.7, 0.55, 0.4, rose, CUBE)
	dans(an, "Dent", T, 0, -1.25, 2.5, 0.6, 0.6, 0.3, A.BLANC, CUBE)
	A.yeux(an, T, 1.45, 0.35, 1.35, 0.95)
	for _, s in COTES do
		-- grandes oreilles rondes
		dans(an, "Oreille" .. s[1], T, s[2] * 1.65, 1.7, -0.5, 2.1, 2.0, 0.6, gris)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.65, 1.7, -0.16, 1.3, 1.2, 0.2, rose, CUBE)
	end
end)

-- 3. Iguane d'obsidienne (Peu commun) : grande crête d'éclats aux pointes de braise, fanon de lave
ajouter("IguaneDObsidienne", 3, "PeuCommun", function(an)
	local peau = c("#6A5580")
	A.tronc(an, "Corps", 3.3, -0.8, 4.2, 3.1, 5.6, peau)
	A.tronc(an, "Epaules", 3.7, 2.0, 3.9, 3.3, 3.0, peau, 14)
	A.tronc(an, "Croupe", 3.1, -3.6, 3.8, 2.8, 2.6, peau, 8)
	bloc(an, "Ventre", v(0, 1.9, -0.8), 3.2, 0.8, 6.0, BRAISE)
	chaine(an, "Queue", { v(0, 3.0, -4.4), v(0, 2.2, -6.8), v(0.8, 1.3, -9.0), v(2.4, 0.9, -10.8), v(4.3, 0.8, -11.4) }, { 2.4, 1.9, 1.4, 1.0, 0.6 }, { 2.4, 1.9, 1.4, 1.0, 0.6 }, peau, { cote = Z })
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, 0, { { 3.2, 2.2, 1.5, 1.6, x = x * 1.6 }, { 2.9, 2.6, 1.25, 1.3, x = x * 3.4 }, { 0.5, 3.4, x = x * 3.7 } }, peau)
		A.jambe(an, ar, 0, { { 3.0, -3.4, 1.7, 1.9, x = x * 1.6 }, { 2.9, -2.6, 1.35, 1.4, x = x * 3.6 }, { 0.5, -3.2, x = x * 3.8 } }, peau)
		bloc(an, av .. "Pied", v(x * 3.75, 0.32, 4.0), 1.7, 0.64, 2.1, OBS)
		bloc(an, ar .. "Pied", v(x * 3.85, 0.32, -2.5), 1.7, 0.64, 2.2, OBS)
	end
	A.os(an, "Cou", v(0, 4.2, 2.8), v(0, 6.4, 4.8), 2.8, 3.0, peau)
	local T = A.repere(v(0, 7.1, 5.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 2.8, 3.4, peau)
	dans(an, "Museau", T, 0, -0.45, 2.3, 2.8, 1.8, 1.8, peau)
	dans(an, "Bouche", T, 0, -0.75, 3.18, 2.3, 0.2, 0.2, OBS, CUBE)
	dans(an, "Fanon", T, 0, -2.0, 0.7, 0.8, 2.2, 3.0, LAVE)
	dans(an, "FanonBas", T, 0, -3.1, 0.2, 0.7, 1.4, 1.9, BRAISE)
	A.regard(an, T, 1.55, 0.4, 1.35, 1.15, JAUNE, true)
	-- crête : de grands éclats noirs, hauts sur la nuque, dont seule la pointe brûle
	for i, t in { { 8.2, 5.2, 1.5 }, { 7.0, 3.6, 2.3 }, { 5.6, 2.0, 2.9 }, { 4.9, 0.3, 3.0 }, { 4.6, -1.5, 2.6 }, { 4.2, -3.2, 2.0 }, { 3.4, -5.0, 1.5 } } do
		local a, u = v(0, t[1] - 0.3, t[2]), v(0, 1, -0.45).Unit * t[3]
		A.segment(an, "Crete" .. i .. "a", a, a + u * 0.6, 0.7, 1.75, OBS, CUBE)
		A.segment(an, "Crete" .. i .. "b", a + u * 0.45, a + u * 0.9, 0.6, 1.25, LAVE, CUBE)
		A.segment(an, "Crete" .. i .. "c", a + u * 0.8, a + u * 1.2, 0.5, 0.7, BRAISE, CUBE)
	end
end)

-- 4. Vipère de magma (Peu commun) : lovée sur deux tours, la tête dressée, deux cornes et des anneaux de lave
ajouter("VipereDeMagma", 4, "PeuCommun", function(an)
	local brun = c("#4A3550")
	bloc(an, "Corps", v(0, 1.6, -0.4), 3.4, 2.6, 3.4, brun)
	-- spirale de la queue (dehors, au sol) vers le cou (dedans, plus haut)
	local pts = {}
	for i = 0, 15 do
		local t = i / 15
		local a = math.rad(-150 + 600 * t)
		local r = 4.3 - 2.1 * t
		table.insert(pts, v(math.sin(a) * r, 0.95 + 2.3 * math.max(0, t - 0.35) / 0.65, -0.4 + math.cos(a) * r))
	end
	for i = 1, 15 do
		local u = (pts[i + 1] - pts[i]).Unit
		local l = i == 1 and 0.9 or i == 2 and 1.4 or 1.95
		A.os(an, "Anneau" .. i, pts[i] - u * 0.4, pts[i + 1] + u * 0.25, l, l, i % 3 == 0 and LAVE or brun)
	end
	-- cou en S
	local q = A.courbe(pts[16], v(-1.6, 5.0, -2.8), v(0, 5.4, -1.8), v(0, 8.8, 1.2), 4)
	for i = 1, 4 do
		local u = (q[i + 1] - q[i]).Unit
		local S = A.os(an, "Cou" .. i, q[i] - u * 0.4, q[i + 1] + u * 0.25, 2.0, 2.0, i == 2 and LAVE or brun)
		if i > 2 then
			dans(an, "CouVentre" .. i, S.R, 0, -0.85, 0, 1.4, 0.6, 1.8, BRAISE)
		end
	end
	local T = A.repere(v(0, 9.5, 2.2), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.7, 2.3, 3.4, brun)
	dans(an, "Museau", T, 0, -0.1, 2.3, 2.6, 1.6, 2.0, brun)
	dans(an, "Machoire", T, 0, -1.15, 1.4, 2.5, 0.6, 3.4, BRAISE)
	A.regard(an, T, 1.6, 0.35, 1.4, 1.1, JAUNE, true)
	for _, s in COTES do
		local x = s[2]
		dans(an, "Sourcil" .. s[1], T, x * 1.5, 1.15, 0.9, 0.9, 0.5, 1.9, OBS, { cube = true, rot = rot(-10) })
		chaine(an, "Corne" .. s[1], { p(T, x * 1.2, 1.0, 0.2), p(T, x * 1.5, 2.3, -0.4), p(T, x * 1.5, 3.3, -1.3) }, { 0.95, 0.75, 0.4 }, { 0.95, 0.75, 0.4 }, LAVE)
		dans(an, "Croc" .. s[1], T, x * 0.8, -1.35, 3.0, 0.36, 1.1, 0.36, A.BLANC, CUBE)
	end
	A.segment(an, "Langue", p(T, 0, -0.75, 2.8), p(T, 0, -0.95, 4.8), 0.5, 0.2, LAVE, CUBE)
	for _, s in COTES do
		A.segment(an, "LangueBout" .. s[1], p(T, 0, -0.93, 4.6), p(T, s[2] * 0.6, -0.75, 5.6), 0.34, 0.22, LAVE, CUBE)
	end
end)

-- 5. Loup des enfers (Rare) : crinière de flammes du front au garrot, la queue est un brasier
ajouter("LoupDesEnfers", 5, "Rare", function(an)
	local robe, clair, sombre = c("#5E2A30"), c("#A8584A"), c("#2E171E")
	A.tronc(an, "Corps", 7.7, -0.5, 4.2, 4.1, 7.2, robe)
	A.tronc(an, "Epaules", 8.0, 2.9, 4.9, 5.2, 3.8, robe)
	A.tronc(an, "Croupe", 7.6, -3.7, 4.2, 4.2, 3.2, robe)
	bloc(an, "Poitrail", v(0, 7.7, 4.8), 3.0, 3.9, 1.1, clair, { rot = rot(-10) })
	for _, s in COTES do
		local x, av, ar = s[2] * 1.5, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 7.4, 3.2, 1.9, 2.3 }, { 4.2, 3.0, 1.5, 1.6 }, { 0.7, 3.3 } }, robe)
		A.jambe(an, ar, x, { { 7.6, -3.9, 2.0, 3.0 }, { 4.4, -2.9, 1.5, 1.7 }, { 2.6, -4.6, 1.3, 1.4 }, { 0.7, -4.2 } }, robe)
		bloc(an, av .. "Pied", v(x, 0.55, 3.7), 1.8, 1.1, 2.2, sombre)
		bloc(an, ar .. "Pied", v(x, 0.55, -3.8), 1.8, 1.1, 2.2, sombre)
	end
	A.segment(an, "Queue", v(0, 8.6, -4.8), v(0, 8.4, -6.6), 1.4, 1.4, robe)
	A.langue(an, "QueueFlamme1x", v(0, 8.0, -6.0), v(0, 0.35, -1), v(0, 3.4, -0.4), 6.4, 3.2, 2.6, FEU)
	A.langue(an, "QueueFlamme2x", v(0, 7.4, -6.2), v(0, -0.15, -1), v(0, 1.6, -0.4), 4.2, 2.0, 1.8, FEU)
	A.os(an, "Cou", v(0, 8.8, 3.6), v(0, 11.0, 5.6), 3.6, 3.9, robe)
	local T = A.repere(v(0, 11.7, 6.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 3.7, 3.6, robe)
	dans(an, "Museau", T, 0, -0.7, 2.6, 2.4, 1.7, 2.6, clair)
	dans(an, "MuseauPont", T, 0, 0.1, 2.3, 1.5, 0.9, 2.2, robe, { rot = rot(-8) })
	dans(an, "Nez", T, 0, -0.2, 3.9, 1.0, 0.7, 0.5, NOIR, CUBE)
	A.oeil(an, T, 1.2, 0.4, 1.76, 1.0, JAUNE, sombre)
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 2.1, -0.8, 0.2, 1.1, 1.7, 2.0, clair, { cube = true, rot = rot(0, 0, s[2] * 14) })
		dans(an, "Croc" .. s[1], T, s[2] * 0.85, -1.7, 3.3, 0.44, 0.9, 0.44, A.BLANC, CUBE)
		A.oreille(an, s, T, 1.45, 1.5, -0.3, 2.6, 1.8, robe, LAVE)
	end
	-- quatre grandes flammes couchées vers l'arrière
	for i, t in { { 13.2, 6.2, 3.6, 1.9 }, { 12.6, 4.6, 4.6, 2.5 }, { 11.2, 3.2, 4.4, 2.6 }, { 10.0, 1.2, 3.2, 2.1 } } do
		A.langue(an, "Flamme" .. i .. "x", v(0, t[1] - 0.4, t[2]), v(0, 0.75, -1), v(0, 1.3, 0), t[3], t[4], 1.9 - 0.14 * i, FEU)
	end
end)

-- 6. Taureau de lave (Rare) : garrot énorme, la lave lui coule du dos, anneau d'or au mufle
ajouter("TaureauDeLave", 6, "Rare", function(an)
	local robe, mufle = c("#63302C"), c("#A66A58")
	local CORPS = A.tronc(an, "Corps", 8.6, -1.0, 6.0, 6.0, 7.4, robe)
	local EPAULES = A.tronc(an, "Epaules", 9.5, 3.4, 7.2, 8.0, 5.4, robe)
	A.tronc(an, "Croupe", 8.2, -4.9, 6.1, 5.6, 3.8, robe)
	coulee(an, "EpaulesCoulee", EPAULES, { { 1.5, 1.2, 1.6 }, { 0.5, 1.1, -1.4 }, { -0.5, 1.1, 0.6 }, { -1.5, 1.1, -0.5 } }, LAVE)
	coulee(an, "EpaulesCouleeVive", EPAULES, { { 1.1, 1.5, 2.9 }, { 0.2, 0.9, 1.0 }, { -1.0, 1.4, 2.5 } }, BRAISE, 2.6)
	coulee(an, "CorpsCoulee", CORPS, { { 1.2, 1.2, 1.4 }, { 0.2, 1.1, -0.9 }, { -0.8, 1.1, 1.2 }, { -1.8, 1.1, 0.0 }, { -2.8, 1.1, 1.5 } }, LAVE)
	for _, s in COTES do
		local x, av, ar = s[2] * 2.0, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 7.6, 3.6, 2.5, 3.0 }, { 4.2, 3.4, 1.8, 2.0 }, { 1.0, 3.6 } }, robe)
		A.jambe(an, ar, x, { { 8.0, -5.0, 2.5, 3.8 }, { 4.8, -4.0, 1.8, 2.2 }, { 3.0, -5.7, 1.6, 1.8 }, { 1.0, -5.3 } }, robe)
		bloc(an, av .. "Pied", v(x, 0.75, 3.8), 2.1, 1.5, 2.4, OBS)
		bloc(an, ar .. "Pied", v(x, 0.75, -5.1), 2.1, 1.5, 2.4, OBS)
	end
	chaine(an, "Queue", { v(0, 10.4, -6.4), v(0, 8.0, -8.0), v(0, 6.4, -8.4) }, { 0.95, 0.8, 0.7 }, { 0.95, 0.8, 0.7 }, robe)
	A.langue(an, "QueueFlamme", v(0, 6.8, -8.2), v(0, -0.6, -1), v(0, 2.2, -0.6), 3.4, 1.9, 1.7, FEU)
	A.os(an, "Cou", v(0, 9.6, 4.8), v(0, 9.2, 8.0), 5.0, 5.6, robe)
	local T = A.repere(v(0, 9.0, 9.0), -16)
	dans(an, "Tete", T, 0, 0, 0, 4.5, 4.4, 4.2, robe)
	dans(an, "Museau", T, 0, -0.8, 3.0, 3.4, 2.7, 2.6, mufle)
	dans(an, "Toupet", T, 0, 2.2, 0.9, 2.6, 0.9, 2.2, OBS)
	A.regard(an, T, 2.1, 0.6, 1.8, 1.15, JAUNE)
	local or_ = c("#FFCB3A")
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Narine" .. n, T, x * 0.95, -0.4, 4.32, 0.7, 0.6, 0.2, OBS, CUBE)
		dans(an, "MuseauAnneau" .. n, T, x * 0.75, -1.7, 4.45, 0.36, 1.2, 0.4, or_, CUBE)
		chaine(an, "Oreille" .. n, { p(T, x * 2.0, 1.0, -0.9), p(T, x * 3.2, 0.7, -1.5), p(T, x * 4.1, 0.2, -1.7) }, { 1.2, 1.3, 0.7 }, { 0.6, 0.6, 0.5 }, robe, { cote = Vector3.yAxis })
		-- cornes larges qui pointent vers l'avant
		chaine(an, "Corne" .. n, { p(T, x * 1.7, 1.9, -0.2), p(T, x * 4.2, 2.3, 0.0), p(T, x * 5.6, 3.5, 1.4) }, { 1.8, 1.5, 1.2 }, { 1.8, 1.5, 1.2 }, OS, { cote = Z })
		chaine(an, "CorneBout" .. n, { p(T, x * 5.5, 3.3, 1.2), p(T, x * 5.7, 4.6, 2.6), p(T, x * 5.4, 5.6, 3.3) }, { 1.2, 0.9, 0.45 }, { 1.2, 0.9, 0.45 }, LAVE)
	end
	dans(an, "MuseauAnneauBas", T, 0, -2.3, 4.45, 1.8, 0.4, 0.46, or_, CUBE)
end)

-- 7. Rhinocéros d'obsidienne (Épique) : trois plaques noires sur un corps de lave, corne de feu
ajouter("RhinocerosDObsidienne", 7, "Epique", function(an)
	-- le corps de lave ne se voit qu'entre les plaques
	A.tronc(an, "Corps", 8.4, -0.8, 7.4, 6.8, 12.6, LAVE)
	A.tronc(an, "PlaqueEpaules", 9.0, 3.9, 8.6, 8.2, 4.6, OBS)
	A.tronc(an, "PlaqueDos", 8.9, -0.9, 8.3, 7.6, 4.0, OBS)
	A.tronc(an, "PlaqueCroupe", 8.6, -5.6, 8.4, 7.7, 4.4, OBS)
	bloc(an, "Ventre", v(0, 4.9, -0.9), 6.0, 1.2, 10.0, OBS2)
	for _, s in COTES do
		local x, av, ar = s[2] * 2.6, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 6.9, 3.9, 2.9, 3.2 }, { 1.1, 3.7 } }, OBS2)
		A.jambe(an, ar, x, { { 7.2, -5.5, 3.1, 4.0 }, { 3.6, -5.1, 2.6, 2.8 }, { 1.1, -5.5 } }, OBS2)
		for _, l in { { av, 3.8 }, { ar, -5.3 } } do
			bloc(an, l[1] .. "Pied", v(x, 0.7, l[2]), 3.4, 1.4, 3.6, OBS)
			for i = -1, 1 do
				bloc(an, l[1] .. "Ongle" .. (i + 2), v(x + i * 1.05, 0.48, l[2] + 1.8), 0.8, 0.76, 0.34, BRAISE, CUBE)
			end
		end
	end
	A.segment(an, "Queue", v(0, 10.6, -7.4), v(0, 7.4, -8.6), 0.9, 0.9, OBS2)
	A.langue(an, "QueueFlamme", v(0, 7.6, -8.4), v(0, -0.8, -1), v(0, 1.4, -0.4), 2.6, 1.5, 1.4, FEU)
	-- trois éclats de lave sur l'échine
	for i, t in { { 12.8, 4.2, 2.6, 1.7 }, { 12.5, -0.8, 2.2, 1.5 }, { 12.2, -5.4, 1.8, 1.3 } } do
		A.cristal(an, "Cristal" .. i, v(0, t[1] - 0.3, t[2]), v(0, 1, -0.35), t[3], t[4], LAVE, BRAISE)
	end
	A.os(an, "Cou", v(0, 9.6, 5.2), v(0, 8.6, 9.0), 5.6, 6.0, OBS2)
	local T = A.repere(v(0, 8.0, 9.8), -18)
	dans(an, "Tete", T, 0, 0, 0, 4.9, 4.6, 4.6, OBS2)
	dans(an, "Front", T, 0, 2.0, 0.2, 3.9, 1.1, 3.8, OBS)
	dans(an, "Museau", T, 0, -0.5, 3.3, 4.0, 3.4, 3.2, OBS2)
	dans(an, "Levre", T, 0, -1.8, 4.1, 3.5, 1.1, 2.0, OBS)
	chaine(an, "Corne", { p(T, 0, 0.7, 4.0), p(T, 0, 3.0, 5.0) }, { 2.5, 2.0 }, { 2.5, 2.0 }, OBS)
	chaine(an, "CorneFeu", { p(T, 0, 2.6, 4.8), p(T, 0, 5.2, 5.3), p(T, 0, 7.4, 4.8) }, { 2.0, 1.5, 0.7 }, { 2.0, 1.5, 0.7 }, LAVE, CUBE)
	A.segment(an, "CornePointe", p(T, 0, 7.0, 4.9), p(T, 0, 8.3, 4.4), 0.7, 0.7, JAUNE, CUBE)
	chaine(an, "CorneArriere", { p(T, 0, 2.0, 1.8), p(T, 0, 3.8, 2.1), p(T, 0, 5.0, 1.9) }, { 1.7, 1.3, 0.6 }, { 1.7, 1.3, 0.6 }, LAVE, CUBE)
	A.regard(an, T, 2.3, 0.7, 2.0, 1.15, JAUNE)
	for _, s in COTES do
		chaine(an, "Oreille" .. s[1], { p(T, s[2] * 1.7, 1.8, -1.6), p(T, s[2] * 2.3, 3.5, -1.6), p(T, s[2] * 2.5, 4.6, -1.5) }, { 1.5, 1.4, 0.8 }, { 0.8, 0.7, 0.6 }, OBS2)
		dans(an, "Narine" .. s[1], T, s[2] * 1.2, -0.3, 4.92, 0.7, 0.5, 0.2, LAVE, CUBE)
	end
end)

-- 8. Cerbère (Mythique) : trois têtes, trois colliers de fer rouge, un serpent pour queue
ajouter("Cerbere", 8, "Mythique", function(an)
	local robe, clair, sombre, rouge, or_ = c("#4C3448"), c("#8A6478"), c("#241A26"), c("#D8322A"), c("#FFCB3A")
	A.tronc(an, "Corps", 9.8, -1.4, 6.0, 5.8, 8.8, robe)
	A.tronc(an, "Epaules", 10.6, 3.2, 8.4, 7.4, 5.2, robe)
	A.tronc(an, "Croupe", 9.6, -5.8, 6.2, 5.9, 4.4, robe)
	bloc(an, "Poitrail", v(0, 9.6, 5.8), 5.0, 5.0, 1.0, clair)
	for _, s in COTES do
		local x, av, ar = s[2] * 2.7, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 9.6, 3.6, 2.9, 3.4 }, { 5.2, 3.2, 2.3, 2.5 }, { 1.0, 3.8 } }, robe)
		A.jambe(an, ar, s[2] * 2.2, { { 9.6, -6.0, 2.8, 4.2 }, { 5.4, -4.6, 2.1, 2.4 }, { 3.1, -7.0, 1.8, 1.9 }, { 0.9, -6.4 } }, robe)
		for _, l in { { av, x, 4.4 }, { ar, s[2] * 2.2, -5.9 } } do
			bloc(an, l[1] .. "Pied", v(l[2], 0.8, l[3]), 2.8, 1.6, 3.2, sombre)
			for i = -1, 1 do
				bloc(an, l[1] .. "Griffe" .. (i + 2), v(l[2] + i * 0.9, 0.45, l[3] + 1.7), 0.5, 0.7, 0.6, OS, CUBE)
			end
		end
	end
	-- les trois cous en éventail, les têtes de côté un peu plus basses
	for _, t in { { "C", 0, 12.6, 4.2, 16.6, 8.0, 0 }, { "G", -1, 11.6, 4.0, 14.0, 7.6, 30 }, { "D", 1, 11.6, 4.0, 14.0, 7.6, -30 } } do
		local n, x = t[1], t[2]
		local S = A.os(an, "Cou" .. n, v(x * 2.4, t[3], t[4]), v(x * 5.4, t[5], t[6]), 3.5, 3.7, robe)
		A.bague(an, "Collier" .. n, S, 0.2, 1.2, rouge, nil, 0, 3)
		for i = -1, 1 do
			dans(an, "Collier" .. n .. "Pointe" .. (i + 2), S.R, i * 1.2, i == 0 and -2.3 or -2.2, 0.2, 0.6, 0.9, 0.6, or_, CUBE)
		end
		local T = A.repere(v(x * 6.0, t[5] + 0.7, t[6] + 0.9), -4, t[7])
		dans(an, "Tete" .. n, T, 0, 0, 0, 4.3, 3.8, 3.8, robe)
		dans(an, "Museau" .. n, T, 0, -0.75, 2.8, 2.7, 1.9, 2.7, clair)
		dans(an, "MuseauPont" .. n, T, 0, 0.15, 2.5, 1.6, 0.9, 2.2, robe, { rot = rot(-8) })
		dans(an, "Nez" .. n, T, 0, -0.2, 4.15, 1.2, 0.8, 0.5, NOIR, CUBE)
		dans(an, "Machoire" .. n, T, 0, -1.9, 2.3, 2.1, 0.6, 2.4, sombre)
		-- yeux, crocs et oreilles : mêmes noms que sur les autres animaux, suivis de la tête
		for _, s in COTES do
			local g, m = s[2], s[1] .. n
			dans(an, "OeilContour" .. m, T, g * 1.15, 0.5, 1.85, 1.2, 1.0, 0.25, sombre, CUBE)
			dans(an, "Oeil" .. m, T, g * 1.15, 0.5, 1.96, 0.9, 0.68, 0.22, JAUNE, CUBE)
			dans(an, "Pupille" .. m, T, g * 1.05, 0.5, 2.06, 0.36, 0.66, 0.2, NOIR, CUBE)
			dans(an, "Croc" .. m, T, g * 0.95, -1.85, 3.75, 0.5, 1.0, 0.5, A.BLANC, CUBE)
			local a, b = p(T, g * 1.4, 1.5, -0.5), p(T, g * 1.9, 4.2, -0.9)
			chaine(an, "Oreille" .. m, { a, a:Lerp(b, 0.5), b }, { 1.7, 1.2, 0.5 }, { 0.7, 0.6, 0.5 }, robe)
			A.segment(an, "OreilleInt" .. m, p(T, g * 1.42, 1.7, -0.12), p(T, g * 1.68, 3.2, -0.36), 0.8, 0.3, rouge, CUBE)
		end
	end
	-- flammes le long de l'échine
	for i, t in { { 13.4, 1.8, 4.4, 2.6 }, { 12.6, -0.8, 3.8, 2.4 }, { 12.2, -3.4, 3.0, 2.0 } } do
		A.langue(an, "Flamme" .. i .. "x", v(0, t[1] - 0.5, t[2]), v(0, 0.9, -1), v(0, 1.2, 0), t[3], t[4], 2.2 - 0.2 * i, FEU)
	end
	-- queue-serpent
	local q = A.courbe(v(0, 11.0, -7.6), v(0, 10.6, -12.0), v(0, 17.4, -13.4), v(0, 17.6, -9.4), 6)
	for i = 1, 6 do
		local u = (q[i + 1] - q[i]).Unit
		A.os(an, "Queue" .. i, q[i] - u * 0.3, q[i + 1] + u * 0.2, 1.6 - 0.05 * i, 1.6 - 0.05 * i, i % 2 == 0 and OBS or rouge)
	end
	local S = A.repere(q[7] + v(0, 0.3, 0.8), -6)
	dans(an, "QueueTete", S, 0, 0, 0, 2.4, 1.7, 2.8, rouge)
	for _, s in COTES do
		dans(an, "QueueOeil" .. s[1], S, s[2] * 1.1, 0.35, 0.5, 0.4, 0.7, 0.7, JAUNE, CUBE)
		dans(an, "QueuePupille" .. s[1], S, s[2] * 1.16, 0.35, 0.6, 0.4, 0.5, 0.3, NOIR, CUBE)
	end
	A.segment(an, "QueueLangue", A.p(S, 0, -0.3, 1.2), A.p(S, 0, -0.5, 2.7), 0.4, 0.2, OBS, CUBE)
end)

-- 9. Béhémoth de lave (Secret) : colosse aux poings de roche, un volcan en éruption sur le dos
ajouter("BehemothDeLave", 0, "Secret", function(an)
	local roche, roche2, sombre = c("#4A3A46"), c("#665260"), c("#2C222C")
	A.tronc(an, "Corps", 11.0, -1.4, 9.8, 8.6, 10.0, roche, 8)
	A.tronc(an, "Epaules", 13.0, 4.0, 12.4, 9.4, 6.4, roche, 6)
	A.tronc(an, "Croupe", 8.8, -6.6, 8.6, 7.6, 5.4, roche)
	-- cœur de lave dans le poitrail
	bloc(an, "PoitrailLave", v(0, 11.6, 7.5), 5.0, 4.4, 0.8, LAVE, CUBE)
	bloc(an, "PoitrailLaveVif", v(0, 11.8, 7.8), 2.8, 2.4, 0.7, JAUNE, CUBE)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, 0, { { 14.0, 4.4, 4.6, 5.2, x = x * 6.2 }, { 7.6, 5.2, 4.3, 4.6, x = x * 7.2 }, { 2.0, 6.2, x = x * 6.8 } }, roche)
		bloc(an, av .. "Main", v(x * 6.8, 1.6, 6.8), 5.0, 3.2, 4.8, sombre)
		for i = -1, 1 do
			bloc(an, av .. "Ongle" .. (i + 2), v(x * 6.8 + i * 1.5, 1.7, 9.2), 1.1, 1.6, 0.5, LAVE, CUBE)
		end
		A.jambe(an, ar, x * 3.6, { { 8.8, -6.6, 4.0, 5.2 }, { 4.6, -5.4, 3.4, 3.8 }, { 1.2, -6.4 } }, roche)
		bloc(an, ar .. "Pied", v(x * 3.6, 0.9, -5.6), 4.0, 1.8, 4.8, sombre)
		for i = -1, 1 do
			bloc(an, ar .. "Ongle" .. (i + 2), v(x * 3.6 + i * 1.2, 0.6, -3.1), 0.9, 0.9, 0.4, LAVE, CUBE)
		end
	end
	chaine(an, "Queue", { v(0, 9.0, -8.6), v(0, 6.4, -11.4), v(0, 5.6, -14.0) }, { 3.0, 2.2, 1.6 }, { 3.0, 2.2, 1.6 }, roche)
	A.langue(an, "QueueFlamme", v(0, 5.6, -13.4), v(0, 0.2, -1), v(0, 2.4, -0.4), 5.0, 2.6, 2.3, FEU)
	-- le volcan : trois marches de roche, le cratère plein de lave, quatre coulées inégales
	local function etage(nom, y, r, h, couleur)
		A.disque(an, nom, CFrame.new(v(0, y, -2.2)), r, h, couleur)
	end
	etage("Volcan1", 16.2, 5.0, 2.6, roche2)
	etage("Volcan2", 18.2, 3.9, 2.4, roche)
	etage("Volcan3", 20.0, 2.9, 2.2, roche2)
	etage("LaveCratere", 21.2, 2.2, 0.7, LAVE)
	etage("LaveCratereVif", 21.5, 1.3, 0.6, JAUNE)
	for i, t in { { 1, 0, 6.0 }, { -1, 0.3, 4.2 }, { 0.2, 1, 5.0 }, { -0.3, -1, 5.6 } } do
		local u = (v(t[1], 0, t[2]) - v(0, 0, 0)).Unit
		local a = v(0, 21.3, -2.2) + u * 1.9
		local b = v(0, 19.2, -2.2) + u * 3.5
		local d = v(0, 21.3 - t[3], -2.2) + u * 5.0
		local cote = u:Cross(Vector3.yAxis)
		A.chaine(an, "Coulee" .. i .. "x", { a, b, d }, { 1.7, 1.5, 1.1 }, { 0.9, 0.9, 0.8 }, i % 2 == 0 and BRAISE or LAVE, { cote = cote, cube = true })
	end
	A.langue(an, "Flamme1x", v(0, 21.2, -2.4), v(0, 1, -0.1), v(0, 0.3, -1.4), 5.4, 2.4, 2.2, FEU)
	A.langue(an, "Flamme2x", v(0.9, 21.2, -1.6), v(0.35, 1, 0.1), v(0.3, 0.2, -0.6), 3.4, 1.4, 1.4, FEU)
	A.os(an, "Cou", v(0, 13.6, 6.0), v(0, 13.2, 9.6), 7.0, 7.4, roche)
	-- tête basse, cornes de taureau géantes, défenses
	local T = A.repere(v(0, 13.0, 11.0), -8)
	dans(an, "Tete", T, 0, 0, 0, 6.8, 5.8, 5.4, roche)
	dans(an, "Arcade", T, 0, 1.6, 2.6, 6.0, 1.3, 1.6, sombre)
	dans(an, "Museau", T, 0, -1.0, 3.4, 4.6, 2.8, 2.8, roche2)
	dans(an, "Machoire", T, 0, -3.0, 2.6, 5.4, 1.8, 4.4, sombre)
	dans(an, "Bouche", T, 0, -2.2, 4.4, 4.2, 0.5, 0.9, LAVE, CUBE)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Oeil" .. n, T, x * 1.7, 0.4, 2.75, 1.7, 1.2, 0.4, JAUNE, CUBE)
		dans(an, "Pupille" .. n, T, x * 1.5, 0.4, 2.92, 0.6, 1.15, 0.3, NOIR, CUBE)
		dans(an, "Narine" .. n, T, x * 1.1, -0.4, 4.82, 0.9, 0.7, 0.24, LAVE, CUBE)
		chaine(an, "Defense" .. n, { p(T, x * 2.3, -2.7, 4.2), p(T, x * 2.9, -1.9, 5.6), p(T, x * 2.9, -0.1, 6.2) }, { 1.3, 1.1, 0.6 }, { 1.3, 1.1, 0.6 }, OS)
		chaine(an, "Corne" .. n, { p(T, x * 2.6, 2.0, -0.6), p(T, x * 5.8, 3.6, -0.6), p(T, x * 8.0, 5.4, 1.2) }, { 2.8, 2.4, 1.9 }, { 2.8, 2.4, 1.9 }, OS, { cote = Z })
		chaine(an, "CorneFeu" .. n, { p(T, x * 7.9, 5.2, 1.0), p(T, x * 8.4, 7.2, 3.0), p(T, x * 7.8, 8.8, 4.2) }, { 1.9, 1.4, 0.6 }, { 1.9, 1.4, 0.6 }, LAVE)
	end
end)

if _G.AnimVers then
	return A.zone(17, ANIMAUX, _G.AnimVers)
end
return A.zone(17, ANIMAUX)
