--!nocheck
-- Animaux de la zone 19 (Planètes), anatomie naturelle, même style que zone_14.luau (T-410, 2026-12-17). Après
-- 00_outils.luau. Remplace les modèles de la zone 19 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52), plumes (D-53).
-- Choix de Claude (D-55) : Hippocampe de Neptune (Mythique, à la place de l'Orque de Neptune, déjà vue en zone 3) ;
-- la Pieuvre de Saturne reste le Secret, la planète et ses anneaux formant sa tête. Repère : x = côté, y = hauteur,
-- f = avant. Idées de départ : assets/plans/animaux_z19.luau.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local MARS, MARS2, MARS3 = c("#D8562E"), c("#A83A22"), c("#FF9A4A")
local JUP1, JUP2, JUP3, JUPR = c("#FFDFA0"), c("#E8903A"), c("#A85A2A"), c("#D8342A")
local SAT, SAT2, CYAN, NUIT, ETOILE = c("#FFC850"), c("#E8983A"), c("#4AE4FF"), c("#26286A"), c("#FFF09A")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- 1. Gerboise de Mars (Commun) : en plein bond, pattes arrière immenses, longue queue à plumeau
ajouter("GerboiseDeMars", 1, "Commun", function(an)
	local creme, rose = c("#FFE6C4"), c("#FF8C8C")
	bloc(an, "Corps", v(0, 4.4, 0), 2.6, 2.8, 3.4, MARS, { rot = rot(34) })
	bloc(an, "Ventre", v(0, 3.8, 0.8), 2.0, 2.4, 1.6, creme, { rot = rot(34) })
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.2, 3.3, -0.9), 1.1, 2.2, 1.9, MARS, { rot = rot(-24) })
		chaine(an, "Jambe" .. s[1], { v(s[2] * 1.3, 2.8, -0.4), v(s[2] * 1.3, 1.9, -2.2), v(s[2] * 1.3, 0.4, -1.0) }, { 0.7, 0.5, 0.45 }, { 0.7, 0.5, 0.45 }, MARS2)
		A.segment(an, "Pied" .. s[1], v(s[2] * 1.3, 0.5, -1.3), v(s[2] * 1.3, 0.2, 1.2), 0.65, 0.42, creme, { cube = true })
		chaine(an, "Bras" .. s[1], { v(s[2] * 0.9, 4.6, 1.4), v(s[2] * 1.0, 3.9, 2.2) }, { 0.45, 0.4 }, { 0.45, 0.4 }, MARS)
		bloc(an, "Main" .. s[1], v(s[2] * 1.0, 3.8, 2.4), 0.42, 0.42, 0.5, rose)
	end
	local T = A.repere(v(0, 6.3, 1.5), -6)
	dans(an, "Tete", T, 0, 0, 0, 2.3, 2.1, 2.2, MARS)
	chaine(an, "Museau", { p(T, 0, -0.35, 0.9), p(T, 0, -0.5, 1.8) }, { 1.3, 0.8 }, { 1.1, 0.7 }, creme)
	dans(an, "Nez", T, 0, -0.35, 1.9, 0.4, 0.34, 0.2, rose, { cube = true })
	for _, s in COTES do
		A.oreille(an, s, T, 0.75, 0.9, -0.3, 3.4, 1.7, MARS, rose)
		for k = 0, 1 do
			dans(an, "Moustache" .. s[1] .. k, T, s[2] * 1.05, -0.4 - k * 0.2, 1.4, 1.5, 0.07, 0.07, creme, { cube = true, rot = rot(0, 0, s[2] * (10 - k * 18)) })
		end
	end
	A.yeux(an, T, 1.05, 0.25, 0.95, 0.72)
	local q = A.courbe(v(0, 3.8, -1.2), v(0, 4.4, -4.4), v(0, 7.2, -4.4), v(0, 7.6, -6.8), 6)
	chaine(an, "Queue", q, A.degrade(0.5, 0.34, 6), A.degrade(0.5, 0.34, 6), MARS2)
	A.segment(an, "QueuePlumeau", q[7] + v(0, 0, 0.3), q[7] + v(0, 0.2, -1.4), 0.95, 0.95, creme)
	A.segment(an, "QueueBout", q[7] + v(0, 0.16, -1.2), q[7] + v(0, 0.3, -2.1), 0.6, 0.6, MARS2, { cube = true })
end)

