--!nocheck
-- Animaux de la zone 16 (Royaume des géants), anatomie naturelle, même style que zone_14.luau (T-410, 2026-12-17).
-- Après 00_outils.luau. Remplace les modèles de la zone 16 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52), plumes (D-53).
-- Choix de Claude (D-55) : l'Aigle à deux têtes reste le Mythique ; le Secret devient le Mammouth citadelle, qui porte
-- un château sur le dos (à la place de l'Éléphant de guerre). Repère : x = côté, y = hauteur, f = avant.
-- Idées de départ : assets/plans/animaux_z16.luau.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local ACIER, ACIER2, ROUGE, ROUGE2, OR, OR2 = c("#B8C4D4"), c("#8592A8"), c("#D42A34"), c("#A01C2C"), c("#FFC832"), c("#E09A1E")
local PIERRE, PIERRE2, BOIS, NOIR = c("#A4A49C"), c("#82827C"), c("#7A4E2C"), c("#2A2630")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Couronne d'or dans le repère T, posée en (y, f), de largeur l
local function couronne(an, nom, T, x, y, f, l)
	dans(an, nom, T, x, y, f, l, l * 0.3, l, OR, { cube = true })
	for i, q in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 }, { 0, 1 }, { 0, -1 }, { -1, 0 }, { 1, 0 } } do
		local h = l * (i > 4 and 0.5 or 0.38)
		dans(an, nom .. "Pic" .. i, T, x + q[1] * l * 0.4, y + l * 0.12 + h / 2, f + q[2] * l * 0.4, l * 0.17, h, l * 0.17, i > 4 and OR2 or OR, { cube = true })
	end
	dans(an, nom .. "Joyau", T, x, y, f + l * 0.5, l * 0.22, l * 0.2, l * 0.12, ROUGE, { cube = true })
end

-- Emblème plat : une couronne à trois pointes, centrée en o sur une face de normale nrm
local function embleme(an, nom, o, nrm, t, couleur)
	local l = Vector3.yAxis:Cross(nrm).Unit
	local h = Vector3.yAxis
	A.plat(an, nom .. "Bas", o - l * t * 0.5 - h * t * 0.32, o + l * t * 0.5 - h * t * 0.32, t * 0.26, t * 0.14, couleur, nrm)
	for i = -1, 1 do
		local b = o + l * t * 0.38 * i
		A.plat(an, nom .. "Dent" .. (i + 2), b - h * t * 0.3, b + h * t * (i == 0 and 0.5 or 0.34) + l * t * 0.08 * i, t * 0.24, t * (0.1 + (i % 2) * 0.03), couleur, nrm)
	end
end

-- Pattes d'oiseau : jambe, tarse et trois serres devant, une derrière
local function pattesOiseau(an, x, y, f, ep, couleur, culotte)
	for _, s in COTES do
		bloc(an, "Culotte" .. s[1], v(s[2] * x, y - ep * 1.2, f), ep * 2.6, ep * 3.6, ep * 2.8, culotte)
		chaine(an, "Patte" .. s[1], { v(s[2] * x, y - ep * 2, f), v(s[2] * x, ep * 0.5, f + ep * 0.2) }, { ep, ep * 0.9 }, { ep, ep * 0.9 }, couleur)
		for j = -1, 1 do
			A.segment(an, "Serre" .. s[1] .. (j + 2), v(s[2] * x, ep * 0.45, f), v(s[2] * x + j * ep * 1.4, ep * 0.36, f + ep * 3.2), ep * 0.8, ep * 0.7, couleur, { cube = true })
		end
		A.segment(an, "Ergot" .. s[1], v(s[2] * x, ep * 0.42, f), v(s[2] * x, ep * 0.36, f - ep * 1.8), ep * 0.76, ep * 0.66, couleur, { cube = true })
	end
end

-- 1. Pigeon messager (Commun) : képi rouge, sacoche et lettre cachetée
ajouter("PigeonMessager", 1, "Commun", function(an)
	local gris, gris2, vert, violet, rose = c("#8C9CB8"), c("#5A6884"), c("#2EA87A"), c("#8A4AC0"), c("#F0706A")
	bloc(an, "Corps", v(0, 3.3, -0.1), 2.8, 2.8, 4.4, gris, { rot = rot(16) })
	bloc(an, "Poitrine", v(0, 3.6, 1.4), 2.5, 2.6, 1.6, violet, { rot = rot(16) })
	for _, s in COTES do
		A.aileRepliee(an, s, v(s[2] * 1.5, 3.4, -0.5), 12, 0.5, 2.0, 3.6, gris, { c("#B4C0D6"), gris, gris2 }, 3, 3, 2, NOIR)
	end
	chaine(an, "Queue", { v(0, 2.7, -2.0), v(0, 2.2, -4.2) }, { 1.6, 2.0 }, { 0.5, 0.4 }, gris2)
	pattesOiseau(an, 0.7, 2.3, 0.2, 0.42, rose, gris)
	chaine(an, "Cou", { v(0, 4.5, 1.4), v(0, 5.7, 1.9) }, { 1.9, 1.5 }, { 1.9, 1.5 }, vert)
	local T = A.repere(v(0, 6.3, 2.1), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.7, 1.5, 1.8, gris)
	dans(an, "Cire", T, 0, 0.1, 0.95, 0.6, 0.4, 0.4, A.BLANC, { cube = true })
	chaine(an, "Bec", { p(T, 0, -0.1, 0.8), p(T, 0, -0.25, 1.7) }, { 0.5, 0.3 }, { 0.45, 0.25 }, NOIR)
	A.yeux(an, T, 0.88, 0.15, 0.6, 0.48, c("#FF8A2A"))
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.03, 0.15, 0.36, 0.1, 0.24, 0.24, A.NOIR, { cube = true })
	end
	-- képi
	dans(an, "Kepi", T, 0, 1.0, -0.15, 1.5, 0.75, 1.5, ROUGE, { cube = true })
	dans(an, "RubanKepi", T, 0, 0.78, -0.15, 1.6, 0.22, 1.6, OR, { cube = true })
	dans(an, "Visiere", T, 0, 0.7, 0.85, 1.3, 0.16, 0.7, NOIR, { cube = true })
	-- sacoche sur le flanc droit et sa lettre
	A.segment(an, "RubanSangle", v(-1.3, 4.9, 0.9), v(1.95, 2.9, 0.5), 0.45, 3.1, BOIS, { cote = Vector3.zAxis, cube = true })
	bloc(an, "Sacoche", v(2.2, 2.5, 0.5), 0.8, 1.5, 1.9, BOIS, { cube = true })
	bloc(an, "SacocheRabat", v(2.3, 3.0, 0.5), 0.9, 0.7, 2.0, c("#9A6A3E"), { cube = true })
	bloc(an, "Lettre", v(2.2, 3.6, 0.4), 0.22, 1.2, 1.5, c("#FFF6E0"), { cube = true, rot = rot(8) })
	bloc(an, "CireLettre", v(2.34, 3.75, 0.4), 0.12, 0.4, 0.4, ROUGE, { cube = true, rot = rot(8) })
