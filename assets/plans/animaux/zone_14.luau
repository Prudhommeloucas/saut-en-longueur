--!nocheck
-- Animaux de la zone 14 (Orage), anatomie naturelle, même style que zone_13.luau (T-410, 2026-12-17). Après
-- 00_outils.luau. Remplace les modèles de la zone 14 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52), plumes (D-53).
-- Rangs 8 et 0 choisis par Claude (D-55) : Kirin d'orage (à la place du Lion de l'orage) et Manticore d'orage (à la
-- place du Bison tonnerre). Repère : x = côté, y = hauteur, f = avant.
-- Idées de départ des rangs 1 à 7 : assets/plans/animaux_z14.luau.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local OR, OR2, ARDOISE, NUAGE, NUAGE2 = c("#FFE040"), c("#FFB820"), c("#5A6478"), c("#4A5064"), c("#343A4C")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- 1. Grenouille des flaques (Commun) : bleu ardoise, yeux d'or, un éclair sur chaque cuisse
ajouter("GrenouilleDesFlaques", 1, "Commun", function(an)
	A.batracien(an, { peau = c("#3E78A8"), sombre = c("#2A567E"), ventre = c("#D0E4F4"), bouche = c("#1E3248"), iris = OR })
	for _, s in COTES do
		A.eclair(an, "Eclair" .. s[1], s[2], 3.02, 1.6, -1.6, 0.8, OR)
	end
	for i, t in { { -0.9, -1.4 }, { 0.8, -0.6 }, { 0.2, -2.0 } } do
		bloc(an, "Tache" .. i, v(t[1], 3.62 + t[2] * 0.25, t[2]), 0.7, 0.2, 0.7, c("#2A567E"), { cube = true, rot = rot(14) })
	end
end)

-- 2. Corbeau d'orage (Commun) : plumes d'encre aux reflets bleus, gros bec, huppe en éclair
ajouter("CorbeauDOrage", 2, "Commun", function(an)
	local noir, bleu, bec = c("#262A38"), c("#3A4668"), c("#5A5E70")
	bloc(an, "Corps", v(0, 3.5, -0.2), 2.6, 2.8, 4.4, noir, { rot = rot(24) })
	bloc(an, "Poitrine", v(0, 3.7, 1.3), 2.2, 2.6, 1.6, bleu, { rot = rot(24) })
	for _, s in COTES do
		A.aileRepliee(an, s, v(s[2] * 1.45, 3.7, -0.6), 20, 0.5, 2.2, 3.8, noir, { bleu, noir, c("#313A56") }, 3, 3, 3, noir)
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.7, 2.3, 0), v(s[2] * 0.7, 1.2, -0.3), v(s[2] * 0.7, 0.2, 0.1) }, { 0.6, 0.35, 0.3 }, { 0.6, 0.35, 0.3 }, bec)
		for j = -1, 1 do
			A.segment(an, "Serre" .. s[1] .. (j + 2), v(s[2] * 0.7, 0.14, 0), v(s[2] * 0.7 + j * 0.4, 0.12, 0.9), 0.24, 0.24, bec, { cube = true })
		end
	end
	chaine(an, "Queue", { v(0, 2.8, -2.0), v(0, 1.9, -4.2) }, { 1.7, 2.1 }, { 0.5, 0.35 }, noir)
	chaine(an, "Cou", { v(0, 4.6, 1.3), v(0, 5.6, 2.0) }, { 1.9, 1.7 }, { 1.9, 1.7 }, noir)
	local T = A.repere(v(0, 6.2, 2.3), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.1, 1.8, 2.1, noir)
	chaine(an, "Bec", { p(T, 0, -0.1, 0.9), p(T, 0, -0.1, 2.0), p(T, 0, -0.5, 2.7) }, { 0.9, 0.7, 0.35 }, { 0.8, 0.65, 0.3 }, bec)
	A.yeux(an, T, 1.05, 0.25, 0.75, 0.45, OR)
	A.zigzag(an, "Eclair", { p(T, 0, 0.7, 0.2), p(T, 0, 1.7, -0.5), p(T, 0, 1.6, 0.1), p(T, 0, 2.9, -0.9) }, 0.5, 0.35, OR, Vector3.xAxis, 0.3)
end)

