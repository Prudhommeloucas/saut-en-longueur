--!nocheck
-- Animaux de la zone 7 (Jungle), anatomie naturelle (T-410). Modèles et motifs repris un par un le 2026-12-17 : silhouette
-- juste, peu de motifs, grands et lisibles sur mobile. Après 00_outils.luau. Remplace les 9 modèles de la zone 7 dans
-- ReplicatedStorage.Assets.Animaux (ou range-les dans _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49).
-- Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local CUBE = A.CUBE
local COTES = { { "G", -1 }, { "D", 1 } }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- 1. Grenouille dorée (Commun) : assise, une goutte de rosée sur la tête
ajouter("GrenouilleDoree", 1, "Commun", function(an)
	local C = { peau = c("#F4C21E"), sombre = c("#E08A14"), ventre = c("#FBE88E"), bouche = c("#8A5210"), iris = c("#FFF3C4") }
	local T = A.batracien(an, C)
	-- trois grosses taches orange sur le dos
	local DOS = A.surface(CFrame.new(v(0, 2.3, -0.5)) * rot(14), 4.2, 2.6, 4.4)
	A.tache(an, "CorpsTache1", DOS, "dos", -0.75, -0.6, 1.0, 1.1, 12, C.sombre)
	A.tache(an, "CorpsTache2", DOS, "dos", 0.8, -1.0, 0.9, 1.0, -15, C.sombre)
	for _, s in COTES do
		A.tache(an, "CorpsTacheCuisse" .. s[1], A.surface(CFrame.new(v(s[2] * 2.3, 1.5, -1.5)) * rot(-18), 1.4, 2.0, 3.0), s[2], 0.1, -0.2, 0.9, 1.1, 10, C.sombre)
	end
	-- goutte de rosée entre les yeux
	local eau = c("#9ADCFF")
	dans(an, "Goutte", T, 0, 1.4, -0.2, 1.0, 0.95, 1.0, eau, CUBE)
	dans(an, "GoutteHaut", T, 0, 2.05, -0.2, 0.55, 0.6, 0.55, eau, CUBE)
	dans(an, "GoutteReflet", T, -0.26, 1.55, 0.32, 0.24, 0.34, 0.14, A.BLANC, CUBE)
end)

-- 2. Toucan (Commun) : un bec plus grand que la tête
ajouter("Toucan", 2, "Commun", function(an)
	an.e = 0.09
	local noir, aile, blanc, rouge = c("#1E1C22"), c("#34323E"), c("#F8F4E8"), c("#E0281E")
	local jaune, orange, bleu, patte = c("#FFD23A"), c("#FF8A1E"), c("#3FA0E8"), c("#5A7A9A")
	-- perché droit, la poitrine bombée, la queue en bas
	local CORPS = A.os(an, "Corps", v(0, 7.6, 0.6), v(0, 2.8, -1.0), 3.5, 3.4, noir)
	dans(an, "Gorge", CORPS.R, 0, -1.15, -1.1, 2.8, 1.5, 2.8, blanc)
	bloc(an, "SousQueue", v(0, 2.7, -1.0), 2.5, 1.1, 1.8, rouge)
	A.segment(an, "Queue", v(0, 3.6, -1.6), v(0, 0.5, -3.8), 2.0, 0.7, noir)
	for _, s in COTES do
		-- aile repliée : une épaule et trois longues plumes
		local n, x = s[1], s[2]
		dans(an, "Aile" .. n, CORPS.R, x * 1.8, 0.35, -0.6, 0.85, 2.6, 2.8, aile)
		for i = 1, 3 do
			dans(an, "Plume" .. n .. i, CORPS.R, x * (1.9 - 0.12 * i), -0.5 + i * 0.62, 1.1 + i * 0.36, 0.5, 0.85, 2.6, i == 2 and aile or c("#26242E"), { cube = true, rot = rot(6) })
		end
		local px = x * 0.85
		A.segment(an, "PatteAr" .. n, v(px, 2.8, -0.3), v(px, 0.3, 0.2), 0.55, 0.55, patte)
		bloc(an, "PatteAr" .. n .. "Pied", v(px, 0.22, 0.55), 1.1, 0.44, 1.7, patte, CUBE)
	end
	local T = A.repere(v(0, 8.6, 0.9), -2)
	dans(an, "Tete", T, 0, 0, 0, 3.1, 2.9, 2.9, noir)
	-- l'énorme bec orange, crête jaune, bout noir
	local L1 = { p(T, 0, 0.0, 1.0), p(T, 0, 0.05, 3.4) }
	A.segment(an, "Bec", L1[1], L1[2], 1.8, 2.5, orange)
	A.segment(an, "Bec2", p(T, 0, 0.0, 3.0), p(T, 0, -0.5, 5.2), 1.6, 2.15, orange, { roulis = 1 })
	A.segment(an, "Bec3", p(T, 0, -0.4, 4.9), p(T, 0, -1.2, 6.5), 1.35, 1.5, noir)
	A.segment(an, "BecHaut", p(T, 0, 1.2, 1.2), p(T, 0, 1.15, 3.6), 1.3, 0.5, jaune, { cube = true })
	A.segment(an, "BecHaut2", p(T, 0, 1.15, 3.3), p(T, 0, 0.65, 5.1), 1.15, 0.5, jaune, { cube = true, roulis = 1 })
	dans(an, "BecBase", T, 0, 0.0, 1.5, 2.0, 2.8, 0.45, noir, CUBE)
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 1.32, -0.75, 0.15, 0.6, 1.5, 2.4, blanc, CUBE)
		dans(an, "TourOeil" .. s[1], T, s[2] * 1.28, 0.45, 0.55, 0.72, 1.3, 1.35, bleu, CUBE)
		dans(an, "Oeil" .. s[1], T, s[2] * 1.4, 0.45, 0.6, 0.7, 0.8, 0.8, A.NOIR, CUBE)
		dans(an, "Reflet" .. s[1], T, s[2] * 1.52, 0.6, 0.72, 0.68, 0.3, 0.3, A.BLANC, CUBE)
	end
