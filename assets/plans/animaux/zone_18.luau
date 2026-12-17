--!nocheck
-- Animaux de la zone 18 (Lune), anatomie naturelle (T-410). Modèles redessinés un par un le 2026-12-17 : la lune est tenue ou
-- portée (croissant au bec, fromage entre les pattes, auréole d'éclipse), plus aucun autocollant sur les flancs. Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 18 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49). Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local CUBE, NOIR = A.CUBE, A.NOIR
local COTES = { { "G", -1 }, { "D", 1 } }
local X, Z = Vector3.xAxis, Vector3.zAxis
local BLANC, NUIT, ETOILE, OR, ROSE = c("#F6F8FF"), c("#26306A"), c("#FFF09A"), c("#FFC832"), c("#FF9AB8")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- 1. Tardigrade lunaire (Commun) : petit ourson d'eau dodu, quatre bourrelets, huit pattes, trompe ronde
ajouter("TardigradeLunaire", 1, "Commun", function(an)
	an.e = 0.1
	local bleu, clair, sombre = c("#7C8CF0"), c("#A9B6FF"), c("#5663C8")
	-- bourrelets : un large, un creux ; le dos fait des vagues
	bloc(an, "Corps", v(0, 3.1, -1.0), 5.0, 4.3, 2.6, bleu)
	for i, t in { { 2.9, -3.1, 4.3, 3.6, 2.3 }, { 3.1, 1.2, 4.8, 4.2, 2.5 } } do
		bloc(an, "Bourrelet" .. i, v(0, t[1], t[2]), t[3], t[4], t[5], bleu)
	end
	for i, f in { -2.1, 0.1, 2.1 } do
		bloc(an, "Pli" .. i, v(0, 3.0, f), 4.2, 3.6, 0.9, sombre)
	end
	for _, s in COTES do
		local x = s[2]
		for i, f in { 1.9, 0.0, -1.7, -3.3 } do
			local nom = (i == 1 and "PatteAv" or i == 4 and "PatteAr" or "PatteMil" .. i) .. s[1]
			A.segment(an, nom, v(x * 1.7, 1.9, f), v(x * 2.1, 0.5, f + 0.3), 1.35, 1.35, bleu)
			bloc(an, nom .. "Pied", v(x * 2.15, 0.35, f + 0.45), 1.3, 0.7, 1.3, ETOILE)
		end
	end
	-- cratères ronds sur le dos, en creux
	for i, t in { { -0.7, 5.24, -1.2, 1.5 }, { 0.9, 5.2, 1.2, 1.2 } } do
		bloc(an, "Cratere" .. i, v(t[1], t[2], t[3]), t[4], 0.24, t[4], clair, CUBE)
		bloc(an, "CratereInt" .. i, v(t[1], t[2] + 0.1, t[3]), t[4] * 0.55, 0.24, t[4] * 0.55, sombre, CUBE)
	end
	local T = A.repere(v(0, 3.3, 3.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 4.1, 3.6, 2.5, bleu)
	dans(an, "Museau", T, 0, -0.5, 1.6, 2.1, 2.0, 1.5, ROSE)
	dans(an, "Bouche", T, 0, -0.5, 2.36, 1.2, 1.1, 0.2, c("#C23A78"), CUBE)
	A.yeux(an, T, 1.85, 0.65, 1.3, 1.1)
end)

-- 2. Chinchilla des cratères (Commun) : boule de fourrure, oreilles rondes, il grignote un croissant de lune
ajouter("ChinchillaDesCrateres", 2, "Commun", function(an)
	an.e = 0.1
	local gris, clair = c("#8C9CC4"), BLANC
	bloc(an, "Corps", v(0, 2.9, -0.5), 5.0, 5.0, 4.7, gris)
	bloc(an, "Ventre", v(0, 2.5, 1.8), 3.6, 3.8, 0.9, clair)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		bloc(an, ar, v(x * 2.1, 1.5, 0.0), 1.5, 2.6, 3.0, gris)
		bloc(an, ar .. "Pied", v(x * 1.7, 0.35, 1.9), 1.2, 0.7, 2.4, ROSE)
		A.jambe(an, av, x * 2.0, { { 4.2, 1.2, 1.1, 1.2 }, { 3.1, 2.3, 0.95, 0.95, x = x * 2.2 }, { 3.2, 3.2, x = x * 1.4 } }, gris)
	end
	-- queue touffue relevée dans le dos
	chaine(an, "Queue", { v(0, 1.4, -2.6), v(0, 1.8, -4.6), v(0, 4.0, -5.4), v(0, 6.0, -4.9) }, { 1.6, 2.0, 2.3, 1.6 }, { 1.6, 2.0, 2.3, 1.6 }, gris)
	bloc(an, "QueueBout", v(0, 6.3, -4.8), 1.5, 1.5, 1.5, clair)
	local T = A.repere(v(0, 6.2, 0.9), -2)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 3.7, 3.7, gris)
	dans(an, "Museau", T, 0, -0.75, 1.7, 2.6, 1.7, 1.2, clair)
	dans(an, "Nez", T, 0, -0.2, 2.3, 0.75, 0.5, 0.34, ROSE, CUBE)
	A.yeux(an, T, 2.0, 0.35, 1.5, 1.2)
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 1.75, -0.95, 1.3, 1.1, 1.2, 1.1, clair, CUBE)
		-- larges oreilles rondes
		dans(an, "Oreille" .. s[1], T, s[2] * 1.75, 2.8, -0.6, 2.3, 2.9, 0.7, gris, { rot = rot(8, 0, -s[2] * 14) })
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.78, 2.8, -0.2, 1.4, 2.0, 0.2, ROSE, { cube = true, rot = rot(8, 0, -s[2] * 14) })
	end
	A.croissant(an, "LuneCroissant", CFrame.new(v(0, 3.1, 3.5)) * rot(0, 0, 90), 1.75, 0.8, ETOILE)
