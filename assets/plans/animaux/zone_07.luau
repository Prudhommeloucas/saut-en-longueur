--!nocheck
-- Animaux de la zone 7 (Jungle), anatomie naturelle, même style que zone_06.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 7 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49). Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Fleur à quatre pétales en croix autour d'un cœur, à plat face à l'avant (centre o, taille t)
local function fleur(an, nom, o, t, petale, coeur)
	for i, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		bloc(an, nom .. "Petale" .. i, o + v(d[1] * t * 0.55, d[2] * t * 0.55, 0), t * 0.6, t * 0.6, t * 0.2, petale, { cube = true })
	end
	bloc(an, nom .. "Coeur", o + v(0, 0, 0.05), t * 0.5, t * 0.5, t * 0.3, coeur, { cube = true })
end

-- 1. Grenouille dorée (Commun) : assise, une goutte de rosée sur la tête
ajouter("GrenouilleDoree", 1, "Commun", function(an)
	local jaune, fonce, ventre, rosee = c("#F2C21E"), c("#C88A10"), c("#F8E27A"), c("#BFE8FF")
	bloc(an, "Corps", v(0, 2.4, -0.4), 5.0, 3.0, 5.6, jaune, { rot = rot(20) })
	bloc(an, "Ventre", v(0, 1.8, 0.8), 4.2, 2.2, 3.6, ventre, { rot = rot(20) })
	for _, s in COTES do
		-- cuisses repliées et longs pieds arrière à plat
		bloc(an, "Cuisse" .. s[1], v(s[2] * 2.4, 1.2, -1.6), 1.6, 2.0, 3.4, jaune)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 2.9, 0.25, 0.4), 1.6, 0.5, 3.0, fonce)
		chaine(an, "PatteAv" .. s[1], { v(s[2] * 1.6, 2.0, 2.0), v(s[2] * 1.8, 0.3, 2.8) }, { 0.7, 0.6 }, { 0.7, 0.6 }, jaune)
		bloc(an, "Main" .. s[1], v(s[2] * 1.9, 0.2, 3.2), 1.2, 0.4, 1.2, fonce, { cube = true })
		for i, f in { 0.6, -1.4 } do
			bloc(an, "Tache" .. s[1] .. i, v(s[2] * 2.55, 2.6, f), 0.2, 0.6, 0.8, fonce, { cube = true })
		end
	end
	local T = A.repere(v(0, 4.0, 2.2), 6)
	dans(an, "Tete", T, 0, 0, 0, 4.6, 2.2, 3.6, jaune)
	dans(an, "Bouche", T, 0, -0.5, 1.85, 3.0, 0.15, 0.2, fonce, { cube = true })
	for _, s in COTES do
		-- yeux en bosses sur le dessus de la tête
		dans(an, "Bosse" .. s[1], T, s[2] * 1.4, 1.3, 0.6, 1.4, 1.2, 1.4, jaune)
	end
	A.yeux(an, T, 1.4, 1.4, 1.4, 0.8)
	dans(an, "Goutte", T, 0, 1.3, 0.0, 0.8, 0.8, 0.8, rosee, { cube = true })
	dans(an, "GoutteHaut", T, 0, 1.85, 0.0, 0.4, 0.4, 0.4, rosee, { cube = true })
end)

