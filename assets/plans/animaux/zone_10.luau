--!nocheck
-- Animaux de la zone 10 (Montagne), anatomie naturelle, même style que zone_09.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 10 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51, exceptions dans A.DETAILS_CAS).
-- Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- 1. Marmotte (Commun) : debout, un edelweiss entre les pattes
ajouter("Marmotte", 1, "Commun", function(an)
	local brun, clair, sombre = c("#8A6A4A"), c("#C8A878"), c("#4A3A2A")
	bloc(an, "Corps", v(0, 3.8, 0), 4.4, 5.0, 4.0, brun)
	bloc(an, "Poitrine", v(0, 6.6, 0.2), 3.6, 2.0, 3.4, brun)
	bloc(an, "Ventre", v(0, 3.6, 1.9), 3.0, 3.4, 0.4, clair)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.9, 1.6, 0.2), 1.2, 2.6, 2.8, brun)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.6, 0.3, 1.3), 1.3, 0.6, 2.4, sombre)
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.5, 6.4, 1.4), v(s[2] * 0.7, 5.2, 2.6) }, { 0.9, 0.8 }, { 0.9, 0.8 }, brun, { rab = 0.1 })
	end
	local o = v(0, 5.0, 2.85)
	local blanc = c("#F4F2EA")
	bloc(an, "EdelPetale1", o, 1.6, 0.4, 0.2, blanc, { cube = true })
	bloc(an, "EdelPetale2", o, 0.4, 1.6, 0.2, blanc, { cube = true })
	bloc(an, "EdelPetale3", o, 1.4, 0.35, 0.18, blanc, { cube = true, rot = rot(0, 0, 45) })
	bloc(an, "EdelPetale4", o, 1.4, 0.35, 0.18, blanc, { cube = true, rot = rot(0, 0, -45) })
	bloc(an, "EdelCoeur", o + v(0, 0, 0.05) - v(0, 0, 0), 0.6, 0.6, 0.3, c("#F2D04A"), { cube = true })
	bloc(an, "Queue", v(0, 2.4, -2.3), 1.0, 1.2, 1.0, sombre)
	local T = A.repere(v(0, 8.4, 0.6), 0)
	dans(an, "Tete", T, 0, 0, 0, 3.2, 2.6, 2.8, brun)
	dans(an, "Museau", T, 0, -0.5, 1.5, 2.0, 1.2, 1.0, clair)
	dans(an, "TacheFront", T, 0, 0.75, 1.42, 1.2, 0.5, 0.1, sombre, { cube = true })
	dans(an, "Nez", T, 0, -0.15, 2.05, 0.7, 0.4, 0.2, sombre, { cube = true })
	dans(an, "Dents", T, 0, -1.15, 1.7, 0.6, 0.4, 0.2, c("#FFFFFF"), { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.2, 1.3, -0.5, 0.7, 0.6, 0.5, brun)
	end
	A.yeux(an, T, 1.0, 0.35, 1.5, 0.55)
end)

-- 2. Lagopède (Commun) : plumage d'hiver tout blanc, des myrtilles dans la neige
ajouter("Lagopede", 2, "Commun", function(an)
	local blanc, gris, noir, rouge = c("#F4F4F0"), c("#D0D0CC"), c("#22222A"), c("#E03A2A")
	bloc(an, "Corps", v(0, 3.2, -0.2), 3.6, 3.2, 4.4, blanc)
	bloc(an, "Poitrine", v(0, 3.6, 1.8), 3.0, 2.6, 1.0, blanc)
	chaine(an, "Queue", { v(0, 3.6, -2.2), v(0, 2.6, -3.6) }, { 2.2, 2.0 }, { 0.5, 0.4 }, noir, { cote = Vector3.xAxis })
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 1.85, 3.2, -0.4), 0.4, 2.4, 3.4, blanc)
		bloc(an, "Patte" .. s[1], v(s[2] * 0.8, 1.0, 0.4), 1.0, 1.4, 1.0, blanc)
		bloc(an, "Pied" .. s[1], v(s[2] * 0.8, 0.25, 0.8), 1.2, 0.5, 1.6, gris)
	end
	local T = A.repere(v(0, 5.4, 1.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.2, 2.0, 2.2, blanc)
	dans(an, "Bec", T, 0, -0.2, 1.3, 0.6, 0.5, 0.6, noir)
	for _, s in COTES do
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.05, 0.55, 0.5, 0.3, 0.3, 0.8, rouge, { cube = true })
	end
	A.yeux(an, T, 1.05, 0.1, 0.8, 0.4)
	-- myrtilles sur une feuille, contre la patte gauche
	bloc(an, "MyrtilleFeuille", v(-1.6, 0.1, 1.9), 1.4, 0.2, 1.0, c("#5A8A3A"), { cube = true })
	for i, m in { { -1.8, 1.7, 0.6 }, { -1.3, 2.1, 0.55 }, { -2.0, 2.2, 0.5 } } do
		bloc(an, "Myrtille" .. i, v(m[1], 0.45, m[2]), m[3], m[3], m[3], c("#3A4A9A"), { cube = true })
	end
