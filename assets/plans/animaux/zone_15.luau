--!nocheck
-- Animaux de la zone 15 (Forêt enchantée), anatomie naturelle, même style que zone_14.luau (T-410, 2026-12-17). Après
-- 00_outils.luau. Remplace les modèles de la zone 15 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52), plumes (D-53).
-- Rang 8 choisi par Claude (D-55) : Renard à neuf queues (à la place du Renard à trois queues) ; le Secret reste la
-- Tortue arbre-monde, avec un arbre bien plus grand qu'elle. Repère : x = côté, y = hauteur, f = avant.
-- Idées de départ : assets/plans/animaux_z15.luau.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local MOUSSE, MOUSSE2, MOUSSE3 = c("#4FB858"), c("#349044"), c("#86DC6A")
local CHAMPI, TURQ, LUC, BOIS, CREME = c("#FF4FB0"), c("#28D0C0"), c("#E6FF5A"), c("#7A4E2C"), c("#FFF2DC")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Champignon planté en o : pied de hauteur h, chapeau de largeur l en deux étages, points clairs
local function champi(an, nom, o, h, l, couleur)
	bloc(an, nom .. "Pied", o + v(0, h * 0.4, 0), l * 0.3, h * 1.1, l * 0.3, CREME, { cube = true })
	bloc(an, nom .. "Bas", o + v(0, h + l * 0.1, 0), l, l * 0.3, l, couleur, { cube = true })
	bloc(an, nom .. "Haut", o + v(0, h + l * 0.34, 0), l * 0.66, l * 0.28, l * 0.66, couleur, { cube = true })
	for i, q in { { 0.36, 0.1, 0.1 }, { -0.34, -0.2, 0.1 }, { 0.05, 0.36, 0.1 }, { 0, 0, 0.36 } } do
		bloc(an, "ChampiPoint" .. nom .. i, o + v(q[1] * l, h + l * (0.16 + q[3]), q[2] * l), l * 0.22, l * 0.2, l * 0.22, A.BLANC, { cube = true })
	end
end

-- 1. Souris des mousses (Commun) : dos couvert de mousse, grandes oreilles, un champignon lui pousse dessus
ajouter("SourisDesMousses", 1, "Commun", function(an)
	local poil, clair, rose = c("#9A7A5A"), c("#E8D2B4"), c("#FF9CB4")
	bloc(an, "Corps", v(0, 2.1, -0.4), 2.8, 2.6, 3.6, poil, { rot = rot(6) })
	bloc(an, "Ventre", v(0, 1.2, 0.6), 2.2, 1.2, 2.2, clair)
	bloc(an, "Mousse1", v(0, 3.35, -0.7), 2.4, 0.6, 2.8, MOUSSE)
	bloc(an, "Mousse2", v(0.7, 3.0, -1.6), 1.6, 0.9, 1.4, MOUSSE2)
	bloc(an, "Mousse3", v(-0.9, 3.0, 0.1), 1.4, 0.8, 1.3, MOUSSE3)
	local T = A.repere(v(0, 2.6, 1.9), -8)
	dans(an, "Tete", T, 0, 0, 0, 2.1, 1.9, 2.0, poil)
	chaine(an, "Museau", { p(T, 0, -0.25, 0.7), p(T, 0, -0.4, 1.7) }, { 1.2, 0.65 }, { 1.0, 0.6 }, clair)
	dans(an, "Nez", T, 0, -0.3, 1.8, 0.45, 0.4, 0.3, rose, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.25, 1.2, -0.5, 1.6, 1.6, 0.4, poil, { rot = rot(0, 0, s[2] * -20) })
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.25, 1.2, -0.25, 1.05, 1.05, 0.16, rose, { cube = true, rot = rot(0, 0, s[2] * -20) })
		dans(an, "Moustache" .. s[1], T, s[2] * 0.95, -0.35, 1.1, 1.1, 0.07, 0.07, CREME, { cube = true, rot = rot(0, 0, s[2] * 10) })
		chaine(an, "Bras" .. s[1], { v(s[2] * 0.8, 1.5, 1.3), v(s[2] * 0.7, 0.5, 1.8) }, { 0.55, 0.45 }, { 0.55, 0.45 }, poil)
		bloc(an, "Main" .. s[1], v(s[2] * 0.7, 0.2, 2.0), 0.55, 0.4, 0.7, rose)
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.2, 1.1, -1.0), 1.0, 1.8, 2.0, poil)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.2, 0.2, -0.2), 0.7, 0.4, 1.7, rose)
	end
	A.yeux(an, T, 1.0, 0.25, 0.7, 0.5)
	chaine(an, "Queue", A.courbe(v(0, 1.2, -2.0), v(0, 0.2, -3.4), v(1.0, 0.4, -4.6), v(0.4, 1.8, -5.0), 4), A.degrade(0.42, 0.24, 4), A.degrade(0.42, 0.24, 4), rose)
	champi(an, "Champi", v(-0.2, 3.5, -0.9), 0.9, 1.7, CHAMPI)