-- 3. Lapin tonnerre (Peu commun) : lièvre assis, oreilles brisées en éclairs à pointe dorée
ajouter("LapinTonnerre", 3, "PeuCommun", function(an)
	local gris, clair, rose = c("#6E7C96"), c("#DCE4F0"), c("#F0A0B4")
	bloc(an, "Corps", v(0, 3.4, -0.4), 3.2, 4.4, 3.4, gris, { rot = rot(16) })
	bloc(an, "Poitrail", v(0, 3.9, 1.2), 2.2, 2.8, 1.0, clair, { rot = rot(16) })
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.6, 1.7, -0.6), 1.3, 2.7, 3.0, gris)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.6, 0.3, 1.0), 1.1, 0.6, 2.8, clair)
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.0, 3.8, 1.2), v(s[2] * 0.9, 2.2, 2.0), v(s[2] * 0.8, 0.7, 2.1) }, { 0.9, 0.7, 0.6 }, { 0.9, 0.7, 0.6 }, gris)
		bloc(an, "Main" .. s[1], v(s[2] * 0.75, 0.35, 2.4), 0.8, 0.6, 0.9, clair)
		A.eclair(an, "Eclair" .. s[1], s[2], 2.27, 1.9, -0.7, 0.9, OR)
	end
	bloc(an, "Queue", v(0, 1.9, -2.5), 1.5, 1.5, 1.6, clair)
	local T = A.repere(v(0, 6.7, 1.0), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.7, 2.4, 2.7, gris)
	dans(an, "Museau", T, 0, -0.55, 1.45, 1.6, 1.1, 0.7, clair)
	dans(an, "Nez", T, 0, -0.2, 1.83, 0.5, 0.35, 0.15, rose, { cube = true })
	for _, s in COTES do
		local a, b, d, e = p(T, s[2] * 0.75, 1.0, -0.4), p(T, s[2] * 1.5, 2.8, -0.6), p(T, s[2] * 0.95, 3.1, -0.6), p(T, s[2] * 1.9, 5.2, -0.9)
		A.segment(an, "Oreille" .. s[1], a, b, 1.0, 0.5, gris, { rab = 0.2 })
		A.segment(an, "Oreille" .. s[1] .. "2", b, d, 0.9, 0.58, gris, { rab = 0.35 })
		A.segment(an, "Oreille" .. s[1] .. "3", d, d:Lerp(e, 0.6), 0.9, 0.5, gris, { rab = 0.1 })
		A.segment(an, "EclairOreille" .. s[1], d:Lerp(e, 0.55), e, 0.62, 0.62, OR, { cube = true })
		A.segment(an, "OreilleInt" .. s[1], a:Lerp(b, 0.25) + v(0, 0, 0.26), a:Lerp(b, 0.9) + v(0, 0, 0.26), 0.5, 0.14, rose, { cube = true })
		dans(an, "Moustache" .. s[1], T, s[2] * 1.15, -0.5, 1.5, 1.1, 0.08, 0.08, clair, { cube = true, rot = rot(0, 0, s[2] * 8) })
	end
	A.yeux(an, T, 1.3, 0.3, 0.95, 0.6)
end)