end)

-- 2. Lapin écuyer (Commun) : debout, casque percé pour les oreilles, épée de bois et bouclier
ajouter("LapinEcuyer", 2, "Commun", function(an)
	local poil, clair, rose = c("#C89A68"), c("#FBEAD2"), c("#FF9CB4")
	bloc(an, "Corps", v(0, 3.4, 0), 2.8, 3.6, 2.4, poil)
	bloc(an, "Tunique", v(0, 3.3, 0), 3.0, 2.7, 2.6, ROUGE)
	bloc(an, "Ceinture", v(0, 2.6, 0), 3.15, 0.45, 2.75, BOIS, { cube = true })
	bloc(an, "RivetBoucle", v(0, 2.6, 1.42), 0.6, 0.6, 0.2, OR, { cube = true })
	A.etoile(an, "EtoileTunique", v(0, 3.9, 1.38), Vector3.new(0, 0, -1), 1.2, OR)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 0.95, 1.4, 0), 1.3, 1.7, 1.7, poil)
		bloc(an, "Pied" .. s[1], v(s[2] * 0.95, 0.35, 0.6), 1.1, 0.7, 2.5, clair)
		bloc(an, "Epauliere" .. s[1], v(s[2] * 1.6, 4.8, 0), 1.1, 0.7, 1.5, ACIER)
	end
	bloc(an, "Queue", v(0, 1.9, -1.6), 1.2, 1.2, 1.0, clair)
	chaine(an, "BrasG", { v(-1.6, 4.6, 0.1), v(-2.1, 3.6, 0.7), v(-2.1, 3.4, 1.6) }, { 0.8, 0.7, 0.65 }, { 0.8, 0.7, 0.65 }, poil)
	chaine(an, "BrasD", { v(1.6, 4.6, 0.1), v(2.2, 3.7, 0.8), v(2.1, 4.2, 1.8) }, { 0.8, 0.7, 0.65 }, { 0.8, 0.7, 0.65 }, poil)
	bloc(an, "MainD", v(2.1, 4.3, 2.0), 0.75, 0.75, 0.75, clair)
	-- bouclier au bras gauche, tourné vers l'extérieur et l'avant
	local B = A.repere(v(-2.5, 3.4, 1.9), 0, 35)
	dans(an, "Bouclier", B, 0, 0, 0, 2.6, 2.6, 0.4, ACIER2, { cube = true })
	dans(an, "BouclierFond", B, 0, 0, 0.1, 2.1, 2.1, 0.44, ROUGE, { cube = true })
	dans(an, "BouclierBande", B, 0, 0, 0.2, 0.5, 2.2, 0.4, OR, { cube = true })
	dans(an, "RivetBouclier", B, 0, 0, 0.35, 0.8, 0.8, 0.5, ACIER, { cube = true })
	-- épée de bois levée
	local E = A.repere(v(2.1, 4.3, 2.0), -14)
	dans(an, "EpeePoignee", E, 0, 0, 0, 0.3, 1.3, 0.3, NOIR, { cube = true })
	dans(an, "EpeeGarde", E, 0, 0.65, 0, 0.36, 0.3, 1.5, OR, { cube = true })
	dans(an, "EpeeLame", E, 0, 2.4, 0, 0.26, 3.3, 0.7, c("#D8A868"), { cube = true })
	dans(an, "EpeePointe", E, 0, 4.15, 0, 0.2, 0.5, 0.4, c("#D8A868"), { cube = true })
	local T = A.repere(v(0, 6.3, 0.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.5, 2.1, 2.2, poil)
	dans(an, "Museau", T, 0, -0.5, 1.2, 1.4, 0.9, 0.6, clair)
	dans(an, "Nez", T, 0, -0.2, 1.53, 0.45, 0.32, 0.14, rose, { cube = true })
	dans(an, "Dents", T, 0, -0.95, 1.4, 0.5, 0.4, 0.2, A.BLANC, { cube = true })
	dans(an, "Casque", T, 0, 0.95, -0.1, 2.8, 0.9, 2.5, ACIER)
	dans(an, "CasqueBord", T, 0, 0.6, -0.1, 3.0, 0.32, 2.7, ACIER2, { cube = true })
	dans(an, "CasqueNasal", T, 0, 0.25, 1.22, 0.36, 0.9, 0.2, ACIER, { cube = true })
	for _, s in COTES do
		A.oreille(an, s, T, 0.7, 1.2, -0.2, 2.9, 1.0, poil, rose)
		dans(an, "RivetCasque" .. s[1], T, s[2] * 1.3, 0.6, 1.2, 0.26, 0.26, 0.24, OR, { cube = true })
	end
	A.yeux(an, T, 1.15, 0.05, 1.2, 0.55)
end)