end)

-- 2. Luciole géante (Commun) : abdomen jaune annelé, élytres ouverts, ailes turquoise
ajouter("LucioleGeante", 2, "Commun", function(an)
	local noir, col, elytre = c("#3A3050"), c("#FF6A3A"), c("#1E7A5A")
	bloc(an, "Corps", v(0, 2.6, 0.6), 2.2, 1.8, 2.2, noir)
	bloc(an, "Collier", v(0, 2.8, 1.9), 2.4, 1.6, 0.8, col)
	for i, q in { { 2.3, 2.0 }, { 2.5, 2.2 }, { 2.3, 2.0 }, { 1.7, 1.5 } } do
		local o = v(0, 2.6 - i * 0.16, 0.1 - i * 0.95)
		bloc(an, "Abdomen" .. i, o, q[1], q[2], 0.95, LUC)
		if i < 4 then
			bloc(an, "Bande" .. i, o + v(0, 0.05, -0.48), q[1] * 0.9, q[2] * 0.92, 0.28, noir, { cube = true })
		end
	end
	local T = A.repere(v(0, 2.8, 2.8), -6)
	dans(an, "Tete", T, 0, 0, 0, 1.7, 1.4, 1.2, noir)
	dans(an, "Bouche", T, 0, -0.35, 0.62, 0.6, 0.14, 0.1, col, { cube = true })
	for _, s in COTES do
		dans(an, "OeilBlanc" .. s[1], T, s[2] * 0.62, 0.15, 0.45, 0.85, 0.95, 0.55, A.BLANC, { cube = true })
		dans(an, "Pupille" .. s[1], T, s[2] * 0.6, 0.12, 0.74, 0.48, 0.6, 0.14, A.NOIR, { cube = true })
		dans(an, "Reflet" .. s[1], T, s[2] * 0.52, 0.28, 0.83, 0.18, 0.18, 0.08, A.BLANC, { cube = true })
		chaine(an, "Antenne" .. s[1], { p(T, s[2] * 0.4, 0.6, 0.3), p(T, s[2] * 0.9, 1.8, 0.7), p(T, s[2] * 1.5, 2.3, 1.4) }, { 0.22, 0.2, 0.18 }, { 0.22, 0.2, 0.18 }, noir)
		dans(an, "AntenneBout" .. s[1], T, s[2] * 1.55, 2.35, 1.5, 0.5, 0.5, 0.5, LUC, { cube = true })
		-- élytre soulevé et aile au-dessous
		A.segment(an, "Elytre" .. s[1], v(s[2] * 0.7, 3.5, 1.3), v(s[2] * 2.6, 4.9, -2.0), 1.7, 0.35, elytre, { cote = Vector3.new(s[2] * 0.8, -0.2, -0.5).Unit })
		A.segment(an, "Aile" .. s[1], v(s[2] * 0.8, 3.2, 0.6), v(s[2] * 4.2, 3.7, -2.4), 1.8, 0.14, TURQ, { cote = Vector3.new(0.6 * s[2], 0, -0.8), cube = true })
		for k, f in { 1.5, 0.5, -0.5 } do
			chaine(an, "Patte" .. s[1] .. k, { v(s[2] * 0.9, 2.1, f), v(s[2] * 2.0, 1.9, f + (1 - k) * -0.5), v(s[2] * 2.2, 0.1, f + (2 - k) * 0.6) }, { 0.36, 0.32, 0.24 }, { 0.36, 0.32, 0.24 }, noir)
		end
	end
end)

-- 3. Crapaud champignon (Peu commun) : un grand champignon rose lui sert de chapeau
ajouter("CrapaudChampignon", 3, "PeuCommun", function(an)
	local sombre = c("#5E7A2A")
	local T = A.batracien(an, { peau = c("#8AA83A"), sombre = sombre, ventre = c("#F0E4B0"), bouche = c("#3E4A1C"), iris = c("#FFB830") })
	for i, q in { { -1.2, 3.3, -1.2 }, { 0.9, 3.2, -1.5 }, { 0, 3.0, -2.3 }, { 1.4, 3.5, -0.4 } } do
		bloc(an, "Verrue" .. i, v(q[1], q[2], q[3]), 0.6, 0.4, 0.6, sombre, { cube = true, rot = rot(14) })
	end
	champi(an, "Champi", p(T, 0, 0.8, -0.4), 1.7, 4.2, CHAMPI)
	champi(an, "PetitChampi", v(-1.6, 3.1, -1.9), 0.6, 1.2, TURQ)
end)

