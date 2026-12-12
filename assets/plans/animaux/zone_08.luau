--!nocheck
-- Animaux de la zone 8 (Marais), anatomie naturelle, même style que zone_07.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 8 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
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

-- Crocodile et alligator : C = couleurs (peau, ventre, ecaille, ombre, dent, oeil) ; o.ouvert = ouverture de la
-- mâchoire (degrés), o.tangage = tête levée, o.queue = côté où la queue revient (1 ou -1), o.museau = largeur.
-- Queue repliée en U le long du flanc : la hauteur du rang (D-49) se règle sur
-- la hauteur du modèle, un crocodile à plat et queue tendue faisait 50 à 70 studs de long. Renvoie le repère de la tête.
local function crocodilien(an, C, o)
	local H = 0.4
	bloc(an, "Corps", v(0, 4.0 + H, -0.4), 5.4, 2.6, 9.0, C.peau)
	bloc(an, "Ventre", v(0, 2.75 + H, -0.4), 4.4, 0.4, 8.0, C.ventre)
	for i = 0, 5 do
		for _, s in COTES do
			bloc(an, "Ecaille" .. s[1] .. i, v(s[2] * 1.0, 5.45 + H, 3.2 - i * 1.5), 0.7, 0.5, 0.9, C.ecaille, { cube = true })
		end
	end
	-- pattes écartées sur les côtés, coude et genou dehors
	for _, s in COTES do
		chaine(an, "PatteAv" .. s[1], { v(s[2] * 2.4, 3.6 + H, 2.8), v(s[2] * 4.4, 3.0 + H, 3.2), v(s[2] * 4.0, 0.4, 3.6) }, { 1.2, 1.0, 0.9 }, { 1.2, 1.0, 0.9 }, C.peau)
		bloc(an, "PiedAv" .. s[1], v(s[2] * 4.1, 0.25, 4.2), 1.4, 0.5, 1.4, C.ombre)
		chaine(an, "PatteAr" .. s[1], { v(s[2] * 2.4, 3.6 + H, -3.2), v(s[2] * 4.6, 3.0 + H, -3.4), v(s[2] * 4.2, 0.4, -3.0) }, { 1.4, 1.2, 1.0 }, { 1.4, 1.2, 1.0 }, C.peau)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 4.3, 0.25, -2.4), 1.6, 0.5, 1.6, C.ombre)
	end
	-- queue épaisse repliée en U le long du flanc, crête d'écailles
	local k = o.queue
	local q = A.courbe(v(0, 3.8 + H, -4.6), v(0, 3.0 + H * 0.5, -8.4), v(k * 6.6, 1.0, -8.4), v(k * 6.8, 0.8, -1.6), 6)
	local w, e = A.degrade(3.2, 0.6, 6), A.degrade(2.2, 0.5, 6)
	chaine(an, "Queue", q, w, e, C.peau)
	for i = 2, 5 do
		bloc(an, "QueueCrete" .. i, q[i] + v(0, e[i] * 0.5, 0), 0.5, 0.5, 0.5, C.ecaille, { cube = true })
	end
	local T = A.repere(v(0, 4.2 + H, 5.4), o.tangage or 0)
	dans(an, "Crane", T, 0, 0, 0, 4.4, 2.2, 3.0, C.peau)
	dans(an, "MachoireBas", T, 0, -0.6, 4.0, o.museau, 0.9, 5.4, C.peau)
	dans(an, "Bouche", T, 0, -0.12, 3.8, o.museau - 0.6, 0.1, 4.4, c("#E88A8A"), { cube = true })
	local J = A.repere(p(T, 0, 0.4, 1.0), (o.tangage or 0) + o.ouvert)
	dans(an, "MachoireHaut", J, 0, 0.3, 2.8, o.museau - 0.2, 0.9, 5.6, C.peau)
	local xd = o.museau / 2 - 0.2
	for i = 0, 4 do
		for _, s in COTES do
			dans(an, "DentHaut" .. s[1] .. i, J, s[2] * xd, -0.3, 1.0 + i * 1.0, 0.25, 0.4, 0.25, C.dent, { cube = true })
			dans(an, "DentBas" .. s[1] .. i, T, s[2] * xd, 0.0, 2.6 + i * 1.0, 0.25, 0.4, 0.25, C.dent, { cube = true })
		end
	end
	for _, s in COTES do
		dans(an, "Bosse" .. s[1], T, s[2] * 1.2, 1.4, 0.2, 1.1, 0.9, 1.1, C.peau)
		dans(an, "Narine" .. s[1], J, s[2] * 0.4, 0.8, 5.3, 0.35, 0.15, 0.35, C.ombre, { cube = true })
	end
	A.yeux(an, T, 1.2, 1.5, 0.85, 0.5, C.oeil)
	return T, J