-- 4. Chat éclair (Peu commun) : il marche, rayé d'or, la queue dressée en zigzag
ajouter("ChatEclair", 4, "PeuCommun", function(an)
	local gris, clair, rose = c("#4E5872"), c("#A8B4CC"), c("#F0A0B4")
	bloc(an, "Corps", v(0, 4.2, -0.2), 2.6, 2.4, 6.0, gris)
	bloc(an, "Poitrine", v(0, 4.1, 2.4), 2.3, 2.5, 1.6, clair)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 0.85, 3.6, 2.2, gris, { ep = 0.85, couleurPied = clair })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 0.9, 4.0, -2.4, gris, { ep = 0.9, cuisse = 1.6, couleurPied = clair })
		for i, f in { 1.2, -0.1, -1.4 } do
			local x = s[2] * 1.31
			A.zigzag(an, "Rayure" .. s[1] .. i, { v(x, 5.2, f), v(x, 4.6, f - 0.35), v(x, 4.3, f + 0.1), v(x, 3.5, f - 0.3) }, 0.34, 0.16, OR, Vector3.xAxis, 0.22)
		end
	end
	for i, f in { 1.2, -0.1, -1.4 } do
		bloc(an, "RayureDos" .. i, v(0, 5.41, f), 1.9, 0.16, 0.36, OR, { cube = true })
	end
	local q = { v(0, 4.8, -3.0), v(0, 5.6, -4.4), v(0, 6.9, -3.6), v(0, 7.7, -4.9), v(0, 9.4, -3.9) }
	for i = 1, 4 do
		local l = 0.85 - i * 0.05
		A.segment(an, i == 4 and "QueueEclair" or "Queue" .. i, q[i], q[i + 1], l, l * (i % 2 == 0 and 1.12 or 1), i == 4 and OR or gris, { rab = 0.22 })
	end
	chaine(an, "Cou", { v(0, 4.8, 2.6), v(0, 5.7, 3.4) }, { 1.6, 1.45 }, { 1.65, 1.5 }, gris)
	local T = A.repere(v(0, 6.5, 3.9), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.7, 2.3, 2.3, gris)
	dans(an, "Museau", T, 0, -0.5, 1.25, 1.4, 0.9, 0.6, clair)
	dans(an, "Nez", T, 0, -0.2, 1.57, 0.4, 0.3, 0.14, rose, { cube = true })
	for _, s in COTES do
		A.oreille(an, s, T, 0.85, 0.95, -0.2, 1.4, 1.2, gris, rose)
		for j = 0, 1 do
			dans(an, "Moustache" .. s[1] .. j, T, s[2] * 1.1, -0.45 - j * 0.25, 1.3, 1.3, 0.07, 0.07, clair, { cube = true, rot = rot(0, 0, s[2] * (10 - j * 18)) })
		end
	end
	A.zigzag(an, "EclairFront", { p(T, 0.2, 1.0, 1.17), p(T, -0.15, 0.6, 1.17), p(T, 0.15, 0.55, 1.17), p(T, -0.1, 0.1, 1.17) }, 0.22, 0.14, OR, Vector3.zAxis)
	A.yeux(an, T, 0.8, 0.2, 1.2, 0.55, OR)
end)

-- 5. Renard foudre (Rare) : bleu nuit, plastron blanc, grande queue brisée en éclair
ajouter("RenardFoudre", 5, "Rare", function(an)
	local bleu, blanc, noir = c("#3A52A0"), c("#EEF2FC"), c("#1E2238")
	bloc(an, "Corps", v(0, 5.4, 0), 3.2, 3.0, 7.0, bleu)
	bloc(an, "Poitrine", v(0, 5.5, 2.9), 2.9, 3.3, 2.0, blanc)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.1, 4.6, 2.7, noir, { ep = 0.95 })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.15, 5.1, -2.7, bleu, { ep = 1.05, cuisse = 1.6, couleurPied = noir })
		A.eclair(an, "Eclair" .. s[1], s[2], 1.62, 5.5, 0.2, 1.1, OR)
	end
	-- queue : gros tronçons brisés, les deux derniers en or
	local q = { v(0, 6.0, -3.2), v(0, 7.6, -5.6), v(0, 6.6, -6.4), v(0, 9.2, -8.8), v(0, 8.4, -9.2), v(0, 11.2, -11.0) }
	for i = 1, 5 do
		local l = ({ 1.5, 2.0, 2.1, 1.7, 1.2 })[i]
		A.segment(an, (i > 3 and "QueueEclair" or "Queue") .. i, q[i], q[i + 1], l, l * (i % 2 == 0 and 1.1 or 1), i > 3 and OR or bleu, { rab = 0.35 })
	end
	chaine(an, "Cou", { v(0, 6.4, 3.0), v(0, 7.8, 4.0) }, { 2.3, 2.0 }, { 2.3, 2.0 }, bleu)
	local T = A.repere(v(0, 8.8, 4.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.1, 2.6, 2.7, bleu)
	for _, s in COTES do
		dans(an, "PoilJoue" .. s[1], T, s[2] * 1.35, -0.65, 0.5, 0.9, 1.1, 1.7, blanc)
		A.oreille(an, s, T, 1.0, 1.0, -0.4, 2.3, 1.5, bleu, blanc, noir)
	end
	chaine(an, "Museau", { p(T, 0, -0.5, 1.0), p(T, 0, -0.7, 2.9) }, { 1.6, 0.9 }, { 1.2, 0.7 }, blanc)
	dans(an, "Nez", T, 0, -0.5, 2.95, 0.55, 0.45, 0.35, noir, { cube = true })
	A.yeux(an, T, 1.05, 0.3, 1.4, 0.6, OR)
end)