-- 2. Escargot planète (Commun) : la coquille est une planète à bandes ceinte d'un anneau
ajouter("EscargotPlanete", 2, "Commun", function(an)
	local peau, peau2, violet, rose = c("#58D0A0"), c("#34A880"), c("#8A4AE8"), c("#FF6AC0")
	chaine(an, "Corps", { v(0, 0.75, -3.6), v(0, 0.95, 0), v(0, 1.0, 2.6) }, { 1.4, 2.6, 2.2 }, { 0.8, 1.5, 1.5 }, peau)
	bloc(an, "Pied", v(0, 0.3, -0.2), 2.9, 0.6, 6.4, peau2)
	chaine(an, "Cou", { v(0, 1.2, 2.2), v(0, 3.2, 3.2) }, { 1.8, 1.5 }, { 1.7, 1.4 }, peau)
	local T = A.repere(v(0, 3.7, 3.5), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.0, 1.6, 1.7, peau)
	dans(an, "Bouche", T, 0, -0.35, 0.87, 0.9, 0.14, 0.1, NUIT, { cube = true })
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 0.75, -0.2, 0.84, 0.4, 0.28, 0.12, rose, { cube = true })
		chaine(an, "Pedoncule" .. s[1], { p(T, s[2] * 0.5, 0.5, 0.2), p(T, s[2] * 0.9, 2.2, 0.5) }, { 0.4, 0.36 }, { 0.4, 0.36 }, peau2)
		dans(an, "OeilBlanc" .. s[1], T, s[2] * 0.95, 2.5, 0.55, 0.95, 0.95, 0.8, A.BLANC, { cube = true })
		dans(an, "Pupille" .. s[1], T, s[2] * 0.95, 2.5, 0.96, 0.5, 0.6, 0.14, A.NOIR, { cube = true })
		dans(an, "Reflet" .. s[1], T, s[2] * 0.95 - 0.1, 2.64, 1.05, 0.18, 0.18, 0.08, A.BLANC, { cube = true })
	end
	-- planète : étages croisés pour l'arrondir, bandes de couleur
	local o = v(0, 4.3, -1.3)
	for i, b in { { 2.0, 2.4, 0.9, rose }, { 1.2, 3.8, 1.0, violet }, { 0.2, 4.6, 1.1, c("#B07CFF") }, { -0.8, 4.3, 1.0, violet }, { -1.7, 3.2, 0.9, rose } } do
		bloc(an, "Coquille" .. i, o + v(0, b[1], 0), b[2], b[3], b[2], b[4])
	end
	A.etoile(an, "Etoile1", o + v(2.2, 1.25, 0.4), Vector3.xAxis, 0.0 + 1.0, ETOILE)
	A.etoile(an, "Etoile2", o + v(-2.2, 1.25, -0.4), -Vector3.xAxis, 1.0, ETOILE)
	A.anneau(an, "Anneau", o, Vector3.new(0.28, 1, 0.12), 3.5, 1.0, 0.2, 16, { SAT, SAT2 })
end)

-- 3. Tatou comète (Peu commun) : carapace bleu glacé à bandes, la queue s'étire en traînée de comète
ajouter("TatouComete", 3, "PeuCommun", function(an)
	local peau, car, car2, glace = c("#FFB08C"), c("#3A5AD0"), c("#2A3E9A"), c("#8AF0FF")
	bloc(an, "Corps", v(0, 2.8, -0.2), 3.2, 2.6, 5.0, peau)
	for i, q in { { 1.9, 3.5, 3.0, 1.7 }, { 0.8, 3.9, 3.4, 0.8 }, { 0.0, 4.0, 3.5, 0.8 }, { -0.8, 4.0, 3.5, 0.8 }, { -2.2, 3.7, 3.2, 2.0 } } do
		bloc(an, "Plaque" .. i, v(0, 1.75 + q[3] / 2, q[1]), q[2], q[3], q[4] + 0.14 * (i % 2), i % 2 == 0 and car2 or car)
	end
	for i, f in { 1.0 + 0.0, 0.4, -0.4, -1.2 } do
		bloc(an, "Bande" .. i, v(0, 3.5, f - 0.02), 4.14, 3.66, 0.2, glace, { cube = true })
	end
	for _, s in COTES do
		for k, f in { 1.8, -1.9 } do
			chaine(an, "Patte" .. s[1] .. k, { v(s[2] * 1.2, 2.2, f), v(s[2] * 1.4, 0.3, f + 0.3) }, { 1.0, 0.85 }, { 1.0, 0.8 }, peau)
			for j = -1, 1 do
				bloc(an, "Griffe" .. s[1] .. k .. (j + 2), v(s[2] * 1.4 + j * 0.25, 0.25, f + 0.6), 0.2, 0.42, 0.8, NUIT, { cube = true })
			end
		end
		A.etoile(an, "Etoile" .. s[1], v(s[2] * 1.9, 3.8, -2.3), Vector3.new(s[2], 0, 0), 1.2, ETOILE)
		A.etoile(an, "EtoileB" .. s[1], v(s[2] * 1.8, 3.2, 2.0), Vector3.new(s[2], 0, 0), 0.8, ETOILE, true)
	end
	local T = A.repere(v(0, 3.0, 3.3), -12)
	dans(an, "Tete", T, 0, 0, 0, 1.9, 1.8, 1.8, peau)
	dans(an, "Casque", T, 0, 0.75, 0.1, 2.0, 0.7, 2.0, car)
	chaine(an, "Museau", { p(T, 0, -0.2, 0.7), p(T, 0, -0.4, 2.4) }, { 1.3, 0.7 }, { 1.2, 0.6 }, peau)
	dans(an, "Nez", T, 0, -0.35, 2.5, 0.5, 0.45, 0.25, NUIT, { cube = true })
	for _, s in COTES do
		A.oreille(an, s, T, 0.6, 0.8, -0.5, 1.5, 0.9, peau, c("#FF7A8A"))
	end
	A.yeux(an, T, 0.95, 0.05, 0.9, 0.5)
	-- queue de comète : tronçons de plus en plus clairs, filets de glace
	local q = A.courbe(v(0, 3.0, -2.8), v(0, 2.2, -5.2), v(0, 4.2, -6.8), v(0, 5.6, -8.6), 5)
	for i = 1, 5 do
		local l = 1.4 - i * 0.12
		A.segment(an, "Queue" .. i, q[i], q[i + 1], l * (1 + (i % 2) * 0.08), l, i < 3 and car or (i < 5 and CYAN or glace), { rab = 0.1 })
	end
	for i, t in { { -0.5, 0.4, 3, 2.8 }, { 0.5, 0.1, 3, 3.0 }, { -0.25, -0.5, 4, 2.6 }, { 0.3, 0.6, 4, 2.8 }, { 0, 0, 5, 3.0 } } do
		local o = q[t[3]] + v(t[1], t[2], 0)
		A.segment(an, "Trainee" .. i, o, o + v(t[1] * 0.8, 0.45 + t[2] * 0.6, -1).Unit * t[4], 0.36, 0.3 + i * 0.03, i % 2 == 0 and ETOILE or glace, { cube = true })
	end
end)