end)

-- 3. Chamois (Peu commun) : face blanche rayée de noir, un flocon sur la corne
ajouter("Chamois", 3, "PeuCommun", function(an)
	local brun, clair, noir = c("#7A5A3A"), c("#E8DCC4"), c("#222222")
	bloc(an, "Corps", v(0, 6.4, -0.2), 3.4, 3.0, 6.4, brun)
	bloc(an, "Poitrine", v(0, 6.2, 2.8), 3.2, 3.4, 1.8, brun)
	bloc(an, "Ventre", v(0, 4.95, 0), 2.6, 0.3, 5.0, clair)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.1, 5.2, 2.8, brun, { ep = 1.0, sabot = true, couleurPied = noir })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.2, 5.6, -2.8, brun, { ep = 1.1, cuisse = 1.5, sabot = true, couleurPied = noir })
	end
	bloc(an, "Queue", v(0, 7.0, -3.5), 0.6, 0.9, 0.5, noir)
	chaine(an, "Cou", { v(0, 7.0, 2.8), v(0, 8.6, 3.8) }, { 2.2, 1.8 }, { 2.4, 2.0 }, brun)
	local T = A.repere(v(0, 9.4, 4.2), -12)
	dans(an, "Tete", T, 0, 0, 0, 2.0, 2.0, 2.6, clair)
	dans(an, "Museau", T, 0, -0.5, 1.7, 1.4, 1.1, 1.2, clair)
	dans(an, "Nez", T, 0, -0.2, 2.32, 0.5, 0.3, 0.15, noir, { cube = true })
	for _, s in COTES do
		dans(an, "Raie" .. s[1], T, s[2] * 0.95, 0.0, 0.3, 0.2, 0.6, 2.0, noir, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 0.9, 1.1, -0.6, 0.4, 0.9, 0.4, brun)
		chaine(an, "Corne" .. s[1], { p(T, s[2] * 0.45, 0.9, 0.4), p(T, s[2] * 0.5, 2.4, 0.4), p(T, s[2] * 0.5, 3.0, -0.3) }, { 0.4, 0.35, 0.3 }, { 0.4, 0.35, 0.3 }, noir)
	end
	A.yeux(an, T, 1.05, 0.4, 0.6, 0.45)
	local o, glace = p(T, 0.5, 3.2, -0.4), c("#CCE8FF")
	for i, r in { 0, 60, -60 } do
		bloc(an, "Flocon" .. i, o, 0.9, 0.15, 0.15, glace, { cube = true, rot = rot(0, 0, r) })
	end
end)