-- 4. Raton lanterne (Peu commun) : debout, il lève une lanterne pleine de lucioles
ajouter("RatonLanterne", 4, "PeuCommun", function(an)
	local gris, clair, noir = c("#8C8C9C"), c("#E6E6EE"), c("#2C2A38")
	bloc(an, "Corps", v(0, 4.0, -0.2), 3.2, 4.4, 2.8, gris)
	bloc(an, "Ventre", v(0, 3.8, 1.15), 2.2, 3.2, 0.5, clair)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.1, 1.6, 0.1), 1.4, 2.0, 2.0, gris)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.1, 0.35, 0.6), 1.2, 0.7, 2.0, noir)
	end
	-- bras gauche sur la hanche, bras droit levé
	chaine(an, "BrasG", { v(-1.5, 5.4, 0.2), v(-2.3, 4.2, 0.6), v(-1.5, 3.4, 1.3) }, { 1.0, 0.85, 0.7 }, { 1.0, 0.85, 0.7 }, gris)
	bloc(an, "MainG", v(-1.3, 3.3, 1.5), 0.8, 0.8, 0.8, noir)
	chaine(an, "BrasD", { v(1.5, 5.4, 0.2), v(2.5, 5.3, 1.4), v(2.4, 6.6, 2.6) }, { 1.0, 0.85, 0.7 }, { 1.0, 0.85, 0.7 }, gris)
	bloc(an, "MainD", v(2.4, 6.8, 2.8), 0.8, 0.8, 0.8, noir)
	bloc(an, "LanterneAnse", v(2.4, 6.1, 2.8), 0.24, 1.0, 0.24, BOIS, { cube = true })
	bloc(an, "LanterneToit", v(2.4, 5.5, 2.8), 1.9, 0.4, 1.9, BOIS, { cube = true })
	bloc(an, "VitreLanterne", v(2.4, 4.6, 2.8), 1.35, 1.5, 1.35, LUC, { cube = true })
	bloc(an, "LanterneBas", v(2.4, 3.7, 2.8), 1.8, 0.36, 1.8, BOIS, { cube = true })
	for i, q in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
		bloc(an, "LanterneMontant" .. i, v(2.4 + q[1] * 0.72, 4.6, 2.8 + q[2] * 0.72), 0.22, 1.6, 0.22, BOIS, { cube = true })
	end
	-- queue annelée relevée
	local q = A.courbe(v(0, 2.2, -1.4), v(0, 1.4, -3.8), v(0, 3.4, -4.8), v(0, 5.8, -4.2), 6)
	for i = 1, 6 do
		local l = i < 6 and 1.5 + (i % 2) * 0.12 or 1.1
		A.segment(an, "Queue" .. i, q[i], q[i + 1], l, l, i % 2 == 0 and noir or gris, { rab = 0.1 })
	end
	local T = A.repere(v(0, 7.3, 0.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 2.6, 2.5, gris)
	dans(an, "PoilJoue", T, 0, -0.5, 0.1, 4.0, 1.2, 1.7, clair)
	for _, s in COTES do
		dans(an, "Masque" .. s[1], T, s[2] * 0.95, 0.15, 1.24, 1.5, 0.95, 0.16, noir, { cube = true, rot = rot(0, 0, s[2] * -12) })
		dans(an, "Sourcil" .. s[1], T, s[2] * 0.95, 0.82, 1.26, 1.3, 0.28, 0.16, clair, { cube = true, rot = rot(0, 0, s[2] * -12) })
		A.oreille(an, s, T, 1.15, 1.0, -0.2, 1.2, 1.3, gris, clair)
	end
	dans(an, "Museau", T, 0, -0.5, 1.5, 1.3, 0.9, 1.0, clair)
	dans(an, "Nez", T, 0, -0.2, 2.05, 0.6, 0.45, 0.3, noir, { cube = true })
	for _, s in COTES do
		dans(an, "OeilBlanc" .. s[1], T, s[2] * 0.9, 0.18, 1.34, 0.58, 0.62, 0.12, A.BLANC, { cube = true })
		dans(an, "Pupille" .. s[1], T, s[2] * 0.85, 0.16, 1.42, 0.34, 0.44, 0.12, A.NOIR, { cube = true })
	end
end)

