--!nocheck
-- Animaux de la zone 6 (Savane), anatomie naturelle, même style que zone_02.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 6 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49). Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local NOIR, BLANC = A.NOIR, A.BLANC
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Pièce plate de a à b (monde), à plat dans le plan de normale nrm
local function plat(an, nom, a, b, larg, ep, couleur, nrm)
	A.segment(an, nom, a, b, larg, ep, couleur, { cote = (b - a).Unit:Cross(nrm) })
end

-- Fleur à cinq pétales en croix autour d'un cœur, à plat face à l'avant (centre o, taille t)
local function fleur(an, nom, o, t, petale, coeur)
	for i, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		bloc(an, nom .. "Petale" .. i, o + v(d[1] * t * 0.55, d[2] * t * 0.55, 0), t * 0.6, t * 0.6, t * 0.2, petale, { cube = true })
	end
	bloc(an, nom .. "Coeur", o + v(0, 0, 0.05), t * 0.5, t * 0.5, t * 0.3, coeur, { cube = true })
end

-- Éléphant commun aux rangs 8 et 0 : C = couleurs (peau, ombre, defense, oreille), retourne le repère de la tête
local function elephant(an, C)
	bloc(an, "Corps", v(0, 12.0, -0.6), 11.0, 9.6, 15.0, C.peau)
	bloc(an, "Ventre", v(0, 8.0, -0.4), 9.0, 1.6, 12.0, C.ombre)
	bloc(an, "Dos", v(0, 17.0, 0.6), 8.6, 1.2, 11.0, C.peau)
	for _, s in COTES do
		-- pattes en colonnes, ongles clairs
		for _, l in { { "Av", 4.6 }, { "Ar", -5.4 } } do
			chaine(an, "Patte" .. l[1] .. s[1], { v(s[2] * 3.4, 9.0, l[2]), v(s[2] * 3.4, 1.0, l[2]) }, { 3.4, 3.4 }, { 3.6, 3.6 }, C.peau)
			bloc(an, "Pied" .. l[1] .. s[1], v(s[2] * 3.4, 0.6, l[2] + 0.2), 3.8, 1.2, 4.0, C.ombre)
			for i = -1, 1 do
				bloc(an, "Ongle" .. l[1] .. s[1] .. (i + 2), v(s[2] * 3.4 + i * 1.1, 0.45, l[2] + 2.25), 0.7, 0.6, 0.2, C.defense, { cube = true })
			end
		end
	end
	chaine(an, "Queue", { v(0, 14.0, -8.0), v(0, 10.0, -9.0), v(0, 7.6, -8.8) }, { 0.6, 0.5, 0.4 }, { 0.6, 0.5, 0.4 }, C.peau)
	bloc(an, "QueueTouffe", v(0, 7.0, -8.8), 0.9, 1.2, 0.9, C.ombre, { cube = true })
	local T = A.repere(v(0, 15.6, 8.2), 10)
	dans(an, "Tete", T, 0, 0, 0, 7.4, 7.0, 5.4, C.peau)
	dans(an, "Front", T, 0, 2.8, -0.4, 6.0, 2.0, 4.4, C.peau)
	for _, s in COTES do
		-- grandes oreilles plates rabattues sur les côtés, bord rose vers l'avant
		dans(an, "Oreille" .. s[1], T, s[2] * 4.1, 0.4, -2.6, 0.6, 7.6, 6.0, C.peau, { rot = rot(0, s[2] * 15) })
		dans(an, "OreilleInt" .. s[1], T, s[2] * 4.0, 0.4, 0.1, 0.3, 6.0, 1.0, C.oreille, { rot = rot(0, s[2] * 15), cube = true })
		-- défenses qui sortent sous la tête et remontent vers l'avant
		chaine(an, "Defense" .. s[1], { p(T, s[2] * 1.8, -2.4, 2.2), p(T, s[2] * 2.0, -4.4, 4.4), p(T, s[2] * 1.6, -4.0, 6.6) }, { 1.0, 0.8, 0.5 }, { 1.0, 0.8, 0.5 }, C.defense)
	end
	A.yeux(an, T, 2.6, 0.6, 2.75, 1.0)
	return T
end