end)

-- 3. Kangourou lunaire (Peu commun) : dressé sur ses longs pieds, un petit curieux dans la poche
ajouter("KangourouLunaire", 3, "PeuCommun", function(an)
	an.e = 0.09
	local robe, clair, sombre = c("#8C9CE0"), c("#E6EAFF"), c("#5A68B8")
	local CORPS = A.os(an, "Corps", v(0, 7.4, 1.0), v(0, 3.4, -1.6), 3.6, 3.7, robe)
	bloc(an, "Croupe", v(0, 3.3, -1.6), 4.0, 3.6, 3.6, robe)
	dans(an, "Ventre", CORPS.R, 0, -1.65, 0.1, 2.5, 0.8, 4.2, clair)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, ar, x * 1.95, { { 3.9, -1.6, 1.7, 3.2 }, { 2.6, 0.8, 1.3, 1.5 }, { 0.9, -2.0, 1.1, 1.1 }, { 0.6, -1.4 } }, robe)
		bloc(an, ar .. "Pied", v(x * 1.95, 0.4, 0.4), 1.4, 0.8, 4.8, sombre)
		A.jambe(an, av, x * 1.8, { { 7.2, 1.3, 1.1, 1.2 }, { 5.4, 1.5, 0.95, 0.95, x = x * 2.1 }, { 5.0, 3.0, x = x * 1.7 } }, robe)
		bloc(an, av .. "Main", v(x * 1.65, 4.9, 3.3), 0.95, 0.9, 1.0, sombre)
	end
	-- grosse queue posée au sol, troisième appui
	chaine(an, "Queue", { v(0, 3.0, -2.8), v(0, 1.4, -5.0), v(0, 0.75, -7.6), v(0, 0.6, -9.6) }, { 2.2, 1.7, 1.3, 0.9 }, { 2.2, 1.7, 1.3, 0.9 }, robe)
	-- la poche et le petit
	bloc(an, "Poche", v(0, 3.7, 1.0), 2.9, 2.4, 1.8, clair, { rot = rot(-20) })
	bloc(an, "PetitTete", v(0, 5.4, 2.0), 1.7, 1.5, 1.6, robe)
	bloc(an, "PetitMuseau", v(0, 5.1, 2.9), 0.9, 0.7, 0.8, clair, CUBE)
	bloc(an, "PetitNez", v(0, 5.22, 3.32), 0.42, 0.3, 0.2, NOIR, CUBE)
	for _, s in COTES do
		bloc(an, "PetitOeil" .. s[1], v(s[2] * 0.82, 5.65, 2.45), 0.2, 0.45, 0.45, NOIR, CUBE)
		bloc(an, "PetitOreille" .. s[1], v(s[2] * 0.5, 6.5, 1.8), 0.5, 1.1, 0.4, robe, CUBE)
	end
	A.os(an, "Cou", v(0, 7.0, 1.0), v(0, 9.2, 1.8), 2.0, 2.2, robe)
	local T = A.repere(v(0, 9.9, 2.3), -6)
	dans(an, "Tete", T, 0, 0, 0, 2.6, 2.4, 2.7, robe)
	chaine(an, "Museau", { p(T, 0, -0.35, 1.0), p(T, 0, -0.55, 2.8) }, { 1.7, 1.3 }, { 1.5, 1.2 }, clair)
	dans(an, "Nez", T, 0, -0.25, 2.9, 0.9, 0.6, 0.4, NOIR, CUBE)
	A.yeux(an, T, 1.18, 0.35, 1.15, 0.95)
	for _, s in COTES do
		A.oreille(an, s, T, 0.85, 0.9, -0.5, 3.2, 1.4, robe, ROSE)
	end