-- 3. Chèvre des remparts (Peu commun) : un chemin de ronde crénelé sur le dos, grandes cornes
ajouter("ChevreDesRemparts", 3, "PeuCommun", function(an)
	local blanc, gris, corne, sabot = c("#F4EFE4"), c("#B8AC9C"), c("#8A6A44"), c("#4A3828")
	bloc(an, "Corps", v(0, 5.0, -0.2), 3.0, 2.9, 5.8, blanc)
	bloc(an, "Poitrine", v(0, 4.95, 2.55), 2.75, 3.35, 1.6, gris)
	bloc(an, "Ventre", v(0, 3.5, -0.2), 2.3, 0.6, 4.6, gris)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 0.95, 4.1, 2.2, blanc, { ep = 0.95, sabot = true, couleurPied = sabot })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.0, 4.6, -2.3, blanc, { ep = 0.95, cuisse = 1.6, sabot = true, couleurPied = sabot })
		bloc(an, "Tapis" .. s[1], v(s[2] * 1.56, 5.0, -0.4), 0.3, 2.2, 3.4, ROUGE, { cube = true })
		bloc(an, "BordTapis" .. s[1], v(s[2] * 1.58, 3.95, -0.4), 0.36, 0.34, 3.5, OR, { cube = true })
	end
	-- rempart : socle de pierre, créneaux, fanion
	bloc(an, "Rempart", v(0, 6.9, -0.4), 3.5, 1.2, 3.8, PIERRE)
	for i, q in { { -1.35, 1.1 }, { 0, 1.15 }, { 1.35, 1.1 }, { -1.35, -0.4 }, { 1.35, -0.4 }, { -1.35, -1.9 }, { 0, -1.95 }, { 1.35, -1.9 } } do
		bloc(an, "Creneau" .. i, v(q[1], 7.85, q[2]), 0.85, 1.0, 0.85, i % 2 == 0 and PIERRE2 or PIERRE, { cube = true })
	end
	bloc(an, "BordMat", v(0, 9.3, -0.4), 0.24, 3.8, 0.24, BOIS, { cube = true })
	bloc(an, "BordFanion1", v(0, 10.6, -1.2), 0.16, 1.1, 1.5, ROUGE, { cube = true })
	bloc(an, "BordFanion2", v(0, 10.6, -2.2), 0.12, 0.6, 0.8, ROUGE2, { cube = true })
	chaine(an, "Queue", { v(0, 5.7, -2.7), v(0, 6.9, -3.9) }, { 0.8, 0.5 }, { 0.7, 0.45 }, blanc)
	chaine(an, "Cou", { v(0, 5.6, 2.6), v(0, 7.3, 3.6) }, { 1.9, 1.5 }, { 2.0, 1.6 }, blanc)
	local T = A.repere(v(0, 8.0, 4.1), -12)
	dans(an, "Tete", T, 0, 0, 0, 1.9, 1.8, 2.2, blanc)
	chaine(an, "Museau", { p(T, 0, -0.2, 0.9), p(T, 0, -0.5, 2.3) }, { 1.5, 1.2 }, { 1.3, 1.0 }, gris)
	dans(an, "Nez", T, 0, -0.2, 2.36, 0.7, 0.4, 0.2, c("#E08A8A"), { cube = true })
	chaine(an, "Barbe", { p(T, 0, -0.9, 1.6), p(T, 0, -2.4, 1.3) }, { 0.8, 0.3 }, { 0.7, 0.3 }, gris)
	for _, s in COTES do
		A.segment(an, "Oreille" .. s[1], p(T, s[2] * 0.8, 0.4, -0.5), p(T, s[2] * 2.4, 0.0, -0.8), 0.8, 0.35, blanc, { cote = T.UpVector })
		local q = A.courbe(p(T, s[2] * 0.5, 0.7, -0.1), p(T, s[2] * 0.8, 3.2, 0.2), p(T, s[2] * 1.2, 4.0, -2.2), p(T, s[2] * 1.6, 2.2, -3.4), 5)
		chaine(an, "Corne" .. s[1], q, A.degrade(0.8, 0.3, 5), A.degrade(0.95, 0.35, 5), corne)
	end
	A.yeux(an, T, 0.97, 0.25, 0.8, 0.55, c("#FFB830"))
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.14, 0.25, 0.52, 0.1, 0.18, 0.4, A.NOIR, { cube = true })
	end
end)