end)

-- 3. Paresseux (Peu commun) : assis, une fleur d'hibiscus à l'oreille
ajouter("Paresseux", 3, "PeuCommun", function(an)
	local brun, clair, fonce, griffe = c("#A08A6A"), c("#E6D6B4"), c("#5A4632"), c("#F2E6CC")
	-- corps en poire, bras très longs : c'est la paresse qu'on reconnaît
	A.tronc(an, "Corps", 4.2, -0.2, 5.2, 6.0, 4.6, brun)
	A.tronc(an, "Epaules", 6.9, 0.0, 4.5, 2.8, 4.0, brun)
	bloc(an, "Ventre", v(0, 4.0, 2.0), 3.5, 4.4, 0.9, clair)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.os(an, ar, v(x * 1.8, 1.8, 0.4), v(x * 2.2, 1.3, 3.2), 1.9, 2.0, brun)
		bloc(an, ar .. "Pied", v(x * 2.2, 1.35, 3.4), 1.6, 2.0, 0.9, fonce)
		A.os(an, av, v(x * 2.3, 7.5, 0.0), v(x * 3.3, 4.4, 1.0), 1.6, 1.8, brun)
		A.os(an, av .. "2", v(x * 3.25, 4.9, 0.8), v(x * 1.6, 3.5, 3.0), 1.4, 1.5, brun)
		for i = -1, 1 do
			bloc(an, ar .. "Griffe" .. (i + 2), v(x * 2.2 + i * 0.5, 2.1, 4.1), 0.34, 0.4, 1.2, griffe, CUBE)
			bloc(an, av .. "Griffe" .. (i + 2), v(x * 1.8 + i * 0.42, 3.0, 3.3), 0.34, 1.5, 0.4, griffe, CUBE)
		end
	end
	local T = A.repere(v(0, 9.5, 0.7), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.5, 3.7, 3.6, brun)
	dans(an, "TeteFrange", T, 0, 1.75, 0.2, 3.4, 0.7, 3.2, fonce)
	dans(an, "Visage", T, 0, -0.2, 1.6, 3.7, 2.8, 0.9, clair)
	dans(an, "Nez", T, 0, -0.35, 2.15, 1.1, 0.7, 0.5, fonce, CUBE)
	-- grand sourire et bandeaux sombres tombants
	dans(an, "Bouche", T, 0, -1.05, 2.06, 1.6, 0.2, 0.2, fonce, CUBE)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "BoucheCoin" .. n, T, x * 0.88, -0.93, 2.08, 0.22, 0.4, 0.2, fonce, CUBE)
		dans(an, "Masque" .. n, T, x * 1.15, 0.12, 2.06, 1.6, 0.85, 0.22, fonce, { cube = true, rot = rot(0, 0, -x * 24) })
		dans(an, "Oeil" .. n, T, x * 0.98, 0.2, 2.17, 0.62, 0.62, 0.24, A.NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 0.98 + 0.1, 0.32, 2.27, 0.26, 0.26, 0.22, A.BLANC, CUBE)
	end
	local F = A.repere(p(T, 2.1, 1.5, 0.9), 8, -18)
	for i = 0, 4 do
		dans(an, "FleurPetale" .. i, F * CFrame.Angles(0, 0, math.rad(72 * i + 10)), 0, 0.62, -0.05 * i, 0.66, 0.95, 0.2, c("#FF4F7A"), CUBE)
	end
	dans(an, "FleurCoeur", F, 0, 0, 0.25, 0.5, 0.5, 0.4, c("#FFD84A"), CUBE)
end)