-- 4. Chameau de Mars (Peu commun) : deux bosses en volcans, cratères et poussière orange
ajouter("ChameauDeMars", 4, "PeuCommun", function(an)
	local lave, sabot = c("#FFD23A"), c("#5A2418")
	bloc(an, "Corps", v(0, 6.6, -0.3), 3.4, 3.2, 6.8, MARS)
	bloc(an, "Ventre", v(0, 5.0, -0.2), 2.6, 0.6, 5.2, MARS3)
	-- bosses-volcans en étages, coulée de lave
	for i, f in { 1.3, -1.9 } do
		bloc(an, "Bosse" .. i, v(0, 8.4, f), 2.9, 1.6, 2.6, MARS)
		bloc(an, "BosseHaut" .. i, v(0, 9.5, f), 2.1, 1.2, 1.9, MARS2)
		bloc(an, "BosseBord" .. i, v(0, 10.2, f), 1.5, 0.5, 1.4, sabot, { cube = true })
		bloc(an, "LueurCratere" .. i, v(0, 10.35, f), 0.9, 0.5, 0.85, lave, { cube = true })
		for _, s in COTES do
			A.zigzag(an, "FissureBosse" .. i .. s[1], { v(s[2] * 0.75, 10.3, f), v(s[2] * 1.1, 9.4, f + 0.3), v(s[2] * 1.5, 8.6, f - 0.2), v(s[2] * 1.55, 7.8, f + 0.2) }, 0.42, 0.22, lave, Vector3.new(s[2], 0.4, 0).Unit, 0.28)
		end
	end
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.15, 5.8, 2.4, MARS, { ep = 1.05, couleurPied = sabot })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.15, 5.8, -2.8, MARS, { ep = 1.15, cuisse = 1.5, couleurPied = sabot })
		for i, t in { { 6.8, 0.2, 0.9 }, { 6.0, -1.0, 0.6 }, { 7.2, -2.0, 0.7 }, { 5.9, 1.3, 0.5 } } do
			bloc(an, "Tache" .. s[1] .. i, v(s[2] * 1.72, t[1], t[2]), 0.2, t[3], t[3], MARS2, { cube = true })
			bloc(an, "TacheFond" .. s[1] .. i, v(s[2] * 1.78, t[1], t[2]), 0.2, t[3] * 0.5, t[3] * 0.5, MARS3, { cube = true })
		end
	end
	chaine(an, "Queue", { v(0, 7.4, -3.5), v(0, 5.6, -4.4) }, { 0.5, 0.4 }, { 0.5, 0.4 }, MARS)
	bloc(an, "QueueTouffe", v(0, 5.2, -4.5), 0.75, 1.0, 0.75, sabot)
	-- cou en col de cygne
	local q = A.courbe(v(0, 7.0, 2.6), v(0, 5.6, 5.4), v(0, 7.6, 6.2), v(0, 10.4, 5.6), 4)
	chaine(an, "Cou", q, A.degrade(2.1, 1.5, 4), A.degrade(2.2, 1.5, 4), MARS)
	bloc(an, "Criniere", v(0, 6.0, 5.6), 1.3, 1.6, 1.0, MARS2)
	local T = A.repere(v(0, 11.0, 6.1), -6)
	dans(an, "Tete", T, 0, 0, 0, 1.9, 1.8, 2.2, MARS)
	dans(an, "Toupet", T, 0, 1.0, -0.2, 1.5, 0.7, 1.5, MARS2)
	chaine(an, "Museau", { p(T, 0, -0.15, 0.9), p(T, 0, -0.45, 2.6) }, { 1.5, 1.4 }, { 1.4, 1.2 }, MARS3)
	dans(an, "Bouche", T, 0, -0.75, 2.05, 1.45, 0.14, 1.0, sabot, { cube = true })
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.35, -0.15, 2.66, 0.26, 0.3, 0.12, sabot, { cube = true })
		A.segment(an, "Oreille" .. s[1], p(T, s[2] * 0.8, 0.6, -0.7), p(T, s[2] * 1.4, 1.6, -0.9), 0.6, 0.35, MARS2, { cube = true })
		dans(an, "Cil" .. s[1], T, s[2] * 1.0, 0.68, 0.7, 0.5, 0.16, 0.9, sabot, { cube = true })
	end
	A.yeux(an, T, 0.95, 0.3, 1.0, 0.58)