end)

-- 4. Chien de l'espace (Peu commun) : beagle en combinaison, casque relevé derrière les oreilles, réservoir au dos
ajouter("ChienDeLEspace", 4, "PeuCommun", function(an)
	local combi, orange, gris, bleu = c("#F2F4FA"), c("#FF7A1E"), c("#A8B2CC"), c("#4AA8FF")
	local brun, creme, fonce = c("#C47A34"), c("#FFF4E0"), c("#6A3C1C")
	local CORPS = A.tronc(an, "Corps", 5.8, -0.4, 4.4, 4.2, 6.6, combi)
	A.tronc(an, "Epaules", 6.0, 2.6, 4.6, 4.5, 2.8, combi)
	A.bague(an, "CorpsBande", CORPS, -1.6, 0.8, orange, nil, 0, 1.5)
	for _, s in COTES do
		local x, av, ar = s[2] * 1.45, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 5.4, 2.7, 1.8, 2.0 }, { 0.8, 2.8 } }, combi)
		A.jambe(an, ar, x, { { 5.6, -2.8, 2.0, 2.6 }, { 3.0, -2.2, 1.7, 1.8 }, { 0.8, -2.9 } }, combi)
		bloc(an, av .. "Pied", v(x, 0.65, 3.1), 2.0, 1.3, 2.3, orange)
		bloc(an, ar .. "Pied", v(x, 0.65, -2.6), 2.0, 1.3, 2.3, orange)
	end
	A.segment(an, "Queue", v(0, 7.0, -3.4), v(0, 9.6, -5.2), 1.0, 1.0, brun)
	A.segment(an, "QueueBout", v(0, 9.3, -5.0), v(0, 10.8, -5.6), 0.9, 0.9, creme)
	-- sac à dos : deux bouteilles et une antenne
	bloc(an, "Sac", v(0, 8.4, -0.9), 3.4, 1.6, 3.6, gris)
	for _, s in COTES do
		bloc(an, "Bouteille" .. s[1], v(s[2] * 0.95, 9.4, -0.9), 1.3, 1.3, 4.0, bleu)
	end
	-- collerette du casque, visière dorée relevée sur le crâne
	local T = A.repere(v(0, 10.0, 4.4), 0)
	dans(an, "Collerette", T, 0, -2.4, -0.5, 5.0, 1.1, 4.4, orange)
	dans(an, "Tete", T, 0, 0, 0, 4.8, 4.0, 4.0, brun)
	dans(an, "Casque", T, 0, 1.2, -1.2, 5.6, 3.6, 3.0, combi)
	dans(an, "Visiere", T, 0, 2.7, 0.9, 4.6, 0.9, 2.6, c("#FFC832"), { rot = rot(14) })
	dans(an, "TeteListe", T, 0, 0.3, 1.8, 1.3, 2.8, 0.7, creme, CUBE)
	dans(an, "Museau", T, 0, -0.9, 2.6, 2.5, 1.8, 2.0, creme)
	dans(an, "Nez", T, 0, -0.35, 3.65, 1.1, 0.75, 0.5, NOIR, CUBE)
	dans(an, "Langue", T, 0, -2.0, 3.0, 0.8, 0.9, 0.34, ROSE, CUBE)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Oeil" .. n, T, x * 1.35, 0.35, 2.02, 0.95, 1.1, 0.3, NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 1.35 + 0.16, 0.65, 2.13, 0.36, 0.36, 0.22, A.BLANC, CUBE)
		-- longues oreilles tombantes
		chaine(an, "Oreille" .. n, { p(T, x * 2.4, 0.7, 0.3), p(T, x * 3.1, -0.9, 0.4), p(T, x * 3.0, -2.7, 0.6) }, { 0.8, 0.8, 0.7 }, { 1.8, 2.1, 1.7 }, fonce)
	end
	A.segment(an, "Antenne", p(T, 1.8, 2.6, -1.4), p(T, 2.0, 4.8, -1.8), 0.36, 0.36, gris, CUBE)
	dans(an, "AntenneBout", T, 2.0, 5.0, -1.8, 1.0, 1.0, 1.0, c("#E8352E"), CUBE)