-- 4. Perroquet ara (Peu commun) : une noix de palme au bout du bec
ajouter("PerroquetAra", 4, "PeuCommun", function(an)
	local rouge, jaune, bleu, nuit, blanc = c("#E0281E"), c("#FFD23A"), c("#2A6AD9"), c("#1C4AA0"), c("#F8F4EA")
	local bec, becNoir, patte, noix = c("#F2E6D0"), c("#2A2420"), c("#6A6A6A"), c("#8A5A2A")
	local CORPS = A.os(an, "Corps", v(0, 8.2, 0.7), v(0, 3.4, -0.9), 3.3, 3.3, rouge)
	for _, s in COTES do
		-- aile repliée : rouge, jaune, puis trois longues plumes bleues
		local n, x = s[1], s[2]
		dans(an, "Aile" .. n, CORPS.R, x * 1.75, 0.25, -1.0, 0.7, 2.7, 2.2, rouge)
		dans(an, "Aile" .. n .. "Jaune", CORPS.R, x * 1.82, 0.4, 0.45, 0.7, 2.6, 1.3, jaune)
		dans(an, "Aile" .. n .. "Bleu", CORPS.R, x * 1.68, 0.5, 1.7, 0.75, 2.4, 1.7, bleu)
		for i = 1, 3 do
			dans(an, "Plume" .. n .. i, CORPS.R, x * (1.78 - 0.1 * i), -0.5 + i * 0.6, 2.5 + i * 0.4, 0.5, 0.8, 2.2, i == 2 and bleu or nuit, { cube = true, rot = rot(5) })
		end
		local px = x * 0.85
		A.segment(an, "PatteAr" .. n, v(px, 3.4, -0.2), v(px, 0.4, 0.4), 0.75, 0.75, patte)
		bloc(an, "PatteAr" .. n .. "Pied", v(px, 0.28, 0.75), 1.2, 0.56, 1.8, patte, CUBE)
	end
	-- très longue queue rouge bordée de bleu
	chaine(an, "Queue", { v(0, 3.9, -1.4), v(0, 1.9, -4.0), v(0, 0.9, -7.6) }, { 1.7, 1.4, 1.0 }, { 0.8, 0.7, 0.6 }, rouge)
	for _, s in COTES do
		A.segment(an, "QueueBleu" .. s[1], v(s[2] * 0.75, 2.6, -2.6), v(s[2] * 0.72, 1.15, -6.0), 0.6, 0.5, bleu)
	end
	A.segment(an, "QueueBout", v(0, 1.0, -7.2), v(0, 0.75, -8.8), 0.9, 0.5, bleu)
	local T = A.repere(v(0, 9.2, 1.1), -2)
	dans(an, "Tete", T, 0, 0, 0, 3.2, 3.0, 3.0, rouge)
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 1.4, -0.05, 0.6, 0.56, 2.1, 1.9, blanc, CUBE)
		dans(an, "Oeil" .. s[1], T, s[2] * 1.5, 0.3, 0.85, 0.56, 0.85, 0.85, A.NOIR, CUBE)
		dans(an, "Reflet" .. s[1], T, s[2] * 1.6, 0.46, 0.99, 0.52, 0.32, 0.32, A.BLANC, CUBE)
	end
	-- gros bec crochu, la noix tenue dessous
	chaine(an, "Bec", { p(T, 0, 0.3, 1.0), p(T, 0, 0.25, 2.5), p(T, 0, -0.6, 3.4), p(T, 0, -1.7, 3.4) }, { 1.7, 1.6, 1.2, 0.6 }, { 1.9, 1.7, 1.2, 0.7 }, bec)
	dans(an, "BecBas", T, 0, -1.0, 1.8, 1.3, 1.0, 1.3, becNoir)
	dans(an, "Noix", T, 0, -1.75, 2.5, 1.3, 1.3, 1.2, noix)
end)

-- 5. Singe capucin (Rare) : assis, une banane bien gardée
ajouter("SingeCapucin", 5, "Rare", function(an)
	local brun, creme, visage, museau = c("#6A472E"), c("#F4E6CA"), c("#F0CDAA"), c("#DDB08E")
	local noir, banane, bout = c("#2E2018"), c("#FFE04A"), c("#7A5A22")
	A.tronc(an, "Corps", 4.8, -0.4, 3.9, 5.4, 3.5, brun, -6)
	A.tronc(an, "Epaules", 7.2, 0.0, 4.4, 2.5, 3.3, creme, -6)
	bloc(an, "Poitrine", v(0, 5.8, 1.4), 2.9, 3.0, 0.9, creme, { rot = rot(-6) })
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		-- assis, genoux relevés
		A.os(an, ar, v(x * 1.6, 2.2, -0.2), v(x * 2.2, 3.4, 2.6), 1.8, 2.0, brun)
		A.os(an, ar .. "2", v(x * 2.2, 3.7, 2.4), v(x * 2.1, 0.7, 2.6), 1.35, 1.4, brun)
		bloc(an, ar .. "Pied", v(x * 2.1, 0.4, 3.2), 1.4, 0.8, 2.3, noir)
		-- la main droite tient la banane, la gauche est posée sur le genou. Les mains restent loin du milieu : sinon
		-- l'animation de l'enclos prend la poitrine pour un morceau de bras.
		local main = s[1] == "D" and v(1.75, 5.6, 2.9) or v(-2.4, 4.9, 2.7)
		A.os(an, av, v(x * 2.2, 7.6, 0.0), v(x * 2.8, 5.5, 1.0), 1.4, 1.5, creme)
		A.os(an, av .. "2", v(x * 2.75, 5.9, 0.9), main, 1.2, 1.25, brun)
		bloc(an, av .. "Main", main + v(0, 0, 0.15), 1.2, 1.1, 1.1, noir)
	end
	local B = { v(1.9, 4.5, 3.2), v(1.75, 5.3, 3.7), v(1.6, 6.6, 3.9), v(1.65, 7.8, 3.5) }
	chaine(an, "PatteAvDBanane", B, { 0.8, 1.15, 1.15, 0.8 }, { 0.8, 1.15, 1.15, 0.8 }, banane)
	bloc(an, "PatteAvDBananeBout", B[4] + v(0, 0.2, -0.06), 0.55, 0.7, 0.55, bout, CUBE)
	-- longue queue enroulée en crosse derrière lui
	local q = A.courbe(v(0, 2.4, -1.8), v(0, -0.6, -6.6), v(0, 8.6, -8.4), v(0, 6.4, -4.0), 6)
	local w = A.degrade(1.3, 0.8, 6)
	chaine(an, "Queue", q, w, w, brun)
	local T = A.repere(v(0, 9.9, 0.5), -3)
	dans(an, "Tete", T, 0, 0, 0, 4.2, 3.7, 3.5, creme)
	-- la calotte sombre en pointe sur le front
	dans(an, "Calotte", T, 0, 1.5, -0.3, 3.7, 1.3, 3.4, noir)
	dans(an, "CalottePointe", T, 0, 1.3, 1.5, 1.5, 0.9, 0.8, noir, CUBE)
	dans(an, "Visage", T, 0, -0.35, 1.6, 2.9, 2.3, 0.6, visage)
	dans(an, "Museau", T, 0, -1.0, 2.0, 1.9, 1.15, 0.9, museau)
	dans(an, "Nez", T, 0, -0.55, 2.44, 0.8, 0.34, 0.3, noir, CUBE)
	dans(an, "Bouche", T, 0, -1.15, 2.46, 1.1, 0.16, 0.14, noir, CUBE)
	A.oeil(an, T, 0.78, 0.2, 1.92, 0.9, c("#7A4522"), c("#C4946E"), true)
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.2, 0.0, -0.1, 0.7, 1.5, 1.2, visage)
	end