-- 5. Biche de mousse (Rare) : mousse et champignons sur le dos, couronne de fleurs
ajouter("BicheDeMousse", 5, "Rare", function(an)
	local fauve, creme, sabot = c("#C8843E"), c("#FFEED0"), c("#4A3020")
	bloc(an, "Corps", v(0, 6.6, -0.3), 2.8, 2.8, 6.2, fauve)
	bloc(an, "Poitrine", v(0, 6.7, 2.7), 2.5, 3.1, 1.6, fauve)
	bloc(an, "Ventre", v(0, 5.15, -0.2), 2.0, 0.5, 5.0, creme)
	bloc(an, "Mousse1", v(0, 8.0, 0.7), 2.6, 0.7, 2.4, MOUSSE)
	bloc(an, "Mousse2", v(0.2, 8.05, -1.5), 2.4, 0.8, 2.2, MOUSSE2)
	bloc(an, "Mousse3", v(-1.3, 7.4, -0.5), 0.7, 1.2, 2.2, MOUSSE3)
	bloc(an, "Mousse4", v(1.35, 7.5, 0.6), 0.7, 1.0, 1.8, MOUSSE)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 0.95, 5.6, 2.5, fauve, { ep = 0.82, sabot = true, couleurPied = sabot })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.0, 6.0, -2.7, fauve, { ep = 0.92, cuisse = 1.55, sabot = true, couleurPied = sabot })
		for i, t in { { 6.6, 1.4 }, { 6.0, 0.4 }, { 6.8, -1.6 }, { 6.0, -1.2 } } do
			bloc(an, "Tache" .. s[1] .. i, v(s[2] * 1.42, t[1], t[2]), 0.14, 0.42, 0.42, creme, { cube = true })
		end
	end
	champi(an, "Champi1", v(0.5, 8.3, -1.8), 0.8, 1.5, CHAMPI)
	champi(an, "Champi2", v(-0.6, 8.2, 0.2), 0.6, 1.1, TURQ)
	champi(an, "Champi3", v(0.6, 8.2, 1.0), 0.4, 0.8, CHAMPI)
	chaine(an, "Queue", { v(0, 7.5, -3.3), v(0, 7.0, -4.0) }, { 0.8, 0.6 }, { 0.8, 0.6 }, creme)
	chaine(an, "Cou", { v(0, 7.6, 2.8), v(0, 9.6, 4.0) }, { 1.6, 1.3 }, { 1.8, 1.4 }, fauve)
	local T = A.repere(v(0, 10.4, 4.5), -14)
	dans(an, "Tete", T, 0, 0, 0, 1.8, 1.8, 2.0, fauve)
	chaine(an, "Museau", { p(T, 0, -0.2, 0.8), p(T, 0, -0.45, 2.2) }, { 1.3, 0.95 }, { 1.2, 0.85 }, creme)
	dans(an, "Nez", T, 0, -0.25, 2.28, 0.6, 0.42, 0.2, sabot, { cube = true })
	for _, s in COTES do
		A.segment(an, "Oreille" .. s[1], p(T, s[2] * 0.75, 0.6, -0.5), p(T, s[2] * 2.5, 1.2, -0.9), 0.9, 0.4, fauve, { cote = T.UpVector })
		A.segment(an, "OreilleInt" .. s[1], p(T, s[2] * 1.0, 0.7, -0.35), p(T, s[2] * 2.2, 1.1, -0.64), 0.5, 0.16, c("#FFB4B8"), { cote = T.UpVector, cube = true })
	end
	A.yeux(an, T, 0.92, 0.2, 0.8, 0.5)
	-- couronne de fleurs
	for i, f in { { -0.9, 0.9, 0.1, TURQ }, { -0.35, 1.1, 0.5, CHAMPI }, { 0.35, 1.1, 0.5, A.BLANC }, { 0.9, 0.9, 0.1, CHAMPI }, { 0.4, 1.15, -0.5, TURQ }, { -0.4, 1.15, -0.5, c("#FFD83A") } } do
		dans(an, "Petale" .. i, T, f[1], f[2], f[3], 0.72, 0.36, 0.72, f[4], { cube = true, rot = rot(0, i * 30) })
		dans(an, "Coeur" .. i, T, f[1], f[2] + 0.2, f[3], 0.3, 0.22, 0.3, c("#FFE25A"), { cube = true })
	end
end)

