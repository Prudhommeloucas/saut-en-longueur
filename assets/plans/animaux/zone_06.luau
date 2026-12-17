--!nocheck
-- Animaux de la zone 6 (Savane), anatomie naturelle (T-410). Modèles et motifs repris un par un le 2026-12-17 : silhouette
-- juste, peu de motifs, grands et lisibles sur mobile. Après 00_outils.luau. Remplace les 9 modèles de la zone 6 dans
-- ReplicatedStorage.Assets.Animaux (ou range-les dans _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49).
-- Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local NOIR, BLANC = A.NOIR, A.BLANC
local c = A.c
local CUBE = A.CUBE
local COTES = { { "G", -1 }, { "D", 1 } }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Pièce plate de a à b (monde), à plat dans le plan de normale nrm
local function plat(an, nom, a, b, larg, ep, couleur, nrm)
	A.segment(an, nom, a, b, larg, ep, couleur, { cote = (b - a).Unit:Cross(nrm) })
end

-- Fleur à cinq pétales dans le repère F (face à l'avant), taille t
local function fleur(an, nom, F, t, petale, coeur)
	for i = 0, 4 do
		dans(an, nom .. "Petale" .. i, F * CFrame.Angles(0, 0, math.rad(72 * i + 10)), 0, t * 0.39, -0.02 * t * i, t * 0.37, t * 0.57, t * 0.1, petale, CUBE)
	end
	dans(an, nom .. "Coeur", F, 0, 0, t * 0.11, t * 0.33, t * 0.33, t * 0.2, coeur, CUBE)
end

-- Éléphant commun aux rangs 8 et 0 : C = couleurs (peau, ombre, defense, oreille). Renvoie le repère de la tête et la
-- surface du corps.
local function elephant(an, C)
	local CORPS = A.tronc(an, "Corps", 12.6, -1.0, 10.0, 9.6, 9.6, C.peau)
	A.tronc(an, "Epaules", 13.0, 3.6, 9.4, 9.8, 5.2, C.peau)
	A.tronc(an, "Croupe", 12.0, -5.8, 9.5, 9.0, 5.0, C.peau)
	bloc(an, "Ventre", v(0, 8.0, -1.0), 7.6, 1.6, 10.0, C.ombre)
	for _, s in COTES do
		local x, av, ar = s[2] * 2.9, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.os(an, av, v(x, 10.4, 3.9), v(x, 1.0, 3.6), 3.5, 3.8, C.peau)
		A.os(an, ar, v(x, 11.2, -5.8), v(x, 4.8, -5.2), 3.6, 4.7, C.peau)
		A.os(an, ar .. "2", v(x, 5.6, -5.3), v(x, 1.0, -5.9), 3.15, 3.5, C.peau)
		for _, l in { { av, 3.7 }, { ar, -5.7 } } do
			bloc(an, l[1] .. "Pied", v(x, 0.8, l[2]), 3.9, 1.6, 4.2, C.peau)
			for i = -1, 1 do
				bloc(an, l[1] .. "Ongle" .. (i + 2), v(x + i * 1.15, 0.55, l[2] + 2.1), 0.85, 0.8, 0.3, C.defense, CUBE)
			end
		end
	end
	chaine(an, "Queue", { v(0, 14.4, -8.0), v(0, 10.6, -9.2), v(0, 7.6, -9.0) }, { 0.9, 0.7, 0.6 }, { 0.9, 0.7, 0.6 }, C.peau)
	bloc(an, "QueueTouffe", v(0, 6.9, -9.0), 1.0, 1.8, 1.0, C.ombre)
	A.segment(an, "Cou", v(0, 13.8, 4.6), v(0, 15.6, 7.4), 6.6, 7.4, C.peau)
	local T = A.repere(v(0, 16.2, 8.4), 6)
	dans(an, "Tete", T, 0, 0, 0, 6.4, 6.6, 5.2, C.peau)
	dans(an, "Front", T, 0, 3.0, -0.2, 4.8, 2.2, 4.0, C.peau)
	for _, s in COTES do
		-- grandes oreilles en éventail, attachées à la tête et ouvertes vers l'arrière ; la face de devant est rosée
		local E = T * CFrame.new(v(s[2] * 2.9, 0.6, -0.6)) * rot(0, s[2] * 38)
		local n = s[1]
		dans(an, "Oreille" .. n, E, 0, 0.6, -2.4, 0.7, 7.2, 4.6, C.peau)
		dans(an, "Oreille" .. n .. "Bord", E, 0, 0.9, -3.0, 0.62, 5.2, 6.4, C.peau)
		dans(an, "Oreille" .. n .. "Lobe", E, 0, -3.2, -1.9, 0.62, 2.4, 2.8, C.peau)
		dans(an, "OreilleInt" .. n .. "1", E, s[2] * 0.3, 0.6, -2.4, 0.34, 5.6, 3.0, C.oreille, CUBE)
		dans(an, "OreilleInt" .. n .. "2", E, s[2] * 0.3, 0.9, -2.9, 0.4, 3.8, 4.6, C.oreille, CUBE)
		dans(an, "OreilleInt" .. n .. "3", E, s[2] * 0.3, -2.7, -1.9, 0.4, 1.9, 1.4, C.oreille, CUBE)
		-- défenses qui sortent sous la tête et remontent vers l'avant
		local d = { p(T, s[2] * 1.9, -2.2, 1.6), p(T, s[2] * 2.2, -4.1, 4.0), p(T, s[2] * 2.1, -4.1, 6.2), p(T, s[2] * 1.8, -3.0, 7.8) }
		chaine(an, "Defense" .. n, d, { 1.2, 1.1, 0.9, 0.6 }, { 1.2, 1.1, 0.9, 0.6 }, C.defense)
	end
	A.yeux(an, T, 2.75, 0.9, 2.9, 1.15)
	return T, CORPS
end

-- 1. Suricate (Commun) : debout pour guetter, un scarabée entre les pattes
ajouter("Suricate", 1, "Commun", function(an)
	an.e = 0.1
	local sable, creme, fonce = c("#D8B888"), c("#F2E2C2"), c("#5A4430")
	-- dressé, corps fin plus large aux hanches, queue en appui
	local CORPS = A.os(an, "Corps", v(0, 8.3, 0.4), v(0, 2.2, -0.3), 2.5, 2.4, sable)
	bloc(an, "Bassin", v(0, 2.9, -0.3), 3.1, 3.0, 2.9, sable)
	dans(an, "Ventre", CORPS.R, 0, -1.0, 0.3, 1.8, 0.7, 4.8, creme)
	for _, s in COTES do
		local x, av, ar = s[2] * 1.2, "PatteAv" .. s[1], "PatteAr" .. s[1]
		bloc(an, ar, v(x, 2.0, 0.2), 1.3, 2.8, 2.3, sable)
		bloc(an, ar .. "Pied", v(x, 0.32, 1.1), 1.0, 0.64, 2.4, sable)
		bloc(an, ar .. "Griffe", v(x, 0.22, 2.3), 0.8, 0.34, 0.4, fonce, CUBE)
		chaine(an, av, { v(s[2] * 1.3, 7.5, 0.6), v(s[2] * 1.5, 5.9, 1.2), v(s[2] * 0.75, 5.5, 2.2) }, { 0.95, 0.8, 0.65 }, { 0.95, 0.8, 0.65 }, sable)
		bloc(an, av .. "Griffe", v(s[2] * 0.62, 5.45, 2.4), 0.5, 0.55, 0.5, fonce, CUBE)
	end
	-- scarabée vert tenu contre le ventre
	bloc(an, "Scarabee", v(0, 5.4, 2.4), 1.1, 1.3, 0.9, c("#2E8A5A"))
	bloc(an, "ScarabeeTete", v(0, 6.2, 2.4), 0.7, 0.45, 0.6, c("#1E4A3A"), CUBE)
	bloc(an, "ScarabeeRaie", v(0, 5.4, 2.87), 0.14, 1.2, 0.16, c("#1E4A3A"), CUBE)
	chaine(an, "Queue", { v(0, 1.9, -1.2), v(0, 0.8, -3.0), v(0, 0.45, -5.0) }, { 1.1, 0.85, 0.65 }, { 1.1, 0.85, 0.65 }, sable)
	A.segment(an, "QueueBout", v(0, 0.45, -4.9), v(0, 0.8, -6.4), 0.62, 0.62, fonce)
	A.segment(an, "Cou", v(0, 7.6, 0.4), v(0, 9.2, 0.7), 1.9, 1.9, sable)
	local T = A.repere(v(0, 9.9, 0.8), -2)
	dans(an, "Tete", T, 0, 0, 0, 2.7, 2.3, 2.4, sable)
	chaine(an, "Museau", { p(T, 0, -0.35, 0.9), p(T, 0, -0.5, 2.0), p(T, 0, -0.55, 2.7) }, { 1.5, 1.1, 0.8 }, { 1.2, 0.9, 0.7 }, creme)
	dans(an, "Nez", T, 0, -0.35, 2.75, 0.6, 0.45, 0.34, NOIR, CUBE)
	-- lunettes sombres autour des yeux, petites oreilles basses
	A.oeil(an, T, 0.82, 0.32, 1.2, 0.9, c("#D08A34"), fonce, true)
	for _, s in COTES do
		dans(an, "LunetteCoin" .. s[1], T, s[2] * 1.2, 0.2, 0.95, 0.44, 0.75, 0.5, fonce, CUBE)
		dans(an, "Oreille" .. s[1], T, s[2] * 1.42, 0.25, -0.35, 0.4, 0.95, 0.8, fonce)
	end
end)

-- 2. Gazelle (Commun) : une fleur jaune à la base de la corne
ajouter("Gazelle", 2, "Commun", function(an)
	an.e = 0.13
	local fauve, blanc, noir, corne = c("#D49A5A"), c("#F6EEE2"), c("#3A2A20"), c("#4A3C32")
	local CORPS = A.tronc(an, "Corps", 9.6, -0.4, 3.9, 3.7, 7.4, fauve)
	A.tronc(an, "Epaules", 9.6, 3.0, 3.7, 4.2, 3.0, fauve)
	A.tronc(an, "Croupe", 9.35, -4.0, 4.1, 3.9, 3.0, fauve)
	bloc(an, "Ventre", v(0, 7.42, -0.35), 3.3, 1.5, 7.2, blanc)
	-- la bande noire du flanc, entre le fauve et le blanc : c'est elle qu'on reconnaît
	for _, s in COTES do
		A.flanc(an, "CorpsBande" .. s[1] .. "1", CORPS, s[2], -1.3, 0.0, 0.95, 5.4, 4, an.e * 1.3, noir)
		A.flanc(an, "CorpsBande" .. s[1] .. "2", CORPS, s[2], -1.0, 1.4, 0.85, 2.2, 10, an.e * 2, noir)
	end
	bloc(an, "CroupeFesse", v(0, 9.0, -5.45), 2.9, 2.8, 0.5, blanc, CUBE)
	chaine(an, "Queue", { v(0, 11.2, -5.4), v(0, 9.2, -6.2) }, { 0.8, 0.7 }, { 0.8, 0.7 }, noir)
	for _, s in COTES do
		local x, av, ar = s[2] * 1.3, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.os(an, av, v(x, 8.6, 3.2), v(x, 4.4, 3.1), 1.2, 1.6, fauve)
		A.os(an, av .. "2", v(x, 4.9, 3.1), v(x, 0.6, 3.3), 0.85, 0.9, fauve)
		A.os(an, ar, v(x, 9.4, -4.0), v(x, 5.6, -3.2), 1.6, 2.8, fauve)
		A.os(an, ar .. "2", v(x, 6.2, -3.2), v(x, 4.0, -4.7), 1.05, 1.2, fauve)
		A.os(an, ar .. "3", v(x, 4.5, -4.65), v(x, 0.6, -4.4), 0.85, 0.9, fauve)
		bloc(an, av .. "Pied", v(x, 0.4, 3.4), 1.0, 0.8, 1.3, noir, CUBE)
		bloc(an, ar .. "Pied", v(x, 0.4, -4.3), 1.0, 0.8, 1.3, noir, CUBE)
	end
	chaine(an, "Cou", { v(0, 10.4, 3.4), v(0, 12.6, 4.9), v(0, 14.6, 5.7) }, { 2.2, 1.8, 1.6 }, { 2.6, 2.1, 1.8 }, fauve)
	bloc(an, "Poitrail", v(0, 9.0, 4.5), 2.3, 2.6, 0.5, blanc)
	local T = A.repere(v(0, 15.2, 6.3), -14)
	dans(an, "Tete", T, 0, 0, 0, 2.5, 2.4, 2.8, fauve)
	chaine(an, "Museau", { p(T, 0, -0.35, 1.0), p(T, 0, -0.7, 2.9) }, { 1.7, 1.3 }, { 1.6, 1.2 }, fauve)
	dans(an, "MuseauBout", T, 0, -0.85, 3.0, 1.4, 1.1, 0.7, blanc, CUBE)
	dans(an, "Nez", T, 0, -0.45, 3.35, 0.9, 0.5, 0.34, NOIR, CUBE)
	for _, s in COTES do
		-- trait noir de l'œil au nez, blanc au-dessus
		dans(an, "JoueTrait" .. s[1], T, s[2] * 0.8, -0.5, 2.0, 0.3, 0.42, 1.7, noir, { cube = true, rot = rot(-10) })
		dans(an, "MasqueBlanc" .. s[1], T, s[2] * 0.7, 0.35, 1.42, 0.5, 1.0, 0.3, blanc, CUBE)
		chaine(an, "Oreille" .. s[1], { p(T, s[2] * 0.9, 0.7, -0.8), p(T, s[2] * 1.9, 1.5, -1.2), p(T, s[2] * 2.7, 1.9, -1.4) }, { 1.0, 1.1, 0.6 }, { 0.5, 0.5, 0.4 }, fauve, { cote = Vector3.zAxis })
		-- cornes en lyre
		local pts = { p(T, s[2] * 0.55, 1.0, -0.2), p(T, s[2] * 0.95, 2.3, -0.9), p(T, s[2] * 0.95, 3.7, -1.4), p(T, s[2] * 0.6, 5.0, -1.1) }
		chaine(an, "Corne" .. s[1], pts, { 0.8, 0.7, 0.6, 0.45 }, { 0.8, 0.7, 0.6, 0.45 }, corne)
	end
	A.yeux(an, T, 1.14, 0.27, 1.24, 1.1)
	fleur(an, "Fleur", A.repere(p(T, 1.0, 1.6, 0.5), 10, -15), 1.7, c("#FFD84A"), c("#E87A2A"))
end)

-- 3. Hyène (Peu commun) : dos en pente, un os à ronger
ajouter("Hyene", 3, "PeuCommun", function(an)
	an.e = 0.09
	local fauve, tache, fonce, os = c("#C0A274"), c("#5E4632"), c("#3A2E26"), c("#F0E8D4")
	-- avant haut et massif, arrière bas : le dos descend vers la queue
	local CORPS = A.tronc(an, "Corps", 8.7, -0.6, 4.6, 4.6, 6.8, fauve, 12)
	local EPAULES = A.tronc(an, "Epaules", 9.4, 2.9, 5.0, 5.8, 4.4, fauve, 8)
	local CROUPE = A.tronc(an, "Croupe", 7.5, -4.1, 4.4, 4.3, 3.6, fauve, 18)
	bloc(an, "Ventre", v(0, 6.35, -0.5), 3.3, 1.0, 6.0, c("#D8C49C"), { rot = rot(10) })
	for _, t in {
		{ "G", EPAULES, 1.0, 0.7, 1.2, 1.3, 12 }, { "G", EPAULES, -0.8, -0.6, 1.0, 1.2, -15 },
		{ "G", CORPS, 0.7, 0.6, 1.1, 1.2, -10 }, { "G", CORPS, -0.7, -0.7, 1.0, 1.1, 15 }, { "G", CORPS, 0.6, -1.7, 1.0, 1.0, 10 },
		{ "G", CROUPE, 0.6, -0.5, 1.1, 1.1, -12 },
		{ "D", EPAULES, 1.1, -0.4, 1.2, 1.2, -12 }, { "D", EPAULES, -0.6, 0.8, 1.0, 1.2, 15 },
		{ "D", CORPS, -0.5, 0.7, 1.1, 1.2, 12 }, { "D", CORPS, 0.8, -0.5, 1.1, 1.1, -10 }, { "D", CORPS, -0.6, -1.8, 0.9, 1.0, -15 },
		{ "D", CROUPE, 0.8, -0.7, 1.0, 1.1, 12 },
	} do
		A.tache(an, "CorpsTache" .. #an.pieces, t[2], t[1] == "G" and -1 or 1, t[3], t[4], t[5], t[6], t[7], tache)
	end
	-- crinière courte, de la nuque au milieu du dos
	chaine(an, "Criniere", { v(0, 13.0, 5.4), v(0, 12.5, 3.2), v(0, 11.2, 0.2) }, { 1.0, 1.1, 0.8 }, { 1.4, 1.5, 0.9 }, fonce)
	for _, s in COTES do
		local x, k, av, ar = s[2] * 1.65, s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		local bras = A.os(an, av, v(x, 8.4, 3.4), v(x, 4.2, 3.1), 1.7, 2.1, fauve)
		A.os(an, av .. "2", v(x, 4.8, 3.1), v(x, 0.7, 3.5), 1.3, 1.45, fauve)
		local cuisse = A.os(an, ar, v(x, 7.4, -4.2), v(x, 4.2, -3.2), 1.9, 2.8, fauve)
		A.os(an, ar .. "2", v(x, 4.9, -3.3), v(x, 2.7, -4.9), 1.3, 1.5, fauve)
		A.os(an, ar .. "3", v(x, 3.3, -4.8), v(x, 0.7, -4.5), 1.15, 1.2, fauve)
		A.tache(an, av .. "Tache", bras, 0, 0.2 * k, 0.6, 0.9, 1.1, 12 * k, tache)
		A.tache(an, ar .. "Tache1", cuisse, 0, 0.5 * k, -0.2, 1.0, 1.0, 12 * k, tache)
		A.tache(an, ar .. "Tache2", cuisse, 0, -0.6 * k, 0.9, 0.8, 0.9, -12 * k, tache)
		bloc(an, av .. "Pied", v(x, 0.55, 3.8), 1.6, 1.1, 2.1, fonce)
		bloc(an, ar .. "Pied", v(x, 0.55, -4.1), 1.5, 1.1, 2.0, fonce)
	end
	A.segment(an, "Queue", v(0, 8.2, -5.6), v(0, 6.2, -6.8), 0.9, 0.9, fauve)
	A.segment(an, "QueueTouffe", v(0, 6.6, -6.6), v(0, 4.2, -7.2), 1.3, 1.3, fonce)
	A.os(an, "Cou", v(0, 10.4, 3.8), v(0, 11.4, 6.8), 3.5, 3.7, fauve)
	local T = A.repere(v(0, 11.6, 7.8), -5)
	dans(an, "Tete", T, 0, 0, 0, 4.1, 3.5, 3.4, fauve)
	dans(an, "Museau", T, 0, -0.75, 2.3, 2.6, 1.8, 2.4, fonce)
	dans(an, "MuseauPont", T, 0, 0.15, 2.0, 1.6, 0.9, 1.6, fauve)
	dans(an, "Nez", T, 0, -0.2, 3.5, 1.2, 0.8, 0.4, NOIR, CUBE)
	A.oeil(an, T, 1.12, 0.5, 1.68, 0.9, c("#B8742A"), fonce, true)
	for _, s in COTES do
		-- grandes oreilles rondes
		dans(an, "Oreille" .. s[1], T, s[2] * 1.6, 2.1, -0.5, 2.0, 1.6, 0.65, fauve)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.6, 2.1, -0.14, 1.2, 0.9, 0.14, fonce, CUBE)
	end
	-- l'os à ronger en travers de la gueule
	dans(an, "Os", T, 0, -1.75, 2.9, 4.0, 0.75, 0.75, os)
	for _, s in COTES do
		dans(an, "OsBout" .. s[1] .. "1", T, s[2] * 2.1, -1.38, 2.9, 0.85, 0.8, 0.95, os, CUBE)
		dans(an, "OsBout" .. s[1] .. "2", T, s[2] * 2.1, -2.12, 2.9, 0.72, 0.8, 0.8, os, CUBE)
	end
end)

-- 4. Zèbre (Peu commun) : un pique-bœuf pour ami sur le dos
ajouter("Zebre", 4, "PeuCommun", function(an)
	local blanc, noir = c("#F4F4F4"), c("#22222A")
	local CORPS = A.tronc(an, "Corps", 9.7, -0.3, 5.0, 5.0, 8.0, blanc)
	local EPAULES = A.tronc(an, "Epaules", 9.8, 3.6, 5.5, 5.4, 3.8, blanc)
	local CROUPE = A.tronc(an, "Croupe", 9.9, -4.2, 5.2, 5.3, 4.0, blanc)
	-- rayures : droites sur l'épaule, de plus en plus couchées vers la croupe
	for _, t in {
		{ EPAULES, { -2.4, 1.0, 0.7 }, { -0.5, 1.1, 0.75 }, { 1.4, 0.8, 0.7 }, { 3.2, 0.9, 0.25 } },
		{ EPAULES, { -2.4, -0.5, 0.7 }, { -0.5, -0.4, 0.8 }, { 1.4, -0.6, 0.7 }, { 2.6, -0.5, 0.25 } },
		{ CORPS, { -2.5, 1.1, 0.7 }, { -0.5, 1.2, 0.8 }, { 1.2, 0.9, 0.7 }, { 2.7, 1.0, 0.25 } },
		{ CORPS, { -2.5, -0.5, 0.7 }, { -0.5, -0.4, 0.8 }, { 1.2, -0.8, 0.7 }, { 2.5, -1.1, 0.25 } },
		{ CROUPE, { -2.6, 1.7, 0.7 }, { -0.5, 1.6, 0.8 }, { 1.0, 1.0, 0.75 }, { 2.6, -0.4, 0.3 } },
		{ CROUPE, { -2.6, 0.2, 0.7 }, { -0.5, 0.0, 0.8 }, { 0.7, -0.5, 0.7 }, { 1.7, -1.5, 0.3 } },
	} do
		local pts = { t[2], t[3], t[4], t[5] }
		for _, s in COTES do
			A.trait(an, "CorpsRaie" .. s[1] .. #an.pieces .. "x", t[1], s[2], pts, noir)
		end
	end
	for _, s in COTES do
		local x, av, ar = s[2] * 1.65, "PatteAv" .. s[1], "PatteAr" .. s[1]
		local bras = A.os(an, av, v(x, 8.8, 3.9), v(x, 4.6, 3.7), 1.7, 2.2, blanc)
		local avant = A.os(an, av .. "2", v(x, 5.2, 3.7), v(x, 0.8, 3.9), 1.25, 1.35, blanc)
		local cuisse = A.os(an, ar, v(x, 9.4, -4.4), v(x, 5.4, -3.5), 2.1, 3.3, blanc)
		local jambe = A.os(an, ar .. "2", v(x, 6.1, -3.6), v(x, 3.6, -5.2), 1.45, 1.7, blanc)
		A.os(an, ar .. "3", v(x, 4.2, -5.1), v(x, 0.8, -4.9), 1.2, 1.3, blanc)
		A.bague(an, av .. "Raie1", bras, 0.6, 0.55, noir, nil, 8)
		A.bague(an, av .. "Raie2", avant, -0.9, 0.5, noir, nil, -6)
		A.bague(an, av .. "Raie3", avant, 0.5, 0.45, noir, nil, 6)
		A.bague(an, ar .. "Raie1", cuisse, 0.0, 0.6, noir, nil, 14)
		A.bague(an, ar .. "Raie2", cuisse, 1.3, 0.5, noir, nil, 8)
		A.bague(an, ar .. "Raie3", jambe, 0.3, 0.45, noir, nil, 6)
		bloc(an, av .. "Pied", v(x, 0.55, 4.0), 1.45, 1.1, 1.7, noir)
		bloc(an, ar .. "Pied", v(x, 0.55, -4.75), 1.45, 1.1, 1.7, noir)
	end
	A.segment(an, "Queue", v(0, 11.6, -6.0), v(0, 8.0, -7.2), 0.75, 0.75, blanc)
	A.segment(an, "QueueTouffe", v(0, 8.6, -7.0), v(0, 5.8, -7.5), 1.1, 1.1, noir)
	-- encolure rayée, crinière en brosse dont les mèches prolongent les rayures
	local COU = A.os(an, "Cou", v(0, 10.4, 4.0), v(0, 15.4, 7.0), 2.7, 3.7, blanc)
	for i = 0, 2 do
		A.bague(an, "CouRaie" .. i, COU, -1.1 + i * 1.35, 0.62, noir, nil, 4 - 4 * i)
	end
	for i = 0, 5 do
		dans(an, "Criniere" .. i, COU.R, 0, 2.15 + (i % 2) * 0.12, -1.75 + i * 0.83, 0.8 + (i % 2) * 0.14, 1.3, 0.86, i % 2 == 0 and blanc or noir, CUBE)
	end
	local T = A.repere(v(0, 15.9, 7.9), -28)
	local TETE = A.surface(T, 2.8, 3.0, 3.2)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 3.0, 3.2, blanc)
	local M = A.os(an, "Museau", p(T, 0, -0.3, 1.1), p(T, 0, -0.65, 4.1), 2.1, 2.1, blanc)
	dans(an, "MuseauBout", T, 0, -0.75, 4.2, 2.0, 1.8, 1.1, noir)
	A.bague(an, "TeteRaie", TETE, 0.1, 0.5, noir, 0.3, 0)
	A.flanc(an, "TeteRaieJoue1", TETE, 0, -0.5, -0.1, 0.5, 1.5, 30, 0.07, noir)
	A.flanc(an, "TeteRaieJoue2", TETE, 0, 0.3, -0.9, 0.5, 1.0, 30, 0.07, noir)
	A.bague(an, "MuseauRaie1", M, -0.5, 0.45, noir, 0, 0)
	A.bague(an, "MuseauRaie2", M, 0.5, 0.45, noir, 0.2, 0)
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 0.95, 2.2, -0.9, 0.95, 1.9, 0.65, blanc, { rot = rot(10, 0, -s[2] * 10) })
		dans(an, "OreilleInt" .. s[1], T, s[2] * 0.97, 2.15, -0.55, 0.5, 1.2, 0.2, noir, { cube = true, rot = rot(10, 0, -s[2] * 10) })
	end
	A.yeux(an, T, 1.3, 0.45, 1.5, 0.85)
	-- le pique-bœuf posé sur le dos
	local o = v(0.4, 12.1, -2.2)
	bloc(an, "OiseauCorps", o + v(0, 0.75, 0), 1.1, 1.1, 1.8, c("#8A6238"))
	bloc(an, "OiseauTete", o + v(0, 1.6, 0.8), 0.9, 0.9, 0.9, c("#8A6238"), CUBE)
	bloc(an, "OiseauBec", o + v(0, 1.5, 1.4), 0.4, 0.4, 0.6, c("#FF4A2A"), CUBE)
	bloc(an, "OiseauQueue", o + v(0, 0.8, -1.2), 0.7, 0.3, 1.1, c("#5A3E28"), CUBE)
end)