-- 4. Bouquetin (Peu commun) : les plus grandes cornes de la montagne, et une barbiche
ajouter("Bouquetin", 4, "PeuCommun", function(an)
	local robe, clair, noir, corne = c("#8A7A62"), c("#D8CCB4"), c("#2A2420"), c("#9A8A6A")
	bloc(an, "Corps", v(0, 7.2, -0.4), 4.0, 3.6, 7.2, robe)
	bloc(an, "Poitrine", v(0, 7.0, 3.0), 3.6, 4.0, 2.0, robe)
	bloc(an, "Ventre", v(0, 5.45, 0), 3.0, 0.3, 5.6, clair)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.3, 5.8, 3.0, robe, { ep = 1.2, sabot = true, couleurPied = noir })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.4, 6.2, -3.4, robe, { ep = 1.3, cuisse = 1.4, sabot = true, couleurPied = noir })
	end
	bloc(an, "Queue", v(0, 8.0, -4.15), 0.6, 0.8, 0.5, noir)
	chaine(an, "Cou", { v(0, 8.0, 3.2), v(0, 9.6, 4.2) }, { 2.6, 2.2 }, { 2.8, 2.2 }, robe)
	local T = A.repere(v(0, 10.4, 4.6), -10)
	dans(an, "Tete", T, 0, 0, 0, 2.2, 2.2, 2.8, robe)
	dans(an, "Museau", T, 0, -0.5, 1.8, 1.6, 1.2, 1.2, robe)
	dans(an, "Nez", T, 0, -0.2, 2.42, 0.5, 0.3, 0.15, noir, { cube = true })
	dans(an, "Barbe", T, 0, -1.6, 1.4, 0.8, 1.2, 0.8, noir)
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.3, 0.5, -0.6, 0.9, 0.4, 0.5, robe)
		-- grande corne en arc vers l'arrière, avec ses bourrelets
		local cq = A.courbe(p(T, s[2] * 0.5, 1.0, 0.2), p(T, s[2] * 0.8, 3.6, -0.4), p(T, s[2] * 1.0, 4.0, -4.0), p(T, s[2] * 1.2, 1.8, -5.6), 6)
		local cw = A.degrade(1.0, 0.5, 6)
		chaine(an, "Corne" .. s[1], cq, cw, cw, corne)
		for i = 1, 5 do
			A.segment(an, "CorneNoeud" .. s[1] .. i, cq[i], cq[i] + (cq[i + 1] - cq[i]).Unit * 0.25, cw[i] * 1.2, cw[i] * 1.2, c("#B8A882"))
		end
	end
	A.yeux(an, T, 1.1, 0.3, 0.8, 0.45)
end)

-- 5. Gypaète barbu (Rare) : le grand barbu des falaises, poitrail orange, masque noir et œil cerclé de rouge
ajouter("GypaeteBarbu", 5, "Rare", function(an)
	local aile, orange, creme, noir, gris, rouge = c("#3A3A3E"), c("#D8884A"), c("#F0E0C0"), c("#1E1E22"), c("#8A8A8E"), c("#E03A2A")
	bloc(an, "Corps", v(0, 5.4, -0.4), 4.0, 5.4, 4.0, orange, { rot = rot(-15) })
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 2.15, 5.4, -0.9), 0.5, 5.0, 4.0, aile, { rot = rot(-15) })
		chaine(an, "Remiges" .. s[1], { v(s[2] * 2.1, 3.2, -2.4), v(s[2] * 1.6, 0.6, -4.6) }, { 0.4, 0.4 }, { 1.6, 1.0 }, noir)
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.8, 3.0, 0.4), v(s[2] * 0.8, 0.3, 0.6) }, { 0.5, 0.5 }, { 0.5, 0.5 }, gris)
		bloc(an, "Doigts" .. s[1], v(s[2] * 0.8, 0.2, 0.9), 0.8, 0.4, 1.4, gris, { cube = true })
	end
	chaine(an, "Queue", { v(0, 3.8, -2.0), v(0, 1.0, -4.4) }, { 1.8, 1.4 }, { 0.5, 0.4 }, aile, { cote = Vector3.xAxis })
	chaine(an, "Cou", { v(0, 7.8, 0.6), v(0, 8.8, 1.4) }, { 1.8, 1.6 }, { 1.8, 1.6 }, orange)
	local T = A.repere(v(0, 9.4, 1.8), -5)
	dans(an, "Tete", T, 0, 0, 0, 2.0, 1.8, 2.2, creme)
	chaine(an, "Bec", { p(T, 0, 0, 1.0), p(T, 0, -0.2, 2.2), p(T, 0, -0.8, 2.7) }, { 0.7, 0.5, 0.35 }, { 0.9, 0.7, 0.4 }, gris)
	chaine(an, "Barbe", { p(T, 0, -0.6, 1.6), p(T, 0, -1.4, 1.8) }, { 0.4, 0.25 }, { 0.3, 0.2 }, noir)
	for _, s in COTES do
		dans(an, "Masque" .. s[1], T, s[2] * 0.98, 0.15, 0.9, 0.12, 0.4, 1.4, noir, { cube = true })
		dans(an, "TourOeil" .. s[1], T, s[2] * 1.0, 0.25, 0.9, 0.18, 0.6, 0.6, rouge, { cube = true })
	end
	A.yeux(an, T, 1.0, 0.25, 1.1, 0.4)