end)

-- 5. Grue lunaire (Rare) : grue à couronne rouge, cou noir en S, la lune suspendue au bec
ajouter("GrueLunaire", 5, "Rare", function(an)
	local blanc, nuit, patte, rouge = BLANC, c("#232A50"), c("#5A6488"), c("#E8352E")
	local CORPS = A.os(an, "Corps", v(0, 9.6, 1.8), v(0, 8.4, -2.8), 3.5, 3.4, blanc)
	bloc(an, "Poitrine", v(0, 9.4, 1.7), 3.1, 3.2, 2.2, blanc)
	for _, s in COTES do
		local n, x = s[1], s[2]
		dans(an, "Aile" .. n, CORPS.R, x * 1.85, 0.2, -0.2, 0.8, 2.6, 4.4, blanc)
		-- plumes noires de l'arrière, qui retombent comme une traîne
		for i = 1, 3 do
			local a = p(CORPS.R, x * (1.9 - 0.25 * i), 1.0 - 0.5 * i, 1.6)
			chaine(an, "Plume" .. n .. i .. "x", { a, a + v(0, -0.3, -2.6), a + v(0, -2.6 + 0.2 * i, -4.0 + 0.3 * i) }, { 0.5, 0.5, 0.4 }, { 1.2, 1.1, 0.6 }, nuit, CUBE)
		end
		local px = x * 0.95
		A.jambe(an, "PatteAr" .. n, px, { { 8.2, -0.6, 1.1, 1.4, blanc }, { 6.2, -0.1, 0.6, 0.6 }, { 3.4, -0.6, 0.55, 0.55 }, { 0.3, 0.0 } }, patte)
		bloc(an, "PatteAr" .. n .. "Pied", v(px, 0.24, 0.8), 1.4, 0.48, 2.4, patte, CUBE)
	end
	local q = { v(0, 10.0, 2.2), v(0, 11.6, 4.0), v(0, 13.4, 3.9), v(0, 15.4, 3.0), v(0, 17.0, 3.5) }
	for i = 1, 4 do
		local u = (q[i + 1] - q[i]).Unit
		A.os(an, "Cou" .. i, q[i] - u * 0.4, q[i + 1] + u * 0.2, 1.7 - 0.12 * i, 1.8 - 0.14 * i, i < 2 and blanc or nuit)
	end
	local T = A.repere(v(0, 17.6, 4.1), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.1, 1.9, 2.4, blanc)
	dans(an, "Couronne", T, 0, 1.05, 0.15, 1.5, 0.76, 1.8, rouge)
	chaine(an, "Bec", { p(T, 0, -0.1, 1.0), p(T, 0, -0.35, 3.0), p(T, 0, -0.8, 4.8) }, { 0.9, 0.7, 0.4 }, { 0.9, 0.7, 0.4 }, c("#E8B03A"))
	A.yeux(an, T, 0.95, 0.15, 0.85, 0.75)
	A.croissant(an, "BecCroissant", CFrame.new(p(T, 0, -2.2, 4.2)) * CFrame.Angles(0, math.rad(-90), 0) * CFrame.Angles(0, 0, math.rad(20)), 1.9, 0.7, ETOILE)
end)