end)

-- 5. Caméléon de Jupiter (Rare) : bandes de la planète, grande tache rouge, queue en spirale, langue tirée
ajouter("CameleonDeJupiter", 5, "Rare", function(an)
	local bandes = { JUP1, JUP2, JUP3, JUP2, JUP1, JUP3, JUP2 }
	-- corps haut et plat, en tranches empilées comme les bandes de Jupiter
	for i, b in { { 7.1, 1.6, 2.6 }, { 6.5, 2.3, 4.2 }, { 5.7, 2.8, 5.4 }, { 4.8, 3.1, 6.0 }, { 3.9, 2.9, 5.6 }, { 3.2, 2.3, 4.4 } } do
		bloc(an, i == 4 and "Corps" or "Tranche" .. i, v(0, b[1], -0.2), b[2], 1.0, b[3], bandes[i])
	end
	for _, s in COTES do
		bloc(an, "TacheRouge" .. s[1], v(s[2] * 1.55, 4.8, -0.8), 0.34, 1.5, 2.3, JUPR, { cube = true })
		bloc(an, "TacheRougeB" .. s[1], v(s[2] * 1.65, 4.8, -0.8), 0.34, 0.8, 1.4, c("#FF7A4A"), { cube = true })
		for k, l in { { 2.0, 1 }, { -2.2, -1 } } do
			chaine(an, "Patte" .. s[1] .. k, { v(s[2] * 1.1, 3.8, l[1]), v(s[2] * 2.2, 3.0, l[1] + l[2] * 0.7), v(s[2] * 1.6, 0.8, l[1] + l[2] * 0.3) }, { 0.9, 0.75, 0.6 }, { 0.9, 0.75, 0.6 }, JUP2)
			bloc(an, "Pied" .. s[1] .. k, v(s[2] * 1.6, 0.4, l[1] + l[2] * 0.3), 0.9, 0.8, 0.8, JUP3)
			for j = -1, 1, 2 do
				A.segment(an, "Doigt" .. s[1] .. k .. (j + 2), v(s[2] * 1.6, 0.35, l[1] + l[2] * 0.3), v(s[2] * 1.6, 0.25, l[1] + l[2] * 0.3 + j * 1.1), 0.6 + j * 0.05, 0.5, JUP3, { cube = true })
			end
		end
	end
	-- crête
	for i = 0, 5 do
		bloc(an, "Crete" .. i, v(0, 7.7 - math.abs(i - 2) * 0.22, 1.7 - i * 0.8), 0.4 + (i % 2) * 0.1, 0.9, 0.6, i % 2 == 0 and JUPR or JUP3, { cube = true, rot = rot(20) })
	end
	-- queue enroulée en spirale, dans le plan du corps
	chaine(an, "Queue", { v(0, 4.6, -2.8), v(0, 4.4, -4.6), v(0, 3.4, -6.2) }, { 1.6, 1.3, 1.1 }, { 1.8, 1.4, 1.1 }, JUP2)
	A.spirale(an, "QueueSpire", v(0, 2.55, -4.95), Vector3.new(0, 0.5, 0.86), Vector3.new(0, -0.86, 0.5), 1.55, 0.35, 1.7, 13, 1.0, 0.9, { JUP2, JUP1, JUP3 })
	local T = A.repere(v(0, 5.8, 3.4), -2)
	dans(an, "Tete", T, 0, 0, 0, 2.5, 2.3, 2.6, JUP2)
	chaine(an, "Museau", { p(T, 0, -0.35, 1.0), p(T, 0, -0.5, 2.4) }, { 2.0, 1.3 }, { 1.5, 1.0 }, JUP1)
	dans(an, "Bouche", T, 0, -0.75, 1.5, 2.02, 0.16, 2.0, JUP3, { cube = true })
	A.segment(an, "Casque", p(T, 0, 0.6, 0.2), p(T, 0, 2.3, -1.6), 1.6, 1.5, JUP3)
	for _, s in COTES do
		-- yeux en tourelle
		dans(an, "Tourelle" .. s[1], T, s[2] * 1.35, 0.35, 0.6, 0.9, 1.5, 1.5, JUP1)
		dans(an, "Iris" .. s[1], T, s[2] * 1.85, 0.35, 0.7, 0.3, 0.95, 0.95, JUPR, { cube = true })
		dans(an, "Pupille" .. s[1], T, s[2] * 1.98, 0.35, 0.8, 0.2, 0.55, 0.55, A.NOIR, { cube = true })
		dans(an, "Reflet" .. s[1], T, s[2] * 2.06, 0.5, 0.92, 0.12, 0.2, 0.2, A.BLANC, { cube = true })
	end
	chaine(an, "Langue", { p(T, 0, -0.8, 2.2), p(T, 0, -0.7, 3.8), p(T, 0, 0, 4.8) }, { 0.45, 0.4, 0.4 }, { 0.4, 0.36, 0.36 }, c("#FF5A8A"), { cube = true })
	dans(an, "LangueBout", T, 0, 0.2, 4.9, 0.8, 0.7, 0.7, c("#FF8AB0"), { cube = true })
end)