end)

-- 6. Lynx boréal (Rare) : pelage d'hiver gris, pinceaux noirs aux oreilles, de la neige sur le dos
ajouter("LynxBoreal", 6, "Rare", function(an)
	local gris, clair, tache, noir, rose, neige = c("#A89A88"), c("#E8E0D4"), c("#5A4E44"), c("#1E1E22"), c("#C88A7A"), c("#FFFFFF")
	bloc(an, "Corps", v(0, 7.6, -0.4), 4.4, 4.0, 8.0, gris)
	bloc(an, "Poitrine", v(0, 7.4, 3.6), 4.0, 4.4, 2.0, gris)
	bloc(an, "Ventre", v(0, 5.5, 0), 3.4, 0.3, 6.0, clair)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.5, 6.0, 3.6, gris, { ep = 1.6 })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.5, 6.6, -3.6, gris, { ep = 1.8, cuisse = 1.5 })
		for i, t in { { 8.2, 1.6 }, { 7.0, 0.2 }, { 8.0, -1.6 }, { 6.6, -2.6 }, { 7.6, -3.4 } } do
			bloc(an, "Tache" .. s[1] .. i, v(s[2] * 2.25, t[1], t[2]), 0.2, 0.7, 0.7, tache, { cube = true })
		end
	end
	chaine(an, "Queue", { v(0, 8.8, -4.4), v(0, 8.2, -5.8) }, { 1.1, 1.1 }, { 1.1, 1.1 }, gris)
	bloc(an, "QueueBout", v(0, 8.0, -6.2), 1.1, 1.1, 0.9, noir)
	bloc(an, "Neige1", v(0, 9.75, 0.6), 2.8, 0.4, 2.2, neige)
	bloc(an, "Neige2", v(0.4, 9.7, -2.2), 2.0, 0.3, 1.6, neige)
	chaine(an, "Cou", { v(0, 8.4, 3.8), v(0, 9.6, 4.8) }, { 3.0, 2.6 }, { 3.0, 2.6 }, gris)
	local T = A.repere(v(0, 10.4, 5.2), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.2, 2.8, 2.8, gris)
	dans(an, "Museau", T, 0, -0.7, 1.7, 1.8, 1.2, 0.8, clair)
	dans(an, "Nez", T, 0, -0.25, 2.15, 0.6, 0.4, 0.15, rose, { cube = true })
	for _, s in COTES do
		dans(an, "Favori" .. s[1], T, s[2] * 1.8, -0.9, 0.0, 0.8, 1.6, 1.6, clair)
		dans(an, "Oreille" .. s[1], T, s[2] * 1.1, 1.8, -0.4, 0.8, 1.0, 0.4, gris)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.1, 1.75, -0.15, 0.4, 0.6, 0.1, clair, { cube = true })
		dans(an, "Pinceau" .. s[1], T, s[2] * 1.1, 2.65, -0.4, 0.25, 0.8, 0.25, noir, { cube = true })
	end
	A.yeux(an, T, 1.0, 0.4, 1.5, 0.55)
end)