-- 6. Lama des étoiles (Rare) : toison en gros flocons, tapis de nuit à étoile d'or, pompons roses
ajouter("LamaDesEtoiles", 6, "Rare", function(an)
	local laine, peau, rose = c("#F0F2FC"), c("#B8C0E0"), c("#FF5FA2")
	A.tronc(an, "Corps", 8.2, -0.6, 5.0, 4.6, 7.0, laine)
	A.tronc(an, "Epaules", 8.4, 2.8, 5.2, 5.2, 3.0, laine)
	A.tronc(an, "Croupe", 8.3, -3.9, 5.2, 5.0, 3.0, laine)
	for _, s in COTES do
		local x, av, ar = s[2] * 1.6, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 7.4, 2.9, 2.2, 2.4, laine }, { 4.2, 2.8, 1.3, 1.4 }, { 0.8, 2.9 } }, peau)
		A.jambe(an, ar, x, { { 7.6, -4.0, 2.3, 3.0, laine }, { 4.4, -3.4, 1.4, 1.5 }, { 0.8, -3.9 } }, peau)
		bloc(an, av .. "Pied", v(x, 0.55, 3.1), 1.5, 1.1, 1.8, NUIT)
		bloc(an, ar .. "Pied", v(x, 0.55, -3.7), 1.5, 1.1, 1.8, NUIT)
	end
	bloc(an, "Queue", v(0, 9.8, -5.6), 1.8, 2.2, 1.5, laine)
	-- tapis : bleu nuit bordé d'or, une seule grande étoile de chaque côté
	bloc(an, "Tapis", v(0, 9.4, -0.6), 5.9, 3.8, 3.8, NUIT, CUBE)
	bloc(an, "TapisBord", v(0, 7.5, -0.6), 5.7, 0.7, 3.95, OR, CUBE)
	for _, s in COTES do
		A.astre(an, "TapisEtoile" .. s[1], CFrame.new(v(s[2] * 2.98, 9.35, -0.6)) * rot(0, -s[2] * 90), 1.35, 0.24, ETOILE)
		for i = -1, 1 do
			bloc(an, "TapisPompon" .. s[1] .. (i + 2), v(s[2] * 2.75, 6.9, -0.6 + i * 1.4), 0.75, 0.85, 0.75, rose, CUBE)
		end
	end
	local COU = A.os(an, "Cou", v(0, 9.4, 2.9), v(0, 15.0, 4.6), 3.2, 3.4, laine)
	A.bague(an, "Collier", COU, -0.6, 0.8, rose, nil, 0, 2)
	dans(an, "CollierCloche", COU.R, 0, -2.2, -0.6, 1.1, 1.0, 1.2, OR)
	local T = A.repere(v(0, 15.8, 5.2), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.2, 2.9, 3.0, laine)
	dans(an, "Houppe", T, 0, 1.6, 0.4, 2.5, 1.5, 2.5, laine)
	dans(an, "Museau", T, 0, -0.45, 2.2, 2.0, 1.7, 2.0, peau)
	dans(an, "Nez", T, 0, -0.1, 3.2, 1.0, 0.5, 0.34, NUIT, CUBE)
	A.yeux(an, T, 1.48, 0.25, 1.35, 1.05)
	for _, s in COTES do
		-- oreilles « banane », un pompon à la base
		chaine(an, "Oreille" .. s[1], { p(T, s[2] * 1.2, 1.3, -0.6), p(T, s[2] * 1.7, 2.9, -0.7), p(T, s[2] * 1.3, 4.2, -0.5) }, { 0.95, 0.9, 0.5 }, { 0.75, 0.7, 0.5 }, peau)
		dans(an, "OreillePompon" .. s[1], T, s[2] * 1.75, 1.1, -0.3, 0.9, 0.9, 0.9, rose, CUBE)
	end
end)