-- 1. Suricate (Commun) : debout pour guetter, un scarabée entre les pattes
ajouter("Suricate", 1, "Commun", function(an)
	local sable, creme, fonce = c("#D8B888"), c("#F2E2C2"), c("#5A4430")
	-- dressé sur les pattes arrière, corps long et fin, queue en appui
	bloc(an, "Corps", v(0, 5.2, 0), 3.0, 5.6, 2.8, sable)
	bloc(an, "Ventre", v(0, 4.8, 1.2), 2.2, 4.4, 0.8, creme)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.2, 2.0, -0.2), 1.2, 3.0, 2.2, sable)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.2, 0.3, 0.6), 1.0, 0.6, 2.0, fonce)
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.1, 6.8, 1.0), v(s[2] * 0.7, 5.8, 2.0) }, { 0.6, 0.5 }, { 0.6, 0.5 }, sable)
	end
	-- scarabée vert brillant tenu contre le ventre
	bloc(an, "Scarabee", v(0, 5.4, 2.1), 1.2, 0.9, 0.8, c("#2E8A5A"))
	bloc(an, "ScarabeeTete", v(0, 6.0, 2.1), 0.6, 0.4, 0.5, c("#1E4A3A"), { cube = true })
	chaine(an, "Queue", { v(0, 2.6, -0.8), v(0, 1.0, -3.2), v(0, 0.4, -5.0) }, { 0.9, 0.7, 0.4 }, { 0.9, 0.7, 0.4 }, sable)
	bloc(an, "QueueBout", v(0, 0.3, -5.2), 0.4, 0.5, 0.6, fonce, { cube = true })
	chaine(an, "Cou", { v(0, 7.6, 0.2), v(0, 8.6, 0.4) }, { 2.0, 1.8 }, { 2.0, 1.8 }, sable)
	local T = A.repere(v(0, 9.6, 0.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.6, 2.4, 2.4, sable)
	chaine(an, "Museau", { p(T, 0, -0.3, 1.0), p(T, 0, -0.6, 2.6) }, { 1.6, 0.8 }, { 1.4, 0.7 }, creme)
	dans(an, "Nez", T, 0, -0.6, 2.75, 0.6, 0.5, 0.3, NOIR, { cube = true })
	for _, s in COTES do
		-- lunettes sombres autour des yeux
		dans(an, "Lunette" .. s[1], T, s[2] * 0.75, 0.3, 1.25, 0.9, 0.9, 0.2, fonce, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 1.35, 0.5, -0.3, 0.3, 0.7, 0.6, fonce, { cube = true })
	end
	A.yeux(an, T, 0.95, 0.5, 1.4, 0.55)
end)