-- 4. Faucon royal (Peu commun) : ailes ouvertes, couronne d'or et cape rouge
ajouter("FauconRoyal", 4, "PeuCommun", function(an)
	local brun, brun2, creme, bec = c("#6A4A34"), c("#4A3224"), c("#FFF0D4"), c("#FFC23A")
	bloc(an, "Corps", v(0, 5.0, -0.2), 2.6, 4.4, 2.6, brun, { rot = rot(-20) })
	bloc(an, "Poitrine", v(0, 5.2, 0.9), 2.3, 3.2, 1.7, creme, { rot = rot(-14) })
	for i, q in { { -0.6, 6.0 }, { 0.6, 5.8 }, { 0, 5.3 }, { -0.7, 4.8 }, { 0.65, 4.6 } } do
		bloc(an, "Tache" .. i, v(q[1], q[2], 1.78 + (q[2] - 5.2) * 0.25), 0.4, 0.5, 0.3, brun, { cube = true, rot = rot(-14) })
	end
	chaine(an, "Queue", { v(0, 3.8, -0.9), v(0, 1.6, -2.8) }, { 1.7, 2.1 }, { 0.6, 0.4 }, brun2)
	A.segment(an, "BordQueue", v(0, 1.9, -2.55), v(0, 1.2, -3.15), 2.2, 0.5, creme, { cube = true })
	pattesOiseau(an, 0.8, 3.2, 0.3, 0.5, bec, creme)
	for _, s in COTES do
		A.aileOuverte(an, s, v(s[2] * 1.0, 6.4, -0.2), v(s[2] * 4.6, 8.6, -0.8), Vector3.new(0, 0.15, 1), 8, Vector3.new(s[2] * 0.15, -1, 0.1), Vector3.new(s[2] * 1, 0.5, 0.15), 3.2, 4.6, 0.95, 0.14, brun, { brun2, brun }, { c("#A87A4E"), c("#8C6240") })
	end
	-- cape : elle tombe dans le dos, fermée par un collier d'or
	A.segment(an, "Cape", v(0, 6.9, -0.6), v(0, 3.0, -2.6), 2.4, 0.4, ROUGE, { cube = true })
	A.segment(an, "BordCape", v(0, 3.3, -2.45), v(0, 2.8, -2.7), 2.6, 0.52, OR, { cube = true })
	bloc(an, "BordCollier", v(0, 6.9, 0.3), 2.2, 0.5, 2.0, OR, { cube = true })
	local T = A.repere(v(0, 7.9, 0.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.1, 1.8, 2.1, brun)
	dans(an, "Face", T, 0, -0.35, 0.35, 2.2, 0.9, 1.6, creme)
	for _, s in COTES do
		dans(an, "Moustache" .. s[1], T, s[2] * 0.95, -0.45, 0.75, 0.5, 1.0, 0.5, brun2, { cube = true })
		dans(an, "Sourcil" .. s[1], T, s[2] * 0.95, 0.55, 0.7, 0.5, 0.24, 1.0, brun2, { cube = true, rot = rot(-14) })
	end
	chaine(an, "Bec", { p(T, 0, 0, 0.9), p(T, 0, -0.05, 1.5), p(T, 0, -0.7, 1.85) }, { 0.9, 0.7, 0.35 }, { 0.8, 0.65, 0.35 }, bec)
	A.yeux(an, T, 1.06, 0.2, 0.95, 0.5)
	couronne(an, "BordCouronne", T, 0, 1.05, -0.1, 1.6)
end)

-- 5. Ours porte-bannière (Rare) : debout, plastron d'acier, grande bannière rouge au lion d'or
ajouter("OursPorteBanniere", 5, "Rare", function(an)
	local brun, brun2, clair = c("#8A5230"), c("#6A3C20"), c("#E0B484")
	bloc(an, "Corps", v(0, 5.2, 0), 5.0, 6.2, 4.2, brun)
	bloc(an, "Plastron", v(0, 6.6, 0.1), 5.3, 3.2, 4.5, ACIER)
	bloc(an, "PlastronBas", v(0, 4.9, 0.1), 5.15, 0.5, 4.35, OR, { cube = true })
	bloc(an, "Ventre", v(0, 3.9, 1.9), 3.6, 2.4, 0.7, clair)
	embleme(an, "EmblemePlastron", v(0, 6.7, 2.45), Vector3.new(0, 0, -1), 2.2, OR)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.5, 1.9, 0.2), 2.2, 2.8, 2.8, brun)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.5, 0.5, 0.9), 2.1, 1.0, 3.2, brun2)
		for j = -1, 1 do
			bloc(an, "Griffe" .. s[1] .. (j + 2), v(s[2] * 1.5 + j * 0.6, 0.3, 2.6), 0.3, 0.3, 0.5, A.BLANC, { cube = true })
		end
		bloc(an, "Epauliere" .. s[1], v(s[2] * 2.8, 8.1, 0), 1.8, 1.3, 2.4, ACIER2)
	end
	bloc(an, "Queue", v(0, 3.0, -2.3), 1.2, 1.2, 0.8, brun2)
	chaine(an, "BrasG", { v(-2.7, 7.6, 0.1), v(-3.7, 5.8, 0.7), v(-2.8, 4.6, 2.0) }, { 1.8, 1.5, 1.3 }, { 1.8, 1.5, 1.3 }, brun)
	bloc(an, "MainG", v(-2.6, 4.4, 2.3), 1.4, 1.3, 1.4, brun2)
	chaine(an, "BrasD", { v(2.7, 7.6, 0.1), v(3.8, 6.4, 1.3), v(3.8, 7.2, 2.8) }, { 1.8, 1.5, 1.3 }, { 1.8, 1.5, 1.3 }, brun)
	bloc(an, "MainD", v(3.8, 7.3, 3.1), 1.4, 1.4, 1.4, brun2)
	-- bannière : hampe, traverse, drap fendu en deux pointes, emblème
	bloc(an, "Hampe", v(3.8, 8.0, 3.1), 0.45, 15.8, 0.45, BOIS, { cube = true })
	A.segment(an, "HampePointe", v(3.8, 15.7, 3.1), v(3.8, 17.1, 3.1), 0.7, 0.7, OR, { cube = true })
	bloc(an, "Traverse", v(3.8, 15.0, 0.6), 0.35, 0.35, 5.4, OR2, { cube = true })
	bloc(an, "Drap", v(3.8, 12.5, 0.4), 0.3, 4.8, 4.6, ROUGE, { cube = true })
	bloc(an, "DrapBande", v(3.8, 10.3, 0.4), 0.42, 0.45, 4.7, OR, { cube = true })
	bloc(an, "DrapPointe1", v(3.8, 9.4, 1.8), 0.26, 1.7, 1.7, ROUGE2, { cube = true })
	bloc(an, "DrapPointe2", v(3.8, 9.4, -1.0), 0.26, 1.7, 1.7, ROUGE2, { cube = true })
	for _, s in COTES do
		local x = 3.8 + s[2] * 0.2
		embleme(an, "Embleme" .. s[1], v(x, 12.8, 0.4), Vector3.new(s[2], 0, 0), 3.0, OR)
	end
	local T = A.repere(v(0, 9.8, 0.5), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.0, 3.3, 3.2, brun)
	dans(an, "Museau", T, 0, -0.6, 2.0, 2.2, 1.6, 1.5, clair)
	dans(an, "Nez", T, 0, -0.05, 2.8, 1.0, 0.65, 0.3, NOIR, { cube = true })
	dans(an, "Bouche", T, 0, -0.9, 2.78, 1.0, 0.16, 0.1, NOIR, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.6, 1.75, -0.3, 1.3, 1.3, 0.7, brun)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.6, 1.7, 0.1, 0.8, 0.8, 0.14, clair, { cube = true })
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.15, 0.95, 1.6, 0.9, 0.26, 0.26, brun2, { cube = true, rot = rot(0, 0, s[2] * 8) })
	end
	A.yeux(an, T, 1.2, 0.35, 1.95, 0.62)
end)