end

-- 1. Libellule (Commun) : grandes ailes ouvertes, posée sur ses six pattes
ajouter("Libellule", 1, "Commun", function(an)
	local bleu, fonce, aile, vert = c("#2A8AC8"), c("#1A5A8A"), c("#CDEBF5"), c("#3AA87A")
	bloc(an, "Corps", v(0, 3.0, 0.6), 1.4, 1.4, 2.0, vert)
	-- abdomen long et fin, anneaux sombres
	chaine(an, "Abdomen", { v(0, 3.0, -0.4), v(0, 3.1, -4.0), v(0, 3.4, -7.0) }, { 0.9, 0.7, 0.5 }, { 0.9, 0.7, 0.5 }, bleu)
	for i = 1, 5 do
		local f = -0.2 - i * 1.2
		local t = (f + 0.4) / -3.6
		local y, l = 3.0 + 0.1 * t, 0.9 - 0.2 * t
		if f < -4.0 then
			t = (f + 4.0) / -3.0
			y, l = 3.1 + 0.3 * t, 0.7 - 0.2 * t
		end
		bloc(an, "Anneau" .. i, v(0, y, f), l + 0.1, l + 0.1, 0.25, fonce, { cube = true })
	end
	local T = A.repere(v(0, 3.1, 2.0), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.6, 1.2, 1.0, vert)
	A.yeux(an, T, 0.7, 0.2, 0.9, 0.9)
	for _, s in COTES do
		-- deux paires d'ailes à plat, tache sombre au bout
		local a1, b1 = v(s[2] * 0.6, 3.6, 1.0), v(s[2] * 5.0, 3.8, 1.3)
		local a2, b2 = v(s[2] * 0.6, 3.6, 0.1), v(s[2] * 4.6, 3.7, -0.6)
		plat(an, "AileAv" .. s[1], a1, b1, 1.2, 0.1, aile, Vector3.yAxis)
		plat(an, "AileAr" .. s[1], a2, b2, 1.3, 0.1, aile, Vector3.yAxis)
		bloc(an, "TacheAv" .. s[1], a1:Lerp(b1, 0.9), 0.5, 0.16, 0.5, fonce, { cube = true })
		bloc(an, "TacheAr" .. s[1], a2:Lerp(b2, 0.9), 0.5, 0.16, 0.5, fonce, { cube = true })
		for i, f in { 1.2, 0.6, 0.0 } do
			chaine(an, "Patte" .. s[1] .. i, { v(s[2] * 0.5, 2.4, f), v(s[2] * 1.4, 1.4, f + 0.3), v(s[2] * 1.8, 0, f + 0.5) }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, NOIR)
		end
	end
end)