-- 2. Gazelle (Commun) : une fleur jaune piquée sur la corne
ajouter("Gazelle", 2, "Commun", function(an)
	local fauve, blanc, fonce, corne = c("#D49A5A"), c("#F6EEE2"), c("#5A3A22"), c("#3A2E26")
	bloc(an, "Corps", v(0, 9.0, -0.2), 4.4, 4.0, 9.0, fauve)
	bloc(an, "Ventre", v(0, 7.4, 0), 3.6, 1.0, 7.4, blanc)
	-- bande sombre sur le flanc, typique de la gazelle
	for _, s in COTES do
		bloc(an, "Bande" .. s[1], v(s[2] * 2.25, 8.0, 0), 0.2, 0.7, 7.0, fonce, { cube = true })
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.4, 7.4, 3.4, fauve, { ep = 0.9, pied = 0.6, couleurPied = fonce, sabot = true })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.5, 8.0, -3.4, fauve, { ep = 1.0, cuisse = 1.5, pied = 0.6, couleurPied = fonce, sabot = true })
	end
	bloc(an, "Fesse", v(0, 9.2, -4.6), 3.2, 2.8, 0.4, blanc, { cube = true })
	bloc(an, "Queue", v(0, 10.0, -5.0), 0.6, 1.6, 0.5, fonce, { cube = true, rot = rot(-15) })
	chaine(an, "Cou", { v(0, 10.0, 3.6), v(0, 12.6, 5.0), v(0, 14.0, 5.6) }, { 2.0, 1.6, 1.4 }, { 2.2, 1.8, 1.6 }, fauve)
	local T = A.repere(v(0, 15.0, 6.2), -14)
	dans(an, "Tete", T, 0, 0, 0, 2.4, 2.4, 2.8, fauve)
	chaine(an, "Museau", { p(T, 0, -0.4, 1.0), p(T, 0, -0.8, 3.0) }, { 1.8, 1.2 }, { 1.6, 1.1 }, fauve)
	dans(an, "Nez", T, 0, -0.6, 3.25, 0.8, 0.6, 0.3, NOIR, { cube = true })
	for _, s in COTES do
		-- masque blanc et larme sombre
		dans(an, "Masque" .. s[1], T, s[2] * 0.75, 0.0, 1.45, 0.6, 1.4, 0.2, blanc, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 1.6, 0.8, -0.6, 1.6, 0.6, 0.6, fauve, { rot = rot(0, 0, -s[2] * 25) })
		-- cornes annelées en lyre
		local pts = { p(T, s[2] * 0.6, 1.0, -0.4), p(T, s[2] * 0.9, 3.0, -1.4), p(T, s[2] * 0.7, 4.8, -1.6), p(T, s[2] * 0.9, 5.8, -1.0) }
		chaine(an, "Corne" .. s[1], pts, { 0.5, 0.45, 0.35, 0.25 }, { 0.5, 0.45, 0.35, 0.25 }, corne)
	end
	A.yeux(an, T, 1.1, 0.4, 1.0, 0.6)
	-- fleur jaune piquée sur la corne droite
	fleur(an, "Fleur", p(T, 1.6, 3.4, -1.2), 1.0, c("#FFD84A"), c("#E87A2A"))
end)

-- 3. Hyène (Peu commun) : dos en pente, un os à ronger
ajouter("Hyene", 3, "PeuCommun", function(an)
	local fauve, tache, fonce, creme = c("#B8A07A"), c("#5A4A3A"), c("#3A3028"), c("#D8C8A8")
	-- avant haut et massif, arrière bas : le dos descend vers la queue
	bloc(an, "Corps", v(0, 8.6, -0.4), 5.2, 4.8, 10.0, fauve, { rot = rot(-10) })
	bloc(an, "Garrot", v(0, 9.6, 3.2), 5.6, 5.6, 3.6, fauve)
	for i, t in { { -2.65, 9.0, 2.6 }, { 2.65, 8.4, 0.6 }, { -2.65, 8.0, -1.6 }, { 2.65, 7.4, -3.2 }, { -2.65, 7.0, -3.8 }, { 2.65, 9.6, 3.4 } } do
		bloc(an, "Tache" .. i, v(t[1], t[2], t[3]), 0.3, 1.0, 1.0, tache, { cube = true })
	end
	-- crinière courte sur le cou et le dos
	for i = 1, 4 do
		plat(an, "Criniere" .. i, v(0, 12.2 - i * 0.6, 4.6 - i * 1.4), v(0, 13.2 - i * 0.6, 4.0 - i * 1.4), 1.0, 0.6, fonce, Vector3.xAxis)
	end
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.9, 7.4, 3.8, fauve, { ep = 1.4, couleurPied = fonce })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.9, 6.6, -4.0, fauve, { ep = 1.4, cuisse = 1.4, couleurPied = fonce })
	end
	chaine(an, "Queue", { v(0, 7.6, -5.4), v(0, 5.6, -6.4) }, { 0.8, 0.6 }, { 0.8, 0.6 }, fauve)
	bloc(an, "QueueTouffe", v(0, 4.8, -6.7), 1.0, 1.6, 1.0, fonce)
	chaine(an, "Cou", { v(0, 10.4, 4.6), v(0, 11.2, 6.2) }, { 3.4, 3.0 }, { 3.4, 3.0 }, fauve)
	local T = A.repere(v(0, 11.4, 7.4), -6)
	dans(an, "Tete", T, 0, 0, 0, 3.8, 3.4, 3.4, fauve)
	chaine(an, "Museau", { p(T, 0, -0.6, 1.4), p(T, 0, -0.8, 3.4) }, { 2.4, 1.8 }, { 2.0, 1.6 }, fonce)
	dans(an, "Nez", T, 0, -0.2, 3.65, 1.0, 0.7, 0.3, NOIR, { cube = true })
	for _, s in COTES do
		-- oreilles rondes
		dans(an, "Oreille" .. s[1], T, s[2] * 1.5, 2.2, -0.6, 1.6, 1.6, 0.5, fauve)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.5, 2.2, -0.25, 1.0, 1.0, 0.2, fonce, { cube = true })
	end
	A.yeux(an, T, 1.2, 0.6, 1.65, 0.75)
	-- l'os à ronger en travers de la gueule
	chaine(an, "Os", { p(T, -2.2, -1.6, 2.8), p(T, 2.2, -1.6, 2.8) }, { 0.6, 0.6 }, { 0.6, 0.6 }, creme)
	for _, s in COTES do
		bloc(an, "OsBout" .. s[1], p(T, s[2] * 2.5, -1.6, 2.8), 0.6, 1.1, 1.0, creme, { cube = true })
	end