-- 6. Sanglier cuirassé (Rare) : plaques d'acier rivetées, pointes sur l'échine, défenses d'or
ajouter("SanglierCuirasse", 6, "Rare", function(an)
	local brun, brun2, groin = c("#6A4632"), c("#422A1E"), c("#E08A84")
	bloc(an, "Corps", v(0, 4.8, -0.8), 4.6, 4.4, 6.6, brun)
	bloc(an, "Epaules", v(0, 5.3, 2.0), 5.0, 5.4, 3.8, brun)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.5, 3.6, 2.4, brun, { ep = 1.25, sabot = true, couleurPied = brun2 })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.5, 4.0, -2.9, brun, { ep = 1.25, cuisse = 1.5, sabot = true, couleurPied = brun2 })
	end
	-- cuirasse : trois plaques qui se chevauchent, liseré d'or, rivets
	for i, q in { { 2.2, 5.7, 8.35, 2.6 }, { -0.3, 5.3, 7.75, 2.7 }, { -2.8, 5.0, 7.3, 2.6 } } do
		local f, lx, haut, lf = q[1], q[2], q[3], q[4]
		bloc(an, "Plaque" .. i, v(0, haut - 1.9, f), lx, 3.8, lf, i == 2 and ACIER2 or ACIER)
		bloc(an, "PlaqueLisere" .. i, v(0, haut - 3.75, f), lx + 0.16, 0.4, lf + 0.16, OR, { cube = true })
		for _, s in COTES do
			for k, df in { -0.75, 0.75 } do
				bloc(an, "Rivet" .. i .. s[1] .. k, v(s[2] * (lx / 2 + 0.04), haut - 1.3, f + df), 0.3, 0.42, 0.42, OR2, { cube = true })
			end
		end
		for k = -1, 1, 2 do
			A.segment(an, "Pique" .. i .. (k + 2), v(0, haut - 0.3, f + k * 0.62), v(0, haut + 1.5, f + k * 0.62 - 0.4), 0.7, 0.7, NOIR, { cube = true })
			A.segment(an, "PiqueBout" .. i .. (k + 2), v(0, haut + 1.3, f + k * 0.62 - 0.36), v(0, haut + 2.1, f + k * 0.62 - 0.54), 0.36, 0.36, ACIER, { cube = true })
		end
	end
	chaine(an, "Queue", { v(0, 5.8, -4.2), v(0, 5.2, -5.4), v(0, 4.0, -5.6) }, { 0.5, 0.4, 0.35 }, { 0.5, 0.4, 0.35 }, brun)
	bloc(an, "QueueTouffe", v(0, 3.8, -5.6), 0.7, 0.9, 0.7, brun2)
	local T = A.repere(v(0, 5.2, 4.8), -14)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.4, 3.0, brun)
	chaine(an, "Museau", { p(T, 0, -0.5, 1.2), p(T, 0, -0.8, 3.2) }, { 2.4, 1.9 }, { 2.2, 1.7 }, brun2)
	dans(an, "Groin", T, 0, -0.8, 3.3, 2.1, 1.8, 0.5, groin, { cube = true })
	dans(an, "Casque", T, 0, 1.15, 0.3, 3.8, 1.5, 2.8, ACIER)
	dans(an, "CasqueArete", T, 0, 1.6, 0.4, 0.6, 1.2, 3.1, OR, { cube = true })
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.5, -0.75, 3.57, 0.4, 0.6, 0.12, brun2, { cube = true })
		chaine(an, "Defense" .. s[1], { p(T, s[2] * 0.95, -1.3, 2.3), p(T, s[2] * 1.8, -0.9, 3.0), p(T, s[2] * 2.0, 0.8, 3.3) }, { 0.6, 0.5, 0.25 }, { 0.6, 0.5, 0.25 }, OR)
		A.oreille(an, s, T, 1.4, 1.5, -0.8, 1.6, 1.3, brun, groin)
		dans(an, "RivetTete" .. s[1], T, s[2] * 1.9, 1.1, 0.8, 0.26, 0.42, 0.42, OR2, { cube = true })
	end
	A.yeux(an, T, 1.8, 0.1, 1.4, 0.62, c("#FF5A2A"))
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.98, 0.1, 1.15, 0.12, 0.34, 0.3, A.NOIR, { cube = true })
	end
end)