-- 2. Crapaud (Commun) : verruqueux, assis contre son champignon
ajouter("Crapaud", 2, "Commun", function(an)
	local brun, fonce, ventre, verrue = c("#8A6A42"), c("#6A4E30"), c("#D8C8A0"), c("#A0804E")
	local pied, chapeau = c("#F2EAD8"), c("#A0623A")
	local R = A.repere(v(0, 2.6, -0.4), 15)
	dans(an, "Corps", R, 0, 0, 0, 5.6, 3.4, 5.6, brun)
	dans(an, "Ventre", R, 0, -0.6, 1.2, 4.6, 2.4, 3.8, ventre)
	for i, w in { { -1.2, 1.4 }, { 1.0, 0.6 }, { 0.2, -0.8 }, { -1.4, -1.6 }, { 1.4, -1.8 } } do
		dans(an, "Verrue" .. i, R, w[1], 1.75, w[2], 0.5, 0.3, 0.5, verrue, { cube = true })
	end
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 2.6, 1.2, -1.6), 1.6, 2.0, 3.4, brun)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 3.0, 0.25, 0.4), 1.6, 0.5, 3.0, fonce)
		chaine(an, "PatteAv" .. s[1], { v(s[2] * 1.8, 2.0, 2.0), v(s[2] * 2.0, 0.3, 2.8) }, { 0.8, 0.7 }, { 0.8, 0.7 }, brun)
		bloc(an, "Main" .. s[1], v(s[2] * 2.1, 0.2, 3.2), 1.3, 0.4, 1.3, fonce, { cube = true })
		dans(an, "VerrueFlanc" .. s[1], R, s[2] * 2.85, 0.2, -0.4, 0.2, 0.6, 0.6, verrue, { cube = true })
	end
	local T = A.repere(v(0, 4.2, 2.2), 4)
	dans(an, "Tete", T, 0, 0, 0, 5.0, 2.4, 3.6, brun)
	dans(an, "Bouche", T, 0, -0.6, 1.85, 3.4, 0.15, 0.2, fonce, { cube = true })
	for _, s in COTES do
		-- glandes derrière les yeux
		dans(an, "Bosse" .. s[1], T, s[2] * 1.5, 1.3, 0.4, 1.4, 1.0, 1.4, brun)
	end
	A.yeux(an, T, 1.5, 1.4, 1.2, 0.75)
	-- champignon posé contre le pied gauche
	bloc(an, "ChampiPied", v(-4.0, 1.2, 1.0), 0.9, 2.4, 0.9, pied)
	bloc(an, "ChampiChapeau", v(-4.0, 2.7, 1.0), 2.8, 0.9, 2.8, chapeau)
	for i, d in { { -0.7, -0.5 }, { 0.6, 0.6 }, { 0.5, -0.7 } } do
		bloc(an, "ChampiPoint" .. i, v(-4.0 + d[1], 3.17, 1.0 + d[2]), 0.45, 0.15, 0.45, pied, { cube = true })
	end
end)

-- 3. Tortue des marais (Peu commun) : un nénuphar en fleur sur la carapace
ajouter("TortueDesMarais", 3, "PeuCommun", function(an)
	local carapace, clair, point, peau = c("#3A3A2A"), c("#4A4A36"), c("#E8C840"), c("#3A3A30")
	local plastron, tache, nenuphar, fleurC, coeur = c("#C8A848"), c("#C8B040"), c("#4E9A3A"), c("#F8C8D8"), c("#F2D040")
	bloc(an, "Corps", v(0, 2.6, 0), 6.4, 2.0, 7.6, carapace)
	bloc(an, "Dome", v(0, 3.8, 0), 5.0, 1.2, 6.0, clair)
	bloc(an, "Plastron", v(0, 1.4, 0), 5.6, 0.8, 6.8, plastron)
	for i, d in { { 1.8, 1.6 }, { -1.8, 1.6 }, { 1.8, -1.6 }, { -1.8, -1.6 }, { 0, 2.3 }, { 0, -2.4 } } do
		bloc(an, "Point" .. i, v(d[1], 4.45, d[2]), 0.5, 0.2, 0.5, point, { cube = true })
	end
	for _, s in COTES do
		chaine(an, "PatteAv" .. s[1], { v(s[2] * 2.6, 1.8, 2.4), v(s[2] * 3.4, 0.4, 2.9) }, { 1.0, 0.9 }, { 1.0, 0.9 }, peau)
		bloc(an, "PiedAv" .. s[1], v(s[2] * 3.5, 0.25, 3.1), 1.2, 0.5, 1.2, peau)
		chaine(an, "PatteAr" .. s[1], { v(s[2] * 2.6, 1.8, -2.4), v(s[2] * 3.4, 0.4, -2.9) }, { 1.0, 0.9 }, { 1.0, 0.9 }, peau)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 3.5, 0.25, -3.1), 1.2, 0.5, 1.2, peau)
	end
	chaine(an, "Queue", { v(0, 1.8, -3.6), v(0, 1.0, -4.8) }, { 0.8, 0.4 }, { 0.8, 0.4 }, peau)
	chaine(an, "Cou", { v(0, 2.0, 3.4), v(0, 3.2, 4.8) }, { 1.4, 1.2 }, { 1.4, 1.2 }, peau)
	local T = A.repere(v(0, 3.6, 5.6), -6)
	dans(an, "Tete", T, 0, 0, 0, 1.8, 1.5, 2.2, peau)
	dans(an, "Bouche", T, 0, -0.45, 1.05, 1.2, 0.1, 0.15, c("#1E1E18"), { cube = true })
	for _, s in COTES do
		dans(an, "Tache" .. s[1], T, s[2] * 0.95, 0, 0.2, 0.15, 0.4, 0.8, tache, { cube = true })
	end
	A.yeux(an, T, 0.6, 0.3, 1.15, 0.45)
	-- feuille de nénuphar et sa fleur
	bloc(an, "Nenuphar", v(0, 4.5, -0.6), 2.6, 0.2, 2.6, nenuphar)
	for i, d in { { 0.5, 0 }, { -0.5, 0 }, { 0, 0.5 }, { 0, -0.5 } } do
		bloc(an, "Petale" .. i, v(d[1], 4.9, -0.6 + d[2]), 0.5, 0.6, 0.5, fleurC, { cube = true })
	end
	bloc(an, "FleurCoeur", v(0, 5.05, -0.6), 0.5, 0.4, 0.5, coeur, { cube = true })