end)

-- 4. Zèbre (Peu commun) : un pique-bœuf pour ami sur le dos
ajouter("Zebre", 4, "PeuCommun", function(an)
	local blanc, noir = c("#F4F4F4"), c("#22222A")
	bloc(an, "Corps", v(0, 9.6, -0.4), 5.4, 5.2, 11.0, blanc)
	bloc(an, "Poitrine", v(0, 9.4, 4.4), 5.0, 5.6, 2.6, blanc)
	-- rayures : bandes verticales sur le flanc, horizontales sur les pattes
	for i = 1, 5 do
		local f = 4.4 - i * 1.8
		for _, s in COTES do
			bloc(an, "Rayure" .. s[1] .. i, v(s[2] * 2.75, 9.6, f), 0.2, 4.8, 0.7, noir, { cube = true, rot = rot(i <= 2 and 0 or -12) })
		end
		bloc(an, "RayureDos" .. i, v(0, 12.25, f), 4.6, 0.2, 0.7, noir, { cube = true })
	end
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.7, 7.8, 4.0, blanc, { ep = 1.3, pied = 0.8, couleurPied = noir, sabot = true })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.8, 8.6, -4.2, blanc, { ep = 1.4, cuisse = 1.5, pied = 0.8, couleurPied = noir, sabot = true })
		for i = 1, 2 do
			bloc(an, "RayurePatteAv" .. s[1] .. i, v(s[2] * 1.7, 2.0 + i * 1.6, 4.0), 1.0, 0.4, 1.0, noir, { cube = true })
		end
	end
	chaine(an, "Queue", { v(0, 11.0, -6.0), v(0, 8.4, -6.8) }, { 0.5, 0.4 }, { 0.5, 0.4 }, blanc)
	bloc(an, "QueueTouffe", v(0, 7.6, -7.0), 0.8, 1.4, 0.8, noir)
	chaine(an, "Cou", { v(0, 10.6, 4.8), v(0, 13.4, 6.4) }, { 3.0, 2.4 }, { 3.6, 3.0 }, blanc)
	-- crinière droite en brosse, rayée
	for i = 0, 4 do
		local o = v(0, 11.6, 4.6):Lerp(v(0, 15.2, 6.4), i / 4)
		bloc(an, "Criniere" .. i, o + v(0, 0.6, -0.8), 0.6, 1.4, 1.0, i % 2 == 0 and noir or blanc, { rot = rot(-30), cube = true })
	end
	local T = A.repere(v(0, 14.6, 7.4), -24)
	dans(an, "Tete", T, 0, 0, 0, 3.0, 3.0, 3.2, blanc)
	chaine(an, "Museau", { p(T, 0, -0.4, 1.4), p(T, 0, -0.8, 4.0) }, { 2.4, 2.0 }, { 2.2, 1.8 }, blanc)
	dans(an, "Bout", T, 0, -0.9, 4.15, 2.0, 1.6, 0.6, noir)
	for i = 1, 2 do
		dans(an, "RayureTete" .. i, T, 0, 1.45, -0.8 + i * 0.9, 2.6, 0.15, 0.4, noir, { cube = true })
	end
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.0, 2.2, -0.6, 0.8, 1.8, 0.6, blanc, { rot = rot(0, 0, -s[2] * 12) })
	end
	A.yeux(an, T, 1.4, 0.5, 1.2, 0.65)
	-- le pique-bœuf posé sur le dos
	local o = v(0.8, 11.9, -1.6)
	bloc(an, "OiseauCorps", o + v(0, 0.6, 0), 0.9, 0.9, 1.4, c("#7A5A3A"))
	bloc(an, "OiseauTete", o + v(0, 1.2, 0.8), 0.7, 0.7, 0.7, c("#7A5A3A"))
	bloc(an, "OiseauBec", o + v(0, 1.1, 1.3), 0.3, 0.3, 0.5, c("#FF4A2A"), { cube = true })
	bloc(an, "OiseauQueue", o + v(0, 0.5, -1.0), 0.6, 0.2, 0.8, c("#5A3E28"), { cube = true })