-- 6. Coq girouette (Rare) : queue en faucilles ardoise et or, une girouette de laiton sanglée sur le dos
ajouter("CoqGirouette", 6, "Rare", function(an)
	local camail, rouge, bec, laiton, fonce = c("#FFB83A"), c("#E03A3A"), c("#F2C040"), c("#D8A040"), c("#38425A")
	bloc(an, "Corps", v(0, 5.4, -0.2), 3.6, 3.6, 5.0, ARDOISE, { rot = rot(18) })
	bloc(an, "Poitrine", v(0, 5.8, 1.6), 3.2, 3.4, 2.0, c("#8090B0"), { rot = rot(18) })
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.0, 3.2, 0), 1.5, 1.8, 1.8, ARDOISE)
		chaine(an, "Patte" .. s[1], { v(s[2] * 1.0, 2.6, 0), v(s[2] * 1.0, 0.2, 0.1) }, { 0.5, 0.45 }, { 0.5, 0.45 }, bec)
		for j = -1, 1 do
			A.segment(an, "Serre" .. s[1] .. (j + 2), v(s[2] * 1.0, 0.18, 0), v(s[2] * 1.0 + j * 0.6, 0.15, 1.4), 0.36, 0.34, bec, { cube = true })
		end
		A.segment(an, "Ergot" .. s[1], v(s[2] * 1.0, 0.8, -0.1), v(s[2] * 1.0, 0.9, -0.8), 0.25, 0.25, bec, { cube = true })
		A.aileRepliee(an, s, v(s[2] * 1.95, 5.5, -0.5), 14, 0.5, 2.5, 3.8, fonce, { c("#6E7A96"), ARDOISE, fonce }, 3, 3, 3, OR2)
	end
	-- faucilles de la queue
	for i, q in { { -0.9, 1.0, fonce }, { -0.35, 1.35, OR2 }, { 0.25, 1.5, ARDOISE }, { 0.8, 1.15, fonce }, { 0, 0.75, OR2 } } do
		local k = q[2]
		local pts = A.courbe(v(q[1], 6.2, -2.2), v(q[1] * 1.2, 8.4 * k, -3.4), v(q[1] * 1.6, 8.2 * k, -6.6), v(q[1] * 1.8, 4.6 * k, -7.2), 4)
		chaine(an, "Faucille" .. i, pts, { 0.8, 0.9, 0.85, 0.7, 0.4 }, { 1.0, 1.1, 1.0, 0.8, 0.5 }, q[3])
	end
	chaine(an, "Cou", { v(0, 6.8, 1.6), v(0, 8.6, 2.4), v(0, 9.6, 2.5) }, { 2.8, 2.3, 1.9 }, { 2.8, 2.3, 1.9 }, camail)
	local T = A.repere(v(0, 10.3, 2.7), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.9, 1.8, 2.0, camail)
	dans(an, "Face", T, 0, -0.05, 0.35, 2.05, 1.1, 1.0, rouge)
	chaine(an, "Bec", { p(T, 0, 0, 0.9), p(T, 0, -0.25, 1.9) }, { 0.8, 0.35 }, { 0.7, 0.3 }, bec)
	for i, h in { 0.8, 1.2, 1.3, 1.0 } do
		dans(an, "Crete" .. i, T, 0, 0.8 + h / 2, 1.1 - i * 0.55, 0.4, h, 0.6, rouge, { cube = true, rot = rot(12) })
	end
	for _, s in COTES do
		dans(an, "Barbillon" .. s[1], T, s[2] * 0.35, -1.25, 0.9, 0.4, 1.1, 0.5, rouge)
	end
	A.yeux(an, T, 1.04, 0.2, 0.75, 0.42)
	-- girouette : sangle, mât, flèche et croisillon
	bloc(an, "GirouetteSangle", v(0, 5.9, -0.3), 4.0, 3.5, 0.6, c("#6A4426"), { cube = true, rot = rot(18) })
	bloc(an, "GirouetteMat", v(0, 9.3, -0.9), 0.35, 4.0, 0.35, laiton, { cube = true })
	bloc(an, "GirouetteCroix", v(0, 9.6, -0.9), 3.0, 0.24, 0.24, laiton, { cube = true })
	bloc(an, "GirouetteBoule", v(0, 10.3, -0.9), 0.7, 0.7, 0.7, OR, { cube = true })
	bloc(an, "GirouetteFleche", v(0, 11.2, -1.0), 0.28, 0.28, 4.4, laiton, { cube = true })
	for k, d in { -1, 1 } do
		A.segment(an, "GirouettePointe" .. k, v(0, 11.2, 1.7), v(0, 11.2 + d * 0.8, 0.5), 0.3 + k * 0.06, 0.4, laiton, { cube = true })
		A.segment(an, "GirouetteEmpenne" .. k, v(0, 11.2, -2.6), v(0, 11.2 + d * 0.8, -3.5), 0.3 + k * 0.06, 0.6, OR, { cube = true })
	end