end)

-- 4. Canard colvert (Peu commun) : une lentille d'eau collée au bec
ajouter("CanardColvert", 4, "PeuCommun", function(an)
	local vert, blanc, poitrine, gris, dos = c("#1E6A3A"), c("#F4F0E4"), c("#7A4A2A"), c("#B8B4AA"), c("#6A6050")
	local bec, patte, noir, miroir, lentille = c("#E8C83A"), c("#F08A2A"), c("#2A2A2A"), c("#3A5AD0"), c("#8AC040")
	bloc(an, "Corps", v(0, 4.0, -0.4), 3.6, 3.0, 6.0, gris)
	bloc(an, "Poitrine", v(0, 4.2, 2.2), 3.4, 3.0, 2.0, poitrine)
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 1.85, 4.6, -1.0), 0.4, 2.0, 4.4, dos)
		bloc(an, "Miroir" .. s[1], v(s[2] * 2.05, 4.2, -1.6), 0.15, 0.6, 1.2, miroir, { cube = true })
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.9, 2.8, 0), v(s[2] * 0.9, 0.3, 0.2) }, { 0.4, 0.4 }, { 0.4, 0.4 }, patte)
		bloc(an, "Palme" .. s[1], v(s[2] * 0.9, 0.15, 0.8), 1.2, 0.3, 1.4, patte, { cube = true })
	end
	bloc(an, "Queue", v(0, 4.6, -3.8), 2.0, 1.4, 1.6, noir)
	bloc(an, "QueueBlanche", v(0, 4.4, -4.5), 1.8, 0.6, 1.0, blanc)
	chaine(an, "Boucle", { v(0, 5.2, -3.8), v(0, 6.2, -3.6), v(0, 6.4, -3.0) }, { 0.3, 0.3, 0.3 }, { 0.3, 0.3, 0.3 }, noir)
	chaine(an, "Cou", { v(0, 5.2, 2.4), v(0, 6.8, 2.6) }, { 1.8, 1.6 }, { 1.8, 1.6 }, vert)
	bloc(an, "Collier", v(0, 5.9, 2.5), 1.95, 0.3, 1.95, blanc, { cube = true })
	local T = A.repere(v(0, 7.6, 2.8), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.2, 2.0, 2.4, vert)
	chaine(an, "Bec", { p(T, 0, -0.3, 1.0), p(T, 0, -0.5, 2.6) }, { 1.2, 1.0 }, { 0.5, 0.4 }, bec)
	dans(an, "BecBout", T, 0, -0.5, 2.6, 0.6, 0.3, 0.3, noir, { cube = true })
	dans(an, "Lentille", T, 0.3, -0.18, 1.9, 0.35, 0.12, 0.35, lentille, { cube = true })
	A.yeux(an, T, 0.7, 0.35, 1.3, 0.4)