end)

-- 5. Rhinocéros (Rare) : deux cornes, une touffe d'herbe sèche au coin des lèvres
ajouter("Rhinoceros", 5, "Rare", function(an)
	local gris, fonce, corne, herbe = c("#8A8A8E"), c("#5E5E64"), c("#C8BCA8"), c("#D8C060")
	bloc(an, "Corps", v(0, 8.4, -0.4), 8.0, 7.0, 13.0, gris)
	bloc(an, "Bosse", v(0, 12.2, 3.0), 6.0, 1.4, 4.0, gris)
	-- plis de la peau en armure
	for _, s in COTES do
		bloc(an, "Pli" .. s[1], v(s[2] * 4.05, 8.6, 2.6), 0.2, 6.0, 0.4, fonce, { cube = true })
		bloc(an, "Pli2" .. s[1], v(s[2] * 4.05, 8.6, -3.4), 0.2, 6.0, 0.4, fonce, { cube = true })
		for _, l in { { "Av", 4.0 }, { "Ar", -4.6 } } do
			chaine(an, "Patte" .. l[1] .. s[1], { v(s[2] * 2.8, 6.0, l[2]), v(s[2] * 2.8, 0.8, l[2]) }, { 2.4, 2.4 }, { 2.6, 2.6 }, gris)
			bloc(an, "Pied" .. l[1] .. s[1], v(s[2] * 2.8, 0.5, l[2] + 0.2), 2.8, 1.0, 3.0, fonce)
		end
	end
	chaine(an, "Queue", { v(0, 10.0, -7.0), v(0, 7.6, -7.4) }, { 0.4, 0.3 }, { 0.4, 0.3 }, gris)
	bloc(an, "QueueTouffe", v(0, 7.4, -7.4), 0.6, 0.8, 0.6, fonce, { cube = true })
	local T = A.repere(v(0, 8.6, 7.6), -12)
	dans(an, "Tete", T, 0, 0, 0, 4.6, 4.4, 5.4, gris)
	dans(an, "Museau", T, 0, -0.6, 3.6, 4.0, 3.6, 2.0, gris)
	dans(an, "Levre", T, 0, -2.0, 4.4, 2.6, 1.0, 1.0, fonce)
	-- deux cornes : la grande sur le nez, la petite derrière
	chaine(an, "Corne", { p(T, 0, 0.8, 3.6), p(T, 0, 3.4, 4.4), p(T, 0, 5.4, 4.2) }, { 2.0, 1.4, 0.5 }, { 2.0, 1.4, 0.5 }, corne)
	chaine(an, "Corne2", { p(T, 0, 1.6, 1.4), p(T, 0, 3.6, 1.4) }, { 1.4, 0.6 }, { 1.4, 0.6 }, corne)
	for _, s in COTES do
		chaine(an, "Oreille" .. s[1], { p(T, s[2] * 1.8, 1.4, -2.0), p(T, s[2] * 2.4, 3.8, -2.4) }, { 1.2, 0.8 }, { 0.6, 0.5 }, gris)
	end
	A.yeux(an, T, 2.2, 0.6, 1.6, 0.6)
	-- touffe d'herbe sèche au coin des lèvres
	for i = 1, 3 do
		local a = p(T, 1.4, -1.9, 4.6)
		plat(an, "Herbe" .. i, a, a + v(1.4 + i * 0.3, 0.6 + i * 0.5, 0.4), 0.3, 0.2, herbe, Vector3.zAxis)
	end
end)