-- 5. Rhinocéros (Rare) : deux cornes, une touffe d'herbe sèche au coin des lèvres
ajouter("Rhinoceros", 5, "Rare", function(an)
	local gris, fonce, corne, herbe = c("#8E8E94"), c("#65656C"), c("#D8CCB4"), c("#D8C060")
	-- la peau en armure : trois grandes plaques qui se chevauchent, sans trait dessiné
	A.tronc(an, "Corps", 8.3, -0.8, 7.2, 6.8, 7.6, gris)
	A.tronc(an, "Epaules", 8.8, 3.2, 8.0, 7.8, 4.6, gris)
	A.tronc(an, "Croupe", 8.4, -5.0, 7.9, 7.2, 4.4, gris)
	bloc(an, "EpaulesBosse", v(0, 12.6, 3.9), 4.8, 1.8, 3.8, gris)
	bloc(an, "Ventre", v(0, 5.0, -0.9), 5.6, 1.2, 8.0, fonce)
	for _, s in COTES do
		local x, av, ar = s[2] * 2.5, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.os(an, av, v(x, 6.8, 3.4), v(x, 1.0, 3.2), 2.7, 3.0, gris)
		A.os(an, ar, v(x, 7.2, -5.0), v(x, 3.4, -4.6), 2.9, 3.8, gris)
		A.os(an, ar .. "2", v(x, 4.0, -4.7), v(x, 1.0, -5.1), 2.4, 2.6, gris)
		for _, l in { { av, 3.3 }, { ar, -4.9 } } do
			bloc(an, l[1] .. "Pied", v(x, 0.65, l[2]), 3.1, 1.3, 3.3, fonce)
			for i = -1, 1 do
				bloc(an, l[1] .. "Ongle" .. (i + 2), v(x + i * 0.95, 0.42, l[2] + 1.65), 0.7, 0.62, 0.3, corne, CUBE)
			end
		end
	end
	A.segment(an, "Queue", v(0, 10.4, -7.0), v(0, 7.2, -7.8), 0.7, 0.7, gris)
	bloc(an, "QueueTouffe", v(0, 6.8, -7.9), 0.9, 1.4, 0.9, fonce)
	A.os(an, "Cou", v(0, 9.6, 4.6), v(0, 8.4, 8.2), 5.4, 5.8, gris)
	-- tête basse, longue, presque au sol
	local T = A.repere(v(0, 7.7, 9.0), -20)
	dans(an, "Tete", T, 0, 0, 0, 4.6, 4.4, 4.4, gris)
	dans(an, "Museau", T, 0, -0.5, 3.2, 3.8, 3.3, 3.2, gris)
	dans(an, "Levre", T, 0, -1.75, 4.0, 3.4, 1.1, 2.0, fonce)
	chaine(an, "Corne", { p(T, 0, 0.6, 3.9), p(T, 0, 3.2, 4.9), p(T, 0, 5.4, 5.1), p(T, 0, 7.2, 4.6) }, { 2.2, 1.7, 1.2, 0.6 }, { 2.2, 1.7, 1.2, 0.6 }, corne)
	chaine(an, "CorneArriere", { p(T, 0, 1.6, 1.6), p(T, 0, 3.4, 2.0), p(T, 0, 4.6, 1.9) }, { 1.6, 1.2, 0.6 }, { 1.6, 1.2, 0.6 }, corne)
	for _, s in COTES do
		chaine(an, "Oreille" .. s[1], { p(T, s[2] * 1.6, 1.6, -1.5), p(T, s[2] * 2.1, 3.2, -1.4), p(T, s[2] * 2.3, 4.3, -1.3) }, { 1.5, 1.4, 0.8 }, { 0.8, 0.7, 0.6 }, gris)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 2.02, 3.0, -1.02, 0.8, 1.5, 0.2, c("#C08A88"), { cube = true, rot = rot(0, 0, -s[2] * 14) })
		dans(an, "Narine" .. s[1], T, s[2] * 1.2, -0.3, 4.82, 0.7, 0.5, 0.2, fonce, CUBE)
	end
	A.yeux(an, T, 2.1, 0.7, 2.1, 0.95)
	-- touffe d'herbe sèche au coin des lèvres
	for i = 1, 3 do
		local a = p(T, 1.2, -1.8, 4.6)
		plat(an, "LevreHerbe" .. i, a, a + v(1.5 + i * 0.35, -0.4 + i * 0.55, 0.5), 0.5, 0.25 + 0.08 * i, herbe, Vector3.zAxis)
	end