-- 7. Cheval de joute (Épique) : caparaçon rouge et or, chanfrein d'acier, plumet, un antérieur levé
ajouter("ChevalDeJoute", 7, "Epique", function(an)
	local robe, crin, sabot, blanc = c("#3A3038"), c("#F4EAD6"), c("#D8B05A"), c("#FFF4E0")
	bloc(an, "Corps", v(0, 8.6, -0.4), 4.2, 4.2, 8.8, robe)
	bloc(an, "Poitrail", v(0, 8.8, 3.8), 3.9, 4.8, 2.2, robe)
	-- caparaçon : drap rouge jusqu'aux genoux, carreaux blancs, liseré d'or
	bloc(an, "Drap", v(0, 8.4, -0.9), 4.8, 5.0, 8.6, ROUGE)
	bloc(an, "DrapAvant", v(0, 8.2, 3.7), 4.6, 5.3, 3.2, ROUGE)
	bloc(an, "BordDrap", v(0, 5.8, -0.9), 5.1, 0.5, 8.9, OR, { cube = true })
	bloc(an, "BordDrapAvant", v(0, 5.5, 3.75), 4.9, 0.5, 3.5, OR, { cube = true })
	for _, s in COTES do
		for k = 0, 3 do
			bloc(an, "EcuCarreau" .. s[1] .. k, v(s[2] * 2.42, k % 2 == 0 and 9.4 or 7.2, -4.2 + k * 1.75), 0.2, 1.7, 1.7, k % 2 == 0 and blanc or c("#FFDC8A"), { cube = true })
		end
		for k = 0, 4 do
			bloc(an, "BordFrange" .. s[1] .. k, v(s[2] * 2.4, 5.2, -4.4 + k * 1.75), 0.3, 1.0, 0.9, k % 2 == 0 and ROUGE2 or ROUGE, { cube = true })
		end
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.45, 7.6, -3.7, robe, { ep = 1.25, cuisse = 1.6, sabot = true, couleurPied = sabot })
		bloc(an, "Fanon" .. s[1], v(s[2] * 1.45, 1.1, -4.2), 1.35, 1.1, 1.4, crin)
	end
	A.patteAv(an, "PatteAvG", -1.4, 7.2, 3.6, robe, { ep = 1.4, sabot = true, couleurPied = sabot })
	bloc(an, "FanonAvG", v(-1.4, 1.1, 3.55), 1.3, 1.1, 1.3, crin)
	chaine(an, "PatteAvD", { v(1.4, 7.2, 3.8), v(1.4, 6.0, 6.4), v(1.4, 3.6, 5.6) }, { 1.5, 1.1, 0.9 }, { 1.6, 1.15, 0.9 }, robe)
	bloc(an, "FanonAvD", v(1.4, 3.5, 5.5), 1.2, 1.0, 1.2, crin, { rot = rot(-18) })
	bloc(an, "PatteAvDPied", v(1.4, 2.8, 5.3), 1.1, 0.9, 1.2, sabot, { rot = rot(-18) })
	-- selle
	bloc(an, "Selle", v(0, 11.1, -0.4), 2.6, 0.8, 3.2, BOIS)
	bloc(an, "SelleDossier", v(0, 11.9, -2.0), 2.8, 1.7, 0.6, ROUGE2)
	bloc(an, "SellePommeau", v(0, 11.7, 1.1), 2.0, 1.2, 0.6, OR2)
	-- queue
	local q = A.courbe(v(0, 10.0, -4.9), v(0, 10.4, -7.4), v(0, 7.0, -8.2), v(0, 3.2, -7.8), 5)
	chaine(an, "Queue", q, { 0.9, 1.4, 1.6, 1.6, 1.3, 0.7 }, { 0.9, 1.4, 1.6, 1.6, 1.3, 0.7 }, crin)
	chaine(an, "Cou", { v(0, 10.0, 4.0), v(0, 12.4, 5.6), v(0, 14.0, 6.4) }, { 2.6, 2.2, 1.9 }, { 3.4, 2.8, 2.4 }, robe)
	for i = 1, 5 do
		local y = 10.6 + i * 0.95
		bloc(an, "Criniere" .. i, v((i % 2 - 0.5) * 0.3, y, 2.3 + i * 0.62), 0.8 + (i % 2) * 0.12, 1.5, 1.4, crin)
	end
	local T = A.repere(v(0, 14.8, 7.1), -34)
	dans(an, "Tete", T, 0, 0, 0, 2.3, 2.4, 2.7, robe)
	chaine(an, "Museau", { p(T, 0, -0.1, 1.1), p(T, 0, -0.3, 3.4) }, { 1.9, 1.6 }, { 1.9, 1.5 }, robe)
	dans(an, "Naseau", T, 0, -0.3, 3.6, 1.7, 1.5, 0.9, c("#5A4A52"))
	-- chanfrein d'acier et sa corne
	dans(an, "Chanfrein", T, 0, 1.0, 1.4, 1.6, 0.5, 3.6, ACIER, { cube = true })
	dans(an, "BordChanfrein", T, 0, 1.15, 1.4, 0.5, 0.5, 3.8, OR, { cube = true })
	A.segment(an, "CorneChanfrein", p(T, 0, 1.2, 0.8), p(T, 0, 3.8, 1.9), 0.6, 0.6, ACIER2, { cube = true })
	A.segment(an, "CorneChanfreinBout", p(T, 0, 3.5, 1.78), p(T, 0, 4.7, 2.28), 0.32, 0.32, OR, { cube = true })
	for _, s in COTES do
		A.oreille(an, s, T, 0.7, 1.1, -0.8, 1.6, 0.8, robe, c("#8A6A74"))
		dans(an, "Narine" .. s[1], T, s[2] * 0.86, -0.1, 3.75, 0.12, 0.4, 0.4, NOIR, { cube = true })
		dans(an, "BordBride" .. s[1], T, s[2] * 0.9, -0.3, 2.0, 0.3, 2.0, 0.4, OR, { cube = true })
		dans(an, "Paupiere" .. s[1], T, s[2] * 1.15, 0.75, 0.75, 0.3, 0.24, 1.0, ACIER2, { cube = true })
	end
	A.yeux(an, T, 1.16, 0.25, 1.15, 0.75, c("#FFB830"))
	for _, s in COTES do
		dans(an, "Pupille" .. s[1], T, s[2] * 1.38, 0.25, 0.8, 0.12, 0.45, 0.4, A.NOIR, { cube = true })
	end
	-- plumet
	for i, d in { { -0.5, 2.6, -1.0, ROUGE }, { 0.5, 2.8, -1.3, OR }, { 0, 3.4, -2.0, ROUGE } } do
		chaine(an, "Plumet" .. i, { p(T, 0, 1.0, -0.9), p(T, d[1], 1.0 + d[2] * 0.6, -1.2), p(T, d[1] * 1.6, 0.8 + d[2], -1.4 + d[3]) }, { 0.6, 0.8, 0.5 }, { 0.6, 0.8, 0.5 }, d[4])
	end
end)