-- 6. Léopard (Rare) : rosettes, une fleur de baobab derrière l'oreille
ajouter("Leopard", 6, "Rare", function(an)
	local or_, creme, rosette, nez = c("#E8B24A"), c("#FBF0D8"), c("#3A2A1E"), c("#C0705A")
	bloc(an, "Corps", v(0, 9.0, -0.4), 5.6, 5.0, 13.0, or_)
	bloc(an, "Poitrine", v(0, 8.8, 5.0), 5.2, 5.6, 3.4, or_)
	bloc(an, "Ventre", v(0, 6.6, 0), 4.6, 1.0, 10.0, creme)
	-- rosettes : un anneau sombre autour d'un fond doré plus foncé
	local ros = { { 10.0, 3.2 }, { 8.4, 1.2 }, { 10.4, -0.8 }, { 8.2, -2.8 }, { 10.2, -4.6 }, { 8.8, 4.6 } }
	for i, r in ros do
		for _, s in COTES do
			bloc(an, "Rosette" .. s[1] .. i, v(s[2] * 2.85, r[1], r[2]), 0.2, 1.2, 1.2, rosette, { cube = true })
			bloc(an, "RosetteCoeur" .. s[1] .. i, v(s[2] * 2.95, r[1], r[2]), 0.2, 0.6, 0.6, c("#C8902A"), { cube = true })
		end
	end
	for i = 1, 4 do
		bloc(an, "TacheDos" .. i, v((i % 2 - 0.5) * 1.6, 11.6, 4.0 - i * 2.4), 0.8, 0.2, 0.8, rosette, { cube = true })
	end
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.8, 7.6, 4.6, or_, { ep = 1.5, couleurPied = creme })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.9, 8.6, -4.6, or_, { ep = 1.6, cuisse = 1.5, couleurPied = creme })
	end
	-- longue queue qui remonte au bout
	local q = A.courbe(v(0, 10.4, -6.8), v(0, 8.0, -10.0), v(0, 3.4, -11.0), v(0, 4.8, -13.6), 5)
	chaine(an, "Queue", q, A.degrade(1.3, 0.7, 5), A.degrade(1.3, 0.7, 5), or_)
	bloc(an, "QueueBout", q[#q] + v(0, 0.4, -0.2), 0.9, 1.0, 0.9, rosette, { cube = true })
	chaine(an, "Cou", { v(0, 10.2, 5.4), v(0, 11.8, 6.8) }, { 3.4, 3.0 }, { 3.4, 3.0 }, or_)
	local T = A.repere(v(0, 13.2, 7.8), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 3.8, 4.0, or_)
	dans(an, "Museau", T, 0, -1.0, 2.6, 2.6, 1.8, 1.6, creme)
	dans(an, "Nez", T, 0, -0.2, 3.45, 1.0, 0.7, 0.3, nez, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.5, 2.2, -0.4, 1.2, 1.2, 0.6, or_)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.5, 2.15, -0.05, 0.7, 0.7, 0.2, rosette, { cube = true })
		dans(an, "TacheJoue" .. s[1], T, s[2] * 2.25, -0.4, 0.8, 0.2, 0.5, 0.5, rosette, { cube = true })
	end
	A.yeux(an, T, 1.25, 0.6, 2.05, 0.8, c("#9AD04A"))
	-- fleur de baobab blanche derrière l'oreille gauche
	fleur(an, "Fleur", p(T, -2.4, 2.4, -1.0), 1.4, c("#FFFFFF"), c("#FFD84A"))
end)