end)

-- 6. Léopard (Rare) : rosettes, une fleur de baobab derrière l'oreille
ajouter("Leopard", 6, "Rare", function(an)
	local or_, creme, sombre, fauve = c("#E8B24A"), c("#FBF0D8"), c("#2E2018"), c("#D6A24E")
	local nez, rose = c("#8A5048"), c("#E0A090")
	-- tronc bas et long, épaules et croupe musclées
	local CORPS = A.tronc(an, "Corps", 8.7, -0.4, 4.8, 4.6, 9.0, or_)
	local EPAULES = A.tronc(an, "Epaules", 8.95, 4.2, 5.4, 5.4, 4.6, or_)
	-- 5.3 et pas 5.2 : sinon son flanc tombe dans le plan d'une face de la cuisse, et la séparation des faces la gonfle
	local CROUPE = A.tronc(an, "Croupe", 8.85, -4.9, 5.3, 5.0, 4.8, or_)
	bloc(an, "Ventre", v(0, 6.65, -0.3), 3.7, 1.3, 9.2, creme)
	bloc(an, "Poitrail", v(0, 8.7, 6.2), 3.0, 3.0, 0.9, creme)
	-- flancs, en repère du monde : { bloc, hauteur, avant, hauteur et longueur du motif, penché, rosette ? }
	local ROBE = {
		G = {
			{ EPAULES, 9.85, 4.4, 1.15, 1.35, 12, true },
			{ CORPS, 9.25, 2.0, 1.1, 1.35, -10, true },
			{ CORPS, 8.15, 0.85, 1.0, 1.2, 14, true },
			{ CORPS, 9.3, -0.35, 1.1, 1.4, 8, true },
			{ CORPS, 8.15, -1.55, 1.0, 1.2, -12, true },
			{ CORPS, 9.25, -2.5, 1.05, 1.2, -8, true },
			{ CROUPE, 9.85, -5.0, 1.1, 1.4, 12, true },
			{ EPAULES, 8.85, 3.35, 0.6, 0.7, -15 },
			{ EPAULES, 8.9, 5.2, 0.5, 0.55, 15 },
			{ CORPS, 8.1, 2.25, 0.5, 0.6, 12 },
			{ CROUPE, 9.1, -3.9, 0.55, 0.6, 12 },
			{ CROUPE, 8.9, -6.1, 0.5, 0.5, -15 },
		},
		D = {
			{ EPAULES, 9.75, 4.1, 1.15, 1.4, -12, true },
			{ CORPS, 8.2, 2.1, 1.0, 1.2, 10, true },
			{ CORPS, 9.3, 1.0, 1.1, 1.4, -8, true },
			{ CORPS, 8.1, -0.3, 1.0, 1.2, -14, true },
			{ CORPS, 9.25, -1.5, 1.1, 1.3, 10, true },
			{ CORPS, 8.2, -2.55, 1.0, 1.1, 8, true },
			{ CROUPE, 9.8, -4.7, 1.1, 1.35, -10, true },
			{ EPAULES, 8.85, 5.0, 0.6, 0.7, 15 },
			{ EPAULES, 8.9, 3.2, 0.5, 0.55, -15 },
			{ CORPS, 9.45, 2.4, 0.5, 0.55, -12 },
			{ CROUPE, 9.0, -3.75, 0.5, 0.5, 12 },
			{ CROUPE, 9.2, -6.0, 0.55, 0.55, 15 },
		},
	}
	-- taches sur les marches, entre les flancs et le dos : { bloc, étage, avant, longueur }
	local ARETES = {
		G = { { EPAULES, 2, 3.5, 0.7 }, { CORPS, 2, 0.95, 0.75 }, { CORPS, 1, -1.6, 0.8 }, { CROUPE, 2, -4.1, 0.7 }, { CROUPE, 1, -5.9, 0.6 } },
		D = { { EPAULES, 1, 5.0, 0.7 }, { CORPS, 2, 2.1, 0.7 }, { CORPS, 1, 0.0, 0.8 }, { CORPS, 2, -2.6, 0.75 }, { CROUPE, 2, -5.6, 0.7 } },
	}
	for _, s in COTES do
		for i, t in ROBE[s[1]] do
			local o = t[1].R.Position
			A.tache(an, "CorpsTache" .. s[1] .. i .. "x", t[1], s[2], t[2] - o.Y, t[3] + o.Z, t[4], t[5], t[6], sombre, t[7] and fauve)
		end
		for i, t in ARETES[s[1]] do
			A.arete(an, "CorpsTacheArete" .. s[1] .. i, t[1], s[2], t[2], t[3] + t[1].R.Position.Z, t[4], sombre)
		end
	end
	-- dos : deux files de grosses taches décalées : { bloc, côté, avant, largeur, longueur, tournée }
	for i, t in {
		{ EPAULES, -0.7, 4.9, 0.7, 0.8, 15 },
		{ EPAULES, 0.75, 3.8, 0.75, 0.7, -20 },
		{ CORPS, -0.75, 2.2, 0.7, 0.85, -15 },
		{ CORPS, 0.7, 1.1, 0.75, 0.8, 20 },
		{ CORPS, -0.65, 0.0, 0.75, 0.75, 10 },
		{ CORPS, 0.75, -1.2, 0.7, 0.85, -18 },
		{ CORPS, -0.7, -2.4, 0.75, 0.8, 15 },
		{ CROUPE, 0.7, -4.2, 0.75, 0.8, 12 },
		{ CROUPE, -0.75, -5.3, 0.7, 0.75, -15 },
	} do
		A.tache(an, "CorpsTacheDos" .. i .. "x", t[1], "dos", t[2], t[3] + t[1].R.Position.Z, t[4], t[5], t[6], sombre)
	end

	for _, s in COTES do
		local x, k = s[2] * 1.95, s[1] == "G" and 1 or -1
		local av, ar = "PatteAv" .. s[1], "PatteAr" .. s[1]
		local bras = A.os(an, av, v(x, 8.4, 4.4), v(x, 4.1, 3.9), 2.0, 2.4, or_)
		local avant = A.os(an, av .. "2", v(x, 4.8, 3.9), v(x, 0.8, 4.35), 1.6, 1.75, or_)
		local cuisse = A.os(an, ar, v(x, 8.7, -5.0), v(x, 4.6, -3.8), 2.3, 3.1, or_)
		local jambe = A.os(an, ar .. "2", v(x, 5.5, -3.9), v(x, 2.7, -5.8), 1.65, 1.85, or_)
		A.os(an, ar .. "3", v(x, 3.4, -5.7), v(x, 0.7, -5.3), 1.35, 1.45, or_)
		-- taches de plus en plus petites vers le bas, visibles des deux côtés de la patte : { membre, nom, y, f, taille }
		for i, t in {
			{ bras, av, 0.45 * k, 0.0, 0.6 },
			{ bras, av, -0.45 * k, 0.75, 0.55 },
			{ bras, av, 0.4 * k, 1.5, 0.5 },
			{ avant, av, -0.3 * k, -0.4, 0.44 },
			{ avant, av, 0.3 * k, 0.4, 0.4 },
			{ cuisse, ar, 0.75 * k, -0.5, 0.6 },
			{ cuisse, ar, -0.65 * k, -0.2, 0.6 },
			{ cuisse, ar, 0.15 * k, 0.75, 0.62 },
			{ cuisse, ar, -0.7 * k, 1.5, 0.5 },
			{ jambe, ar, 0.3 * k, -0.3, 0.46 },
			{ jambe, ar, -0.3 * k, 0.6, 0.42 },
		} do
			A.tache(an, t[2] .. "Tache" .. i .. "x", t[1], 0, t[3], t[4], t[5] * 0.9, t[5] * 1.15, (i % 3 - 1) * 15, sombre)
		end
		bloc(an, av .. "Pied", v(x, 0.6, 4.7), 2.0, 1.2, 2.5, creme)
		bloc(an, ar .. "Pied", v(x, 0.6, -4.9), 2.0, 1.2, 2.5, creme)
	end

	-- très longue queue relevée au bout : taches, deux anneaux, bout sombre
	-- attachée à -7 au moins : plus près, l'animation de l'enclos prend la croupe pour un morceau de queue
	local q = A.courbe(v(0, 10.2, -7.0), v(0, 9.4, -11.2), v(0, 1.4, -10.6), v(0, 5.6, -16.0), 7)
	for i = 1, 7 do
		local d = (q[i + 1] - q[i]).Unit
		local l = (1.3 - 0.05 * i) * (i % 2 == 0 and 1.06 or 1)
		local Q = A.os(an, "Queue" .. i, q[i] - d * 0.3, q[i + 1] + d * 0.15, l, l, i == 7 and sombre or or_)
		if i > 1 and i < 5 then
			dans(an, "QueueTache" .. i, Q.R, 0, l * 0.25, 0, l + 0.16, l * 0.5 + 0.16, 0.6, sombre, CUBE)
		elseif i == 5 or i == 6 then
			A.bague(an, "QueueRaie" .. i, Q, 0, 0.5, sombre)
		end
	end

	-- cou et tête ronde, portés bas et en avant
	local COU = A.os(an, "Cou", v(0, 9.8, 4.6), v(0, 11.9, 7.4), 3.6, 3.6, or_)
	A.dessus(an, "CouTacheDos", COU, 0.1, -0.1, 0.7, 0.6, 15, 0.08, sombre)
	local T = A.repere(v(0, 12.5, 8.4), -4)
	local TETE = A.surface(T, 4.6, 3.9, 3.9)
	local r = TETE.r
	dans(an, "Tete", T, 0, 0, 0, 4.6, 3.9, 3.9, or_)
	dans(an, "Museau", T, 0, -0.95, 2.35, 2.6, 1.4, 1.6, creme)
	dans(an, "MuseauPont", T, 0, -0.05, 2.2, 1.2, 0.95, 1.4, or_)
	dans(an, "Menton", T, 0, -1.75, 1.95, 1.8, 0.6, 1.4, creme)
	dans(an, "Nez", T, 0, -0.25, 3.05, 0.9, 0.44, 0.4, nez, CUBE)
	dans(an, "Bouche", T, 0, -0.8, 3.1, 0.13, 0.66, 0.14, sombre, CUBE)
	-- front : cinq taches en pointe vers le nez
	for i, t in { { -0.95, 0.25, 0.4 }, { 0, 0.25, 0.44 }, { 0.95, 0.25, 0.4 }, { -0.5, 0.75, 0.38 }, { 0.5, 0.75, 0.38 } } do
		dans(an, "TeteTacheFront" .. i, T, t[1], 1.95 - r * t[2], 1.95 - (t[2] > 0.5 and r / 2 or r), t[3], 0.34, 0.16, sombre, CUBE)
	end
	A.dessus(an, "TeteTacheCrane1", TETE, -0.5, -0.2, 0.55, 0.5, 15, 0.08, sombre)
	A.dessus(an, "TeteTacheCrane2", TETE, 0.5, 0.15, 0.5, 0.55, -15, 0.08, sombre)
	A.oeil(an, T, 1.05, 0.28, 1.9, 0.82, c("#A9D65A"), sombre)
	for _, s in COTES do
		local g, n = s[2], s[1]
		dans(an, "Joue" .. n .. "1", T, g * 2.02, -0.8, 0.45, 0.7, 0.8, 1.5, creme, CUBE)
		dans(an, "Joue" .. n .. "2", T, g * 1.98, -1.4, 0.25, 0.7, 0.6, 1.1, creme, CUBE)
		A.flanc(an, "CouTache" .. n, COU, g, 0.35, 0.1 + g * 0.2, 0.6, 0.6, 15, 0.08, sombre)
		A.flanc(an, "TeteTacheJoue" .. n .. "1", TETE, g, 0.7, 0.2 + g * 0.1, 0.46, 0.5, 15, 0.08, sombre)
		A.flanc(an, "TeteTacheJoue" .. n .. "2", TETE, g, 0.15, -0.75, 0.5, 0.46, -12, 0.08, sombre)
		dans(an, "Larme" .. n, T, g * 0.72, -0.28, 1.95, 0.16, 0.5, 0.14, sombre, CUBE)
		-- oreilles rondes : creux rose, dos noir
		dans(an, "Oreille" .. n, T, g * 1.55, 2.2, -0.35, 1.3, 1.1, 0.62, or_)
		dans(an, "OreilleInt" .. n, T, g * 1.55, 2.2, -0.02, 0.7, 0.6, 0.12, rose, CUBE)
		dans(an, "OreilleRaieDos" .. n, T, g * 1.55, 2.25, -0.67, 0.85, 0.7, 0.12, sombre, CUBE)
	end
	-- fleur de baobab derrière l'oreille gauche
	fleur(an, "Fleur", A.repere(p(T, -2.2, 2.2, -0.1), 6, 22), 1.4, BLANC, c("#FFD84A"))
end)