-- 6. Paon turquoise (Rare) : la roue déployée en deux rangs de plumes à ocelles
ajouter("PaonTurquoise", 6, "Rare", function(an)
	local corps, bleu, bec, roue, roue2 = c("#1FA8A0"), c("#2A62D8"), c("#F0D8A0"), c("#2C9A52"), c("#1C7A48")
	bloc(an, "Corps", v(0, 3.8, 0), 2.2, 2.4, 3.6, corps, { rot = rot(16) })
	bloc(an, "Poitrine", v(0, 4.2, 1.3), 2.0, 2.4, 1.5, bleu, { rot = rot(16) })
	for _, s in COTES do
		A.aileRepliee(an, s, v(s[2] * 1.2, 3.9, -0.3), 12, 0.5, 1.9, 2.8, c("#B8753A"), { c("#E0A860"), c("#B8753A"), c("#8A5228") }, 3, 3, 2, c("#8A5228"))
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.6, 2.9, 0), v(s[2] * 0.6, 1.4, -0.3), v(s[2] * 0.6, 0.2, 0) }, { 0.7, 0.36, 0.32 }, { 0.7, 0.36, 0.32 }, bec)
		for j = -1, 1 do
			A.segment(an, "Serre" .. s[1] .. (j + 2), v(s[2] * 0.6, 0.15, -0.1), v(s[2] * 0.6 + j * 0.4, 0.13, 0.9), 0.26, 0.26, bec, { cube = true })
		end
	end
	chaine(an, "Cou", { v(0, 5.0, 1.5), v(0, 6.8, 2.2), v(0, 8.2, 2.0) }, { 1.6, 1.2, 1.0 }, { 1.6, 1.2, 1.0 }, bleu)
	local T = A.repere(v(0, 8.8, 2.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.4, 1.3, 1.6, bleu)
	chaine(an, "Bec", { p(T, 0, -0.1, 0.7), p(T, 0, -0.3, 1.6) }, { 0.6, 0.28 }, { 0.5, 0.25 }, bec)
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 0.7, -0.25, 0.15, 0.14, 0.4, 0.9, A.BLANC, { cube = true })
	end
	A.yeux(an, T, 0.72, 0.2, 0.55, 0.45)
	for i = -1, 1 do
		local o = p(T, i * 0.2, 0.5, -0.2)
		local b = p(T, i * 0.75, 1.9, -0.5)
		A.segment(an, "Aigrette" .. (i + 2), o, b, 0.14, 0.14, bleu, { cube = true })
		bloc(an, "OcelleAigrette" .. (i + 2), b, 0.4, 0.4, 0.3, CHAMPI, { cube = true })
	end
	-- roue : 13 grandes plumes derrière, 10 plus courtes devant
	local centre = v(0, 3.6, -1.5)
	local function rang(nom, n, r0, r1, larg, f, coul, demi)
		for i = 1, n do
			local a = math.rad(-demi + (i - 1) * 2 * demi / (n - 1))
			local d = Vector3.new(math.sin(a), math.cos(a), 0)
			local o = centre + v(0, 0, f + (i % 2) * 0.16)
			A.plat(an, nom .. i, o + d * r0, o + d * r1, larg, 0.22, coul[i % 2 + 1], Vector3.zAxis)
			local k = larg / 1.5
			local function oeil(n2, r, t, av, col)
				local x = o + d * r + v(0, 0, av)
				A.plat(an, n2 .. nom .. i, x - d * t * 0.5, x + d * t * 0.5, t, 0.16, col, Vector3.zAxis)
			end
			oeil("OcelleA", r1 - 0.75 * k, 1.1 * k, 0.12, c("#FFD83A"))
			oeil("OcelleB", r1 - 0.75 * k, 0.76 * k, 0.2, CHAMPI)
			oeil("OcelleC", r1 - 0.8 * k, 0.4 * k, 0.28, c("#2A2A6A"))
		end
	end
	rang("Plume", 13, 0.8, 8.4, 1.5, -0.3, { roue, roue2 }, 100)
	rang("PlumeB", 10, 0.8, 5.6, 1.35, 0.15, { TURQ, corps }, 88)
end)