-- 6. Flamant de Vénus (Rare) : sur une patte, plumes du rose au jaune soufre, cœur sur l'aile
ajouter("FlamantDeVenus", 6, "Rare", function(an)
	local rose, rose2, jaune, noir = c("#FF6A9A"), c("#E83A78"), c("#FFE05A"), c("#3A1E3A")
	bloc(an, "Corps", v(0, 8.2, -0.2), 3.0, 3.0, 5.0, rose, { rot = rot(10) })
	bloc(an, "Poitrine", v(0, 8.4, 1.8), 2.6, 2.8, 1.8, rose2, { rot = rot(10) })
	for _, s in COTES do
		A.aileRepliee(an, s, v(s[2] * 1.6, 8.5, -0.6), 14, 0.5, 2.5, 4.2, rose, { jaune, c("#FFA04A"), rose2 }, 3, 3, 3, noir)
		-- cœur en plaques sur l'aile
		local h = v(s[2] * 2.3, 9.0, 0.4)
		A.plat(an, "Coeur" .. s[1] .. "1", h + v(0, -0.5, 0), h + v(0, 0.35, 0.42), 0.6, 0.3, c("#FF2A5A"), Vector3.xAxis)
		A.plat(an, "Coeur" .. s[1] .. "2", h + v(0, -0.5, 0), h + v(0, 0.35, -0.42), 0.6, 0.38, c("#FF2A5A"), Vector3.xAxis)
		bloc(an, "Cuisse" .. s[1], v(s[2] * 0.7, 6.7, 0), 1.0, 1.4, 1.2, rose)
	end
	for i = -1, 1 do
		A.segment(an, "PlumeQueue" .. (i + 2), v(i * 0.5, 7.8, -2.0), v(i * 0.9, 6.9 + math.abs(i) * 0.3, -4.0), 0.9, 0.3 + (i % 2) * 0.14, i == 0 and jaune or rose2, { cube = true })
	end
	chaine(an, "PatteG", { v(-0.7, 6.3, 0), v(-0.7, 3.3, -0.2), v(-0.7, 0.3, 0) }, { 0.5, 0.55, 0.4 }, { 0.5, 0.55, 0.4 }, rose2)
	bloc(an, "Palme", v(-0.7, 0.16, 0.6), 1.5, 0.32, 1.7, rose2, { cube = true })
	chaine(an, "PatteD", { v(0.7, 6.3, 0), v(0.7, 4.4, 1.6), v(0.4, 4.6, -1.4) }, { 0.5, 0.5, 0.4 }, { 0.5, 0.5, 0.4 }, rose2)
	A.segment(an, "PalmeRepliee", v(0.4, 4.8, -1.2), v(0.4, 3.6, -1.9), 1.1, 0.34, rose2, { cube = true })
	-- cou en S
	local q = A.courbe(v(0, 8.9, 2.0), v(0, 8.2, 6.0), v(0, 13.0, 0.4), v(0, 14.6, 3.2), 8)
	for i = 1, 8 do
		local l = (1.35 - i * 0.05) * (1 + (i % 2) * 0.08)
		A.segment(an, "Cou" .. i, q[i], q[i + 1], l, l, i % 3 == 0 and c("#FF8AB0") or rose, { rab = 0.15 })
	end
	local T = A.repere(v(0, 14.7, 3.7), -8)
	dans(an, "Tete", T, 0, 0, 0, 1.6, 1.5, 1.9, rose)
	chaine(an, "Bec", { p(T, 0, -0.1, 0.8), p(T, 0, -0.2, 1.9), p(T, 0, -1.3, 2.5) }, { 0.95, 0.85, 0.6 }, { 0.9, 0.8, 0.55 }, jaune)
	A.segment(an, "BecBout", p(T, 0, -1.0, 2.34), p(T, 0, -1.9, 2.75), 0.72, 0.68, noir, { cube = true })
	A.regard(an, T, 0.78, 0.2, 0.6, 0.5, jaune)
	for i = -1, 1 do
		A.segment(an, "PlumeHuppe" .. (i + 2), p(T, i * 0.3, 0.6, -0.3), p(T, i * 0.7, 1.7 - math.abs(i) * 0.3, -1.1), 0.4, 0.3, i == 0 and jaune or rose2, { cube = true })
	end
end)