-- 7. Méduse de lune (Épique) : dôme de lune pâle, joues roses, huit bras souples et trois rubans
ajouter("MeduseDeLune", 7, "Epique", function(an)
	local bleu, pale, lilas, rose = c("#7CC4F4"), c("#DDF0FF"), c("#A78BF0"), c("#FF9ACB")
	-- ombrelle : quatre marches qui se resserrent
	an.e = 0.12
	bloc(an, "Corps", v(0, 15.6, 0), 7.0, 6.0, 7.0, bleu)
	for i, t in { { 14.7, 5.6, 2.8, bleu }, { 16.8, 5.2, 1.9, bleu }, { 18.2, 4.4, 1.5, bleu }, { 19.3, 3.3, 1.2, pale }, { 20.1, 1.9, 0.9, pale } } do
		A.disque(an, "Dome" .. i, CFrame.new(v(0, t[1], 0)), t[2], t[3], t[4])
	end
	-- bord octogonal : quatre lames aussi longues que le dôme (une pièce plus petite suivrait les tentacules en promenade)
	for i = 0, 3 do
		bloc(an, "Bord" .. i, v(0, 13.0, 0), 12.6, 1.2 + 0.14 * i, 5.2, lilas, { cube = true, rot = rot(0, 45 * i) })
	end
	-- volants arrondis sous le bord
	for i = 0, 7 do
		local R = CFrame.Angles(0, math.rad(45 * i), 0) * CFrame.new(0, 12.1, -4.9)
		bloc(an, "Volant" .. i, R.Position, 3.0, 1.7 + 0.2 * (i % 2), 2.6, i % 2 == 0 and lilas or pale, { rot = R.Rotation })
	end
	-- bras : chacun ondule à son tour, les plus longs derrière
	for i = 0, 7 do
		local a = math.rad(45 * i + 22)
		local u, w = Vector3.new(math.sin(a), 0, -math.cos(a)), Vector3.new(math.cos(a), 0, math.sin(a))
		local long = 10.6 - (i % 3) * 1.5
		local s = i % 2 == 0 and 1 or -1
		local h = v(0, 12.2, 0) + u * 4.4
		local pts = { h, h + w * s * 0.9 + Vector3.yAxis * -long * 0.36 + u * 0.5, h - w * s * 0.8 - Vector3.yAxis * long * 0.7 + u * 0.3, h + w * s * 0.5 - Vector3.yAxis * long + u * 0.9 }
		chaine(an, "Bras" .. i .. "x", pts, { 1.1, 0.95, 0.8, 0.5 }, { 1.1, 0.95, 0.8, 0.5 }, i % 2 == 0 and lilas or bleu)
	end
	for i = 0, 2 do
		local a = math.rad(120 * i + 10)
		local u = Vector3.new(math.sin(a), 0, -math.cos(a))
		local h = v(0, 12.6, 0) + u * 1.5
		chaine(an, "Ruban" .. i .. "x", { h, h + u * 1.1 + v(0, -3.0, 0), h + u * 0.1 + v(0, -5.8, 0), h + u * 1.0 + v(0, -8.4 + i, 0) }, { 2.2, 2.1, 1.7, 0.9 }, { 0.8, 0.75, 0.7, 0.6 }, i == 1 and pale or rose, CUBE)
	end
	-- visage sur la grande marche, croissant de lune au front
	local T = CFrame.new(v(0, 14.9, 5.6))
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Oeil" .. n, T, x * 1.75, 0.1, 0.08, 1.4, 1.9, 0.5, NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 1.75 + 0.28, 0.6, 0.3, 0.6, 0.6, 0.34, A.BLANC, CUBE)
		dans(an, "Joue" .. n, T, x * 3.2, -0.85, -0.6, 1.3, 0.7, 0.6, rose, CUBE)
		dans(an, "BoucheCoin" .. n, T, x * 0.6, -0.5, 0.06, 0.34, 0.5, 0.34, NUIT, CUBE)
	end
	dans(an, "Bouche", T, 0, -0.75, 0.06, 1.2, 0.34, 0.34, NUIT, CUBE)
	A.croissant(an, "FrontCroissant", CFrame.new(v(0, 17.6, 5.1)) * rot(0, 0, 90), 1.3, 0.5, ETOILE)
end)

