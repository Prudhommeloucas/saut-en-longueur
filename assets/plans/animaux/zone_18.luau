--!nocheck
-- Animaux de la zone 18 (Lune), anatomie naturelle, même style que zone_14.luau (T-410, 2026-12-17). Après
-- 00_outils.luau. Remplace les modèles de la zone 18 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52), plumes (D-53).
-- Choix de Claude (D-55) : le Chat de l'éclipse (Mythique) et l'Axolotl cosmique (Secret) gardent leur nom ; le chat a
-- la couronne solaire pour crinière, l'axolotl se dresse sur ses pattes, la queue relevée. Repère : x = côté,
-- y = hauteur, f = avant. Idées de départ : assets/plans/animaux_z18.luau.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local BLANC, LUNE, LUNE2, BLEU, NUIT, ETOILE, OR = c("#F6F8FF"), c("#C4CCE0"), c("#98A4C4"), c("#4AA8FF"), c("#26306A"), c("#FFF09A"), c("#FFC832")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Croissant de lune plat : arc de plaques dans le plan de normale nrm, ouvert vers dir
local function croissant(an, nom, o, nrm, dir, t, couleur)
	local u = dir.Unit
	local w = nrm:Cross(u).Unit
	local pts = {}
	for i = 0, 6 do
		local a = math.rad(50 + i * 260 / 6)
		table.insert(pts, o + (u * math.cos(a) + w * math.sin(a)) * t)
	end
	for i = 1, 6 do
		local d = (pts[i + 1] - pts[i]).Unit * t * 0.08
		local l = t * ({ 0.28, 0.48, 0.62, 0.62, 0.48, 0.28 })[i]
		A.plat(an, nom .. i, pts[i] - d, pts[i + 1] + d, l, t * (0.22 + (i % 2) * 0.08), couleur, nrm)
	end
end

-- Cratère rond sur une face de normale nrm
local function cratere(an, nom, o, nrm, t, bord, fond)
	local ref = math.abs(nrm.Y) > 0.9 and Vector3.zAxis or Vector3.yAxis
	local h = (ref - nrm * nrm:Dot(ref)).Unit
	A.plat(an, "Tache" .. nom, o - h * t * 0.5, o + h * t * 0.5, t, t * 0.2, bord, nrm)
	A.plat(an, "TacheFond" .. nom, o - h * t * 0.3, o + h * t * 0.3, t * 0.6, t * 0.32, fond, nrm)
end

-- 1. Tardigrade lunaire (Commun) : boudin dodu à huit pattes, ventouse ronde, cratères sur le dos
ajouter("TardigradeLunaire", 1, "Commun", function(an)
	local peau, peau2, peau3 = c("#5E74F0"), c("#4254D0"), c("#FF8CC0")
	for i, q in { { -2.1, 2.1, 2.6 }, { -0.8, 2.4, 3.2 }, { 0.6, 2.5, 3.3 }, { 1.9, 2.4, 2.9 } } do
		bloc(an, i == 2 and "Corps" or "Anneau" .. i, v(0, q[2], q[1]), q[3], q[3] * 0.92, 1.6, i % 2 == 0 and peau or peau2)
	end
	for _, s in COTES do
		for k, f in { 1.7, 0.4, -0.9, -2.2 } do
			chaine(an, "Patte" .. s[1] .. k, { v(s[2] * 1.0, 1.5, f), v(s[2] * 1.5, 0.35, f + 0.15) }, { 1.0, 0.8 }, { 1.0, 0.8 }, peau)
			for j = -1, 1, 2 do
				bloc(an, "Griffe" .. s[1] .. k .. (j + 2), v(s[2] * 1.45 + j * 0.2, 0.22, f + 0.45), 0.24, 0.36, 0.6, ETOILE, { cube = true })
			end
		end
	end
	local T = A.repere(v(0, 2.9, 3.0), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.5, 2.2, 1.8, peau)
	dans(an, "Museau", T, 0, -0.35, 1.1, 1.3, 1.2, 0.8, peau3)
	dans(an, "Bouche", T, 0, -0.35, 1.53, 0.7, 0.7, 0.14, c("#7A2E6A"), { cube = true })
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 0.95, -0.4, 0.92, 0.5, 0.36, 0.14, peau3, { cube = true })
	end
	A.yeux(an, T, 1.0, 0.35, 1.02, 0.6)
	for _, s in COTES do
		cratere(an, "F" .. s[1], v(s[2] * 1.68, 2.9, 0.6), Vector3.new(s[2], 0, 0), 1.1, NUIT, ETOILE)
		cratere(an, "G" .. s[1], v(s[2] * 1.63, 2.7, -0.9), Vector3.new(s[2], 0, 0), 0.7, NUIT, ETOILE)
	end
	for i, q in { { 0.4, 3.65, -0.7, 0.9 }, { -0.7, 3.85, 0.7, 0.7 }, { 0.6, 3.8, 1.4, 0.5 } } do
		cratere(an, i, v(q[1], q[2] + 0.12, q[3]), Vector3.yAxis, q[4], NUIT, BLEU)
	end
end)