-- 7. Élan des racines (Épique) : bois en racines moussues où poussent des champignons
ajouter("ElanDesRacines", 7, "Epique", function(an)
	local brun, brunF, museau, racine, sabot = c("#6E4426"), c("#46280F"), c("#94683E"), c("#A67C4A"), c("#2A1A0E")
	bloc(an, "Corps", v(0, 10.2, -0.8), 5.0, 5.0, 10.0, brun)
	bloc(an, "Epaules", v(0, 11.2, 3.0), 5.0, 6.2, 4.4, brun)
	bloc(an, "Ventre", v(0, 7.7, -0.6), 3.8, 0.8, 8.0, brunF)
	bloc(an, "Mousse1", v(0, 14.3, 2.8), 4.2, 0.9, 3.6, MOUSSE)
	bloc(an, "Mousse2", v(0.3, 12.8, -1.2), 4.4, 0.9, 4.2, MOUSSE2)
	bloc(an, "Mousse3", v(-2.4, 12.0, 0.2), 0.9, 1.8, 3.0, MOUSSE3)
	bloc(an, "Mousse4", v(2.45, 11.8, -1.6), 0.9, 1.6, 2.6, MOUSSE)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.7, 8.8, 3.2, brun, { ep = 1.4, sabot = true, couleurPied = sabot })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.75, 9.4, -4.4, brun, { ep = 1.55, cuisse = 1.65, sabot = true, couleurPied = sabot })
	end
	champi(an, "ChampiDos", v(-0.6, 13.2, -1.8), 1.0, 1.9, CHAMPI)
	champi(an, "ChampiDos2", v(1.1, 13.1, -0.4), 0.7, 1.3, TURQ)
	bloc(an, "Queue", v(0, 11.6, -6.1), 1.0, 1.8, 0.8, brunF)
	chaine(an, "Cou", { v(0, 12.4, 4.2), v(0, 13.6, 6.6) }, { 3.6, 3.0 }, { 4.2, 3.4 }, brun)
	local T = A.repere(v(0, 14.2, 8.0), -18)
	dans(an, "Tete", T, 0, 0, 0, 2.9, 2.7, 3.2, brun)
	chaine(an, "Museau", { p(T, 0, -0.1, 1.2), p(T, 0, -0.35, 3.2), p(T, 0, -0.8, 4.4) }, { 2.3, 2.1, 2.3 }, { 2.1, 2.0, 2.2 }, museau)
	dans(an, "Bouche", T, 0, -1.2, 4.3, 1.8, 0.2, 1.5, sabot, { cube = true })
	chaine(an, "Fanon", { p(T, 0, -1.2, 0.3), p(T, 0, -3.4, 0.6) }, { 1.0, 0.5 }, { 1.3, 0.6 }, brunF)
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 1.12, -0.3, 4.6, 0.24, 0.5, 0.6, sabot, { cube = true })
		A.segment(an, "Oreille" .. s[1], p(T, s[2] * 1.2, 0.9, -0.9), p(T, s[2] * 3.2, 1.2, -1.8), 1.2, 0.5, brun, { cote = T.UpVector })
		-- racines : une branche maîtresse, quatre andouillers qui montent, une racine qui pend
		local b = { p(T, s[2] * 0.9, 1.1, -0.2), p(T, s[2] * 3.2, 2.2, -0.6), p(T, s[2] * 5.6, 2.8, -1.0), p(T, s[2] * 7.6, 4.8, -1.2) }
		chaine(an, "Bois" .. s[1], b, { 1.3, 1.15, 1.0, 0.5 }, { 1.3, 1.15, 1.0, 0.5 }, racine)
		for i, q in { { 1.9, 1.6, 1.6, 5.0 }, { 3.6, 2.3, 3.6, 6.4 }, { 5.2, 2.7, 5.6, 6.6 } } do
			local o = p(T, s[2] * q[1], q[2], -0.6)
			chaine(an, "BoisBranche" .. s[1] .. i, { o, p(T, s[2] * (q[1] + 0.5), (q[2] + q[4]) / 2, -0.2 + i * 0.1), p(T, s[2] * q[3], q[4], 0.5 - i * 0.3) }, { 0.9, 0.7, 0.35 }, { 0.9, 0.7, 0.35 }, racine)
		end
		chaine(an, "Racine" .. s[1], { p(T, s[2] * 4.6, 2.5, -0.8), p(T, s[2] * 5.0, 1.2, -0.5), p(T, s[2] * 4.6, 0.2, -0.2) }, { 0.6, 0.45, 0.25 }, { 0.6, 0.45, 0.25 }, racine)
		dans(an, "MousseBois" .. s[1], T, s[2] * 3.4, 2.75, -0.7, 2.4, 0.7, 1.5, MOUSSE)
		dans(an, "MousseBois2" .. s[1], T, s[2] * 6.0, 3.55, -1.0, 1.5, 0.7, 1.4, MOUSSE3)
		champi(an, "Champi" .. s[1], p(T, s[2] * 4.6, 2.9, -0.9), 0.8, 1.5, s[2] < 0 and CHAMPI or TURQ)
	end
	A.yeux(an, T, 1.45, 0.45, 1.3, 0.65)
end)