-- 2. Toucan (Commun) : un bec plus grand que la tête
ajouter("Toucan", 2, "Commun", function(an)
	local noir, blanc, rouge = c("#1E1C22"), c("#F4F0E4"), c("#E0281E")
	local jaune, orange, vert, bleu, patte = c("#FFD23A"), c("#FF8A1E"), c("#5AB04A"), c("#3A8AD0"), c("#5A7A9A")
	-- perché droit, le haut du corps vers l'avant
	bloc(an, "Corps", v(0, 4.6, -0.4), 3.6, 4.8, 3.4, noir, { rot = rot(-15) })
	bloc(an, "Gorge", v(0, 6.0, 1.1), 2.8, 2.4, 1.2, blanc)
	bloc(an, "SousQueue", v(0, 2.6, -0.8), 2.4, 0.8, 1.6, rouge)
	chaine(an, "Queue", { v(0, 3.0, -1.6), v(0, 0.6, -3.4) }, { 2.0, 1.6 }, { 0.6, 0.5 }, noir, { cote = Vector3.xAxis })
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 1.85, 4.6, -0.8), 0.4, 3.6, 2.8, noir, { rot = rot(-15) })
		A.plumesRepliees(an, "Plume" .. s[1], s[2], v(s[2] * 1.85, 4.6, -0.8), -15, 0.4, 3.6, 2.8, { c("#2E2C34"), noir }, 2, 3, 3, c("#141218"))
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.8, 2.6, 0), v(s[2] * 0.8, 0.3, 0.2) }, { 0.4, 0.4 }, { 0.4, 0.4 }, patte)
		bloc(an, "Doigts" .. s[1], v(s[2] * 0.8, 0.2, 0.4), 0.6, 0.4, 1.0, patte, { cube = true })
	end
	local T = A.repere(v(0, 7.6, 0.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 2.6, 2.8, noir)
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 1.45, -0.4, 0.4, 0.2, 1.4, 1.6, blanc, { cube = true })
	end
	A.yeux(an, T, 0.95, 0.6, 1.5, 0.6)
	-- grand bec jaune et orange, bague verte à la base, pointe rouge
	chaine(an, "Bec", { p(T, 0, 0, 1.2), p(T, 0, -0.4, 3.8), p(T, 0, -1.2, 5.8) }, { 1.8, 1.4, 0.7 }, { 2.0, 1.6, 0.7 }, jaune)
	dans(an, "BecBase", T, 0, -0.1, 1.5, 1.9, 2.1, 0.4, vert, { cube = true })
	dans(an, "BecTache", T, 0, -0.35, 3.4, 1.5, 0.8, 1.2, orange, { cube = true })
	dans(an, "BecBout", T, 0, -1.3, 5.9, 0.6, 0.7, 0.8, rouge, { cube = true })
	dans(an, "TourOeil", T, 0, 0.6, 1.42, 2.4, 0.9, 0.1, bleu, { cube = true })
end)

-- 3. Paresseux (Peu commun) : assis, une fleur d'hibiscus à l'oreille
ajouter("Paresseux", 3, "PeuCommun", function(an)
	local brun, clair, fonce, griffe = c("#9A8466"), c("#D2C2A2"), c("#4A3A2A"), c("#F2E6CC")
	bloc(an, "Corps", v(0, 5.0, 0), 5.0, 6.0, 4.4, brun)
	bloc(an, "Ventre", v(0, 4.6, 1.9), 3.6, 4.4, 1.0, clair)
	for _, s in COTES do
		-- jambes allongées devant, longues griffes
		chaine(an, "Jambe" .. s[1], { v(s[2] * 1.7, 2.2, 0.6), v(s[2] * 1.9, 1.2, 3.0) }, { 1.6, 1.4 }, { 1.6, 1.4 }, brun)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.9, 1.0, 3.6), 1.4, 1.6, 1.0, fonce)
		chaine(an, "Bras" .. s[1], { v(s[2] * 2.6, 7.0, 0.2), v(s[2] * 3.2, 4.6, 1.0), v(s[2] * 2.2, 3.2, 2.4) }, { 1.4, 1.2, 1.1 }, { 1.4, 1.2, 1.1 }, brun)
		for i = 1, 3 do
			bloc(an, "Griffe" .. s[1] .. i, v(s[2] * (1.9 + (i - 2) * 0.4), 0.5, 4.3), 0.25, 0.25, 0.9, griffe, { cube = true })
			bloc(an, "GriffeMain" .. s[1] .. i, v(s[2] * (2.2 + (i - 2) * 0.35), 2.5, 2.8), 0.25, 1.0, 0.25, griffe, { cube = true })
		end
	end
	local T = A.repere(v(0, 9.4, 0.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.2, 3.6, 3.6, brun)
	dans(an, "Visage", T, 0, -0.2, 1.6, 3.4, 2.6, 0.6, clair)
	for _, s in COTES do
		-- masque sombre qui descend vers l'extérieur
		dans(an, "Masque" .. s[1], T, s[2] * 0.9, 0.1, 1.95, 1.4, 0.6, 0.2, fonce, { cube = true, rot = rot(0, 0, -s[2] * 20) })
	end
	A.yeux(an, T, 0.9, 0.0, 2.15, 0.5)
	dans(an, "Nez", T, 0, -0.6, 1.95, 0.8, 0.5, 0.3, fonce, { cube = true })
	dans(an, "Bouche", T, 0, -1.1, 1.95, 1.0, 0.15, 0.2, fonce, { cube = true })
	fleur(an, "Fleur", p(T, 1.9, 1.4, 0.8), 1.4, c("#FF4F7A"), c("#FFD84A"))
end)