-- 2. Chinchilla des cratères (Commun) : boule de poils gris bleu, oreilles rondes, une étoile entre les pattes
ajouter("ChinchillaDesCrateres", 2, "Commun", function(an)
	local poil, rose = c("#7E90BC"), c("#FFA8C0")
	bloc(an, "Corps", v(0, 2.7, -0.3), 4.0, 4.2, 4.2, poil)
	bloc(an, "Dos", v(0, 3.0, -0.9), 3.4, 4.2, 3.6, c("#62749E"))
	bloc(an, "Ventre", v(0, 2.2, 1.6), 3.0, 2.8, 0.8, BLANC)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.8, 1.4, 0), 1.1, 2.2, 2.6, poil)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.5, 0.25, 1.2), 0.9, 0.5, 2.2, rose)
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.4, 3.0, 1.4), v(s[2] * 0.8, 2.5, 2.4) }, { 0.8, 0.6 }, { 0.8, 0.6 }, poil)
		bloc(an, "Main" .. s[1], v(s[2] * 0.75, 2.4, 2.6), 0.55, 0.55, 0.55, rose)
		cratere(an, "F" .. s[1], v(s[2] * 2.05, 3.5, -0.6), Vector3.new(s[2], 0, 0), 1.0, NUIT, LUNE2)
	end
	A.etoile(an, "Etoile", v(0, 2.5, 2.9), Vector3.new(0, 0, -1), 1.6, OR)
	local T = A.repere(v(0, 5.1, 0.9), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.0, 2.5, 2.6, poil)
	dans(an, "Museau", T, 0, -0.5, 1.3, 1.7, 1.1, 0.7, BLANC)
	dans(an, "Nez", T, 0, -0.15, 1.68, 0.5, 0.35, 0.16, rose, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.5, 1.7, -0.5, 1.9, 2.2, 0.5, poil, { rot = rot(0, 0, s[2] * -18) })
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.5, 1.7, -0.2, 1.2, 1.5, 0.18, rose, { cube = true, rot = rot(0, 0, s[2] * -18) })
		for k = 0, 2 do
			dans(an, "Moustache" .. s[1] .. k, T, s[2] * 1.5, -0.3 - k * 0.25, 1.3, 1.8, 0.07, 0.07, BLANC, { cube = true, rot = rot(0, 0, s[2] * (14 - k * 14)) })
		end
	end
	A.yeux(an, T, 1.4, 0.2, 1.1, 0.75)
	local q = A.courbe(v(0, 1.4, -2.0), v(0, 0.8, -4.2), v(0, 3.4, -5.2), v(0, 4.6, -3.6), 5)
	chaine(an, "Queue", q, { 1.0, 1.4, 1.7, 1.8, 1.6, 1.2 }, { 1.0, 1.4, 1.7, 1.8, 1.6, 1.2 }, c("#62749E"))
	bloc(an, "QueueBout", q[6] + v(0, 0.3, 0.2), 1.3, 1.1, 1.3, BLANC)
end)

-- 3. Kangourou lunaire (Peu commun) : argenté, un petit dans la poche, croissant sur la cuisse
ajouter("KangourouLunaire", 3, "PeuCommun", function(an)
	local poil, rose = c("#7088E0"), c("#FF8CB0")
	chaine(an, "Corps", { v(0, 3.2, -0.6), v(0, 5.2, -0.1), v(0, 7.2, 0.6) }, { 3.2, 2.9, 2.3 }, { 3.2, 2.7, 2.1 }, poil)
	bloc(an, "Ventre", v(0, 4.2, 1.1), 2.2, 3.4, 1.0, BLANC)
	bloc(an, "Poche", v(0, 3.5, 1.6), 2.5, 1.5, 1.2, c("#4A5CB4"))
	-- le petit
	bloc(an, "Petit", v(0, 4.8, 1.9), 1.3, 1.2, 1.1, poil)
	bloc(an, "PetitMuseau", v(0, 4.65, 2.55), 0.7, 0.5, 0.4, BLANC, { cube = true })
	bloc(an, "NezPetit", v(0, 4.78, 2.78), 0.26, 0.2, 0.12, NUIT, { cube = true })
	for _, s in COTES do
		bloc(an, "OeilPetit" .. s[1], v(s[2] * 0.38, 5.0, 2.46), 0.26, 0.32, 0.14, A.NOIR, { cube = true })
		A.segment(an, "PetitOreille" .. s[1], v(s[2] * 0.4, 5.2, 1.8), v(s[2] * 0.75, 6.3, 1.6), 0.45, 0.25, poil, { cube = true })
		-- grandes pattes arrière
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.7, 2.8, -0.2), 1.5, 3.0, 3.2, poil, { rot = rot(-16) })
		chaine(an, "Jambe" .. s[1], { v(s[2] * 1.8, 1.8, 0.8), v(s[2] * 1.8, 0.7, -1.4) }, { 1.0, 0.8 }, { 1.0, 0.8 }, poil)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.8, 0.35, 0.4), 1.0, 0.7, 4.0, c("#4A5CB4"))
		croissant(an, "Lune" .. s[1], v(s[2] * 2.5, 3.0, -0.2), Vector3.new(s[2], 0, 0), v(0, 0.4, 1), 0.8, ETOILE)
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.2, 6.7, 0.8), v(s[2] * 1.6, 5.6, 1.6), v(s[2] * 1.2, 5.5, 2.8) }, { 0.8, 0.65, 0.5 }, { 0.8, 0.65, 0.5 }, poil)
		bloc(an, "Main" .. s[1], v(s[2] * 1.15, 5.45, 3.1), 0.6, 0.5, 0.7, c("#4A5CB4"))
	end
	chaine(an, "Queue", A.courbe(v(0, 3.4, -1.0), v(0, 1.8, -3.6), v(0, 0.2, -4.6), v(0, 0.6, -7.2), 5), A.degrade(1.9, 0.7, 5), A.degrade(1.9, 0.7, 5), poil)
	chaine(an, "Cou", { v(0, 6.8, 0.5), v(0, 8.8, 1.4) }, { 1.6, 1.3 }, { 1.6, 1.3 }, poil)
	local T = A.repere(v(0, 9.5, 1.9), -6)
	dans(an, "Tete", T, 0, 0, 0, 1.9, 1.8, 2.0, poil)
	chaine(an, "Museau", { p(T, 0, -0.2, 0.8), p(T, 0, -0.4, 2.2) }, { 1.4, 1.0 }, { 1.2, 0.9 }, BLANC)
	dans(an, "Nez", T, 0, -0.15, 2.25, 0.65, 0.45, 0.25, NUIT, { cube = true })
	for _, s in COTES do
		A.oreille(an, s, T, 0.6, 0.7, -0.4, 2.6, 1.0, poil, rose)
	end
	A.yeux(an, T, 0.95, 0.25, 0.85, 0.55)