end)

-- 7. Tigre foudre (Épique) : il rôde tête basse, gueule ouverte, rayé d'éclairs
ajouter("TigreFoudre", 7, "Epique", function(an)
	local gris, clair, nez, noir = c("#4A5E8E"), c("#DCE6F8"), c("#F08A9A"), c("#1C2440")
	bloc(an, "Corps", v(0, 7.6, -0.6), 5.0, 4.2, 10.4, gris)
	bloc(an, "Epaules", v(0, 8.1, 3.6), 5.4, 5.0, 3.6, gris)
	bloc(an, "Ventre", v(0, 5.5, -0.4), 4.0, 0.8, 8.4, clair)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.9, 6.6, 4.0, gris, { ep = 1.7, couleurPied = clair })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.9, 7.2, -4.4, gris, { ep = 1.8, cuisse = 1.55, couleurPied = clair })
		for j = -1, 1 do
			bloc(an, "Griffe" .. s[1] .. (j + 2), v(s[2] * 1.9 + j * 0.45, 0.2, 5.15), 0.25, 0.3, 0.3, OR, { cube = true })
		end
		for i, r in { { 1.4, 2.6 }, { -0.4, 3.2 }, { -2.2, 2.8 }, { -3.9, 2.2 } } do
			local x, f, L = s[2] * 2.52, r[1], r[2]
			A.zigzag(an, "Rayure" .. s[1] .. i, { v(x, 9.4, f), v(x, 9.4 - L * 0.4, f - 0.8), v(x, 9.4 - L * 0.5, f + 0.1), v(x, 9.4 - L, f - 0.7) }, 0.62, 0.24, i % 2 == 0 and OR2 or OR, Vector3.xAxis, 0.3)
		end
		local x = s[2] * 2.72
		A.zigzag(an, "RayureEpaule" .. s[1], { v(x, 10.0, 4.2), v(x, 8.4, 3.2), v(x, 8.2, 4.2), v(x, 6.4, 3.4) }, 0.7, 0.24, OR, Vector3.xAxis, 0.32)
	end
	for i, f in { 1.4, -0.4, -2.2, -3.9 } do
		bloc(an, "RayureDos" .. i, v(0, 9.72, f), 4.0, 0.24, 0.66, i % 2 == 0 and OR2 or OR, { cube = true })
	end
	local q = A.courbe(v(0, 8.8, -5.6), v(0, 8.6, -9.4), v(0, 4.6, -9.6), v(0, 6.4, -12.6), 5)
	chaine(an, "Queue", q, A.degrade(1.2, 0.8, 5), A.degrade(1.2, 0.8, 5), gris)
	A.zigzag(an, "QueueEclair", { q[6], q[6] + v(0, 1.6, -1.0), q[6] + v(0, 1.4, 0), q[6] + v(0, 3.2, -1.2) }, 0.9, 0.6, OR, Vector3.xAxis, 0.5)
	chaine(an, "Cou", { v(0, 8.8, 4.6), v(0, 9.2, 6.4) }, { 3.8, 3.4 }, { 3.8, 3.4 }, gris)
	local T = A.repere(v(0, 9.4, 7.6), -6)
	dans(an, "Tete", T, 0, 0, 0, 4.2, 3.6, 3.6, gris)
	dans(an, "Favoris", T, 0, -0.7, 0.3, 5.0, 1.9, 2.4, clair)
	dans(an, "Museau", T, 0, -0.4, 2.2, 2.5, 1.3, 1.5, clair)
	dans(an, "BoucheFond", T, 0, -1.3, 1.9, 1.9, 0.8, 1.6, c("#8A2A3A"), { cube = true })
	dans(an, "Machoire", T, 0, -1.95, 1.7, 2.2, 0.6, 2.2, clair, { rot = rot(-8) })
	dans(an, "Nez", T, 0, 0.1, 2.97, 1.0, 0.6, 0.2, nez, { cube = true })
	for _, s in COTES do
		dans(an, "Croc" .. s[1], T, s[2] * 0.8, -1.3, 2.88, 0.32, 0.9, 0.32, A.BLANC, { cube = true })
		dans(an, "CrocBas" .. s[1], T, s[2] * 0.55, -1.45, 2.55, 0.26, 0.6, 0.26, A.BLANC, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 1.5, 2.0, -0.6, 1.2, 1.2, 0.6, gris)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.5, 1.95, -0.27, 0.7, 0.7, 0.12, clair, { cube = true })
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.2, 1.05, 1.85, 1.2, 0.3, 0.3, noir, { cube = true, rot = rot(0, 0, s[2] * 18) })
	end
	A.zigzag(an, "EclairFront", { p(T, 0.4, 1.9, 1.7), p(T, -0.2, 1.2, 1.85), p(T, 0.25, 1.15, 1.85), p(T, -0.1, 0.5, 1.85) }, 0.36, 0.2, OR, Vector3.zAxis)
	A.yeux(an, T, 1.2, 0.5, 2.0, 0.75, OR)