end)

-- 5. Castor (Rare) : assis, une branche de saule entre les pattes
ajouter("Castor", 5, "Rare", function(an)
	local brun, fonce, clair, queue, queueC = c("#7A4A2A"), c("#5A3420"), c("#9A6A44"), c("#3A2E28"), c("#4E4036")
	local dent, nez, branche, feuille = c("#F0A030"), c("#1E1612"), c("#8A6A40"), c("#5E9A3A")
	bloc(an, "Corps", v(0, 4.6, -0.4), 5.2, 6.0, 4.8, brun, { rot = rot(-10) })
	bloc(an, "Ventre", v(0, 4.2, 1.9), 3.8, 4.4, 0.8, clair)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 2.4, 2.0, 0), 1.6, 3.0, 3.6, brun)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 2.2, 0.4, 2.0), 1.6, 0.8, 2.8, fonce)
		chaine(an, "Bras" .. s[1], { v(s[2] * 2.2, 6.4, 0.8), v(s[2] * 1.6, 5.0, 2.4) }, { 1.0, 0.8 }, { 1.0, 0.8 }, brun)
		bloc(an, "Main" .. s[1], v(s[2] * 1.3, 5.0, 2.7), 0.8, 0.8, 0.8, fonce, { cube = true })
	end
	chaine(an, "Branche", { v(-3.2, 5.0, 2.9), v(3.6, 5.6, 2.9) }, { 0.5, 0.4 }, { 0.5, 0.4 }, branche, { cote = Vector3.yAxis })
	for i, l in { { 3.9, 5.95, 40 }, { -3.5, 5.3, -40 }, { 2.0, 5.85, 30 } } do
		bloc(an, "Feuille" .. i, v(l[1], l[2], 2.9), 0.9, 0.3, 0.5, feuille, { cube = true, rot = rot(0, 0, l[3]) })
	end
	-- queue plate en pagaie, posée au sol
	chaine(an, "Queue", { v(0, 2.4, -2.0), v(0, 0.4, -4.4) }, { 1.6, 2.4 }, { 0.6, 0.6 }, queue, { cote = Vector3.xAxis })
	bloc(an, "Pagaie", v(0, 0.3, -5.8), 2.6, 0.6, 3.0, queue)
	for i = 1, 3 do
		bloc(an, "Ecaille" .. i, v(0, 0.62, -6.8 + i * 0.7), 2.2, 0.1, 0.2, queueC, { cube = true })
	end
	local T = A.repere(v(0, 8.4, 0.6), -6)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.0, 3.4, brun)
	dans(an, "Museau", T, 0, -0.6, 1.9, 2.2, 1.4, 1.0, clair)
	dans(an, "Nez", T, 0, -0.1, 2.45, 0.9, 0.5, 0.2, nez, { cube = true })
	dans(an, "Dents", T, 0, -1.5, 2.15, 0.9, 0.8, 0.25, dent, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.5, 1.5, -0.4, 0.7, 0.7, 0.4, fonce)
	end
	A.yeux(an, T, 0.9, 0.6, 1.75, 0.5)
end)