end)

-- 4. Chien de l'espace (Peu commun) : combinaison blanche, casque à visière levée, sac à dos et fanion
ajouter("ChienDeLEspace", 4, "PeuCommun", function(an)
	local poil, poil2, orange = c("#D89048"), c("#FFF0D8"), c("#FF7A2A")
	bloc(an, "Corps", v(0, 4.6, -0.3), 3.4, 3.2, 5.8, BLANC)
	bloc(an, "Harnais", v(0, 4.6, 1.2), 3.65, 3.45, 0.8, orange, { cube = true })
	bloc(an, "Ceinture", v(0, 4.6, -2.0), 3.6, 3.4, 0.5, LUNE2, { cube = true })
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.15, 3.8, 1.9, BLANC, { ep = 1.2, couleurPied = orange })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.2, 4.2, -2.4, BLANC, { ep = 1.2, cuisse = 1.5, couleurPied = orange })
		bloc(an, "Ecusson" .. s[1], v(s[2] * 1.78, 4.9, -0.6), 0.2, 1.3, 1.3, BLEU, { cube = true })
		A.etoile(an, "EtoileFlanc" .. s[1], v(s[2] * 1.92, 4.9, -0.6), Vector3.new(s[2], 0, 0), 1.0, ETOILE)
	end
	-- sac à dos
	bloc(an, "Sac", v(0, 6.8, -1.0), 2.4, 1.8, 2.6, LUNE)
	bloc(an, "SacBande", v(0, 6.8, -1.0), 2.6, 0.5, 2.8, BLEU, { cube = true })
	for _, s in COTES do
		bloc(an, "Bonbonne" .. s[1], v(s[2] * 1.5, 6.6, -1.0), 0.8, 0.9, 2.4, orange)
	end
	for i, coul in { orange, OR, BLEU } do
		bloc(an, "Bouton" .. i, v(-0.9 + i * 0.45, 7.2, 0.35), 0.3, 0.3, 0.16, coul, { cube = true })
	end
	bloc(an, "DrapeauMat", v(0.8, 9.0, -1.9), 0.2, 4.0, 0.2, LUNE2, { cube = true })
	bloc(an, "Drapeau", v(0.8, 10.2, -2.9), 0.14, 1.4, 2.0, BLEU, { cube = true })
	for _, s in COTES do
		A.etoile(an, "EtoileDrapeau" .. s[1], v(0.8 + s[2] * 0.1, 10.2, -2.9), Vector3.new(s[2], 0, 0), 1.0, ETOILE)
	end
	chaine(an, "Queue", { v(0, 5.6, -2.9), v(0, 7.0, -4.2), v(0, 8.0, -3.9) }, { 0.9, 0.8, 0.5 }, { 0.9, 0.8, 0.5 }, poil)
	-- casque : collerette, coque ouverte devant, visière dorée relevée
	local T = A.repere(v(0, 7.4, 3.6), 0)
	bloc(an, "Cou", v(0, 5.9, 2.5), 2.2, 2.0, 2.0, BLANC)
	dans(an, "Collerette", T, 0, -1.6, -0.3, 3.5, 0.5, 3.3, orange, { cube = true })
	dans(an, "Tete", T, 0, 0, 0, 2.6, 2.4, 2.4, poil)
	dans(an, "CasqueDos", T, 0, 0.1, -1.35, 3.5, 3.4, 0.8, BLANC)
	dans(an, "CasqueHaut", T, 0, 1.75, -0.3, 3.4, 0.7, 2.6, BLANC)
	for _, s in COTES do
		dans(an, "CasqueCote" .. s[1], T, s[2] * 1.65, 0, -0.5, 0.5, 3.2, 1.7, BLANC)
		dans(an, "Ecouteur" .. s[1], T, s[2] * 1.95, 0, -0.5, 0.5, 1.2, 1.2, orange, { cube = true })
		-- oreilles tombantes, dehors
		A.segment(an, "Oreille" .. s[1], p(T, s[2] * 1.1, 0.9, 0.75), p(T, s[2] * 1.5, -1.0, 1.1), 0.5, 0.9, c("#A86428"), { cote = Vector3.xAxis })
	end
	dans(an, "EcranVisiere", T, 0, 2.2, 0.8, 3.0, 0.3, 1.5, OR, { cube = true, rot = rot(24) })
	dans(an, "Front", T, 0, 0.5, 1.15, 0.8, 1.5, 0.3, poil2, { cube = true })
	dans(an, "Museau", T, 0, -0.5, 1.6, 1.5, 1.1, 1.2, poil2)
	dans(an, "Nez", T, 0, -0.1, 2.2, 0.75, 0.5, 0.3, A.NOIR, { cube = true })
	dans(an, "Langue", T, 0.2, -1.15, 1.8, 0.6, 0.6, 0.2, c("#FF6A8A"), { cube = true })
	A.yeux(an, T, 0.8, 0.25, 1.45, 0.55)