-- 4. Perroquet ara (Peu commun) : une noix de palme au bout du bec
ajouter("PerroquetAra", 4, "PeuCommun", function(an)
	local rouge, jaune, bleu, blanc = c("#E0281E"), c("#FFD23A"), c("#2A6AD9"), c("#F4F0E4")
	local bec, becNoir, patte, noix = c("#F2E6D0"), c("#2A2420"), c("#6A6A6A"), c("#8A5A2A")
	bloc(an, "Corps", v(0, 5.4, 0), 3.4, 4.6, 3.4, rouge, { rot = rot(-12) })
	for _, s in COTES do
		-- aile en trois bandes : rouge, jaune, bleu
		bloc(an, "AileHaut" .. s[1], v(s[2] * 1.80, 6.2, -0.3), 0.5, 1.6, 2.8, rouge)
		bloc(an, "AileMilieu" .. s[1], v(s[2] * 1.88, 4.9, -0.6), 0.5, 1.2, 2.8, jaune)
		bloc(an, "AileBas" .. s[1], v(s[2] * 1.96, 3.4, -1.0), 0.5, 2.0, 2.6, bleu)
		A.plumesRepliees(an, "PlumeHaut" .. s[1], s[2], v(s[2] * 1.80, 6.2, -0.3), 0, 0.5, 1.6, 2.8, { c("#C82018") }, 1, 3)
		A.plumesRepliees(an, "PlumeMilieu" .. s[1], s[2], v(s[2] * 1.88, 4.9, -0.6), 0, 0.5, 1.2, 2.8, { c("#F0C020") }, 1, 3)
		A.plumesRepliees(an, "PlumeBas" .. s[1], s[2], v(s[2] * 1.96, 3.4, -1.0), 0, 0.5, 2.0, 2.6, { bleu, c("#1E58C0") }, 2, 3, 3, c("#1A4A9A"))
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.8, 3.4, 0.2), v(s[2] * 0.8, 0.4, 0.4) }, { 0.5, 0.5 }, { 0.5, 0.5 }, patte)
		bloc(an, "Doigts" .. s[1], v(s[2] * 0.8, 0.25, 0.6), 0.7, 0.5, 1.2, patte, { cube = true })
	end
	-- longue queue rouge à pointe bleue
	chaine(an, "Queue", { v(0, 3.4, -1.4), v(0, 1.2, -4.4), v(0, 0.3, -7.0) }, { 1.6, 1.2, 0.8 }, { 0.4, 0.4, 0.4 }, rouge, { cote = Vector3.xAxis })
	bloc(an, "QueueBout", v(0, 0.25, -7.2), 0.9, 0.4, 1.0, bleu, { cube = true })
	local T = A.repere(v(0, 8.8, 0.8), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 2.8, 2.8, rouge)
	for _, s in COTES do
		dans(an, "Visage" .. s[1], T, s[2] * 1.45, 0, 0.6, 0.2, 1.6, 1.8, blanc, { cube = true })
	end
	A.yeux(an, T, 0.9, 0.5, 1.5, 0.6)
	-- bec crochu clair, mandibule noire, la noix tenue dessous
	chaine(an, "Bec", { p(T, 0, 0.2, 1.2), p(T, 0, 0.0, 2.6), p(T, 0, -1.0, 3.2) }, { 1.3, 1.0, 0.5 }, { 1.3, 1.0, 0.5 }, bec)
	dans(an, "BecBas", T, 0, -0.9, 1.9, 1.0, 0.8, 1.0, becNoir)
	dans(an, "Noix", T, 0, -1.6, 2.6, 1.0, 1.0, 1.0, noix)
	dans(an, "NoixPoint", T, 0, -1.6, 3.15, 0.3, 0.3, 0.2, c("#5A3A1A"), { cube = true })
end)