-- 7. Girafe (Épique) : une feuille d'acacia au bord des lèvres
ajouter("Girafe", 7, "Epique", function(an)
	an.e = 0.1
	local fond, tache, fonce, sabot = c("#F4DCA6"), c("#B0622A"), c("#6A4226"), c("#4A3020")
	-- corps court, épaules hautes, dos en pente
	local CORPS = A.tronc(an, "Corps", 15.8, -0.8, 4.9, 5.2, 7.0, fond, 12)
	local EPAULES = A.tronc(an, "Epaules", 16.6, 2.5, 4.85, 6.2, 4.0, fond, 6)
	local CROUPE = A.tronc(an, "Croupe", 15.1, -3.9, 5.0, 4.9, 3.6, fond, 10)
	-- robe en grandes plaques rapprochées, jamais alignées
	for _, t in {
		{ "G", EPAULES, 1.2, 0.2, 2.0, 2.1, 8 }, { "G", EPAULES, -1.1, -0.2, 1.7, 1.9, -8 },
		{ "G", CORPS, 0.75, 0.5, 1.5, 1.8, -6 }, { "G", CORPS, -0.95, -0.2, 1.4, 1.9, 8 }, { "G", CORPS, 0.75, -1.6, 1.5, 1.7, 8 },
		{ "G", CROUPE, 0.6, -0.5, 1.7, 1.8, -8 },
		{ "D", EPAULES, 1.0, -0.2, 1.9, 2.0, -8 }, { "D", EPAULES, -1.2, 0.2, 1.7, 2.0, 8 },
		{ "D", CORPS, -0.75, 0.6, 1.5, 1.8, 8 }, { "D", CORPS, 0.85, -0.3, 1.5, 1.9, -8 }, { "D", CORPS, -0.8, -1.6, 1.4, 1.7, -6 },
		{ "D", CROUPE, 0.7, -0.4, 1.7, 1.8, 8 },
	} do
		A.tache(an, "CorpsTache" .. #an.pieces, t[2], t[1] == "G" and -1 or 1, t[3], t[4], t[5], t[6], t[7], tache)
	end
	A.tache(an, "CorpsTacheDos1", CORPS, "dos", -0.4, 0.4, 1.8, 1.5, 10, tache)
	A.tache(an, "CorpsTacheDos2", CORPS, "dos", 0.4, -1.5, 1.8, 1.4, -10, tache)
	A.tache(an, "CorpsTacheDos3", CROUPE, "dos", 0, -0.5, 1.9, 1.5, 8, tache)
	for _, s in COTES do
		local x, k, av, ar = s[2] * 1.55, s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		local bras = A.os(an, av, v(x, 14.8, 2.9), v(x, 7.4, 2.7), 1.6, 2.1, fond)
		bloc(an, av .. "Genou", v(x, 7.7, 2.75), 1.4, 1.5, 1.55, fond)
		A.os(an, av .. "2", v(x, 7.6, 2.7), v(x, 0.9, 2.9), 1.15, 1.25, fond)
		local cuisse = A.os(an, ar, v(x, 14.8, -3.9), v(x, 9.0, -3.1), 1.9, 3.1, fond)
		A.os(an, ar .. "2", v(x, 9.8, -3.2), v(x, 6.6, -4.9), 1.45, 1.6, fond)
		A.os(an, ar .. "3", v(x, 7.4, -4.8), v(x, 0.9, -4.6), 1.1, 1.25, fond)
		A.tache(an, av .. "Tache1", bras, 0, 0.1 * k, -0.6, 1.4, 1.6, 8 * k, tache)
		A.tache(an, av .. "Tache2", bras, 0, -0.1 * k, 1.5, 1.2, 1.5, -8 * k, tache)
		A.tache(an, ar .. "Tache1", cuisse, 0, 0.35 * k, 0.1, 1.7, 1.8, 8 * k, tache)
		A.tache(an, ar .. "Tache2", cuisse, 0, -0.1 * k, 2.0, 1.4, 1.3, -8 * k, tache)
		bloc(an, av .. "Pied", v(x, 0.6, 3.05), 1.5, 1.2, 1.8, sabot)
		bloc(an, ar .. "Pied", v(x, 0.6, -4.45), 1.5, 1.2, 1.8, sabot)
	end
	A.segment(an, "Queue", v(0, 16.0, -5.6), v(0, 11.0, -6.6), 0.7, 0.7, fond)
	A.segment(an, "QueueTouffe", v(0, 11.6, -6.5), v(0, 8.8, -6.9), 1.1, 1.1, sabot)
	-- l'immense cou, ses plaques et sa crinière
	local BAS = A.os(an, "Cou", v(0, 17.2, 2.4), v(0, 24.2, 5.2), 3.0, 3.8, fond)
	local HAUT = A.os(an, "Cou2", v(0, 23.2, 4.8), v(0, 31.2, 7.2), 2.4, 2.9, fond)
	for _, t in {
		{ "G", BAS, 0.4, -0.6, 1.8, 1.7, 8 }, { "G", BAS, -0.7, 1.2, 1.5, 1.6, -8 }, { "G", BAS, 0.7, 2.6, 1.3, 1.5, 8 },
		{ "G", HAUT, -0.3, -0.7, 1.4, 1.6, 8 }, { "G", HAUT, 0.3, 1.2, 1.3, 1.5, -8 },
		{ "D", BAS, -0.4, -0.5, 1.8, 1.7, -8 }, { "D", BAS, 0.7, 1.1, 1.5, 1.6, 8 }, { "D", BAS, -0.6, 2.7, 1.3, 1.5, -8 },
		{ "D", HAUT, 0.3, -0.6, 1.4, 1.6, -8 }, { "D", HAUT, -0.3, 1.3, 1.3, 1.5, 8 },
	} do
		A.tache(an, "CouTache" .. #an.pieces, t[2], t[1] == "G" and -1 or 1, t[3], t[4], t[5], t[6], t[7], tache)
	end
	dans(an, "Criniere", BAS.R, 0, 2.0, 0.3, 0.8, 1.0, 6.4, fonce, CUBE)
	dans(an, "Criniere2", HAUT.R, 0, 1.5, -0.1, 0.7, 1.0, 7.6, fonce, CUBE)
	local T = A.repere(v(0, 31.9, 8.2), -18)
	dans(an, "Tete", T, 0, 0, 0, 3.0, 2.9, 3.2, fond)
	chaine(an, "Museau", { p(T, 0, -0.25, 1.2), p(T, 0, -0.55, 3.9) }, { 2.3, 1.9 }, { 2.0, 1.7 }, fond)
	dans(an, "MuseauBout", T, 0, -0.6, 4.1, 2.2, 1.7, 1.2, c("#A87C58"))
	for _, s in COTES do
		A.flanc(an, "TeteTache" .. s[1], A.surface(T, 3.0, 2.9, 3.2), s[2], -0.4, -0.5, 1.1, 1.2, 8, 0.1, tache)
		dans(an, "Narine" .. s[1], T, s[2] * 0.55, -0.35, 4.74, 0.4, 0.35, 0.2, fonce, CUBE)
		-- ossicones à bout sombre, oreilles en feuille
		A.segment(an, "Ossicone" .. s[1], p(T, s[2] * 0.75, 1.2, -0.5), p(T, s[2] * 0.85, 3.2, -0.9), 0.75, 0.75, fond)
		dans(an, "OssiconeBout" .. s[1], T, s[2] * 0.86, 3.4, -0.94, 1.1, 0.9, 1.1, sabot)
		chaine(an, "Oreille" .. s[1], { p(T, s[2] * 1.2, 0.8, -0.9), p(T, s[2] * 2.4, 1.3, -1.3), p(T, s[2] * 3.4, 1.2, -1.5) }, { 1.0, 1.2, 0.6 }, { 0.5, 0.5, 0.4 }, fond)
	end
	A.yeux(an, T, 1.4, 0.4, 1.5, 0.95)
	-- feuilles d'acacia au bord des lèvres
	local f0 = p(T, 0.7, -1.2, 4.2)
	local f1 = f0 + v(2.8, -0.7, 0.5)
	chaine(an, "MuseauBrindille", { f0, f1 }, { 0.35, 0.3 }, { 0.35, 0.3 }, c("#6A4A2A"))
	for i = 1, 3 do
		local o = f0:Lerp(f1, 0.15 + i * 0.27)
		plat(an, "MuseauFeuille" .. i, o, o + v(0.4, 1.2, 0.1), 0.9, 0.25, c("#6AB04A"), Vector3.zAxis)
		plat(an, "MuseauFeuilleBas" .. i, o, o + v(0.3, -1.2, 0.1), 0.9, 0.32, c("#4A9A3A"), Vector3.zAxis)
	end
end)

-- 8. Éléphant (Mythique) : une douche fraîche au bout de la trompe
ajouter("Elephant", 8, "Mythique", function(an)
	local C = { peau = c("#8E8A94"), ombre = c("#6E6A74"), defense = c("#F4EEDC"), oreille = c("#C99AA2") }
	local T = elephant(an, C)
	-- trompe levée en S au-dessus de la tête
	local tr = { p(T, 0, -1.2, 2.2), p(T, 0, -3.2, 4.6), p(T, 0, -2.8, 7.2), p(T, 0, 0.0, 8.8), p(T, 0, 3.2, 8.6), p(T, 0, 6.0, 7.4) }
	local w = A.degrade(3.0, 1.5, 5)
	chaine(an, "Trompe", tr, w, w, C.peau)
	-- la douche : un jet qui retombe en gerbe
	local eau, eauC = c("#5AB8FF"), c("#BFE8FF")
	local bout = tr[#tr]
	local jet = { bout, bout + v(0, 2.4, -0.8), bout + v(0, 3.4, -2.6) }
	chaine(an, "TrompeGoutteJet", jet, { 1.3, 1.2, 1.0 }, { 1.3, 1.2, 1.0 }, eauC)
	for i, g in { { -1.5, -0.6, -2.4 }, { 1.5, -0.5, -2.6 }, { 0, -0.7, -4.0 }, { 0, -0.5, -1.6 } } do
		local o = jet[3] + v(g[1], g[2], g[3] + 2.6)
		A.segment(an, "TrompeGoutte" .. i, jet[3] + v(0, 0, 0), o, 0.95 - 0.06 * i, 0.95 - 0.06 * i, i % 2 == 0 and eauC or eau, CUBE)
		bloc(an, "TrompeGoutteBas" .. i, o + v(0, -0.7, 0), 1.05, 1.5, 1.05, i % 2 == 0 and eauC or eau, CUBE)
	end
end)

-- 9. Éléphant blanc (Secret) : la légende blanche de la savane, couronnée de fleurs
ajouter("ElephantBlanc", 0, "Secret", function(an)
	local C = { peau = c("#F4F2F6"), ombre = c("#D8D4E0"), defense = c("#FFE08A"), oreille = c("#FFC6D6") }
	local rouge, or_ = c("#C83A5A"), c("#FFCF4A")
	local T, CORPS = elephant(an, C)
	-- trompe qui descend et s'enroule vers l'avant
	local tr = { p(T, 0, -1.2, 2.2), p(T, 0, -4.4, 4.0), p(T, 0, -7.8, 4.6), p(T, 0, -10.6, 5.8), p(T, 0, -10.6, 8.2), p(T, 0, -8.6, 8.8) }
	local w = A.degrade(3.0, 1.4, 5)
	chaine(an, "Trompe", tr, w, w, C.peau)
	-- couronne de fleurs sur le front
	for i, t in { { -2.1, 3.2, 1.5, 2.5, "#B07AFF", 25 }, { 0, 3.6, 2.1, 3.3, "#FF7AB0", 0 }, { 2.1, 3.2, 1.5, 2.5, "#FF9A4A", -25 } } do
		fleur(an, "Fleur" .. i, T * CFrame.new(v(t[1], t[2], t[3])) * rot(12, t[6]), t[4], c(t[5]), c("#FFF0A0"))
	end
	-- grand tapis de cérémonie : rouge, bordé d'or, une étoile d'or sur chaque flanc
	A.bague(an, "Tapis", CORPS, -0.3, 6.6, rouge, -1.9, 0, 2)
	A.bague(an, "TapisBordAv", CORPS, 2.8, 0.7, or_, -1.9, 0, 3.5)
	A.bague(an, "TapisBordAr", CORPS, -3.4, 0.7, or_, -1.9, 0, 3.5)
	for _, s in COTES do
		A.flanc(an, "TapisBord" .. s[1], CORPS, s[2], -1.9, -0.3, 0.8, 6.9, 0, 0.36, or_)
		for i = -1, 1 do
			A.flanc(an, "TapisPampille" .. s[1] .. (i + 2), CORPS, s[2], -2.7, -0.3 + i * 2.4, 1.1, 0.8, 0, 0.3, or_)
		end
		A.flanc(an, "TapisMotif" .. s[1] .. "1", CORPS, s[2], 0.6, -0.3, 1.9, 1.9, 45, 0.28, or_)
		A.flanc(an, "TapisMotif" .. s[1] .. "2", CORPS, s[2], 0.6, -0.3, 1.9, 1.9, 0, 0.36, or_)
		A.flanc(an, "TapisMotif" .. s[1] .. "3", CORPS, s[2], 0.6, -0.3, 0.9, 0.9, 45, 0.44, rouge)
	end
end)

if _G.AnimVers then
	return A.zone(6, ANIMAUX, _G.AnimVers)
end
return A.zone(6, ANIMAUX)