end)

-- 5. Grue lunaire (Rare) : elle danse sur une patte, ailes levées blanches à pointes bleu nuit, couronne d'or
ajouter("GrueLunaire", 5, "Rare", function(an)
	local patte, rouge = c("#5A6490"), c("#FF4A5A")
	bloc(an, "Corps", v(0, 8.0, -0.3), 2.5, 2.4, 4.6, BLANC, { rot = rot(18) })
	bloc(an, "Poitrine", v(0, 8.5, 1.4), 2.2, 2.4, 1.6, BLANC, { rot = rot(18) })
	for i = -2, 2 do
		A.segment(an, "PlumeQueue" .. (i + 3), v(i * 0.3, 7.6, -1.8), v(i * 0.75, 5.8 - math.abs(i) * 0.2, -4.2 + math.abs(i) * 0.3), 0.75, 0.22 + (i % 2) * 0.12, i % 2 == 0 and NUIT or BLEU, { cube = true })
	end
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 0.6, 6.7, 0), 1.1, 1.8, 1.3, BLANC)
		A.aileOuverte(an, s, v(s[2] * 1.0, 8.9, 0.2), v(s[2] * 4.6, 12.4, -0.4), Vector3.new(0, 0.2, 1), 9, Vector3.new(s[2] * 0.2, -0.9, 0.2), Vector3.new(s[2] * 0.75, 1, 0), 3.0, 4.8, 0.95, 0.14, BLANC, { NUIT, c("#3A4A9A") }, { BLANC, c("#DCE6FF") })
	end
	-- patte d'appui droite, patte gauche repliée
	chaine(an, "PatteG", { v(-0.6, 6.0, 0), v(-0.6, 3.2, 0.1), v(-0.6, 0.3, 0) }, { 0.5, 0.45, 0.4 }, { 0.5, 0.45, 0.4 }, patte)
	chaine(an, "PatteD", { v(0.6, 6.0, 0), v(0.6, 4.6, 2.2), v(0.6, 2.4, 1.4) }, { 0.5, 0.45, 0.4 }, { 0.5, 0.45, 0.4 }, patte)
	for j = -1, 1 do
		A.segment(an, "SerreG" .. (j + 2), v(-0.6, 0.18, -0.1), v(-0.6 + j * 0.6, 0.15, 1.3), 0.3, 0.28, patte, { cube = true })
		A.segment(an, "SerreD" .. (j + 2), v(0.6, 2.5, 1.5), v(0.6 + j * 0.4, 1.4, 1.5), 0.28, 0.26, patte, { cube = true })
	end
	local q = A.courbe(v(0, 9.2, 1.8), v(0, 10.6, 4.6), v(0, 12.4, 1.4), v(0, 14.2, 2.6), 5)
	chaine(an, "Cou", q, A.degrade(1.3, 0.85, 5), A.degrade(1.3, 0.85, 5), BLANC)
	bloc(an, "Collier", v(0, 10.4, 3.1), 1.35, 0.5, 1.35, OR, { cube = true })
	local T = A.repere(v(0, 14.8, 2.9), 4)
	dans(an, "Tete", T, 0, 0, 0, 1.3, 1.2, 1.7, BLANC)
	dans(an, "Calotte", T, 0, 0.6, 0, 1.0, 0.4, 1.3, rouge, { cube = true })
	chaine(an, "Bec", { p(T, 0, -0.05, 0.7), p(T, 0, -0.1, 2.0), p(T, 0, -0.15, 3.2) }, { 0.55, 0.4, 0.22 }, { 0.5, 0.36, 0.2 }, c("#FFB84A"))
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 0.62, -0.1, 0, 0.14, 0.6, 1.2, NUIT, { cube = true })
	end
	A.regard(an, T, 0.62, 0.12, 0.65, 0.42, ETOILE)
	croissant(an, "Lune", p(T, 0, 1.6, -0.1), T.LookVector, Vector3.yAxis, 0.65, OR)
end)