-- 8. Aigle à deux têtes (Mythique) : aigle héraldique, deux têtes couronnées, ailes levées, écu sur la poitrine
ajouter("AigleADeuxTetes", 8, "Mythique", function(an)
	local noir, noir2, blanc, bec = c("#3A2A4A"), c("#271C36"), c("#FFF8EC"), c("#FFC23A")
	bloc(an, "Corps", v(0, 7.2, 0), 4.2, 6.0, 4.0, noir, { rot = rot(-12) })
	bloc(an, "Poitrine", v(0, 8.0, 1.2), 3.8, 4.2, 2.6, noir2, { rot = rot(-12) })
	-- écu
	bloc(an, "EcuBord", v(0, 8.0, 2.75), 2.9, 3.0, 0.5, OR, { cube = true, rot = rot(-12) })
	bloc(an, "EcuFond", v(0, 8.0, 2.9), 2.3, 2.5, 0.5, ROUGE, { cube = true, rot = rot(-12) })
	bloc(an, "EcuPointe", v(0, 6.2, 2.4), 1.6, 1.0, 0.45, OR, { cube = true, rot = rot(-12) })
	A.etoile(an, "EtoileEcu", v(0, 8.1, 3.2), Vector3.new(0, 0.2, -1).Unit, 1.7, OR)
	-- queue en éventail
	for i = -2, 2 do
		A.segment(an, "PlumeQueue" .. (i + 3), v(i * 0.5, 5.2, -1.4), v(i * 1.3, 1.4 + math.abs(i) * 0.4, -4.4), 1.2, 0.3 + (i % 2) * 0.14, i % 2 == 0 and noir or OR2, { cube = true })
	end
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.4, 4.1, 0.4), 2.0, 2.8, 2.2, noir)
		chaine(an, "Patte" .. s[1], { v(s[2] * 1.5, 3.0, 0.5), v(s[2] * 1.5, 0.5, 0.7) }, { 0.95, 0.85 }, { 0.95, 0.85 }, bec)
		for j = -1, 1 do
			chaine(an, "Serre" .. s[1] .. (j + 2), { v(s[2] * 1.5, 0.5, 0.6), v(s[2] * 1.5 + j * 0.8, 0.5, 2.2), v(s[2] * 1.5 + j * 1.1, 0.15, 2.9) }, { 0.7, 0.6, 0.3 }, { 0.6, 0.55, 0.3 }, bec)
		end
		A.segment(an, "Ergot" .. s[1], v(s[2] * 1.5, 0.5, 0.6), v(s[2] * 1.5, 0.3, -0.8), 0.6, 0.5, bec, { cube = true })
		A.aileOuverte(an, s, v(s[2] * 1.7, 9.4, -0.4), v(s[2] * 6.2, 13.4, -1.2), Vector3.new(0, 0.15, 1), 10, Vector3.new(s[2] * 0.25, -1, 0.1), Vector3.new(s[2] * 0.75, 1, 0), 5.0, 7.2, 1.3, 0.2, noir, { noir, noir2, OR2 }, { OR, ROUGE, OR2 })
		-- un cou et une tête de chaque côté
		chaine(an, "Cou" .. s[1], { v(s[2] * 0.9, 9.8, 0.6), v(s[2] * 1.9, 12.0, 1.0), v(s[2] * 2.3, 13.6, 1.4) }, { 2.2, 1.9, 1.7 }, { 2.2, 1.9, 1.7 }, blanc)
		bloc(an, "Joyau" .. s[1], v(s[2] * 1.45, 11.0, 0.8), 2.4, 0.5, 2.4, OR, { cube = true, rot = rot(0, 0, s[2] * -24) })
		local T = A.repere(v(s[2] * 2.5, 14.5, 1.9), -2, s[2] * -28)
		local e = "Tete" .. s[1]
		dans(an, e, T, 0, 0, 0, 2.2, 2.0, 2.5, blanc)
		chaine(an, "Bec" .. s[1], { p(T, 0, -0.1, 1.1), p(T, 0, 0, 2.2), p(T, 0, -1.0, 2.9) }, { 1.1, 0.9, 0.4 }, { 1.0, 0.85, 0.45 }, bec)
		for _, o in COTES do
			dans(an, "Oeil" .. s[1] .. o[1], T, o[2] * 1.1, 0.2, 0.75, 0.3, 0.65, 0.65, ROUGE, { cube = true })
			dans(an, "Pupille" .. s[1] .. o[1], T, o[2] * 1.22, 0.2, 0.85, 0.16, 0.36, 0.36, A.NOIR, { cube = true })
			dans(an, "Sourcil" .. s[1] .. o[1], T, o[2] * 1.05, 0.65, 0.75, 0.5, 0.3, 1.2, blanc, { cube = true, rot = rot(-14) })
		end
		couronne(an, "Joyau" .. s[1] .. "C", T, 0, 1.15, -0.2, 1.8)
	end
end)