end)

-- 6. Tapir (Rare) : une goyave au bout de la trompe
ajouter("Tapir", 6, "Rare", function(an)
	local noir, blanc, gris, rose, vert = c("#2A2728"), c("#F0ECE4"), c("#4E484A"), c("#E88A9A"), c("#7AB03A")
	-- avant noir ; grande selle blanche jusqu'à la croupe, comme le tapir de Malaisie
	A.tronc(an, "Corps", 7.3, -0.8, 5.8, 5.9, 6.0, blanc)
	A.tronc(an, "Epaules", 7.1, 3.5, 5.4, 5.6, 4.6, noir)
	A.tronc(an, "Croupe", 7.1, -4.4, 5.5, 5.3, 4.0, blanc)
	bloc(an, "Ventre", v(0, 4.5, -0.8), 4.4, 1.0, 7.6, noir)
	for _, s in COTES do
		local x, av, ar = s[2] * 1.85, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.os(an, av, v(x, 6.4, 3.8), v(x, 3.0, 3.5), 2.1, 2.5, noir)
		A.os(an, av .. "2", v(x, 3.7, 3.5), v(x, 0.8, 3.7), 1.65, 1.8, noir)
		A.os(an, ar, v(x, 6.4, -4.7), v(x, 3.4, -4.0), 2.4, 3.4, noir)
		A.os(an, ar .. "2", v(x, 4.1, -4.1), v(x, 2.1, -5.3), 1.7, 2.0, noir)
		A.os(an, ar .. "3", v(x, 2.8, -5.2), v(x, 0.8, -5.0), 1.5, 1.65, noir)
		bloc(an, av .. "Pied", v(x, 0.55, 3.95), 2.0, 1.1, 2.3, gris)
		bloc(an, ar .. "Pied", v(x, 0.55, -4.75), 1.9, 1.1, 2.2, gris)
	end
	A.segment(an, "Queue", v(0, 8.6, -6.2), v(0, 7.0, -6.9), 0.9, 0.8, noir)
	A.os(an, "Cou", v(0, 8.0, 4.4), v(0, 8.4, 7.4), 4.0, 4.6, noir)
	local T = A.repere(v(0, 8.2, 8.4), -12)
	dans(an, "Tete", T, 0, 0, 0, 3.9, 4.0, 4.0, noir)
	dans(an, "Museau", T, 0, -0.5, 2.6, 2.7, 2.6, 2.4, noir)
	chaine(an, "Trompe", { p(T, 0, -0.1, 3.2), p(T, 0, -0.6, 4.9), p(T, 0, -2.2, 5.7) }, { 2.0, 1.7, 1.3 }, { 1.9, 1.6, 1.2 }, gris)
	A.oeil(an, T, 1.36, 0.95, 1.95, 0.9, c("#B8783A"), c("#6A6264"), true)
	for _, s in COTES do
		-- oreilles rondes bordées de blanc
		dans(an, "Oreille" .. s[1], T, s[2] * 1.5, 2.4, -0.8, 1.4, 1.5, 0.65, noir)
		dans(an, "OreilleBord" .. s[1], T, s[2] * 1.5, 3.1, -0.8, 1.2, 0.5, 0.8, blanc, CUBE)
	end
	-- goyave ouverte au bout de la trompe
	dans(an, "TrompeGoyave", T, 0, -3.1, 5.9, 1.9, 1.8, 1.8, vert)
	dans(an, "TrompeGoyaveCoeur1", T, 0, -3.1, 6.84, 1.2, 0.8, 0.16, rose, CUBE)
	dans(an, "TrompeGoyaveCoeur2", T, 0, -3.1, 6.87, 0.8, 1.15, 0.16, rose, CUBE)
end)