-- 6. Lama des étoiles (Rare) : toison bleutée en boucles, tapis étoilé et pompons
ajouter("LamaDesEtoiles", 6, "Rare", function(an)
	local laine, laine2, peau, sabot, rose = c("#DCE4FF"), c("#B4C4F4"), c("#8A98D0"), c("#3A4684"), c("#FF5AA8")
	bloc(an, "Corps", v(0, 6.2, -0.4), 4.0, 3.6, 6.4, laine)
	for i, q in { { -1.6, 5.2, 1.8 }, { 1.6, 5.3, 1.7 }, { -1.7, 5.1, -0.4 }, { 1.7, 5.2, -0.5 }, { -1.6, 5.3, -2.5 }, { 1.6, 5.2, -2.6 }, { 0, 6.4, -3.4 }, { 0, 6.4, 2.6 } } do
		bloc(an, "Boucle" .. i, v(q[1], q[2], q[3]), 1.9, 1.9 + (i % 3) * 0.14, 1.9, i % 2 == 0 and laine2 or laine)
	end
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.3, 4.8, 1.9, peau, { ep = 1.0, sabot = true, couleurPied = sabot })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.3, 4.9, -2.7, peau, { ep = 1.0, cuisse = 1.6, sabot = true, couleurPied = sabot })
		-- tapis
		bloc(an, "Tapis" .. s[1], v(s[2] * 2.35, 6.4, -0.4), 0.5, 2.6, 3.6, NUIT, { cube = true })
		bloc(an, "TapisBord" .. s[1], v(s[2] * 2.4, 5.1, -0.4), 0.55, 0.4, 3.7, rose, { cube = true })
		A.etoile(an, "Etoile" .. s[1], v(s[2] * 2.66, 6.5, -0.4), Vector3.new(s[2], 0, 0), 1.7, ETOILE)
		for k = -1, 1, 2 do
			A.etoile(an, "EtoileB" .. s[1] .. (k + 2), v(s[2] * 2.64, 6.2 + k * 0.5, -0.4 + k * 1.2), Vector3.new(s[2], 0, 0), 0.9, BLEU, true)
		end
		for k = 0, 2 do
			bloc(an, "Pompon" .. s[1] .. k, v(s[2] * 2.4, 4.6, -1.8 + k * 1.4), 0.6, 0.7, 0.6, k == 1 and OR or rose, { cube = true })
		end
	end
	bloc(an, "TapisDos", v(0, 8.0, -0.4), 4.5, 0.6, 3.6, NUIT, { cube = true })
	bloc(an, "Queue", v(0, 7.0, -4.3), 1.2, 1.6, 1.2, laine2)
	chaine(an, "Cou", { v(0, 7.2, 2.2), v(0, 9.6, 3.0), v(0, 11.6, 3.2) }, { 2.6, 2.2, 1.9 }, { 2.6, 2.2, 1.9 }, laine)
	bloc(an, "Collier", v(0, 9.0, 2.85), 2.7, 0.5, 2.7, rose, { cube = true })
	bloc(an, "Clochette", v(0, 8.5, 4.3), 0.8, 0.9, 0.7, OR, { cube = true })
	local T = A.repere(v(0, 12.4, 3.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.2, 2.0, 2.2, laine)
	dans(an, "Toupet", T, 0, 1.2, 0.1, 2.0, 1.2, 1.9, laine2)
	dans(an, "Museau", T, 0, -0.3, 1.6, 1.5, 1.2, 1.5, peau)
	dans(an, "Nez", T, 0, 0.05, 2.35, 0.7, 0.4, 0.16, sabot, { cube = true })
	dans(an, "Bouche", T, 0, -0.5, 2.36, 0.9, 0.12, 0.1, sabot, { cube = true })
	for _, s in COTES do
		A.oreille(an, s, T, 0.75, 1.1, -0.5, 2.0, 0.8, laine, rose)
		dans(an, "PomponOreille" .. s[1], T, s[2] * 1.35, 0.6, -0.4, 0.6, 0.7, 0.6, s[2] < 0 and OR or rose, { cube = true })
	end
	A.yeux(an, T, 1.06, 0.2, 1.1, 0.6)
end)