-- 8. Chat de l'éclipse (Mythique) : chat noir assis, l'anneau du soleil éclipsé derrière la tête
ajouter("ChatDeLEclipse", 8, "Mythique", function(an)
	local noir, clair, or2 = c("#3A3260"), c("#5E5290"), c("#FF9A1E")
	-- assis bien droit, silhouette fine de chat d'Égypte
	A.os(an, "Corps", v(0, 11.2, 1.0), v(0, 3.6, -3.4), 4.6, 5.0, noir)
	A.tronc(an, "Epaules", 9.6, 1.6, 4.9, 6.0, 4.0, noir)
	A.tronc(an, "Croupe", 3.4, -3.4, 5.2, 5.2, 4.6, noir)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		bloc(an, ar, v(x * 2.4, 3.1, -2.0), 2.1, 5.2, 5.4, noir)
		bloc(an, ar .. "Pied", v(x * 2.55, 0.6, 0.8), 1.8, 1.2, 3.8, clair)
		A.jambe(an, av, x * 1.35, { { 9.4, 2.5, 2.0, 2.4 }, { 5.0, 2.6, 1.6, 1.7 }, { 0.8, 3.2 } }, noir)
		bloc(an, av .. "Pied", v(x * 1.35, 0.6, 3.7), 2.0, 1.2, 2.5, clair)
	end
	local q = A.courbe(v(0, 1.4, -5.4), v(4.4, 0.6, -7.4), v(5.6, 0.8, -0.6), v(4.4, 0.9, 4.0), 5)
	chaine(an, "Queue", q, A.degrade(1.4, 1.1, 5), A.degrade(1.4, 1.1, 5), noir)
	bloc(an, "QueueBout", q[6] + v(-0.1, 0.1, 0.4), 1.5, 1.5, 1.6, OR)
	local COU = A.os(an, "Cou", v(0, 11.4, 1.4), v(0, 14.4, 2.6), 3.5, 3.6, noir)
	A.bague(an, "Collier", COU, -0.1, 1.0, OR, nil, 0, 3)
	dans(an, "Medaille", COU.R, 0, -2.2, -0.1, 1.5, 0.5, 1.5, c("#FF5A3A"), { cube = true, rot = rot(0, 45) })
	local T = A.repere(v(0, 15.8, 3.3), -4)
	dans(an, "Tete", T, 0, 0, 0, 5.0, 4.2, 4.2, noir)
	dans(an, "Museau", T, 0, -0.95, 2.4, 2.6, 1.5, 1.4, clair)
	dans(an, "Nez", T, 0, -0.35, 3.05, 0.8, 0.5, 0.4, OR, CUBE)
	A.oeil(an, T, 1.25, 0.45, 2.06, 1.35, OR, c("#15111F"))
	for _, s in COTES do
		A.oreille(an, s, T, 1.6, 1.7, -0.2, 3.4, 2.0, noir, OR)
		dans(an, "Joue" .. s[1], T, s[2] * 2.1, -1.0, 0.6, 1.0, 1.4, 2.0, noir, CUBE)
	end
	A.croissant(an, "FrontCroissant", T * CFrame.new(v(0, 1.55, 2.15)) * rot(0, 0, 90), 0.75, 0.4, OR)
	-- l'éclipse : disque sombre, anneau d'or et douze rayons, longs et courts
	local H = CFrame.new(v(0, 16.6, -0.4)) * rot(6)
	local D = H * CFrame.Angles(math.rad(90), 0, 0)
	A.disque(an, "CouronneOr", D, 5.6, 0.7, OR)
	A.disque(an, "CouronneNuit", D * CFrame.new(0, -0.3, 0), 4.6, 0.7, c("#15111F"))
	for i = 0, 11 do
		local F = H * CFrame.Angles(0, 0, math.rad(30 * i))
		local l = i % 2 == 0 and 3.0 or 1.7
		dans(an, "CouronneRayon" .. i .. "a", F, 0, 5.5 + l * 0.3, 0.05, 1.5, l * 0.7, 0.5, i % 2 == 0 and OR or or2, CUBE)
		dans(an, "CouronneRayon" .. i .. "b", F, 0, 5.5 + l * 0.75, 0.05, 0.75, l * 0.6, 0.45, i % 2 == 0 and OR or or2, CUBE)
	end
end)