-- 8. Renard à neuf queues (Mythique, choix de Claude, D-55) : crème, marques turquoise, neuf queues en éventail au bout
-- rose ou turquoise
ajouter("RenardNeufQueues", 8, "Mythique", function(an)
	local creme, blanc, nez = c("#FFE9C4"), c("#FFFFFF"), c("#3A2438")
	bloc(an, "Corps", v(0, 6.6, 0), 3.6, 3.4, 7.2, creme)
	bloc(an, "Poitrine", v(0, 6.8, 3.0), 3.3, 4.0, 2.4, blanc)
	for i, b in { { -0.8, 7.6, 4.2, 1.5 }, { 0.8, 7.4, 4.3, 1.5 }, { 0, 6.2, 4.4, 1.7 } } do
		bloc(an, "Jabot" .. i, v(b[1], b[2], b[3]), b[4], 1.8, 0.9, blanc)
	end
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.2, 5.6, 2.8, creme, { ep = 1.05, couleurPied = TURQ })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.3, 6.2, -2.6, creme, { ep = 1.2, cuisse = 1.65, couleurPied = TURQ })
		-- volute turquoise sur la cuisse et l'épaule
		A.spirale(an, "MarqueCuisse" .. s[1], v(s[2] * 2.1, 5.6, -2.2), Vector3.yAxis, Vector3.zAxis, 0.95, 0.2, 1.4, 9, 0.2, 0.3, { TURQ })
		A.zigzag(an, "MarqueFlanc" .. s[1], { v(s[2] * 1.82, 7.8, 1.8), v(s[2] * 1.82, 6.8, 1.0), v(s[2] * 1.82, 7.3, 0.1), v(s[2] * 1.82, 6.5, -0.7) }, 0.36, 0.2, CHAMPI, Vector3.xAxis, 0.22)
	end
	-- neuf queues : éventail derrière la croupe
	for k = -4, 4 do
		local a = math.rad(k * 23)
		local dx, dy = math.sin(a), math.cos(a)
		local o = v(k * 0.22, 7.2 + dy * 0.4, -3.1)
		local q = A.courbe(o, o + v(dx * 2.5, dy * 0.6 + 0.6, -3.6), o + v(dx * 7.0, dy * 5.5 + 1.6, -5.8 + math.abs(k) * 0.2), o + v(dx * 8.6, dy * 9.0 + 2.2, -3.8), 5)
		local l = { 0.9, 1.5, 1.95, 2.0, 1.7, 1.1 }
		for i = 1, 5 do
			local w = (l[i] + l[i + 1]) / 2 * (i % 2 == 0 and 1.06 or 1)
			local coul = i == 5 and (k % 2 == 0 and CHAMPI or TURQ) or (i == 4 and blanc or creme)
			A.segment(an, (i == 5 and "QueueBout" or "Queue" .. i .. "n") .. (k + 5), q[i], q[i + 1], w, w, coul, { rab = 0.2, cube = true })
		end
	end
	chaine(an, "Cou", { v(0, 7.8, 3.2), v(0, 9.4, 4.4) }, { 2.6, 2.3 }, { 2.6, 2.3 }, creme)
	local T = A.repere(v(0, 10.5, 5.0), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.5, 2.9, 3.0, creme)
	for _, s in COTES do
		dans(an, "PoilJoue" .. s[1], T, s[2] * 1.55, -0.7, 0.4, 1.0, 1.3, 2.0, blanc)
		A.oreille(an, s, T, 1.1, 1.1, -0.4, 3.0, 1.8, creme, TURQ, CHAMPI)
		dans(an, "Marque" .. s[1], T, s[2] * 1.0, -0.15, 1.55, 0.9, 0.24, 0.16, CHAMPI, { cube = true, rot = rot(0, 0, s[2] * 24) })
	end
	chaine(an, "Museau", { p(T, 0, -0.55, 1.1), p(T, 0, -0.8, 3.2) }, { 1.8, 1.0 }, { 1.4, 0.8 }, blanc)
	dans(an, "Nez", T, 0, -0.6, 3.25, 0.65, 0.5, 0.4, nez, { cube = true })
	A.etoile(an, "MarqueFront", p(T, 0, 0.85, 1.55), T.LookVector, 1.1, CHAMPI)
	A.yeux(an, T, 1.15, 0.35, 1.6, 0.7, TURQ)
end)