-- 7. Méduse de lune (Épique) : ombrelle en dôme marquée de croissants, longs bras dentelés
ajouter("MeduseDeLune", 7, "Epique", function(an)
	local dome, dome2, rose, violet = c("#5AB4FF"), c("#8AD4FF"), c("#FF7AD0"), c("#7A6AF0")
	bloc(an, "Corps", v(0, 13.0, 0), 9.0, 3.4, 9.0, dome)
	bloc(an, "DomeHaut", v(0, 15.0, 0), 7.2, 2.2, 7.2, dome2)
	bloc(an, "DomeSommet", v(0, 16.4, 0), 4.6, 1.4, 4.6, BLANC)
	bloc(an, "DomeBord", v(0, 11.4, 0), 10.0, 1.1, 10.0, violet)
	bloc(an, "DomeDessous", v(0, 10.7, 0), 7.6, 0.8, 7.6, rose)
	-- festons du bord
	for i = 0, 15 do
		local cote, k = math.floor(i / 4), i % 4 - 1.5
		local o = ({ v(k * 2.3, 10.6, 4.7), v(4.7, 10.6, k * 2.3), v(k * 2.3, 10.6, -4.7), v(-4.7, 10.6, k * 2.3) })[cote + 1]
		bloc(an, "Feston" .. i, o, 1.5, 1.1 + (i % 2) * 0.3, 1.5, i % 2 == 0 and dome2 or rose)
	end
	-- croissants sur les quatre faces
	for i, n in { Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(-1, 0, 0) } do
		if i > 1 then
			croissant(an, "Lune" .. i, v(0, 13.2, 0) + n * 4.55, n, Vector3.new(0, 1, 0) + n:Cross(Vector3.yAxis) * 0.5, 1.0, ETOILE)
		end
	end
	-- visage devant
	for _, s in COTES do
		bloc(an, "Oeil" .. s[1], v(s[2] * 1.9, 13.0, 4.5), 1.3, 1.6, 0.4, A.NOIR, { cube = true })
		bloc(an, "Reflet" .. s[1], v(s[2] * 1.9 - 0.25, 13.4, 4.72), 0.5, 0.5, 0.16, A.BLANC, { cube = true })
		bloc(an, "Joue" .. s[1], v(s[2] * 3.1, 12.2, 4.5), 0.9, 0.5, 0.3, rose, { cube = true })
	end
	bloc(an, "Bouche", v(0, 12.2, 4.5), 1.1, 0.5, 0.3, c("#26306A"), { cube = true })
	bloc(an, "Langue", v(0, 12.08, 4.64), 0.6, 0.24, 0.16, rose, { cube = true })
	for i, q in { { 1.6, 16.1, 1.4 }, { -1.5, 16.2, -1.2 }, { 2.9, 15.4, -2.2 }, { -2.8, 15.3, 2.4 } } do
		A.etoile(an, "Etoile" .. i, v(q[1], i < 3 and 17.15 or 16.15, q[3]), Vector3.yAxis, 0.9, ETOILE, true)
	end
	-- quatre bras dentelés au centre
	for i, a in { 45, 135, 225, 315 } do
		local d = v(math.sin(math.rad(a)), 0, math.cos(math.rad(a)))
		local w = d:Cross(Vector3.yAxis)
		local q = A.courbe(v(0, 10.6, 0) + d * 1.6, v(0, 7.8, 0) + d * 0.6 + w * 1.4, v(0, 5.0, 0) + d * 2.8 - w * 1.4, v(0, 2.0, 0) + d * 1.8, 6)
		for k = 1, 6 do
			local l = 1.8 - k * 0.18
			A.segment(an, "Ruban" .. i .. "n" .. k, q[k], q[k + 1], l * (k % 2 == 0 and 1.3 or 0.9), 0.5 + (k % 2) * 0.12, k % 2 == 0 and rose or BLANC, { cote = w, rab = 0.12, cube = true })
		end
	end
	-- huit longs tentacules fins
	for i = 0, 7 do
		local a = math.rad(i * 45 + 22)
		local d = v(math.sin(a), 0, math.cos(a))
		local w = d:Cross(Vector3.yAxis)
		local bas = 0.3 + (i % 3) * 1.5
		local q = A.courbe(v(0, 11.0, 0) + d * 3.9, v(0, 8.0, 0) + d * 4.8 + w * 1.2, v(0, 4.6, 0) + d * 3.0 - w * 1.4, v(0, bas, 0) + d * 4.2, 6)
		chaine(an, "Tentacule" .. i, q, A.degrade(0.82, 0.44, 6), A.degrade(0.78, 0.5, 6), i % 2 == 0 and violet or dome2)
		A.segment(an, "TentaculeBout" .. i, q[7] + v(0, 0.3, 0), q[7] - v(0, 0.28, 0), 0.75, 0.75, i % 2 == 0 and ETOILE or rose, { cube = true })
	end
end)