-- 7. Lémurien des anneaux (Épique) : assis, la queue annelée dressée, ceint d'un anneau de Saturne
ajouter("LemurienDesAnneaux", 7, "Epique", function(an)
	local poil, poil2, blanc, noir = c("#5E70DC"), c("#4450B4"), c("#FFF6E6"), c("#241E3A")
	chaine(an, "Corps", { v(0, 2.2, -0.8), v(0, 5.2, -0.2), v(0, 8.0, 0.4) }, { 4.2, 3.8, 3.0 }, { 3.8, 3.4, 2.8 }, poil)
	bloc(an, "Ventre", v(0, 4.6, 1.4), 2.8, 5.0, 1.0, blanc)
	for _, s in COTES do
		local x = s[2]
		chaine(an, "Cuisse" .. s[1], { v(x * 1.7, 2.0, -0.4), v(x * 2.8, 3.6, 2.4), v(x * 2.4, 0.8, 3.2) }, { 1.9, 1.6, 1.2 }, { 2.0, 1.6, 1.2 }, poil2)
		bloc(an, "Pied" .. s[1], v(x * 2.4, 0.45, 4.0), 1.3, 0.9, 2.4, noir)
		chaine(an, "Bras" .. s[1], { v(x * 1.6, 7.6, 0.5), v(x * 3.0, 6.0, 1.6), v(x * 3.6, 5.0, 3.2) }, { 1.3, 1.1, 0.9 }, { 1.3, 1.1, 0.9 }, poil)
		bloc(an, "Main" .. s[1], v(x * 3.7, 4.9, 3.6), 1.0, 1.0, 1.2, noir)
	end
	-- anneau de Saturne autour de la taille, tenu dans les mains
	A.anneau(an, "AnneauA", v(0, 4.9, 0.2), Vector3.new(0.12, 1, 0.1), 4.4, 1.1, 0.3, 18, { SAT, SAT2 })
	A.anneau(an, "AnneauB", v(0, 4.9, 0.2), Vector3.new(0.12, 1, 0.1), 5.7, 0.9, 0.24, 18, { c("#FFE9A8"), JUP2 })
	-- queue annelée, dressée derrière en point d'interrogation
	local q = A.courbe(v(0, 2.0, -2.4), v(0, 2.0, -9.6), v(0, 15.0, -8.4), v(0, 15.6, -3.8), 13)
	for i = 1, 13 do
		local l = (1.5 + math.min(i, 8) * 0.07) * (1 + (i % 2) * 0.08)
		A.segment(an, "Queue" .. i, q[i], q[i + 1], l, l, i % 2 == 0 and blanc or noir, { rab = 0.08 })
	end
	A.etoile(an, "EtoileQueue", q[14] + v(0, 0, 0.5), Vector3.xAxis, 2.2, ETOILE)
	local T = A.repere(v(0, 9.2, 0.9), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.8, 3.2, 3.0, poil)
	dans(an, "Face", T, 0, -0.15, 1.35, 3.3, 2.5, 0.6, blanc)
	dans(an, "Museau", T, 0, -0.65, 2.0, 1.5, 1.2, 1.2, blanc)
	dans(an, "Nez", T, 0, -0.3, 2.65, 0.8, 0.55, 0.3, noir, { cube = true })
	dans(an, "Bouche", T, 0, -1.0, 2.62, 0.8, 0.12, 0.1, noir, { cube = true })
	for _, s in COTES do
		dans(an, "Masque" .. s[1], T, s[2] * 0.95, 0.25, 1.6, 1.5, 1.6, 0.3, noir, { cube = true })
		dans(an, "Iris" .. s[1], T, s[2] * 0.95, 0.25, 1.72, 1.1, 1.15, 0.3, SAT, { cube = true })
		dans(an, "Pupille" .. s[1], T, s[2] * 0.9, 0.25, 1.84, 0.55, 0.6, 0.2, A.NOIR, { cube = true })
		dans(an, "Reflet" .. s[1], T, s[2] * 0.9 - 0.12, 0.4, 1.95, 0.22, 0.22, 0.14, A.BLANC, { cube = true })
		A.oreille(an, s, T, 1.4, 1.2, -0.3, 1.6, 1.5, blanc, noir)
	end
end)