-- 7. Gorille (Épique) : à quatre pattes sur les poings, une pousse de bambou à la main
ajouter("Gorille", 7, "Epique", function(an)
	local noir, gris, peau = c("#2C282A"), c("#A6A6A8"), c("#57504F")
	local bambou, noeud = c("#7AB83A"), c("#5A9A2A")
	-- épaules énormes, dos qui descend vers un petit bassin
	A.tronc(an, "Corps", 9.8, -0.4, 7.0, 6.4, 6.6, noir, 20)
	A.tronc(an, "Epaules", 11.4, 3.0, 8.4, 6.2, 5.0, noir, 10)
	A.tronc(an, "Croupe", 7.4, -4.4, 6.2, 5.6, 4.4, noir, 10)
	bloc(an, "Poitrine", v(0, 10.4, 5.4), 5.0, 3.6, 0.9, peau, { rot = rot(10) })
	-- le dos argenté du mâle
	bloc(an, "CorpsSelle", v(0, 10.6, -1.9), 7.4, 5.0, 5.0, gris, { rot = rot(22) })
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.os(an, av, v(x * 4.1, 12.6, 3.2), v(x * 4.7, 6.8, 4.1), 3.2, 3.6, noir)
		A.os(an, av .. "2", v(x * 4.7, 7.6, 4.0), v(x * 4.3, 1.6, 5.0), 2.8, 3.1, noir)
		bloc(an, av .. "Main", v(x * 4.3, 0.95, 5.4), 2.9, 1.9, 2.9, peau)
		A.os(an, ar, v(x * 2.6, 7.2, -4.6), v(x * 3.1, 3.6, -2.9), 2.9, 3.5, noir)
		A.os(an, ar .. "2", v(x * 3.1, 4.3, -3.0), v(x * 2.9, 1.1, -4.0), 2.4, 2.6, noir)
		bloc(an, ar .. "Pied", v(x * 2.9, 0.6, -3.1), 2.4, 1.2, 3.8, peau)
	end
	A.os(an, "Cou", v(0, 12.6, 3.6), v(0, 14.0, 5.6), 4.6, 4.8, noir)
	local T = A.repere(v(0, 14.3, 6.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.9, 4.7, 4.2, noir)
	dans(an, "Crete", T, 0, 2.5, -0.6, 2.8, 1.9, 3.4, noir)
	dans(an, "Visage", T, 0, -0.5, 1.9, 4.0, 3.4, 0.9, peau)
	dans(an, "Arcade", T, 0, 1.1, 2.3, 4.2, 0.8, 1.0, noir)
	dans(an, "Museau", T, 0, -1.2, 2.5, 3.0, 1.8, 1.2, peau)
	A.oeil(an, T, 0.95, 0.35, 2.32, 0.8, c("#C8802E"), noir, true)
	dans(an, "Nez", T, 0, -0.55, 3.0, 1.9, 0.75, 0.5, noir, CUBE)
	dans(an, "Bouche", T, 0, -1.55, 3.09, 2.0, 0.2, 0.2, noir, CUBE)
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.5, 0.1, -0.1, 0.7, 1.3, 1.0, peau)
	end
	-- pousse de bambou tenue debout contre la main droite
	A.segment(an, "Bambou", v(4.5, 0.8, 7.0), v(4.5, 7.4, 7.3), 1.1, 1.1, bambou)
	for i, y in { 2.6, 4.6, 6.6 } do
		bloc(an, "BambouNoeud" .. i, v(4.5, y, 7.0 + (y - 0.8) * 0.045), 1.4, 0.4, 1.4, noeud, CUBE)
	end
	for i, t in { { 1, 6.9 }, { -1, 7.3 }, { 1, 5.0 } } do
		A.segment(an, "BambouFeuille" .. i, v(4.5, t[2], 7.2), v(4.5 + t[1] * 2.1, t[2] + 1.1, 7.2), 0.4 + 0.1 * i, 1.0, i == 3 and noeud or bambou, CUBE)
	end
end)

-- Robe dessinée flanc par flanc : { bloc, { d, f, l }… }. Une grande rayure, une courte ; flancs différents.
local ROBE_TIGRE = {
	G = {
		{ "Epaules", { -2.0, 5.3, 0.2 }, { -0.8, 5.2, 0.5 }, { 0.7, 4.8, 0.56 }, { 2.1, 5.0, 0.16 } },
		{ "Epaules", { -3.35, 3.6, 0.4 }, { -1.0, 4.0, 0.6 }, { 0.8, 3.6, 0.68 }, { 2.7, 3.5, 0.16 } },
		{ "Corps", { -3.0, 1.5, 0.4 }, { -1.0, 2.0, 0.6 }, { 0.8, 1.7, 0.7 }, { 2.9, 1.1, 0.16 } },
		{ "Corps", { -2.0, 0.2, 0.2 }, { -0.5, 0.45, 0.54 }, { 0.8, 0.2, 0.5 }, { 1.8, 0.35, 0.16 } },
		{ "Corps", { -3.0, -1.7, 0.4 }, { -1.0, -1.2, 0.6 }, { 0.8, -1.5, 0.7 }, { 2.8, -1.1, 0.16 } },
		{ "Corps", { -1.8, -2.9, 0.2 }, { -0.5, -2.75, 0.5 }, { 0.8, -2.95, 0.5 }, { 1.8, -2.65, 0.16 } },
		{ "Croupe", { -3.2, -4.7, 0.4 }, { -1.0, -4.25, 0.6 }, { 0.5, -4.5, 0.62 }, { 2.0, -4.0, 0.2 } },
		{ "Croupe", { -2.2, -5.6, 0.2 }, { -0.8, -5.8, 0.5 }, { 0.5, -5.6, 0.5 }, { 1.8, -5.3, 0.16 } },
	},
	D = {
		{ "Epaules", { -3.35, 4.6, 0.4 }, { -1.0, 5.1, 0.6 }, { 0.8, 4.7, 0.66 }, { 2.4, 4.9, 0.16 } },
		{ "Epaules", { -1.9, 3.9, 0.2 }, { -0.6, 3.65, 0.52 }, { 0.8, 3.7, 0.54 }, { 2.0, 3.45, 0.16 } },
		{ "Corps", { -2.0, 2.1, 0.2 }, { -0.6, 2.35, 0.52 }, { 0.8, 2.1, 0.52 }, { 1.8, 2.2, 0.16 } },
		{ "Corps", { -3.0, 0.5, 0.4 }, { -1.0, 1.0, 0.6 }, { 0.8, 0.6, 0.7 }, { 2.9, 0.3, 0.16 } },
		{ "Corps", { -1.8, -0.9, 0.2 }, { -0.5, -0.65, 0.52 }, { 0.8, -0.85, 0.5 }, { 1.9, -0.6, 0.16 } },
		{ "Corps", { -3.0, -2.6, 0.4 }, { -1.0, -2.15, 0.6 }, { 0.8, -2.5, 0.7 }, { 2.7, -2.0, 0.16 } },
		{ "Croupe", { -2.0, -4.1, 0.2 }, { -0.7, -4.0, 0.52 }, { 0.6, -4.2, 0.52 }, { 1.9, -3.9, 0.16 } },
		{ "Croupe", { -3.2, -5.9, 0.4 }, { -1.0, -5.5, 0.56 }, { 0.5, -5.75, 0.58 }, { 1.9, -5.2, 0.16 } },
	},
}