-- 9. Mammouth citadelle (Secret, choix de Claude, D-55) : défenses cerclées d'or, château à quatre tours et donjon
ajouter("MammouthCitadelle", 0, "Secret", function(an)
	local laine, laine2, laine3, ivoire, ongle = c("#7A4426"), c("#5C3018"), c("#9A5C34"), c("#FFF2D4"), c("#D8C09A")
	bloc(an, "Corps", v(0, 9.6, -1.0), 8.2, 7.0, 11.6, laine)
	bloc(an, "Garrot", v(0, 11.0, 3.2), 7.2, 6.6, 4.6, laine)
	for _, s in COTES do
		for _, l in { { "Av", 3.6 }, { "Ar", -4.8 } } do
			chaine(an, "Patte" .. l[1] .. s[1], { v(s[2] * 2.6, 7.4, l[2]), v(s[2] * 2.7, 3.8, l[2] + 0.1), v(s[2] * 2.7, 1.0, l[2]) }, { 3.2, 2.9, 2.6 }, { 3.2, 2.9, 2.6 }, laine2)
			bloc(an, "Pied" .. l[1] .. s[1], v(s[2] * 2.7, 0.7, l[2] + 0.1), 3.0, 1.4, 3.1, laine2)
			for j = -1, 1 do
				bloc(an, "Ongle" .. l[1] .. s[1] .. (j + 2), v(s[2] * 2.7 + j * 0.85, 0.45, l[2] + 1.65), 0.6, 0.7, 0.3, ongle, { cube = true })
			end
		end
		-- longues mèches sous le ventre
		for k = 0, 5 do
			bloc(an, "Meche" .. s[1] .. k, v(s[2] * (3.75 + (k % 2) * 0.1), 6.0 - (k % 2) * 0.5, -5.6 + k * 1.9), 0.9, 3.4, 1.7, k % 2 == 0 and laine2 or laine3)
		end
		-- drap royal
		bloc(an, "Drap" .. s[1], v(s[2] * 4.25, 10.2, -1.2), 0.5, 5.0, 7.0, ROUGE, { cube = true })
		bloc(an, "BordDrap" .. s[1], v(s[2] * 4.28, 7.8, -1.2), 0.6, 0.6, 7.2, OR, { cube = true })
		embleme(an, "Motif" .. s[1], v(s[2] * 4.52, 10.4, -1.2), Vector3.new(s[2], 0, 0), 3.4, OR)
		for k = 0, 3 do
			bloc(an, "BordGland" .. s[1] .. k, v(s[2] * 4.28, 7.1, -4.2 + k * 2.0), 0.44, 1.0, 0.6, OR2, { cube = true })
		end
	end
	chaine(an, "Queue", { v(0, 11.2, -6.7), v(0, 9.4, -8.0), v(0, 6.4, -8.0) }, { 1.0, 0.8, 0.6 }, { 1.0, 0.8, 0.6 }, laine)
	bloc(an, "QueueTouffe", v(0, 5.8, -8.0), 1.2, 1.8, 1.2, laine2)
	-- tête haute et bombée, trompe levée en S
	local T = A.repere(v(0, 12.6, 7.4), -4)
	dans(an, "Tete", T, 0, 0, 0, 5.2, 5.4, 4.6, laine)
	dans(an, "Bosse", T, 0, 3.0, -0.4, 3.8, 2.2, 3.4, laine3)
	dans(an, "Toupet", T, 0, 2.6, 1.9, 2.8, 2.4, 0.9, laine2)
	local tr = A.courbe(p(T, 0, -1.0, 2.0), p(T, 0, -6.0, 5.0), p(T, 0, -9.5, 8.5), p(T, 0, -2.5, 9.0), 8)
	chaine(an, "Trompe", tr, A.degrade(2.6, 1.2, 8), A.degrade(2.6, 1.2, 8), laine3)
	for _, s in COTES do
		A.segment(an, "Oreille" .. s[1], p(T, s[2] * 2.3, 1.2, -0.6), p(T, s[2] * 4.8, -1.4, -1.4), 3.0, 0.7, laine2, { cote = Vector3.new(0.35 * s[2], 0.75, 0.3) })
		local q = A.courbe(p(T, s[2] * 1.7, -1.9, 1.8), p(T, s[2] * 4.0, -6.5, 5.0), p(T, s[2] * 4.6, -5.6, 10.5), p(T, s[2] * 1.9, 0.6, 10.6), 8)
		chaine(an, "Defense" .. s[1], q, A.degrade(1.35, 0.5, 8), A.degrade(1.35, 0.5, 8), ivoire)
		for k, i in { 3, 5 } do
			local d = (q[i + 1] - q[i]).Unit
			A.segment(an, "BordDefense" .. s[1] .. k, q[i] - d * 0.35, q[i] + d * 0.35, 1.65 - k * 0.14, 1.65 - k * 0.14, OR, { cube = true })
		end
		dans(an, "Sourcil" .. s[1], T, s[2] * 2.0, 1.2, 2.2, 1.4, 0.5, 0.6, laine2, { cube = true, rot = rot(0, 0, s[2] * 12) })
	end
	A.yeux(an, T, 2.55, 0.4, 2.15, 1.0)
	-- citadelle : terrasse, quatre tours d'angle, donjon
	local f0 = -1.4
	bloc(an, "Terrasse", v(0, 14.0, f0), 8.6, 2.0, 9.0, PIERRE2)
	bloc(an, "Rempart", v(0, 15.6, f0), 7.6, 2.0, 8.0, PIERRE)
	for _, s in COTES do
		for k = -1, 1 do
			bloc(an, "CreneauCote" .. s[1] .. (k + 2), v(s[2] * 3.4, 17.0, f0 + k * 1.5), 0.9, 1.0, 0.8, PIERRE2, { cube = true })
		end
		for e, df in { 3.6, -3.6 } do
			local x, f = s[2] * 3.4, f0 + df
			local n = s[1] .. e
			local h = e == 1 and 6.4 or 7.6
			bloc(an, "Tour" .. n, v(x, 14.4 + h / 2, f), 2.4, h, 2.4, PIERRE)
			bloc(an, "TourHaut" .. n, v(x, 14.4 + h, f), 2.9, 0.8, 2.9, PIERRE2, { cube = true })
			for k, z in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
				bloc(an, "TourCreneau" .. n .. k, v(x + z[1] * 1.08, 15.2 + h, f + z[2] * 1.08), 0.7, 0.9, 0.7, PIERRE, { cube = true })
			end
			bloc(an, "Toit" .. n, v(x, 15.3 + h, f), 1.9, 1.2, 1.9, ROUGE, { cube = true })
			bloc(an, "ToitHaut" .. n, v(x, 16.3 + h, f), 1.2, 1.1, 1.2, ROUGE2, { cube = true })
			bloc(an, "ToitPointe" .. n, v(x, 17.2 + h, f), 0.5, 1.2, 0.5, OR, { cube = true })
			bloc(an, "Fenetre" .. n, v(x + s[2] * 1.2, 14.0 + h * 0.72, f), 0.2, 1.1, 0.5, c("#FFD86A"), { cube = true })
		end
	end
	bloc(an, "Donjon", v(0, 19.2, f0 - 0.3), 3.9, 8.0, 3.9, PIERRE)
	bloc(an, "DonjonHaut", v(0, 23.2, f0 - 0.3), 4.6, 1.0, 4.6, PIERRE2, { cube = true })
	for i, q in { { -1, -1 }, { 0, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 } } do
		bloc(an, "DonjonCreneau" .. i, v(q[1] * 1.85, 24.15, f0 - 0.3 + q[2] * 1.85), 0.85, 1.1, 0.85, PIERRE, { cube = true })
	end
	for _, s in COTES do
		bloc(an, "FenetreDonjon" .. s[1], v(s[2] * 1.97, 21.2, f0 - 0.3), 0.2, 1.6, 0.9, c("#FFD86A"), { cube = true })
	end
	bloc(an, "Porte", v(0, 15.6, f0 + 4.02), 1.9, 1.7, 0.3, BOIS, { cube = true })
	bloc(an, "FenetreAvant", v(0, 21.2, f0 + 1.67), 0.9, 1.6, 0.2, c("#FFD86A"), { cube = true })
	bloc(an, "BordMat", v(0, 26.6, f0 - 0.3), 0.36, 6.0, 0.36, BOIS, { cube = true })
	bloc(an, "BordEtendard1", v(0, 28.3, f0 - 1.9), 0.24, 2.2, 3.0, ROUGE, { cube = true })
	bloc(an, "BordEtendard2", v(0, 28.3, f0 - 4.0), 0.2, 1.3, 1.6, ROUGE2, { cube = true })
	bloc(an, "BordPommeau", v(0, 29.7, f0 - 0.3), 0.7, 0.7, 0.7, OR, { cube = true })
end)

if _G.AnimVers then
	return A.zone(16, ANIMAUX, _G.AnimVers)
end
return A.zone(16, ANIMAUX)