-- 8. Hippocampe de Neptune (Mythique, choix de Claude, D-55) : corps annelé bleu profond, couronne en trident, queue en
-- spirale, anneaux de la planète autour du cou
ajouter("HippocampeDeNeptune", 8, "Mythique", function(an)
	local bleu, bleu2, ventre, vif = c("#2A48D0"), c("#1C2E9A"), c("#8AE8FF"), c("#FF5AB0")
	-- corps : anneaux du cou à la queue
	local q = A.courbe(v(0, 18.0, 1.0), v(0, 14.0, -3.4), v(0, 11.4, 4.6), v(0, 5.6, 0.2), 10)
	local larg = { 2.6, 3.0, 3.6, 4.3, 4.8, 4.9, 4.5, 3.8, 3.0, 2.4 }
	for i = 1, 10 do
		local l = larg[i]
		A.segment(an, i == 5 and "Corps" or "Tronc" .. i, q[i], q[i + 1], l * (1 + (i % 2) * 0.05), l * 0.95, i % 2 == 0 and bleu2 or bleu, { rab = 0.2 })
		local d = (q[i + 1] - q[i]).Unit
		local n = Vector3.xAxis:Cross(d).Unit
		if n.Z > 0 then
			n = -n
		end
		local m = (q[i] + q[i + 1]) / 2
		-- plaques claires du ventre et épines sur les flancs
		A.segment(an, "Plastron" .. i, m - d * 0.6 + n * l * 0.4, m + d * 0.6 + n * l * 0.4, l * 0.66, l * 0.36, ventre)
		for _, s in COTES do
			local o = m + Vector3.xAxis * s[2] * l * 0.46
			A.segment(an, "Epine" .. s[1] .. i, o, o + (Vector3.xAxis * s[2] + Vector3.yAxis * 0.4).Unit * 1.0, 0.6, 0.5 + (i % 2) * 0.1, i % 2 == 0 and vif or CYAN, { cube = true })
		end
	end
	-- queue en spirale vers l'avant
	local centre = v(0, 3.2, 1.6)
	A.spirale(an, "QueueSpire", centre, v(0, 0.86, -0.5), v(0, -0.5, -0.86), 2.7, 0.6, 1.85, 17, 2.3, 2.1, { bleu, bleu2, ventre })
	-- nageoire dorsale en éventail
	for i = 0, 6 do
		local a = math.rad(-38 + i * 15)
		local d = v(0, math.sin(a), -math.cos(a))
		A.segment(an, "Nageoire" .. i, v(0, 11.4, 0), v(0, 11.4, 0) + d * (5.4 - math.abs(i - 3) * 0.35), 0.4 + (i % 2) * 0.14, 1.5, ({ CYAN, vif, ventre })[i % 3 + 1], { cube = true })
	end
	local T = A.repere(v(0, 19.2, 2.2), -10)
	dans(an, "Tete", T, 0, 0, 0, 3.8, 3.6, 4.0, bleu)
	dans(an, "Front", T, 0, 1.5, 0.4, 3.0, 1.2, 3.0, bleu2)
	chaine(an, "Museau", { p(T, 0, -0.5, 1.6), p(T, 0, -0.9, 4.4), p(T, 0, -1.0, 5.4) }, { 1.8, 1.3, 1.7 }, { 1.8, 1.3, 1.7 }, bleu)
	dans(an, "Bouche", T, 0, -1.0, 5.45, 1.0, 1.0, 0.2, NUIT, { cube = true })
	for i, e in { 2.4, 3.4 } do
		dans(an, "BandeMuseau" .. i, T, 0, -0.5 - i * 0.15, e, 1.85 - i * 0.12, 1.85 - i * 0.12, 0.36, CYAN, { cube = true })
	end
	for _, s in COTES do
		local x = s[2]
		dans(an, "Oeil" .. s[1], T, x * 1.75, 0.35, 0.9, 0.6, 1.6, 1.6, SAT, { cube = true })
		dans(an, "Pupille" .. s[1], T, x * 1.98, 0.35, 1.0, 0.3, 1.0, 1.0, A.NOIR, { cube = true })
		dans(an, "Reflet" .. s[1], T, x * 2.1, 0.65, 1.25, 0.16, 0.4, 0.4, A.BLANC, { cube = true })
		-- nageoire-oreille
		for k = 0, 3 do
			local a = math.rad(50 - k * 34)
			local o = p(T, x * 1.6, 0, -1.4)
			local d = (Vector3.xAxis * x * 0.75 + Vector3.yAxis * math.sin(a) + v(0, 0, -1) * math.cos(a)).Unit
			A.segment(an, "NageoireJoue" .. s[1] .. k, o, o + d * 2.7, 0.95, 0.28 + (k % 2) * 0.12, k % 2 == 0 and CYAN or vif, { cote = d:Cross(Vector3.xAxis), cube = true })
		end
	end
	-- couronne-trident
	dans(an, "Couronne", T, 0, 2.3, 0.2, 2.6, 0.7, 2.6, SAT, { cube = true })
	for k = -1, 1 do
		local o = p(T, k * 0.95, 2.4, 0.2)
		local h = k == 0 and 3.8 or 2.8
		A.segment(an, "CouronneDent" .. (k + 2), o, o + T.UpVector * h, 0.5, 0.5 + k * 0.06, SAT, { cube = true })
		A.segment(an, "CouronnePointe" .. (k + 2), o + T.UpVector * (h - 0.4), o + T.UpVector * (h + 0.7), 0.9, 0.4, SAT2, { cube = true })
	end
	dans(an, "CouronneJoyau", T, 0, 2.4, 1.6, 0.8, 0.8, 0.4, vif, { cube = true, rot = rot(0, 0, 45) })
	-- crête derrière la tête
	for i = 0, 3 do
		local o = p(T, 0, 1.4 - i * 1.1, -1.6)
		A.segment(an, "Crete" .. i, o, o + (-T.LookVector + T.UpVector * (0.7 - i * 0.35)).Unit * (2.2 - i * 0.2), 0.5 + (i % 2) * 0.12, 1.1, i % 2 == 0 and vif or CYAN, { cube = true })
	end
	-- anneaux de Neptune autour du cou
	A.anneau(an, "AnneauA", q[3] + v(0, -0.1, 0), Vector3.new(0.2, 1, 0.25), 3.6, 0.8, 0.3, 16, { ventre, CYAN })
	A.anneau(an, "AnneauB", q[3] + v(0, -0.1, 0), Vector3.new(0.2, 1, 0.25), 4.7, 0.7, 0.24, 16, { c("#FFFFFF"), ventre })
	for _, s in COTES do
		A.segment(an, "AnneauAttache" .. s[1], q[3], q[3] + Vector3.new(s[2], -0.2 * s[2], 0).Unit * 4.6, 0.3, 0.2, CYAN, { cube = true })
	end
end)