local FORMES_RAIE = {
	croissant = { { 0, 0, 0.5 }, { 0.8, 0.2, 0.5 }, { 1.7, -0.15, 0.16 } },
	tombe = { { 0, 0, 0.5 }, { 0.7, 0.12, 0.5 }, { 1.5, 0.6, 0.16 } },
}

-- Rayure de patte, à la part t de sa longueur : part de l'arrière et s'enroule sur les côtés ; k l'allonge
local function raieMembre(an, nom, S, t, forme, k, couleur)
	local pts = { { -S.W / 2, 0, 0.45 } }
	for _, q in FORMES_RAIE[forme] do
		table.insert(pts, { q[1] * k, q[2] * k, q[3] })
	end
	local R = S.R * CFrame.new(v(0, 0, (t - 0.5) * S.L))
	A.trait(an, nom, { R = R, W = S.W, H = S.H, r = S.r }, 0, pts, couleur)
end

-- 8. Tigre (Mythique) : un poisson attrapé dans la gueule
ajouter("Tigre", 8, "Mythique", function(an)
	local orange, blanc, noir, rose = c("#E8781E"), c("#F6F0E6"), c("#1E1A18"), c("#D98A7A")
	local relief = 0.07
	-- tronc : garrot haut, dos, croupe
	local TRONC = {
		Corps = { y = 9.3, f = -0.2, W = 6.0, H = 5.4, L = 9.0 },
		Epaules = { y = 9.5, f = 4.4, W = 6.7, H = 6.4, L = 5.0 },
		Croupe = { y = 9.35, f = -5.0, W = 6.4, H = 5.8, L = 5.0 },
	}
	for _, nom in { "Corps", "Epaules", "Croupe" } do
		local b = TRONC[nom]
		b.S = A.tronc(an, nom, b.y, b.f, b.W, b.H, b.L, orange)
	end
	bloc(an, "Ventre", v(0, 6.95, -0.2), 4.5, 1.5, 9.4, blanc)
	bloc(an, "Poitrail", v(0, 9.1, 6.6), 3.9, 3.4, 1.0, blanc)
	for _, s in COTES do
		for i, t in ROBE_TIGRE[s[1]] do
			local b, pts = TRONC[t[1]], {}
			for k = 2, #t do
				pts[k - 1] = { t[k][1], t[k][2] - b.f, t[k][3] }
			end
			A.trait(an, "CorpsRaie" .. s[1] .. i .. "x", b.S, s[2], pts, noir)
		end
	end

	for _, s in COTES do
		local x, g = s[2] * 2.35, s[1] == "G"
		local av, ar = "PatteAv" .. s[1], "PatteAr" .. s[1]
		local bras = A.os(an, av, v(x, 8.9, 4.7), v(x, 4.3, 4.1), 2.3, 2.7, orange)
		local avant = A.os(an, av .. "2", v(x, 5.0, 4.1), v(x, 0.9, 4.6), 1.9, 2.05, orange)
		local cuisse = A.os(an, ar, v(x, 9.2, -5.2), v(x, 4.9, -3.9), 2.6, 3.5, orange)
		local jambe = A.os(an, ar .. "2", v(x, 5.9, -4.0), v(x, 2.9, -6.1), 1.95, 2.1, orange)
		A.os(an, ar .. "3", v(x, 3.7, -6.0), v(x, 0.8, -5.5), 1.6, 1.65, orange)
		raieMembre(an, av .. "RaieA1x", bras, g and 0.52 or 0.56, g and "tombe" or "croissant", 1, noir)
		raieMembre(an, av .. "RaieA2x", bras, g and 0.76 or 0.8, g and "croissant" or "tombe", 0.9, noir)
		raieMembre(an, av .. "RaieB1x", avant, g and 0.42 or 0.36, g and "tombe" or "croissant", 0.75, noir)
		raieMembre(an, ar .. "RaieA1x", cuisse, g and 0.4 or 0.36, g and "croissant" or "tombe", 1.4, noir)
		raieMembre(an, ar .. "RaieA2x", cuisse, g and 0.68 or 0.64, g and "tombe" or "croissant", 1.3, noir)
		raieMembre(an, ar .. "RaieB1x", jambe, g and 0.55 or 0.5, g and "croissant" or "tombe", 0.8, noir)
		bloc(an, av .. "Pied", v(x, 0.7, 5.0), 2.4, 1.4, 2.9, blanc)
		bloc(an, ar .. "Pied", v(x, 0.7, -5.1), 2.4, 1.4, 2.9, blanc)
	end

	-- queue : quatre anneaux, bout noir
	local q = A.courbe(v(0, 11.0, -6.9), v(0, 10.6, -10.6), v(0, 3.6, -9.8), v(0, 6.6, -14.0), 6)
	for i = 1, 6 do
		local d = (q[i + 1] - q[i]).Unit
		local l = (1.5 - 0.07 * i) * (i % 2 == 0 and 1.06 or 1)
		local Q = A.os(an, "Queue" .. i, q[i] - d * 0.35, q[i + 1] + d * 0.2, l, l, i == 6 and noir or orange)
		if i > 1 and i < 6 then
			A.bague(an, "QueueRaie" .. i, Q, 0, i % 2 == 0 and 0.55 or 0.42, noir, nil, i % 2 == 0 and 5 or -5)
		end
	end

	-- cou et tête, portés bas et en avant comme un grand félin
	local cou = A.os(an, "Cou", v(0, 10.4, 4.9), v(0, 12.9, 8.0), 4.4, 4.4, orange)
	A.trait(an, "CouRaieGx", cou, -1, { { -2.2, 0.1, 0.4 }, { -0.8, 0.3, 0.5 }, { 0.6, 0.0, 0.5 }, { 1.7, 0.2, 0.16 } }, noir)
	A.trait(an, "CouRaieDx", cou, 1, { { -2.2, -0.2, 0.4 }, { -0.8, 0.15, 0.5 }, { 0.6, -0.1, 0.5 }, { 1.8, -0.35, 0.16 } }, noir)
	local T = A.repere(v(0, 13.5, 9.2), -4)
	local W, H, L = 5.4, 4.6, 4.4
	local TETE = A.surface(T, W, H, L)
	local r = TETE.r
	dans(an, "Tete", T, 0, 0, 0, W, H, L, orange)
	A.trait(an, "RaieCrane1x", TETE, -1, { { -2.0, 0.5, 0.2 }, { -0.6, 0.6, 0.44 }, { 1.1, 0.35, 0.16 } }, noir)
	A.trait(an, "RaieCrane2x", TETE, -1, { { -2.3, -0.75, 0.3 }, { -0.6, -0.5, 0.48 }, { 0.7, -0.7, 0.44 }, { 1.8, -0.5, 0.16 } }, noir)
	A.trait(an, "RaieCrane3x", TETE, 1, { { -2.0, 0.6, 0.2 }, { -0.6, 0.45, 0.44 }, { 1.2, 0.6, 0.16 } }, noir)
	A.trait(an, "RaieCrane4x", TETE, 1, { { -2.3, -0.5, 0.3 }, { -0.6, -0.75, 0.48 }, { 0.7, -0.5, 0.44 }, { 1.7, -0.75, 0.16 } }, noir)
	-- marque du front : un trait et deux chevrons
	for i, t in { { H / 2 - r * 0.25, L / 2 - r, 0.95 }, { H / 2 - r * 0.75, L / 2 - r / 2, 1.25 } } do
		dans(an, "RaieFront" .. i, T, 0, t[1], t[2], 0.32, r * 0.5, 2 * relief, noir, CUBE)
		for _, s in COTES do
			dans(
				an,
				"RaieFrontArc" .. i .. s[1],
				T,
				s[2] * t[3] / 2,
				t[1],
				t[2],
				t[3],
				0.24,
				2 * relief - 0.05,
				noir,
				{ cube = true, rot = rot(0, 0, -s[2] * 12) }
			)
		end
	end
	dans(an, "Museau", T, 0, -1.2, 2.6, 3.0, 1.7, 1.9, blanc)
	dans(an, "MuseauPont", T, 0, -0.1, 2.5, 1.5, 1.1, 1.6, orange)
	dans(an, "Nez", T, 0, -0.3, 3.5, 1.0, 0.5, 0.44, rose, CUBE)
	dans(an, "Bouche", T, 0, -0.95, 3.53, 0.14, 0.8, 0.14, noir, CUBE)
	dans(an, "Menton", T, 0, -2.3, 2.0, 2.2, 0.7, 1.8, blanc)
	A.oeil(an, T, 1.2, 0.35, 2.15, 0.94, c("#F2C230"), noir)
	for _, s in COTES do
		local g, n = s[2], s[1]
		-- collerette blanche des joues
		dans(an, "Favori" .. n .. "1", T, g * 2.4, -0.75, 0.55, 0.9, 1.1, 2.0, blanc, CUBE)
		dans(an, "Favori" .. n .. "2", T, g * 2.35, -1.6, 0.3, 0.86, 0.8, 1.5, blanc, CUBE)
		dans(an, "Sourcil" .. n, T, g * 1.25, 1.05, 2.18, 0.8, 0.3, 0.2, blanc, CUBE)
		dans(an, "Oreille" .. n, T, g * 1.75, 2.65, -0.3, 1.6, 1.4, 0.75, orange)
		dans(an, "OreilleInt" .. n, T, g * 1.75, 2.7, 0.1, 0.85, 0.8, 0.14, rose, CUBE)
		dans(an, "OreilleRaie" .. n, T, g * 1.75, 2.75, -0.68, 1.0, 0.9, 0.14, noir, CUBE)
		dans(an, "OreilleTache" .. n, T, g * 1.75, 2.75, -0.74, 0.45, 0.4, 0.12, blanc, CUBE)
	end
	-- poisson tenu en travers de la gueule
	local bleu = c("#8AB4D0")
	dans(an, "Poisson", T, 0, -2.0, 3.0, 3.7, 1.0, 0.85, bleu)
	dans(an, "PoissonQueue1", T, 2.1, -1.65, 3.0, 0.7, 0.5, 0.4, bleu, { cube = true, rot = rot(0, 0, 35) })
	dans(an, "PoissonQueue2", T, 2.1, -2.35, 3.0, 0.7, 0.5, 0.36, bleu, { cube = true, rot = rot(0, 0, -35) })
	dans(an, "PoissonOeil", T, -1.3, -1.88, 3.42, 0.26, 0.26, 0.14, A.NOIR, CUBE)
end)