-- 8. Chat de l'éclipse (Mythique) : grand chat noir assis, la couronne du soleil éclipsé pour crinière
ajouter("ChatDeLEclipse", 8, "Mythique", function(an)
	local noir, noir2, feu1, feu2, feu3 = c("#241C3C"), c("#3A2E5E"), c("#FF7A1E"), c("#FFB82E"), c("#FFE86A")
	-- assis : croupe au sol, buste dressé
	chaine(an, "Corps", { v(0, 3.0, -2.6), v(0, 6.0, -0.8), v(0, 9.4, 1.2) }, { 5.6, 5.0, 4.0 }, { 5.0, 4.6, 3.6 }, noir)
	bloc(an, "Poitrail", v(0, 8.2, 2.2), 3.4, 4.6, 2.2, noir2)
	for _, s in COTES do
		local x = s[2]
		bloc(an, "Cuisse" .. s[1], v(x * 2.6, 2.6, -1.4), 2.2, 4.4, 5.0, noir)
		bloc(an, "PiedAr" .. s[1], v(x * 2.6, 0.5, 1.4), 1.7, 1.0, 2.6, noir2)
		chaine(an, "Bras" .. s[1], { v(x * 1.6, 8.2, 1.8), v(x * 1.5, 4.4, 2.8), v(x * 1.5, 0.8, 3.2) }, { 2.0, 1.5, 1.4 }, { 2.2, 1.6, 1.4 }, noir)
		bloc(an, "Main" .. s[1], v(x * 1.5, 0.5, 3.7), 1.7, 1.0, 2.0, noir2)
		for j = -1, 1 do
			bloc(an, "Griffe" .. s[1] .. (j + 2), v(x * 1.5 + j * 0.45, 0.25, 4.75), 0.24, 0.34, 0.36, feu3, { cube = true })
		end
		-- soleil éclipsé sur la cuisse
		A.anneau(an, "LuneCuisse" .. s[1], v(x * 3.75, 3.0, -1.4), Vector3.new(x, 0, 0), 1.0, 0.36, 0.2, 10, { feu2, feu3 })
		A.zigzag(an, "FissureBras" .. s[1], { v(x * 2.5, 7.6, 2.2), v(x * 2.45, 6.4, 1.8), v(x * 2.35, 6.0, 2.8), v(x * 2.3, 4.6, 2.4) }, 0.34, 0.24, feu1, Vector3.xAxis, 0.2)
	end
	-- queue enroulée devant les pattes, bout en flamme
	local q = A.courbe(v(0, 1.6, -4.4), v(5.4, 1.0, -6.0), v(6.6, 1.0, 1.8), v(3.4, 1.4, 4.6), 8)
	chaine(an, "Queue", q, A.degrade(1.6, 1.1, 8), A.degrade(1.6, 1.1, 8), noir)
	A.flamme(an, "CouronneQueue", q[9], v(-0.5, 0.9, 0.4), 2.6, 1.5, { feu1, feu2, feu3 })
	chaine(an, "Cou", { v(0, 9.8, 1.4), v(0, 11.8, 2.4) }, { 3.4, 3.0 }, { 3.4, 3.0 }, noir)
	local T = A.repere(v(0, 13.2, 3.2), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 3.8, 3.6, noir)
	dans(an, "Museau", T, 0, -0.85, 2.0, 2.2, 1.4, 1.0, noir2)
	dans(an, "Nez", T, 0, -0.35, 2.55, 0.7, 0.45, 0.2, feu1, { cube = true })
	dans(an, "Bouche", T, 0, -1.05, 2.53, 0.9, 0.12, 0.1, feu2, { cube = true })
	for _, s in COTES do
		A.oreille(an, s, T, 1.35, 1.6, 0.3, 2.4, 1.9, noir, feu1)
		dans(an, "Croc" .. s[1], T, s[2] * 0.6, -1.55, 2.35, 0.26, 0.6, 0.26, A.BLANC, { cube = true })
		dans(an, "Oeil" .. s[1], T, s[2] * 1.15, 0.35, 1.78, 1.2, 1.0, 0.3, feu2, { cube = true })
		dans(an, "Pupille" .. s[1], T, s[2] * 1.15, 0.35, 1.93, 0.3, 0.9, 0.16, A.NOIR, { cube = true })
		dans(an, "Reflet" .. s[1], T, s[2] * 1.15 - 0.25, 0.6, 2.0, 0.24, 0.24, 0.12, A.BLANC, { cube = true })
		for k = 0, 2 do
			dans(an, "Moustache" .. s[1] .. k, T, s[2] * 2.2, -0.6 - k * 0.35, 1.9, 2.4, 0.1, 0.1, feu3, { cube = true, rot = rot(0, 0, s[2] * (14 - k * 14)) })
		end
	end
	croissant(an, "Lune", p(T, 0, 1.25, 1.85), T.LookVector, Vector3.yAxis, 0.45, feu3)
	-- couronne solaire : deux rangs de rayons autour de la tête
	local centre = p(T, 0, -0.2, -1.3)
	local dr, ha, av = T.RightVector, T.UpVector, T.LookVector
	for i = 1, 14 do
		local a = (i - 0.5) / 14 * 2 * math.pi
		local d = dr * math.cos(a) + ha * math.sin(a)
		local long = i % 2 == 0 and 5.6 or 4.5
		local o = centre - av * (i % 2) * 0.5
		A.flamme(an, "Couronne" .. i, o + d * 1.5, d, long, 1.75, { feu1, feu2, feu3 })
	end
	for i = 1, 12 do
		local a = i / 12 * 2 * math.pi
		local d = dr * math.cos(a) + ha * math.sin(a)
		A.segment(an, "CouronneB" .. i, centre + av * 0.9 + d * 1.6, centre + av * 0.7 + d * 3.3, 1.2, 0.7 + (i % 2) * 0.16, i % 2 == 0 and feu3 or feu2, { cote = d:Cross(av), cube = true })
	end
end)