-- 9. Pieuvre de Saturne (Secret) : la planète et ses anneaux pour tête, huit tentacules dressés à ventouses d'or
ajouter("PieuvreDeSaturne", 0, "Secret", function(an)
	local violet, violet2, rose = c("#9A48E0"), c("#6E2EB4"), c("#FF6AC8")
	-- tête-planète en bandes
	local o = v(0, 14.6, 0)
	for i, b in { { 4.9, 4.4, 1.6, SAT2 }, { 3.5, 7.0, 1.8, SAT }, { 1.9, 8.8, 1.9, c("#FFE08A") }, { 0.1, 9.6, 2.1, SAT2 }, { -1.8, 9.2, 2.0, SAT }, { -3.5, 7.8, 1.9, c("#FFE08A") } } do
		bloc(an, i == 4 and "Corps" or "Tete" .. i, o + v(0, b[1], 0), b[2], b[3], b[2], b[4])
	end
	bloc(an, "Jupe", v(0, 9.6, 0), 6.6, 2.6, 6.6, violet)
	bloc(an, "JupeBas", v(0, 8.0, 0), 5.0, 1.8, 5.0, violet2)
	-- anneaux inclinés, en trois couronnes, tenus par quatre rayons
	local nrm = Vector3.new(0.22, 1, -0.14).Unit
	local ca = o + v(0, 1.3, 0)
	A.anneau(an, "AnneauA", ca, nrm, 7.4, 1.5, 0.45, 22, { c("#FFE9A8"), SAT })
	A.anneau(an, "AnneauB", ca, nrm, 9.0, 1.1, 0.35, 22, { violet, rose })
	A.anneau(an, "AnneauC", ca, nrm, 10.5, 1.3, 0.45, 22, { SAT, SAT2 })
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local d = Vector3.new(math.cos(a), 0, math.sin(a))
		d = (d - nrm * nrm:Dot(d)).Unit
		A.segment(an, "AnneauRayon" .. i, ca + d * 3.5, ca + d * 10.8, 0.5, 0.26, violet2, { cote = d:Cross(nrm), cube = true })
	end
	-- visage sous l'anneau
	for _, s in COTES do
		bloc(an, "Oeil" .. s[1], o + v(s[2] * 2.2, -1.6, 4.5), 2.0, 2.3, 0.7, A.BLANC, { cube = true })
		bloc(an, "Iris" .. s[1], o + v(s[2] * 2.05, -1.7, 4.8), 1.4, 1.7, 0.4, violet, { cube = true })
		bloc(an, "Pupille" .. s[1], o + v(s[2] * 2.0, -1.75, 4.98), 0.9, 1.2, 0.3, A.NOIR, { cube = true })
		bloc(an, "Reflet" .. s[1], o + v(s[2] * 2.0 - 0.25, -1.35, 5.12), 0.4, 0.4, 0.2, A.BLANC, { cube = true })
		bloc(an, "Sourcil" .. s[1], o + v(s[2] * 2.2, -0.15, 4.75), 2.4, 0.5, 0.5, violet2, { cube = true, rot = rot(0, 0, s[2] * 14) })
		bloc(an, "Joue" .. s[1], o + v(s[2] * 3.3, -3.2, 3.9), 1.2, 0.6, 0.3, rose, { cube = true })
	end
	bloc(an, "Bouche", o + v(0, -3.4, 3.95), 2.0, 0.8, 0.3, NUIT, { cube = true })
	bloc(an, "Langue", o + v(0, -3.6, 4.1), 1.2, 0.4, 0.2, rose, { cube = true })
	-- tentacules : quatre portent le corps, quatre se dressent
	for i = 0, 7 do
		local a = math.rad(i * 45 + 22.5)
		local d = Vector3.new(math.sin(a), 0, -math.cos(a))
		local leve = i % 2 == 1
		local b = Vector3.new(0, 8.6, 0) + d * 2.2
		local q
		if leve then
			q = A.courbe(b, b + d * 7 + v(0, -6.5, 0), b + d * 11 + v(0, -3.0, 0), b + d * 9.0 + v(0, 4.6, 0), 8)
		else
			q = A.courbe(b, b + d * 4.5 + v(0, -1.0, 0), b + d * 4.0 + v(0, -8.2, 0), b + d * 8.6 + v(0, -7.6, 0), 8)
		end
		local w = d:Cross(Vector3.yAxis)
		for k = 1, 8 do
			local l = (2.9 - k * 0.25) * (1 + (k % 2) * 0.08)
			A.segment(an, "Tentacule" .. i .. "n" .. k, q[k], q[k + 1], l, l * 0.92, (k % 2 == 0) and violet2 or violet, { cote = w, rab = 0.15 })
			if k > 1 then
				local t = (q[k + 1] - q[k]).Unit
				local n = w:Cross(t)
				if leve and n:Dot(d) > 0 then
					n = -n
				elseif not leve and n.Y > 0 and k < 7 then
					n = -n
				end
				for e, cote in { -1, 1 } do
					local m = (q[k] + q[k + 1]) / 2 + n * l * 0.44 + w * cote * l * 0.25
					A.segment(an, "Ventouse" .. i .. k .. e, m, m + n * 0.34, l * 0.34, l * (0.34 + e * 0.03), SAT, { cube = true })
				end
			end
		end
		A.segment(an, "TentaculeBout" .. i, q[9] - (q[9] - q[8]).Unit * 0.3, q[9] + (q[9] - q[8]).Unit * 1.1, 0.75, 0.7, rose, { cube = true })
	end
	A.etoile(an, "EtoileFront", o + v(0, 3.6, 3.65), Vector3.new(0, 0, -1), 1.8, A.BLANC)
end)

if _G.AnimVers then
	return A.zone(19, ANIMAUX, _G.AnimVers)
end
return A.zone(19, ANIMAUX)