-- 7. Ours noir (Épique) : assis, une pomme de pin entre les pattes
ajouter("OursNoir", 7, "Epique", function(an)
	local noir, museau, brun, ecaille = c("#2A2626"), c("#B8946A"), c("#8A5A2A"), c("#5A3A1A")
	bloc(an, "Poitrine", v(0, 9.0, 1.6), 6.0, 7.0, 4.6, noir)
	chaine(an, "Corps", { v(0, 4.0, -2.4), v(0, 9.6, 0.6) }, { 7.0, 6.2 }, { 6.4, 5.6 }, noir)
	for _, s in COTES do
		bloc(an, "Hanche" .. s[1], v(s[2] * 2.8, 3.0, -1.0), 2.2, 5.0, 6.0, noir)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 2.6, 0.6, 2.6), 2.0, 1.2, 3.0, noir)
		bloc(an, "Coussinet" .. s[1], v(s[2] * 2.6, 0.6, 4.15), 1.4, 0.9, 0.1, c("#6A5A4A"), { cube = true })
		chaine(an, "Bras" .. s[1], { v(s[2] * 2.6, 9.6, 1.6), v(s[2] * 1.6, 6.4, 3.6), v(s[2] * 0.9, 6.0, 4.6) }, { 2.0, 1.8, 1.6 }, { 2.0, 1.8, 1.6 }, noir)
	end
	bloc(an, "PommePin", v(0, 6.2, 5.0), 1.6, 2.2, 1.6, brun)
	for i, y in { 5.5, 6.2, 6.9 } do
		bloc(an, "PommePinEcaille" .. i, v(0, y, 5.0), 1.8, 0.25, 1.8, ecaille, { cube = true })
	end
	local T = A.repere(v(0, 13.6, 2.2), -6)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 3.8, 4.0, noir)
	dans(an, "Museau", T, 0, -0.8, 2.4, 2.4, 1.8, 1.4, museau)
	dans(an, "Nez", T, 0, -0.2, 3.12, 1.0, 0.6, 0.25, noir, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.6, 2.0, -0.6, 1.2, 1.2, 0.6, noir)
	end
	A.yeux(an, T, 1.2, 0.6, 2.1, 0.6)
end)

-- 8. Léopard des neiges (Mythique) : une longue queue épaisse ramenée le long du flanc pour garder chaud
ajouter("LeopardDesNeiges", 8, "Mythique", function(an)
	local robe, clair, sombre, coeur, rose = c("#D8D4CC"), c("#F4F2EE"), c("#4A4A4E"), c("#B8A890"), c("#C8A0A0")
	bloc(an, "Corps", v(0, 8.2, -0.4), 4.6, 4.2, 10.0, robe)
	bloc(an, "Poitrine", v(0, 8.0, 4.4), 4.2, 4.6, 2.0, robe)
	bloc(an, "Ventre", v(0, 6.05, 0), 3.6, 0.3, 8.0, clair)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.6, 6.6, 4.2, robe, { ep = 1.9 })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.7, 7.2, -4.2, robe, { ep = 2.1, cuisse = 1.4 })
		for i, r in { { 9.2, 2.4 }, { 7.6, 1.0 }, { 9.0, -0.6 }, { 7.2, -2.0 }, { 8.8, -3.2 }, { 7.4, -4.2 } } do
			bloc(an, "Rosette" .. s[1] .. i, v(s[2] * 2.35, r[1], r[2]), 0.2, 0.9, 0.9, sombre, { cube = true })
			bloc(an, "RosetteCoeur" .. s[1] .. i, v(s[2] * 2.4, r[1], r[2]), 0.2, 0.5, 0.5, coeur, { cube = true })
		end
	end
	for i, t in { { -0.8, 2.0 }, { 0.9, 0.0 }, { -0.6, -2.4 } } do
		bloc(an, "TacheDos" .. i, v(t[1], 10.35, t[2]), 0.7, 0.2, 0.7, sombre, { cube = true })
	end
	local q = A.courbe(v(0, 8.6, -5.2), v(0, 6.0, -9.0), v(-6.0, 4.0, -8.0), v(-6.0, 5.0, -1.0), 6)
	local w = A.degrade(1.8, 1.6, 6)
	chaine(an, "Queue", q, w, w, robe)
	bloc(an, "QueueBout", q[7], 1.8, 1.8, 1.8, sombre)
	chaine(an, "Cou", { v(0, 8.8, 4.6), v(0, 10.2, 5.8) }, { 3.0, 2.6 }, { 3.0, 2.6 }, robe)
	local T = A.repere(v(0, 10.8, 6.4), -6)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.0, 3.2, robe)
	dans(an, "Museau", T, 0, -0.8, 1.9, 2.0, 1.4, 1.0, clair)
	dans(an, "Nez", T, 0, -0.3, 2.45, 0.8, 0.5, 0.2, rose, { cube = true })
	dans(an, "TacheFront", T, 0, 0.7, 1.62, 0.4, 0.4, 0.1, sombre, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.3, 1.6, -0.6, 0.9, 0.8, 0.4, robe)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.3, 1.55, -0.35, 0.5, 0.4, 0.1, clair, { cube = true })
	end
	A.yeux(an, T, 1.0, 0.5, 1.7, 0.6)