-- 5. Singe capucin (Rare) : assis, une banane bien gardée
ajouter("SingeCapucin", 5, "Rare", function(an)
	local brun, creme, visage, museau = c("#5A3E2A"), c("#F2E2C4"), c("#E8C8A8"), c("#D8B090")
	local noir, oeil, banane, bananeB = c("#2A1E18"), c("#3A2418"), c("#FFE04A"), c("#8A6A2A")
	bloc(an, "Corps", v(0, 5.4, -0.2), 4.2, 5.6, 3.6, brun, { rot = rot(-8) })
	bloc(an, "Poitrine", v(0, 7.0, 1.4), 3.4, 2.6, 1.0, creme)
	for _, s in COTES do
		chaine(an, "Cuisse" .. s[1], { v(s[2] * 1.6, 3.0, 0.4), v(s[2] * 1.9, 2.4, 2.6) }, { 1.6, 1.3 }, { 1.6, 1.3 }, brun)
		chaine(an, "Tibia" .. s[1], { v(s[2] * 1.9, 2.4, 2.6), v(s[2] * 1.9, 0.6, 2.8) }, { 1.2, 1.0 }, { 1.2, 1.0 }, brun)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.9, 0.3, 3.2), 1.0, 0.6, 1.6, noir)
		-- bras ramenés devant la poitrine, les mains serrent la banane
		chaine(an, "Bras" .. s[1], { v(s[2] * 2.3, 7.4, 0), v(s[2] * 2.6, 5.6, 1.2), v(s[2] * 1.0, 5.4, 2.6) }, { 1.1, 1.0, 0.9 }, { 1.1, 1.0, 0.9 }, brun)
		bloc(an, "Main" .. s[1], v(s[2] * 0.8, 5.4, 2.8), 0.9, 0.9, 0.9, noir, { cube = true })
	end
	chaine(an, "Banane", { v(-0.6, 4.6, 3.2), v(0, 5.6, 3.4), v(0.4, 7.0, 3.2) }, { 0.7, 0.7, 0.6 }, { 0.7, 0.7, 0.6 }, banane)
	bloc(an, "BananeBout", v(0.45, 7.2, 3.2), 0.4, 0.5, 0.4, bananeB, { cube = true })
	-- longue queue posée au sol, le bout enroulé
	local q = A.courbe(v(0, 3.0, -1.8), v(0, 0.6, -3.6), v(2.4, 0.4, -5.0), v(3.0, 1.6, -3.2), 5)
	chaine(an, "Queue", q, A.degrade(1.0, 0.6, 5), A.degrade(1.0, 0.6, 5), brun)
	local T = A.repere(v(0, 10.0, 0.4), -2)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.4, 3.2, creme)
	dans(an, "Calotte", T, 0, 1.3, -0.2, 3.8, 1.0, 3.2, brun)
	dans(an, "Visage", T, 0, -0.3, 1.6, 2.6, 2.2, 0.4, visage)
	dans(an, "Museau", T, 0, -0.9, 1.9, 1.6, 1.0, 0.6, museau)
	dans(an, "Nez", T, 0, -0.5, 2.25, 0.6, 0.3, 0.2, noir, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.9, 0.2, -0.2, 0.4, 1.0, 0.8, visage)
	end
	A.yeux(an, T, 0.65, 0.3, 1.9, 0.6, oeil)
end)

-- 6. Tapir (Rare) : une goyave au bout de la trompe
ajouter("Tapir", 6, "Rare", function(an)
	local noir, blanc, gris, rose, vert = c("#222020"), c("#ECE8E0"), c("#3A3636"), c("#E88A9A"), c("#6AA03A")
	-- avant et arrière noirs, selle blanche au milieu
	bloc(an, "Corps", v(0, 7.0, 3.6), 6.0, 5.6, 4.0, noir)
	bloc(an, "Selle", v(0, 7.0, -0.6), 6.2, 5.8, 4.6, blanc)
	bloc(an, "Croupe", v(0, 7.0, -4.6), 6.0, 5.6, 3.6, noir)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.0, 5.0, 4.0, noir, { ep = 1.8, sabot = true, couleurPied = gris })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 2.1, 5.6, -4.8, noir, { ep = 2.0, cuisse = 1.5, sabot = true, couleurPied = gris })
	end
	bloc(an, "Queue", v(0, 8.0, -6.6), 0.8, 1.2, 0.6, noir)
	chaine(an, "Cou", { v(0, 7.6, 5.2), v(0, 7.4, 6.8) }, { 3.8, 3.4 }, { 4.2, 3.6 }, noir)
	local T = A.repere(v(0, 7.0, 7.8), -10)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.6, 4.0, noir)
	chaine(an, "Trompe", { p(T, 0, -0.2, 1.8), p(T, 0, -0.8, 3.6), p(T, 0, -1.8, 4.6) }, { 1.6, 1.2, 0.9 }, { 1.4, 1.0, 0.8 }, gris)
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.5, 2.0, -0.8, 1.0, 1.4, 0.5, noir)
		dans(an, "OreilleBord" .. s[1], T, s[2] * 1.5, 2.55, -0.8, 1.1, 0.4, 0.6, blanc)
	end
	A.yeux(an, T, 1.1, 0.6, 2.1, 0.5)
	dans(an, "Goyave", T, 0, -2.6, 4.8, 1.3, 1.3, 1.3, vert)
	dans(an, "GoyaveCoeur", T, 0, -2.6, 5.45, 0.7, 0.7, 0.2, rose, { cube = true })