-- 6. Héron (Rare) : sur ses longues pattes, un petit poisson au bout du bec
ajouter("Heron", 6, "Rare", function(an)
	local gris, fonce, blanc, noir, bec = c("#A8ACB0"), c("#6A6E74"), c("#F2F2EE"), c("#1E1E22"), c("#E8B030")
	local patte, poisson = c("#C8A060"), c("#C0C8D0")
	bloc(an, "Corps", v(0, 7.0, -0.4), 3.0, 3.2, 5.4, gris, { rot = rot(15) })
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 1.6, 7.2, -0.8), 0.4, 2.6, 4.8, fonce, { rot = rot(15) })
		bloc(an, "AileBout" .. s[1], v(s[2] * 1.7, 6.4, -3.0), 0.35, 0.8, 1.2, noir, { rot = rot(15) })
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.6, 5.8, 0), v(s[2] * 0.6, 3.2, -0.2), v(s[2] * 0.6, 0.4, 0.2) }, { 0.4, 0.35, 0.3 }, { 0.4, 0.35, 0.3 }, patte)
		for i, a in { -30, 0, 30 } do
			bloc(an, "Doigt" .. s[1] .. i, v(s[2] * 0.6 + math.sin(math.rad(a)) * 0.6, 0.15, 0.7), 0.2, 0.3, 1.2, patte, { cube = true, rot = rot(0, -a) })
		end
		bloc(an, "Ergot" .. s[1], v(s[2] * 0.6, 0.15, -0.2), 0.2, 0.3, 0.8, patte, { cube = true })
	end
	bloc(an, "Queue", v(0, 6.2, -3.4), 2.0, 0.6, 1.6, fonce, { rot = rot(25) })
	-- long cou en S
	local q = A.courbe(v(0, 7.8, 2.0), v(0, 10.0, 4.0), v(0, 11.0, 1.6), v(0, 13.2, 2.6), 6)
	chaine(an, "Cou", q, A.degrade(1.4, 0.9, 6), A.degrade(1.4, 0.9, 6), blanc)
	local T = A.repere(q[#q] + v(0, 0.4, 0.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.4, 1.3, 1.8, blanc)
	for _, s in COTES do
		dans(an, "Sourcil" .. s[1], T, s[2] * 0.72, 0.3, -0.2, 0.1, 0.3, 1.4, noir, { cube = true })
	end
	chaine(an, "Huppe", { p(T, 0, 0.5, -0.6), p(T, 0, 0.3, -2.6) }, { 0.3, 0.2 }, { 0.3, 0.2 }, noir)
	chaine(an, "Bec", { p(T, 0, -0.1, 0.8), p(T, 0, -0.3, 3.6) }, { 0.5, 0.2 }, { 0.5, 0.2 }, bec)
	A.yeux(an, T, 0.45, 0.2, 0.95, 0.35)
	-- poisson tenu en travers du bec
	dans(an, "Poisson", T, 0, -0.5, 3.0, 1.8, 0.5, 0.4, poisson)
	dans(an, "PoissonQueue", T, 1.0, -0.5, 3.0, 0.3, 0.7, 0.2, poisson, { cube = true })
	for _, s in COTES do
		dans(an, "PoissonOeil" .. s[1], T, -0.65, -0.42, 3.0 + s[2] * 0.22, 0.12, 0.12, 0.06, noir, { cube = true })
	end
end)

-- 7. Loutre (Épique) : debout sur ses pattes arrière, son galet serré contre la poitrine
ajouter("Loutre", 7, "Epique", function(an)
	local brun, clair, fonce, nez = c("#6A4A30"), c("#C8A880"), c("#4A3220"), c("#1E1612")
	local galet, galetC, moustache = c("#9AA0A8"), c("#C8CCD0"), c("#E8E0D0")
	bloc(an, "Corps", v(0, 6.0, 0), 4.0, 7.0, 3.6, brun, { rot = rot(-6) })
	bloc(an, "Ventre", v(0, 5.8, 1.75), 3.0, 5.6, 0.6, clair)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.7, 2.2, 0.2), 1.4, 2.6, 2.8, brun)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.7, 0.5, 1.2), 1.2, 1.0, 2.4, fonce)
		chaine(an, "Bras" .. s[1], { v(s[2] * 2.0, 8.4, 0.4), v(s[2] * 2.0, 6.8, 1.6), v(s[2] * 0.9, 6.6, 2.4) }, { 0.8, 0.8, 0.7 }, { 0.8, 0.8, 0.7 }, brun)
	end
	bloc(an, "Galet", v(0, 6.6, 2.6), 1.6, 1.2, 1.0, galet)
	bloc(an, "GaletReflet", v(-0.3, 7.0, 3.15), 0.5, 0.3, 0.15, galetC, { cube = true })
	-- longue queue épaisse posée au sol, qui tourne sur le côté
	local q = A.courbe(v(0, 2.6, -1.4), v(0, 0.6, -3.4), v(1.6, 0.5, -5.6), v(3.6, 0.5, -6.0), 4)
	chaine(an, "Queue", q, A.degrade(2.0, 0.7, 4), A.degrade(1.6, 0.6, 4), brun)
	chaine(an, "Cou", { v(0, 9.2, 0.2), v(0, 10.2, 0.4) }, { 2.6, 2.4 }, { 2.6, 2.4 }, brun)
	local T = A.repere(v(0, 11.4, 0.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 2.8, 3.0, brun)
	dans(an, "Visage", T, 0, -0.4, 1.4, 2.6, 1.6, 0.5, clair)
	dans(an, "Museau", T, 0, -0.7, 1.8, 1.6, 1.0, 0.6, clair)
	dans(an, "Nez", T, 0, -0.3, 2.15, 0.8, 0.5, 0.2, nez, { cube = true })
	for _, s in COTES do
		dans(an, "Moustache" .. s[1], T, s[2] * 1.2, -0.8, 1.9, 1.4, 0.08, 0.08, moustache, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 1.5, 1.1, -0.4, 0.5, 0.6, 0.5, fonce)
	end
	A.yeux(an, T, 0.75, 0.35, 1.7, 0.45)
end)