end)

-- 8. Kirin d'orage (Mythique, choix de Claude, D-55) : corps de cerf à écailles, tête de dragon, crinière et chevilles
-- de nuages, deux bois en éclairs, queue-éclair
ajouter("KirinDOrage", 8, "Mythique", function(an)
	local robe, robe2, ventre, sabot, blanc = c("#2A6AA8"), c("#4A96D0"), c("#F4E6B8"), c("#FFC830"), c("#F2F6FF")
	local ombre = c("#C4D2EA")
	bloc(an, "Corps", v(0, 9.2, -0.4), 4.2, 4.2, 8.6, robe)
	bloc(an, "Poitrine", v(0, 9.6, 3.6), 3.8, 4.8, 2.4, robe)
	bloc(an, "Plastron", v(0, 9.2, 4.7), 2.6, 4.2, 0.6, ventre)
	bloc(an, "Ventre", v(0, 7.1, -0.4), 3.0, 0.6, 7.0, ventre)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.4, 8.0, 3.2, robe, { ep = 1.35, sabot = true, couleurPied = sabot })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.45, 8.6, -3.8, robe, { ep = 1.42, cuisse = 1.65, sabot = true, couleurPied = sabot })
		-- nuages aux chevilles
		for k, f in { 3.1, -4.4 } do
			bloc(an, "Nuage" .. s[1] .. k, v(s[2] * 1.42, 1.75, f), 1.7, 0.9, 1.8, blanc)
			bloc(an, "NuageB" .. s[1] .. k, v(s[2] * 1.7, 2.35, f - 0.5), 1.1, 0.8, 1.3, ombre)
		end
		-- écailles en quinconce sur le flanc
		for r = 0, 2 do
			for k = 0, 4 - r % 2 do
				bloc(an, "Ecaille" .. s[1] .. r .. k, v(s[2] * 2.13, 10.4 - r * 1.05, 2.2 - k * 1.3 - (r % 2) * 0.65), 0.2 + (k % 2) * 0.06, 0.75, 0.75, r == 1 and c("#7AC0F0") or robe2, { cube = true, rot = rot(45) })
			end
		end
	end
	chaine(an, "Cou", { v(0, 10.8, 3.6), v(0, 13.2, 5.2), v(0, 14.6, 5.6) }, { 3.0, 2.5, 2.2 }, { 3.0, 2.5, 2.2 }, robe)
	local T = A.repere(v(0, 15.6, 6.2), -8)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 2.5, 2.8, robe)
	dans(an, "Museau", T, 0, -0.35, 2.3, 2.1, 1.4, 2.4, robe2)
	dans(an, "Naseaux", T, 0, 0.45, 3.1, 1.7, 0.6, 0.8, robe)
	dans(an, "Machoire", T, 0, -1.25, 1.9, 1.8, 0.5, 2.4, ventre)
	A.yeux(an, T, 1.4, 0.4, 1.1, 0.7, OR)
	for _, s in COTES do
		dans(an, "Croc" .. s[1], T, s[2] * 0.85, -1.05, 3.1, 0.24, 0.6, 0.24, A.BLANC, { cube = true })
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.15, 1.2, 0.9, 0.9, 0.5, 1.6, blanc, { rot = rot(12) })
		A.oreille(an, s, T, 1.2, 0.7, -0.9, 1.3, 0.9, robe, ventre)
		chaine(an, "Moustache" .. s[1], { p(T, s[2] * 0.9, 0.2, 3.2), p(T, s[2] * 2.2, -0.2, 3.8), p(T, s[2] * 3.0, -1.8, 3.2) }, { 0.26, 0.2, 0.14 }, { 0.26, 0.2, 0.14 }, OR)
		-- bois en éclairs, avec une branche
		local b = { p(T, s[2] * 0.75, 1.1, -0.2), p(T, s[2] * 1.9, 3.0, -1.0), p(T, s[2] * 1.3, 3.3, -1.0), p(T, s[2] * 2.9, 6.0, -1.8) }
		A.zigzag(an, "CorneEclair" .. s[1], b, 0.75, 0.5, OR, T.LookVector, 0.45)
		A.zigzag(an, "CorneEclairB" .. s[1], { b[2], p(T, s[2] * 3.2, 3.5, -0.6), p(T, s[2] * 3.0, 3.8, -0.6), p(T, s[2] * 4.0, 4.9, -0.4) }, 0.42, 0.36, OR2, T.LookVector, 0.28)
	end
	-- crinière de nuages : du front au garrot
	for i, b in {
		{ 0, 17.3, 5.2, 1.9, 1.5, 1.8, blanc },
		{ -0.5, 16.6, 4.0, 2.2, 2.0, 1.9, ombre },
		{ 0.5, 15.4, 3.4, 2.4, 2.2, 2.0, blanc },
		{ -0.6, 14.0, 3.2, 2.6, 2.2, 2.1, blanc },
		{ 0.6, 12.8, 2.4, 2.6, 2.1, 2.2, ombre },
		{ 0, 11.7, 1.4, 2.8, 1.7, 2.4, blanc },
	} do
		bloc(an, "Criniere" .. i, v(b[1], b[2], b[3]), b[4], b[5], b[6], b[7])
	end
	chaine(an, "Barbe", { p(T, 0, -1.3, 2.0), p(T, 0, -2.6, 1.6) }, { 1.1, 0.4 }, { 0.8, 0.35 }, blanc)
	for i, b in { { 10.6, -5.2, 2.2, 1.9, 2.0, blanc }, { 11.4, -6.6, 1.9, 1.8, 1.8, ombre } } do
		bloc(an, "QueueNuage" .. i, v(0, b[1], b[2]), b[3], b[4], b[5], b[6])
	end
	A.zigzag(an, "QueueEclair", { v(0, 11.6, -7.0), v(0, 13.4, -9.0), v(0, 12.6, -9.4), v(0, 15.6, -12.0) }, 1.2, 0.7, OR, Vector3.xAxis, 0.6)