end)

-- 7. Gorille (Épique) : à quatre pattes sur les poings, une pousse de bambou à la main
ajouter("Gorille", 7, "Epique", function(an)
	local noir, gris, peau = c("#2A2626"), c("#9A9A98"), c("#3A3434")
	local bambou, noeud = c("#7AB83A"), c("#5A9A2A")
	local R = A.repere(v(0, 10.0, 1.4), 12)
	dans(an, "Corps", R, 0, 0, 0, 8.4, 7.0, 6.4, noir)
	dans(an, "Poitrine", R, 0, -0.6, 3.2, 5.0, 4.4, 0.6, peau)
	-- dos argenté du mâle
	bloc(an, "Selle", v(0, 11.6, -2.4), 6.6, 4.6, 5.0, gris)
	bloc(an, "Bassin", v(0, 7.6, -4.0), 7.0, 5.4, 4.4, noir)
	for _, s in COTES do
		chaine(an, "Bras" .. s[1], { v(s[2] * 4.4, 12.0, 2.6), v(s[2] * 4.8, 7.0, 4.0), v(s[2] * 4.6, 1.4, 5.0) }, { 3.0, 2.6, 2.4 }, { 3.0, 2.6, 2.4 }, noir)
		bloc(an, "Main" .. s[1], v(s[2] * 4.6, 0.9, 5.4), 2.6, 1.8, 2.6, peau)
		chaine(an, "Jambe" .. s[1], { v(s[2] * 3.0, 6.6, -4.4), v(s[2] * 3.4, 3.4, -2.6), v(s[2] * 3.2, 1.0, -3.6) }, { 2.8, 2.4, 2.2 }, { 2.8, 2.4, 2.2 }, noir)
		bloc(an, "Pied" .. s[1], v(s[2] * 3.2, 0.6, -2.8), 2.4, 1.2, 3.2, peau)
	end
	chaine(an, "Cou", { v(0, 12.4, 3.0), v(0, 13.2, 4.6) }, { 3.6, 3.6 }, { 3.4, 3.4 }, noir)
	local T = A.repere(v(0, 13.6, 5.0), 0)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 4.6, 4.0, noir)
	dans(an, "Crete", T, 0, 2.4, -0.6, 2.4, 1.4, 3.0, noir)
	dans(an, "Visage", T, 0, -0.4, 1.8, 3.4, 3.4, 0.6, peau)
	dans(an, "Arcade", T, 0, 0.9, 2.2, 3.6, 0.7, 0.6, noir)
	A.yeux(an, T, 0.8, 0.3, 2.2, 0.6)
	dans(an, "Nez", T, 0, -0.5, 2.3, 1.6, 0.8, 0.4, noir, { cube = true })
	dans(an, "Bouche", T, 0, -1.4, 2.15, 1.6, 0.2, 0.2, c("#1E1A1A"), { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.3, 0.2, 0, 0.4, 0.9, 0.7, peau)
	end
	-- pousse de bambou tenue debout contre la main droite
	chaine(an, "Bambou", { v(4.6, 1.0, 6.8), v(4.6, 6.0, 7.0) }, { 0.8, 0.7 }, { 0.8, 0.7 }, bambou)
	for i, y in { 2.4, 4.0, 5.4 } do
		bloc(an, "BambouNoeud" .. i, v(4.6, y, 6.85 + y * 0.03), 0.95, 0.3, 0.95, noeud, { cube = true })
	end
	bloc(an, "BambouFeuille", v(5.2, 6.1, 7.0), 1.4, 0.2, 0.6, bambou, { cube = true, rot = rot(0, 0, 25) })
end)