-- 9. Jaguar noir (Secret) : la légende noire de la jungle, assis, aux yeux d'or
ajouter("JaguarNoir", 0, "Secret", function(an)
	local noir, clair, rosette, coeur = c("#211E28"), c("#3A3546"), c("#423B56"), c("#15131A")
	local or_, rouge = c("#F0BE3A"), c("#E0405A")
	-- assis bien droit : dos en pente, poitrail large, hanches repliées
	local CORPS = A.os(an, "Corps", v(0, 10.8, 1.2), v(0, 3.8, -4.0), 5.2, 5.6, noir)
	local EPAULES = A.tronc(an, "Epaules", 9.3, 2.2, 5.6, 6.6, 4.4, noir)
	A.tronc(an, "Croupe", 3.5, -4.2, 5.7, 5.6, 5.0, noir)
	for _, s in COTES do
		local x, g, av, ar = s[2], s[1] == "G", "PatteAv" .. s[1], "PatteAr" .. s[1]
		bloc(an, ar, v(x * 2.6, 3.3, -2.6), 2.4, 5.4, 5.8, noir)
		bloc(an, ar .. "Pied", v(x * 2.75, 0.65, 0.4), 2.0, 1.3, 4.0, noir)
		A.os(an, av, v(x * 1.65, 9.4, 3.2), v(x * 1.7, 4.6, 3.1), 2.3, 2.7, noir)
		A.os(an, av .. "2", v(x * 1.7, 5.4, 3.1), v(x * 1.7, 0.9, 3.7), 1.9, 2.0, noir)
		bloc(an, av .. "Pied", v(x * 1.7, 0.7, 4.2), 2.3, 1.4, 2.9, noir)
		-- grandes rosettes violet sombre, à peine plus claires que la robe
		local CUISSE = A.surface(CFrame.new(v(x * 2.6, 3.3, -2.6)), 2.4, 5.4, 5.8)
		for i, t in {
			{ CUISSE, 1.1, g and 0.8 or 0.4, 1.6, 1.8, 12 },
			{ CUISSE, 0.7, g and -1.5 or -1.7, 1.5, 1.6, -12 },
			{ CUISSE, -1.0, g and -0.2 or -0.5, 1.5, 1.7, 10 },
			{ EPAULES, 0.9, g and 0.3 or -0.1, 1.6, 1.6, -10 },
			{ EPAULES, -1.0, g and -0.5 or 0.3, 1.5, 1.5, 12 },
			{ CORPS, 0.7, g and 0.3 or 0.0, 1.5, 1.6, 10 },
		} do
			A.tache(an, (t[1] == CUISSE and ar or "Corps") .. "Tache" .. s[1] .. i .. "x", t[1], x, t[2], t[3], t[4], t[5], g and t[6] or -t[6], rosette, coeur)
		end
	end
	-- queue ramenée autour des pattes
	local q = A.courbe(v(0, 1.6, -6.4), v(4.6, 0.4, -8.2), v(5.8, 0.8, -1.4), v(4.6, 0.9, 3.8), 6)
	local w = A.degrade(1.7, 1.2, 6)
	chaine(an, "Queue", q, w, w, noir)
	local COU = A.os(an, "Cou", v(0, 11.2, 2.2), v(0, 14.0, 3.8), 4.2, 4.4, noir)
	local T = A.repere(v(0, 15.2, 4.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 5.2, 4.4, 4.4, noir)
	dans(an, "Museau", T, 0, -1.1, 2.6, 3.0, 1.7, 1.9, clair)
	dans(an, "MuseauPont", T, 0, 0.0, 2.45, 1.4, 1.1, 1.6, noir)
	dans(an, "Menton", T, 0, -2.0, 2.1, 2.1, 0.7, 1.7, clair)
	dans(an, "Nez", T, 0, -0.25, 3.45, 1.1, 0.55, 0.5, c("#8A6A80"), CUBE)
	dans(an, "Bouche", T, 0, -0.95, 3.5, 0.16, 0.8, 0.16, coeur, CUBE)
	A.oeil(an, T, 1.2, 0.4, 2.15, 1.1, c("#FFC83A"), coeur)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Joue" .. n, T, x * 2.3, -1.0, 0.4, 0.9, 1.5, 1.9, clair, CUBE)
		dans(an, "Oreille" .. n, T, x * 1.75, 2.5, -0.4, 1.5, 1.4, 0.75, noir)
		dans(an, "OreilleInt" .. n, T, x * 1.75, 2.5, 0.0, 0.85, 0.8, 0.16, rosette, CUBE)
	end
	-- collier d'or et sa pierre rouge
	A.bague(an, "Collier", COU, -0.2, 0.9, or_, nil, 0, 3)
	dans(an, "Medaille", COU.R, 0, -2.55, -0.2, 1.7, 0.5, 1.7, or_, CUBE)
	dans(an, "MedailleCoeur", COU.R, 0, -2.75, -0.2, 0.95, 0.4, 0.95, rouge, { cube = true, rot = rot(0, 45) })
end)

if _G.AnimVers then
	return A.zone(7, ANIMAUX, _G.AnimVers)
end
return A.zone(7, ANIMAUX)