-- 9. Axolotl cosmique (Secret) : dressé sur ses pattes, bleu nuit semé d'étoiles, six branchies en plumes de nébuleuse
ajouter("AxolotlCosmique", 0, "Secret", function(an)
	local peau, peau2, rose, violet, cyan, ventre = c("#3C3AA8"), c("#2A2680"), c("#FF58C0"), c("#A048F0"), c("#48E0FF"), c("#FFB4E4")
	chaine(an, "Corps", { v(0, 5.0, -5.6), v(0, 5.8, -1.8), v(0, 8.0, 2.0) }, { 5.4, 6.4, 6.0 }, { 5.0, 5.6, 5.4 }, peau)
	A.segment(an, "Ventre", v(0, 3.0, -4.2), v(0, 4.2, 1.2), 4.4, 1.6, ventre)
	for _, s in COTES do
		local x = s[2]
		for k, l in { { 1.8, 6.4, 3.0 }, { -4.2, 4.8, -3.2 } } do
			chaine(an, "Patte" .. s[1] .. k, { v(x * 2.6, l[2], l[1]), v(x * 4.4, l[2] * 0.6, l[1] + 0.3), v(x * 4.6, 0.8, l[3] + 0.4) }, { 2.4, 2.0, 1.7 }, { 2.4, 2.0, 1.7 }, peau)
			bloc(an, "Pied" .. s[1] .. k, v(x * 4.6, 0.5, l[3] + 0.8), 2.2, 1.0, 2.2, peau2)
			for j = 0, 3 do
				A.segment(an, "Doigt" .. s[1] .. k .. j, v(x * 4.6 + (j - 1.5) * 0.5, 0.4, l[3] + 1.5), v(x * 4.6 + (j - 1.5) * 1.0, 0.3, l[3] + 3.1), 0.6, 0.5 + (j % 2) * 0.1, j % 2 == 0 and rose or cyan, { cube = true })
			end
		end
		-- constellation sur le flanc
		local et = { v(x * 3.3, 8.2, 0.8), v(x * 3.45, 6.8, -0.6), v(x * 3.45, 7.6, -2.2), v(x * 3.2, 5.8, -3.4), v(x * 3.0, 6.6, -4.8) }
		for i, o in et do
			A.etoile(an, "Etoile" .. s[1] .. i, o, Vector3.new(x, 0, 0), i % 2 == 0 and 1.1 or 1.5, i % 2 == 0 and cyan or ETOILE)
			if et[i + 1] then
				A.segment(an, "EtoileTrait" .. s[1] .. i, o, et[i + 1], 0.16, 0.3, BLANC, { cube = true })
			end
		end
	end
	-- queue relevée en arc, nageoire au-dessus et au-dessous
	local q = A.courbe(v(0, 5.1, -5.0), v(0, 3.6, -13.6), v(0, 9.6, -16.6), v(0, 16.0, -12.4), 8)
	chaine(an, "Queue", q, A.degrade(4.4, 1.1, 8), A.degrade(4.4, 1.4, 8), peau)
	for i = 2, 8 do
		local d = (q[i + 1] - q[i]).Unit
		local n = d:Cross(Vector3.xAxis)
		local m = (q[i] + q[i + 1]) / 2
		local l = 3.4 - math.abs(i - 5) * 0.3
		for k, sg in { 1, -1 } do
			A.segment(an, "Nageoire" .. i .. k, m, m + n * sg * l, 0.5 + (i % 2) * 0.14, 2.9, k == 1 and (i % 2 == 0 and violet or rose) or (i % 2 == 0 and cyan or violet), { cube = true })
		end
	end
	-- crête dorsale
	for i, k in { { 10.4, 0.4, 1.6 }, { 9.4, -1.4, 2.0 }, { 8.8, -3.2, 2.0 }, { 8.0, -5.0, 2.0 } } do
		A.segment(an, "Crete" .. i, v(0, k[1] - 1.2, k[2]), v(0, k[1] + k[3] * 0.7, k[2] - 0.8), 0.5 + (i % 2) * 0.14, 2.2, i % 2 == 0 and rose or violet, { cube = true })
	end
	chaine(an, "Cou", { v(0, 8.4, 2.2), v(0, 10.4, 4.6) }, { 5.4, 5.2 }, { 5.0, 4.6 }, peau)
	local T = A.repere(v(0, 11.8, 6.4), -2)
	dans(an, "Tete", T, 0, 0, 0, 8.2, 5.4, 5.6, peau)
	dans(an, "Museau", T, 0, -0.7, 2.9, 7.2, 3.6, 1.4, peau)
	dans(an, "Menton", T, 0, -2.3, 0.6, 6.6, 1.4, 5.4, ventre)
	dans(an, "Bouche", T, 0, -1.5, 3.62, 4.6, 0.24, 0.2, peau2, { cube = true })
	for _, s in COTES do
		local x = s[2]
		dans(an, "BoucheCoin" .. s[1], T, x * 2.5, -1.25, 3.62, 0.8, 0.24, 0.26, peau2, { cube = true, rot = rot(0, 0, x * 40) })
		dans(an, "Joue" .. s[1], T, x * 2.9, -0.7, 3.62, 1.1, 0.6, 0.2, rose, { cube = true })
		dans(an, "Oeil" .. s[1], T, x * 3.2, 0.9, 2.5, 1.7, 1.8, 1.0, A.NOIR, { cube = true })
		dans(an, "Reflet" .. s[1], T, x * 3.2 - 0.25, 1.35, 3.05, 0.7, 0.7, 0.2, A.BLANC, { cube = true })
		dans(an, "RefletB" .. s[1], T, x * 3.2 + 0.4, 0.5, 3.03, 0.36, 0.36, 0.16, cyan, { cube = true })
		-- trois branchies : tige, barbes de part et d'autre, étoile au bout
		for k, g in { { 64, 7.6 }, { 28, 8.2 }, { -8, 7.0 } } do
			local a = math.rad(g[1])
			local d = (T.RightVector * x * math.cos(a) + T.UpVector * math.sin(a) - T.LookVector * 0.45).Unit
			local o = p(T, x * 3.4, 0.6 + (2 - k) * 1.2, -1.2)
			local n = T.LookVector
			local lat = d:Cross(n).Unit
			local coul = ({ rose, violet, cyan })[k]
			chaine(an, "Branchie" .. s[1] .. k, { o, o + d * g[2] * 0.5, o + d * g[2] }, { 1.3, 1.0, 0.6 }, { 1.3, 1.0, 0.6 }, coul)
			for j = 1, 5 do
				local b = o + d * g[2] * (0.14 + j * 0.155)
				local l = 2.1 - j * 0.2
				for m, sg in { 1, -1 } do
					A.segment(an, "BranchiePlume" .. s[1] .. k .. j .. m, b, b + (lat * sg + d * 0.7).Unit * l, 0.7, 0.4 + (j % 2) * 0.14, j % 2 == 0 and ventre or coul, { cote = (lat * sg + d * 0.7):Cross(n), cube = true })
				end
			end
			A.etoile(an, "EtoileBranchie" .. s[1] .. k, o + d * (g[2] + 0.5), n, 1.7, ETOILE)
		end
	end
	-- étoiles sur le front et le dos
	A.etoile(an, "EtoileFront", p(T, 0, 1.4, 2.85), T.LookVector, 1.8, ETOILE)
	for i, e in { { -1.6, 2.75, 0.8 }, { 1.4, 2.75, -0.6 }, { 0.2, 2.75, 1.2 } } do
		A.etoile(an, "EtoileTete" .. i, p(T, e[1], e[2], e[3]), T.UpVector, 0.9, i == 2 and cyan or ETOILE, true)
	end
end)

if _G.AnimVers then
	return A.zone(18, ANIMAUX, _G.AnimVers)
end
return A.zone(18, ANIMAUX)