end)

-- 9. Loup argenté (Secret) : la légende argentée des sommets, assis, il hurle ; un croissant de lune au collier
ajouter("LoupArgente", 0, "Secret", function(an)
	local argent, clair, sombre, nuit, lune = c("#C8CCD4"), c("#EEF0F4"), c("#7A808A"), c("#2E3260"), c("#F2D06A")
	bloc(an, "Poitrine", v(0, 9.4, 2.4), 5.0, 7.0, 3.8, argent)
	chaine(an, "Corps", { v(0, 4.4, -3.4), v(0, 10.2, 1.2) }, { 5.6, 5.0 }, { 5.4, 4.8 }, argent)
	for _, s in COTES do
		bloc(an, "Hanche" .. s[1], v(s[2] * 2.4, 3.2, -2.8), 1.8, 5.0, 5.6, argent)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 2.4, 0.5, 0.4), 1.6, 1.0, 3.0, argent)
		chaine(an, "PatteAv" .. s[1], { v(s[2] * 1.5, 8.0, 3.0), v(s[2] * 1.5, 0.8, 3.6) }, { 1.5, 1.5 }, { 1.7, 1.7 }, argent)
		bloc(an, "PiedAv" .. s[1], v(s[2] * 1.5, 0.5, 4.2), 1.8, 1.0, 2.2, argent)
	end
	local q = A.courbe(v(0, 2.2, -5.6), v(-3.4, 0.6, -6.4), v(-4.6, 0.8, -1.0), v(-3.0, 0.9, 3.0), 5)
	local w = A.degrade(2.0, 1.4, 5)
	chaine(an, "Queue", q, w, w, argent)
	bloc(an, "QueueBout", q[6], 1.4, 1.4, 1.4, clair)
	chaine(an, "Cou", { v(0, 11.2, 2.6), v(0, 13.4, 3.6) }, { 3.4, 3.0 }, { 3.4, 3.0 }, argent)
	local T = A.repere(v(0, 14.4, 4.0), 35)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 3.0, 3.4, argent)
	dans(an, "Museau", T, 0, -0.6, 2.6, 1.8, 1.4, 2.0, clair)
	dans(an, "Nez", T, 0, -0.3, 3.62, 0.6, 0.4, 0.25, c("#22222A"), { cube = true })
	dans(an, "Bouche", T, 0, -1.25, 2.7, 1.2, 0.2, 1.6, sombre, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.0, 2.0, -0.6, 0.9, 1.4, 0.5, argent)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.0, 1.9, -0.3, 0.5, 0.9, 0.1, clair, { cube = true })
	end
	A.yeux(an, T, 1.0, 0.6, 1.75, 0.5)
	-- collier bleu nuit et croissant de lune doré sur le poitrail
	bloc(an, "Collier", v(0, 12.0, 2.8), 4.0, 0.6, 4.2, nuit)
	bloc(an, "Lune", v(0, 10.7, 4.45), 1.8, 1.8, 0.3, lune, { cube = true })
	bloc(an, "LuneCreux", v(0.45, 11.0, 4.47), 1.3, 1.3, 0.35, argent, { cube = true })
end)

if _G.AnimVers then
	return A.zone(10, ANIMAUX, _G.AnimVers)
end
return A.zone(10, ANIMAUX)