-- 7. Girafe (Épique) : une feuille d'acacia au bord des lèvres
ajouter("Girafe", 7, "Epique", function(an)
	local fond, tache, fonce, ossicone = c("#F2D49A"), c("#B86A2A"), c("#5A3A22"), c("#4A3020")
	-- corps court et incliné, pattes très longues, cou immense
	bloc(an, "Corps", v(0, 15.6, -0.4), 5.6, 5.4, 9.0, fond, { rot = rot(12) })
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.7, 14.0, 3.0, fond, { ep = 1.2, pied = 1.0, couleurPied = fonce, sabot = true })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.8, 13.6, -3.6, fond, { ep = 1.3, cuisse = 1.6, pied = 1.0, couleurPied = fonce, sabot = true })
		-- taches en plaques sur le flanc
		for i, t in { { 17.0, 2.4 }, { 15.0, 0.6 }, { 16.6, -1.4 }, { 14.4, -2.8 }, { 16.0, -3.0 } } do
			bloc(an, "Tache" .. s[1] .. i, v(s[2] * 2.85, t[1], t[2]), 0.2, 1.4, 1.6, tache, { cube = true, rot = rot(12) })
		end
	end
	chaine(an, "Queue", { v(0, 15.6, -4.8), v(0, 11.6, -5.6) }, { 0.4, 0.3 }, { 0.4, 0.3 }, fond)
	bloc(an, "QueueTouffe", v(0, 11.0, -5.7), 0.8, 1.4, 0.8, fonce)
	local cou = { v(0, 17.4, 3.6), v(0, 21.6, 5.0), v(0, 25.8, 6.0), v(0, 29.0, 6.6) }
	chaine(an, "Cou", cou, { 3.2, 2.6, 2.2, 1.9 }, { 3.6, 2.8, 2.4, 2.0 }, fond)
	for i = 1, 3 do
		local o = cou[i]:Lerp(cou[i + 1], 0.5)
		for _, s in COTES do
			bloc(an, "TacheCou" .. s[1] .. i, o + v(s[2] * (1.5 - i * 0.2), 0, 0), 0.2, 1.4, 1.2 - i * 0.1, tache, { cube = true })
		end
	end
	-- petite crinière sombre le long de la nuque
	for i = 0, 4 do
		local o = v(0, 18.4, 2.4):Lerp(v(0, 29.0, 5.6), i / 4)
		bloc(an, "Criniere" .. i, o, 0.5, 1.6, 0.6, fonce, { cube = true, rot = rot(-20) })
	end
	local T = A.repere(v(0, 30.2, 7.4), -20)
	dans(an, "Tete", T, 0, 0, 0, 2.6, 2.6, 3.0, fond)
	chaine(an, "Museau", { p(T, 0, -0.3, 1.2), p(T, 0, -0.6, 3.6) }, { 2.0, 1.6 }, { 1.8, 1.4 }, fond)
	dans(an, "Bout", T, 0, -0.6, 3.75, 1.6, 1.2, 0.4, c("#8A6A50"))
	for _, s in COTES do
		-- ossicones à bout sombre, oreilles en feuille
		chaine(an, "Ossicone" .. s[1], { p(T, s[2] * 0.6, 1.2, -0.6), p(T, s[2] * 0.7, 2.6, -0.8) }, { 0.45, 0.4 }, { 0.45, 0.4 }, fond)
		dans(an, "OssiconeBout" .. s[1], A.repere(p(T, s[2] * 0.7, 2.8, -0.8), 0), 0, 0, 0, 0.7, 0.6, 0.7, ossicone)
		dans(an, "Oreille" .. s[1], T, s[2] * 1.7, 0.7, -0.6, 1.6, 0.5, 0.7, fond, { rot = rot(0, 0, -s[2] * 20) })
	end
	A.yeux(an, T, 1.15, 0.3, 1.2, 0.6)
	-- feuille d'acacia au bord des lèvres
	local f0 = p(T, 0.8, -1.2, 3.4)
	chaine(an, "Brindille", { f0, f0 + v(2.6, -0.4, 0.6) }, { 0.2, 0.2 }, { 0.2, 0.2 }, c("#6A4A2A"))
	for i = 1, 3 do
		local o = f0:Lerp(f0 + v(2.6, -0.4, 0.6), i / 3.4)
		plat(an, "Feuille" .. i, o, o + v(0.3, 0.9, 0.2), 0.8, 0.15, c("#6AB04A"), Vector3.zAxis)
		plat(an, "FeuilleBas" .. i, o, o + v(0.3, -0.9, 0.2), 0.8, 0.15, c("#4A9A3A"), Vector3.zAxis)
	end