-- 8. Tigre (Mythique) : un poisson attrapé dans la gueule
ajouter("Tigre", 8, "Mythique", function(an)
	local orange, blanc, noir, nez = c("#E8781E"), c("#F6F0E6"), c("#1E1A18"), c("#D98A7A")
	local poisson = c("#8AB4D0")
	bloc(an, "Corps", v(0, 9.4, -0.4), 6.2, 5.4, 14.0, orange)
	bloc(an, "Poitrine", v(0, 9.0, 5.4), 5.8, 6.0, 3.6, orange)
	bloc(an, "Ventre", v(0, 6.65, 0), 5.0, 1.0, 11.0, blanc)
	-- rayures : larges en haut, fines en bas, de longueurs et de pentes variées ; une sur deux fait le tour du dos
	-- en suivant l'arrondi du corps (biseau de y 10,9 à 12,1 sur le côté)
	local function bande(nom, a, b, larg, nrm)
		A.segment(an, nom, a, b, larg, 0.2, noir, { cote = (b - a).Unit:Cross(nrm), rab = 0.1 })
	end
	-- { avant-arrière au dos, longueur, pliure du chevron, tour du dos ?, fourche ? }
	local raies = {
		{ 3.6, 2.2, 0.5 },
		{ 2.3, 3.6, -0.6, true, true },
		{ 1.2, 2.4, 0.5 },
		{ -0.4, 4.0, -0.7, true, true },
		{ -1.6, 2.6, 0.5 },
		{ -3.0, 3.8, -0.6, true },
		{ -4.6, 3.2, 0.6, true, true },
		{ -5.8, 2.0, 0.4 },
	}
	for i, r in raies do
		local f0, L, d = r[1], r[2], r[3]
		for _, s in COTES do
			local x, nx = s[2] * 3.15, Vector3.xAxis * s[2]
			local haut, milieu, bas = v(x, 10.85, f0), v(x, 10.85 - L * 0.55, f0 + d), v(x, 10.85 - L, f0 + d * 0.2)
			bande("Raie" .. s[1] .. i, haut, milieu, 0.8, nx)
			bande("Raie" .. s[1] .. i .. "Bout", milieu, bas, 0.4, nx)
			if r[5] then
				bande("RaieFourche" .. s[1] .. i, milieu, milieu + v(0, -L * 0.3, -d * 1.2), 0.3, nx)
			end
			if r[4] then
				bande("RaieBiseau" .. s[1] .. i, v(s[2] * 3.135, 10.935, f0), v(s[2] * 1.935, 12.135, f0), 0.8, Vector3.new(s[2], 1, 0).Unit)
			end
		end
		if r[4] then
			bloc(an, "RaieDos" .. i, v(0, 12.15, f0), 3.9, 0.2, 0.8, noir, { cube = true })
		end
	end
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.0, 8.0, 5.2, orange, { ep = 1.8, couleurPied = blanc })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 2.1, 9.0, -5.0, orange, { ep = 1.9, cuisse = 1.6, couleurPied = blanc })
	end
	-- queue annelée de noir
	local q = A.courbe(v(0, 11.0, -7.2), v(0, 8.6, -10.6), v(0, 4.0, -11.6), v(0, 5.4, -14.4), 5)
	local w = A.degrade(1.5, 0.9, 5)
	chaine(an, "Queue", q, w, w, orange)
	for i = 2, 4, 2 do
		local d = (q[i + 1] - q[i]).Unit * 0.3
		A.segment(an, "QueueAnneau" .. i, q[i] - d, q[i] + d, w[i] + 0.15, w[i] + 0.15, noir)
	end
	bloc(an, "QueueBout", q[#q] + v(0, 0.4, -0.2), 1.0, 1.1, 1.0, noir, { cube = true })
	chaine(an, "Cou", { v(0, 10.8, 5.8), v(0, 12.4, 7.4) }, { 3.8, 3.4 }, { 3.8, 3.4 }, orange)
	local T = A.repere(v(0, 13.6, 8.4), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.8, 4.2, 4.4, orange)
	dans(an, "Joues", T, 0, -0.8, 0.6, 5.6, 2.0, 2.8, blanc)
	dans(an, "Museau", T, 0, -1.1, 2.7, 2.8, 1.8, 1.4, blanc)
	dans(an, "Nez", T, 0, -0.3, 3.45, 1.1, 0.7, 0.3, nez, { cube = true })
	for i = 1, 3 do
		dans(an, "RaieFront" .. i, T, (i - 2) * 0.7, 1.5, 2.25, 0.25, 1.0, 0.2, noir, { cube = true })
	end
	for _, s in COTES do
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.25, 1.25, 2.25, 0.8, 0.3, 0.2, blanc, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 1.7, 2.3, -0.4, 1.2, 1.2, 0.6, orange)
		dans(an, "OreilleDos" .. s[1], T, s[2] * 1.7, 2.3, -0.75, 0.8, 0.8, 0.2, blanc, { cube = true })
		dans(an, "RaieJoue" .. s[1], T, s[2] * 2.45, 0.6, 0.6, 0.2, 0.4, 1.6, noir, { cube = true })
	end
	A.yeux(an, T, 1.25, 0.55, 2.3, 0.8, c("#E8C040"))
	-- poisson tenu en travers de la gueule
	dans(an, "Poisson", T, 0, -2.0, 2.8, 4.0, 1.0, 0.8, poisson)
	dans(an, "PoissonQueue", T, 2.2, -2.0, 2.8, 0.6, 1.4, 0.3, poisson, { cube = true })
	dans(an, "PoissonOeil", T, -1.6, -1.85, 3.25, 0.25, 0.25, 0.2, noir, { cube = true })
end)