-- 9. Axolotl cosmique (Secret) : grosse tête souriante, six branchies en panache, longue queue en voile
ajouter("AxolotlCosmique", 0, "Secret", function(an)
	local nuit, violet, rose, cyan, pale = c("#C0A2FF"), c("#8E5CF0"), c("#FF5AB8"), c("#4ADCF0"), c("#FFE2F4")
	A.tronc(an, "Corps", 6.2, -1.8, 6.4, 5.4, 7.0, nuit)
	A.tronc(an, "Epaules", 7.0, 2.0, 6.7, 6.0, 4.6, nuit, 8)
	A.tronc(an, "Croupe", 6.0, -5.8, 5.6, 5.0, 4.0, nuit)
	bloc(an, "Ventre", v(0, 3.6, -1.8), 5.0, 1.2, 9.0, pale)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, 0, { { 6.2, 2.4, 2.8, 3.0, x = x * 3.0 }, { 4.0, 3.6, 2.4, 2.5, x = x * 5.6 }, { 1.0, 4.8, x = x * 6.0 } }, nuit)
		A.jambe(an, ar, 0, { { 5.8, -5.6, 2.8, 3.2, x = x * 2.4 }, { 4.0, -4.4, 2.4, 2.6, x = x * 5.0 }, { 1.0, -5.0, x = x * 5.4 } }, nuit)
		for _, l in { { av, 6.1, 5.6 }, { ar, 5.5, -4.2 } } do
			bloc(an, l[1] .. "Pied", v(x * l[2], 0.7, l[3]), 3.0, 1.4, 2.6, nuit)
			for i = -1, 1 do
				bloc(an, l[1] .. "Ongle" .. (i + 2), v(x * l[2] + i * 1.05, 0.5, l[3] + 1.8), 0.85, 0.95, 1.5, cyan, CUBE)
			end
		end
	end
	-- queue : l'axe, et une voile rose au-dessus et au-dessous
	local q = A.courbe(v(0, 6.2, -7.0), v(0, 5.0, -11.4), v(0, 8.0, -14.6), v(0, 14.6, -14.4), 5)
	chaine(an, "Queue", q, { 4.0, 3.2, 2.5, 1.9, 1.4, 0.8 }, { 4.2, 3.4, 2.6, 2.0, 1.5, 0.9 }, nuit)
	for i = 1, 5 do
		local a, b = q[i], q[i + 1]
		local n = (b - a).Unit:Cross(X)
		local l = ({ 3.4, 5.4, 6.4, 5.8, 3.6 })[i]
		A.segment(an, "QueueVoile" .. i, a - (b - a) * 0.12 - n * 0.2, b + (b - a) * 0.12 - n * 0.2, 0.7 + 0.12 * (i % 2), l, i % 2 == 0 and violet or rose)
	end
	-- crête du dos
	for i, t in { { 10.0, 0.6, 1.7 }, { 9.4, -1.8, 2.0 }, { 8.9, -4.2, 1.7 } } do
		bloc(an, "Crete" .. i, v(0, t[1], t[2]), 0.9, t[3], 2.2, rose, { rot = rot(-16) })
	end
	A.os(an, "Cou", v(0, 7.6, 2.8), v(0, 9.2, 5.4), 6.0, 5.6, nuit)
	-- tête large et plate, sourire d'une joue à l'autre
	local T = A.repere(v(0, 10.8, 7.2), 4)
	dans(an, "Tete", T, 0, 0, 0, 11.0, 5.8, 6.6, nuit)
	dans(an, "TeteHaut", T, 0, 2.9, -0.5, 8.0, 1.4, 5.0, nuit)
	dans(an, "MuseauPlat", T, 0, -0.8, 3.1, 8.8, 3.6, 2.2, nuit)
	dans(an, "Menton", T, 0, -2.8, 1.0, 8.8, 1.3, 5.6, pale)
	dans(an, "Bouche", T, 0, -1.75, 4.24, 5.2, 0.42, 0.4, NUIT, CUBE)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "BoucheCoin" .. n, T, x * 2.8, -1.45, 4.24, 0.46, 1.0, 0.4, NUIT, CUBE)
		dans(an, "Joue" .. n, T, x * 4.5, -0.9, 3.36, 1.5, 0.9, 0.4, rose, CUBE)
		dans(an, "Oeil" .. n, T, x * 3.7, 1.0, 3.3, 1.9, 2.3, 0.8, NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 3.7 + 0.4, 1.5, 3.66, 0.9, 0.9, 0.5, A.BLANC, CUBE)
		-- trois branchies par côté : une tige épaisse, des franges de plus en plus courtes
		for i, t in { { 7.0, 7.6, -3.2 }, { 9.8, 3.2, -3.8 }, { 8.6, -1.8, -3.2 } } do
			local a, b = p(T, x * 4.6, ({ 2.0, 0.6, -1.0 })[i], -1.8), p(T, x * t[1] * 1.12, t[2] * 1.05, t[3])
			chaine(an, "Branchie" .. n .. i .. "x", { a, a:Lerp(b, 0.55), b }, { 1.9, 1.5, 0.8 }, { 1.9, 1.5, 0.8 }, i == 2 and violet or rose)
			local d = (b - a).Unit
			local w = d:Cross(T.LookVector).Unit
			for k, r in { 0.34, 0.6, 0.85 } do
				local o = a:Lerp(b, r)
				local l = 2.6 - 0.55 * k
				A.segment(an, "BranchieFrange" .. n .. i .. k, o - (w - d * 0.3) * l, o, 1.0, 0.8, i == 2 and cyan or pale, CUBE)
				A.segment(an, "BranchieFrangeB" .. n .. i .. k, o + (w + d * 0.3) * l, o, 1.0, 0.74, i == 2 and cyan or pale, CUBE)
			end
		end
	end
	-- une seule grande étoile d'or au front
	A.astre(an, "EtoileFront", T * CFrame.new(v(0, 1.75, 3.3)), 1.35, 0.5, OR)
end)

if _G.AnimVers then
	return A.zone(18, ANIMAUX, _G.AnimVers)
end
return A.zone(18, ANIMAUX)