end)

-- 9. Manticore d'orage (Secret, choix de Claude, D-55) : lion bleu nuit à crinière de nuages noirs traversée d'éclairs,
-- ailes de chauve-souris et queue de scorpion dont le dard est un éclair
ajouter("ManticoreDOrage", 0, "Secret", function(an)
	local robe, clair, nez, aile, aile2 = c("#34488E"), c("#7A90CC"), c("#1A2038"), c("#7A4AC0"), c("#5E36A0")
	bloc(an, "Corps", v(0, 8.0, -0.8), 5.2, 4.8, 10.4, robe)
	bloc(an, "Poitrine", v(0, 8.2, 3.8), 5.0, 5.8, 3.6, robe)
	bloc(an, "Ventre", v(0, 5.6, -0.6), 4.0, 0.8, 8.0, clair)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.9, 7.0, 4.0, robe, { ep = 1.9, couleurPied = clair })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.95, 7.6, -4.8, robe, { ep = 2.0, cuisse = 1.6, couleurPied = clair })
		for j = -1, 1 do
			bloc(an, "GriffeAv" .. s[1] .. (j + 2), v(s[2] * 1.9 + j * 0.5, 0.25, 5.25), 0.3, 0.4, 0.4, OR, { cube = true })
			bloc(an, "GriffeAr" .. s[1] .. (j + 2), v(s[2] * 1.95 + j * 0.5, 0.25, -4.1), 0.3, 0.4, 0.4, OR, { cube = true })
		end
		A.eclair(an, "Eclair" .. s[1], s[2], 2.62, 8.2, -1.6, 1.7, OR)
		A.aileMembrane(an, s, v(s[2] * 1.9, 10.2, 1.4), v(s[2] * 5.6, 17.4, -0.6), {
			v(s[2] * 11.6, 18.6, -2.4),
			v(s[2] * 11.8, 13.8, -3.0),
			v(s[2] * 9.4, 10.2, -3.2),
			v(s[2] * 6.0, 8.8, -3.0),
		}, v(s[2] * 2.2, 9.2, -2.2), 0.95, robe, OR, { aile, aile2 })
		chaine(an, "AileGriffe" .. s[1], { v(s[2] * 5.6, 17.2, -0.5), v(s[2] * 5.4, 19.0, 0.2) }, { 0.7, 0.3 }, { 0.7, 0.3 }, OR)
	end
	-- queue de scorpion : anneaux qui passent au-dessus du dos, dard en éclair
	local q = A.courbe(v(0, 9.0, -5.6), v(0, 10.0, -13.5), v(0, 22.0, -12.0), v(0, 20.6, -4.6), 8)
	for i = 1, 8 do
		local l = (2.2 - i * 0.1) * (i % 2 == 0 and 1.08 or 1)
		local d = (q[i + 1] - q[i]).Unit * 0.3
		A.segment(an, "Queue" .. i, q[i], q[i + 1], l, l, robe, { rab = -0.1 })
		A.segment(an, "QueueJoint" .. i, q[i + 1] - d, q[i + 1] + d, l * 0.8, l * 0.8, nez, { cube = true })
	end
	bloc(an, "QueueBulbe", q[9] + v(0, -0.1, 0.6), 2.4, 2.2, 2.4, clair)
	A.zigzag(an, "DardEclair", { q[9] + v(0, 0, 1.4), q[9] + v(0, -1.2, 3.2), q[9] + v(0, -0.6, 3.4), q[9] + v(0, -3.2, 5.8) }, 1.2, 0.8, OR, Vector3.xAxis, 0.5)
	chaine(an, "Cou", { v(0, 9.4, 4.6), v(0, 11.0, 6.2) }, { 4.0, 3.6 }, { 4.0, 3.6 }, robe)
	local T = A.repere(v(0, 12.0, 7.4), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.2, 3.8, 3.8, robe)
	dans(an, "Museau", T, 0, -0.6, 2.4, 2.6, 1.5, 1.6, clair)
	dans(an, "BoucheFond", T, 0, -1.5, 2.0, 2.0, 0.8, 1.6, c("#8A2A4A"), { cube = true })
	dans(an, "Machoire", T, 0, -2.2, 1.9, 2.3, 0.6, 2.2, clair, { rot = rot(-8) })
	dans(an, "Nez", T, 0, -0.05, 3.23, 1.2, 0.7, 0.2, nez, { cube = true })
	for _, s in COTES do
		dans(an, "Croc" .. s[1], T, s[2] * 0.85, -1.6, 2.95, 0.36, 1.1, 0.36, A.BLANC, { cube = true })
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.15, 1.1, 1.95, 1.4, 0.4, 0.36, nez, { cube = true, rot = rot(0, 0, s[2] * 20) })
		chaine(an, "Corne" .. s[1], { p(T, s[2] * 1.2, 1.6, 0.2), p(T, s[2] * 1.9, 3.4, -0.6), p(T, s[2] * 1.7, 4.8, -2.2) }, { 0.9, 0.7, 0.35 }, { 0.9, 0.7, 0.35 }, c("#E8E4D8"))
	end
	A.yeux(an, T, 1.15, 0.4, 2.05, 0.85, OR)
	-- crinière : couronne de nuages noirs autour de la tête, éclairs qui en sortent
	local centre = p(T, 0, -0.2, -1.6)
	local dr, ha, ar = T.RightVector, T.UpVector, -T.LookVector
	for i = 1, 11 do
		local a = (i - 0.5) / 11 * 2 * math.pi - math.pi / 2
		local d = dr * math.cos(a) + ha * math.sin(a)
		local t = 2.2 + (i % 4) * 0.33
		bloc(an, "Criniere" .. i, centre + d * 2.9 + ar * ((i % 2) * 0.7), t, t * 0.9, t, i % 2 == 0 and NUAGE or NUAGE2)
	end
	for i, g in { 25, 90, 155, 205, 335 } do
		local a = math.rad(g)
		local d = dr * math.cos(a) + ha * math.sin(a)
		local l = (dr * -math.sin(a) + ha * math.cos(a)) * 0.45
		local o = centre + d * 3.6 - ar * 0.5
		A.zigzag(an, "EclairCriniere" .. i .. "x", { o, o + d * 1.1 + l, o + d * 1.2 - l, o + d * 2.8 }, 0.5, 0.36, OR, T.LookVector, 0.3)
	end
end)

if _G.AnimVers then
	return A.zone(14, ANIMAUX, _G.AnimVers)
end
return A.zone(14, ANIMAUX)