-- 9. Jaguar noir (Secret) : la légende noire de la jungle, assis, aux yeux d'or
ajouter("JaguarNoir", 0, "Secret", function(an)
	local noir, clair, rosette, or_ = c("#1E1C22"), c("#2E2A32"), c("#3A3640"), c("#E8B83A")
	bloc(an, "Poitrine", v(0, 9.4, 2.4), 5.4, 7.0, 4.0, noir)
	chaine(an, "Corps", { v(0, 4.4, -3.6), v(0, 10.4, 1.4) }, { 5.8, 5.4 }, { 5.6, 5.0 }, noir)
	for _, s in COTES do
		-- hanches repliées au sol, pattes avant droites
		bloc(an, "Hanche" .. s[1], v(s[2] * 2.6, 3.2, -3.0), 1.8, 5.0, 6.0, noir)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 2.6, 0.5, 0.2), 1.6, 1.0, 3.0, clair)
		chaine(an, "PatteAv" .. s[1], { v(s[2] * 1.6, 8.0, 3.0), v(s[2] * 1.6, 0.8, 3.6) }, { 1.6, 1.6 }, { 1.8, 1.8 }, noir)
		bloc(an, "PiedAv" .. s[1], v(s[2] * 1.6, 0.5, 4.2), 1.9, 1.0, 2.2, clair)
		-- rosettes à peine visibles sur la robe noire
		for i, r in { { 4.2, -3.0 }, { 2.4, -1.4 }, { 2.2, -4.6 } } do
			bloc(an, "Rosette" .. s[1] .. i, v(s[2] * 3.55, r[1], r[2]), 0.2, 1.0, 1.0, rosette, { cube = true })
		end
	end
	-- queue enroulée autour des pattes
	local q = A.courbe(v(0, 2.0, -5.8), v(3.4, 0.4, -6.4), v(4.6, 0.5, -1.0), v(3.0, 0.6, 3.0), 5)
	local w = A.degrade(1.3, 0.8, 5)
	chaine(an, "Queue", q, w, w, noir)
	chaine(an, "Cou", { v(0, 11.4, 2.8), v(0, 13.0, 3.2) }, { 3.6, 3.4 }, { 3.6, 3.4 }, noir)
	local T = A.repere(v(0, 14.2, 3.4), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.6, 4.0, 4.2, noir)
	dans(an, "Museau", T, 0, -1.0, 2.5, 2.6, 1.8, 1.4, clair)
	dans(an, "Nez", T, 0, -0.25, 3.25, 1.0, 0.7, 0.3, c("#4A3A44"), { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.6, 2.3, -0.4, 1.2, 1.2, 0.6, noir)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.6, 2.25, -0.05, 0.7, 0.7, 0.2, clair, { cube = true })
	end
	A.yeux(an, T, 1.25, 0.6, 2.2, 0.9, c("#FFC83A"))
	-- collier d'or et médaille
	bloc(an, "Collier", v(0, 12.0, 3.0), 4.2, 0.6, 4.4, or_)
	bloc(an, "Medaille", v(0, 11.3, 5.0), 1.0, 1.0, 0.3, or_, { cube = true, rot = rot(0, 0, 45) })
end)

if _G.AnimVers then
	return A.zone(7, ANIMAUX, _G.AnimVers)
end
return A.zone(7, ANIMAUX)