end)

-- 8. Éléphant (Mythique) : une douche fraîche au bout de la trompe
ajouter("Elephant", 8, "Mythique", function(an)
	local C = { peau = c("#8E8A94"), ombre = c("#6E6A74"), defense = c("#F4EEDC"), oreille = c("#C89AA0") }
	local T = elephant(an, C)
	-- trompe levée en S au-dessus de la tête, la douche en jet de gouttes
	local tr = { p(T, 0, -1.4, 2.8), p(T, 0, -3.6, 4.6), p(T, 0, -2.6, 6.6), p(T, 0, 0.6, 7.6), p(T, 0, 4.0, 7.0), p(T, 0, 6.4, 5.6) }
	chaine(an, "Trompe", tr, A.degrade(2.4, 1.2, 6), A.degrade(2.4, 1.2, 6), C.peau)
	local bout = tr[#tr]
	for i = 1, 3 do
		bloc(an, "PliTrompe" .. i, tr[i + 1] + v(0, 0, 0.1), 2.6 - i * 0.3, 0.3, 2.6 - i * 0.3, C.ombre, { cube = true })
	end
	-- la douche : un jet relié au bout de la trompe, qui retombe en gerbe de gouttes collées les unes aux autres
	local eau, eauC = c("#5AB8FF"), c("#BFE8FF")
	local jet = { bout, bout + v(0, 2.0, -0.8), bout + v(0, 2.8, -2.6) }
	chaine(an, "Jet", jet, { 1.0, 0.9, 0.7 }, { 1.0, 0.9, 0.7 }, eauC)
	for i = 1, 5 do
		local a = math.rad(-90 + i * 30)
		bloc(an, "Goutte" .. i, jet[3] + v(math.sin(a) * 0.7, -0.5 - (i % 2) * 0.4, -0.3), 0.8, 1.0, 0.8, i % 2 == 0 and eau or eauC, { cube = true })
	end
end)

-- 9. Éléphant blanc (Secret) : la légende blanche de la savane, couronnée de fleurs
ajouter("ElephantBlanc", 0, "Secret", function(an)
	local C = { peau = c("#F4F2F6"), ombre = c("#D8D4E0"), defense = c("#FFE9A0"), oreille = c("#FFD0DC") }
	local T = elephant(an, C)
	-- trompe qui descend et s'enroule vers l'avant
	local tr = { p(T, 0, -1.4, 2.8), p(T, 0, -4.0, 4.0), p(T, 0, -7.0, 4.6), p(T, 0, -9.4, 5.6), p(T, 0, -10.0, 7.4), p(T, 0, -8.8, 8.4) }
	chaine(an, "Trompe", tr, A.degrade(2.4, 1.2, 6), A.degrade(2.4, 1.2, 6), C.peau)
	-- couronne de fleurs sur le front
	local couleurs = { c("#FF7AB0"), c("#FFD84A"), c("#B07AFF"), c("#FF9A4A") }
	for i = 0, 4 do
		local a = math.rad(-60 + i * 30)
		fleur(an, "Fleur" .. i, p(T, math.sin(a) * 3.0, 4.2 + math.cos(a) * 0.2, 0.8 - math.abs(math.sin(a)) * 1.4), 1.2, couleurs[i % 4 + 1], c("#FFF4C0"))
	end
	-- caparaçon doré sur le dos, frange de pampilles
	bloc(an, "Tapis", v(0, 17.75, 0), 9.0, 0.3, 7.0, c("#D8A030"), { cube = true })
	for _, s in COTES do
		bloc(an, "TapisFlanc" .. s[1], v(s[2] * 5.65, 15.4, 0), 0.3, 4.6, 7.0, c("#C83A5A"), { cube = true })
		for i = -2, 2 do
			bloc(an, "Pampille" .. s[1] .. (i + 3), v(s[2] * 5.75, 12.7, i * 1.5), 0.3, 0.8, 0.5, c("#FFD84A"), { cube = true })
		end
	end
end)

if _G.AnimVers then
	return A.zone(6, ANIMAUX, _G.AnimVers)
end
return A.zone(6, ANIMAUX)