-- 8. Crocodile (Mythique) : gueule ouverte, un pluvier fait le ménage entre ses dents
ajouter("Crocodile", 8, "Mythique", function(an)
	local C = {
		peau = c("#4A6A3A"),
		ventre = c("#C8C08A"),
		ecaille = c("#2E4226"),
		ombre = c("#3A5230"),
		dent = c("#F2EEE0"),
		oeil = c("#D8C040"),
	}
	local T = crocodilien(an, C, { ouvert = 35, queue = 1, museau = 2.6 })
	local oiseau, oiseauF = c("#C8B89A"), c("#3A3A3A")
	dans(an, "OiseauPattes", T, 0, 0.0, 5.6, 0.3, 0.3, 0.2, oiseauF, { cube = true })
	dans(an, "Oiseau", T, 0, 0.55, 5.4, 0.8, 0.8, 1.3, oiseau)
	dans(an, "OiseauTete", T, 0, 1.15, 5.9, 0.6, 0.6, 0.6, oiseau)
	dans(an, "OiseauBec", T, 0, 1.1, 6.35, 0.15, 0.15, 0.4, oiseauF, { cube = true })
	dans(an, "OiseauQueue", T, 0, 0.6, 4.6, 0.5, 0.2, 0.4, oiseauF, { cube = true })
	for _, s in COTES do
		dans(an, "OiseauAile" .. s[1], T, s[2] * 0.42, 0.6, 5.3, 0.1, 0.5, 1.0, oiseauF, { cube = true })
		dans(an, "OiseauOeil" .. s[1], T, s[2] * 0.31, 1.2, 6.0, 0.06, 0.12, 0.12, NOIR, { cube = true })
	end
end)

-- 9. Alligator albinos (Secret) : la légende blanche du marais, couvert de lucioles
ajouter("AlligatorAlbinos", 0, "Secret", function(an)
	local C = {
		peau = c("#F2EEE6"),
		ventre = c("#FFF8F0"),
		ecaille = c("#E0D6C8"),
		ombre = c("#DCD4C8"),
		dent = BLANC,
		oeil = c("#E07A9A"),
	}
	local T, J = crocodilien(an, C, { ouvert = 10, tangage = 15, queue = -1, museau = 3.4 })
	local luciole, aile = c("#D8FF7A"), c("#FFFFFF")
	local places = { v(0, 5.85, 2.4), v(0, 5.85, -1.2), v(0, 5.85, -4.2), p(T, 0, 1.25, -0.6), p(J, 0, 0.95, 3.6) }
	for i, o in places do
		bloc(an, "Luciole" .. i, o, 0.4, 0.4, 0.5, luciole, { cube = true })
		bloc(an, "LucioleAile" .. i, o + v(0, 0.25, -0.05), 0.7, 0.1, 0.3, aile, { cube = true })
	end
end)

if _G.AnimVers then
	return A.zone(8, ANIMAUX, _G.AnimVers)
end
return A.zone(8, ANIMAUX)