-- 9. Tortue arbre-monde (Secret) : vieille tortue moussue, un arbre immense enraciné sur la carapace, lanternes-fruits
ajouter("TortueArbreMonde", 0, "Secret", function(an)
	local carapace, bord, peau, plastron = c("#6A7A34"), c("#465622"), c("#9AAE62"), c("#E0CE92")
	bloc(an, "Corps", v(0, 4.6, 0), 9.0, 3.6, 11.0, carapace)
	bloc(an, "CarapaceBord", v(0, 3.2, 0), 10.2, 1.3, 12.2, bord)
	bloc(an, "Dome", v(0, 6.8, 0), 7.0, 1.6, 8.6, MOUSSE)
	bloc(an, "Plastron", v(0, 2.3, 0), 7.4, 1.0, 9.6, plastron)
	for _, s in COTES do
		for k, f in { 3.4, 0, -3.4 } do
			bloc(an, "Ecaille" .. s[1] .. k, v(s[2] * 4.5, 5.0, f), 0.6, 2.4, 2.6, c("#869A42"))
		end
		for _, l in { { "Av", 4.0, 0.5 }, { "Ar", -4.2, -0.3 } } do
			chaine(an, "Patte" .. l[1] .. s[1], { v(s[2] * 3.6, 3.0, l[2]), v(s[2] * 4.6, 0.9, l[2] + l[3]) }, { 2.6, 2.4 }, { 2.6, 2.4 }, peau)
			bloc(an, "Pied" .. l[1] .. s[1], v(s[2] * 4.7, 0.5, l[2] + l[3] + 0.4), 2.8, 1.0, 3.0, peau)
			for j = -1, 1 do
				bloc(an, "Ongle" .. l[1] .. s[1] .. (j + 2), v(s[2] * 4.7 + j * 0.8, 0.35, l[2] + l[3] + 2.0), 0.55, 0.6, 0.4, plastron, { cube = true })
			end
		end
	end
	chaine(an, "Queue", { v(0, 2.8, -5.6), v(0, 1.6, -7.8) }, { 1.4, 0.6 }, { 1.2, 0.5 }, peau)
	chaine(an, "Cou", { v(0, 3.8, 5.2), v(0, 4.6, 7.2), v(0, 6.0, 8.6) }, { 2.8, 2.5, 2.3 }, { 2.6, 2.4, 2.2 }, peau)
	local T = A.repere(v(0, 6.8, 9.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 2.8, 3.4, peau)
	dans(an, "Bec", T, 0, -0.32, 1.8, 2.4, 1.5, 1.2, plastron)
	dans(an, "Bouche", T, 0, -0.7, 2.42, 2.0, 0.16, 0.1, bord, { cube = true })
	for _, s in COTES do
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.3, 1.25, 0.9, 1.2, 0.6, 1.4, MOUSSE)
		dans(an, "Joue" .. s[1], T, s[2] * 1.72, -0.5, 0.6, 0.14, 0.5, 0.8, c("#FF9CB4"), { cube = true })
	end
	A.yeux(an, T, 1.7, 0.4, 1.3, 0.8)
	champi(an, "ChampiTete", p(T, 0.2, 1.2, -0.6), 0.8, 1.6, CHAMPI)
	-- tronc torsadé, racines sur la carapace
	local tr = { v(0, 6.6, -0.6), v(0.6, 10.0, -0.2), v(-0.3, 13.2, -0.9), v(0.2, 16.4, -0.5) }
	chaine(an, "Tronc", tr, { 3.6, 2.8, 2.5, 2.2 }, { 3.6, 2.8, 2.5, 2.2 }, BOIS)
	for i, a in { 20, 95, 160, 215, 280, 335 } do
		local d = v(math.sin(math.rad(a)), 0, math.cos(math.rad(a)))
		local o = tr[1] + v(0, 2.2, 0)
		chaine(an, "Racine" .. i, { o + d * 0.9, o + d * 2.8 + v(0, -1.2, 0), o + d * 4.4 + v(0, -2.6, 0) }, { 1.2, 1.0, 0.6 }, { 1.2, 1.0, 0.6 }, BOIS)
	end
	for i, b in { { 12.0, 5.2, 16.0, 0.8 }, { 12.8, -5.4, 16.6, -0.6 }, { 13.6, 1.0, 17.4, 4.6 }, { 13.4, -0.8, 17.2, -5.2 } } do
		chaine(an, "Branche" .. i, { v(0, b[1], -0.6), v(b[2] * 0.55, (b[1] + b[3]) / 2, b[4] * 0.5 - 0.5), v(b[2], b[3], b[4]) }, { 1.3, 1.1, 0.8 }, { 1.3, 1.1, 0.8 }, BOIS)
	end
	-- feuillage en gros volumes, plus clair en haut
	for i, b in {
		{ 0, 18.6, -0.5, 9.0, 4.4, 9.0, MOUSSE }, { 5.4, 17.4, 0.8, 5.6, 3.6, 6.0, MOUSSE2 }, { -5.6, 18.0, -0.8, 5.8, 3.8, 6.2, MOUSSE2 },
		{ 1.0, 17.8, 5.0, 6.4, 3.4, 4.8, MOUSSE2 }, { -0.8, 17.8, -5.6, 6.6, 3.4, 4.8, MOUSSE2 }, { -1.4, 21.4, 0.4, 6.4, 2.8, 6.2, MOUSSE3 },
		{ 2.8, 20.8, -1.6, 4.6, 2.6, 4.8, MOUSSE }, { -0.4, 23.2, -0.2, 3.6, 1.6, 3.6, MOUSSE3 }, { -4.6, 20.2, 2.6, 3.8, 2.2, 3.6, MOUSSE3 }, { 4.4, 19.6, 3.4, 3.6, 2.2, 3.4, MOUSSE3 },
	} do
		bloc(an, "Feuillage" .. i, v(b[1], b[2], b[3]), b[4], b[5], b[6], b[7])
	end
	for i, f in { { 6.6, 15.2, 1.6, CHAMPI }, { -7.0, 15.8, 0.2, TURQ }, { 2.6, 15.6, 6.0, LUC }, { -2.0, 15.8, -6.4, CHAMPI }, { -3.6, 15.8, 3.0, LUC }, { 4.4, 15.2, -0.9, TURQ }, { -0.8, 15.4, 6.4, CHAMPI } } do
		bloc(an, "LianeFruit" .. i, v(f[1], f[2] - 0.2, f[3]), 0.2, 2.2, 0.2, MOUSSE2, { cube = true })
		bloc(an, "Fruit" .. i, v(f[1], f[2] - 1.5, f[3]), 1.0, 1.2, 1.0, f[4], { cube = true })
	end
	champi(an, "ChampiDos1", v(-2.6, 7.4, 2.6), 0.9, 1.8, TURQ)
	champi(an, "ChampiDos2", v(2.7, 7.4, 3.0), 1.1, 2.1, CHAMPI)
	champi(an, "ChampiDos3", v(2.4, 7.4, -3.2), 0.8, 1.6, CHAMPI)
end)

if _G.AnimVers then
	return A.zone(15, ANIMAUX, _G.AnimVers)
end
return A.zone(15, ANIMAUX)
