--!nocheck
-- Animaux de la zone 20 (Galaxie), anatomie naturelle, même style que zone_14.luau (T-410, 2026-12-17). Après
-- 00_outils.luau. Remplace les modèles de la zone 20 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52), plumes (D-53).
-- Rangs 8 et 0 choisis par Claude (D-55) : Capricorne stellaire (mi-bouc, mi-poisson, à la place du Guépard supernova)
-- et Dragon galaxie (lové, dressé à la verticale, à la place du Narval cosmique) ; sa silhouette de serpent ailé ne
-- ressemble ni au Dragon de lave ni à l'Hydre de cristal. Repère : x = côté, y = hauteur, f = avant.
-- Idées de départ : assets/plans/animaux_z20.luau.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local NUIT, NUIT2, VIOLET, ROSE, CYAN, ETOILE, LAIT = c("#2E1E6E"), c("#4630A8"), c("#8E4CF0"), c("#FF4FB8"), c("#3CD8FF"), c("#FFF09A"), c("#F4EAFF")
local OR = c("#FFC832")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Constellation sur un flanc : étoiles aux points { y, f, taille } à la distance x, reliées par des traits
local function constellation(an, nom, s, x, pts, coul, coul2)
	local prec
	for i, q in pts do
		local o = v(s * (q[4] or x), q[1], q[2])
		A.etoile(an, "Etoile" .. nom .. (s < 0 and "G" or "D") .. i, o, Vector3.new(s, 0, 0), q[3], i % 2 == 0 and coul2 or coul, q[3] < 0.8)
		if prec then
			A.segment(an, "Trait" .. nom .. (s < 0 and "G" or "D") .. i, prec, o, 0.14, 0.16 + (i % 2) * 0.05, LAIT, { cube = true })
		end
		prec = o
	end
end

-- 1. Hamster des étoiles (Commun) : joues gonflées d'étoiles, une autre entre les pattes
ajouter("HamsterDesEtoiles", 1, "Commun", function(an)
	local poil, creme, rose = c("#9A5CF0"), c("#FFF0E0"), c("#FF8CC0")
	bloc(an, "Corps", v(0, 2.4, -0.2), 3.6, 3.8, 3.4, poil)
	bloc(an, "Ventre", v(0, 2.1, 1.3), 2.8, 2.8, 0.9, creme)
	for _, s in COTES do
		bloc(an, "Pied" .. s[1], v(s[2] * 1.1, 0.3, 1.2), 1.0, 0.6, 1.8, rose)
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.5, 2.9, 1.0), v(s[2] * 0.9, 2.4, 2.2) }, { 0.8, 0.6 }, { 0.8, 0.6 }, poil)
		bloc(an, "Main" .. s[1], v(s[2] * 0.75, 2.4, 2.4), 0.55, 0.55, 0.55, rose)
	end
	A.etoile(an, "EtoileTenue", v(0, 2.5, 2.7), Vector3.new(0, 0, -1), 1.5, OR)
	bloc(an, "Queue", v(0, 1.2, -2.0), 0.8, 0.8, 0.8, rose)
	local T = A.repere(v(0, 4.7, 0.5), -2)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 2.6, 2.8, poil)
	for _, s in COTES do
		dans(an, "Bajoue" .. s[1], T, s[2] * 1.45, -0.5, 0.7, 1.5, 1.6, 1.9, creme)
		A.etoile(an, "EtoileJoue" .. s[1], p(T, s[2] * 2.24, -0.5, 0.7), T.RightVector * s[2], 0.95, OR)
		dans(an, "Oreille" .. s[1], T, s[2] * 1.2, 1.5, -0.5, 1.2, 1.1, 0.5, poil)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.2, 1.45, -0.2, 0.7, 0.65, 0.16, rose, { cube = true })
		dans(an, "Moustache" .. s[1], T, s[2] * 1.7, -0.3, 1.7, 1.2, 0.07, 0.07, LAIT, { cube = true, rot = rot(0, 0, s[2] * 8) })
	end
	dans(an, "Museau", T, 0, -0.45, 1.5, 1.3, 1.0, 0.6, creme)
	dans(an, "Nez", T, 0, -0.1, 1.83, 0.4, 0.3, 0.14, rose, { cube = true })
	dans(an, "Dents", T, 0, -0.85, 1.78, 0.45, 0.4, 0.14, A.BLANC, { cube = true })
	dans(an, "Raie", T, 0, 1.2, 0.2, 0.8, 0.4, 2.2, NUIT2, { cube = true })
	A.yeux(an, T, 1.0, 0.4, 1.65, 0.65)
end)

-- 2. Coccinelle constellation (Commun) : élytres bleu nuit, des étoiles reliées à la place des points
ajouter("CoccinelleConstellation", 2, "Commun", function(an)
	bloc(an, "Corps", v(0, 1.8, -0.4), 3.6, 1.6, 4.4, c("#1C1238"))
	for _, s in COTES do
		bloc(an, "Elytre" .. s[1], v(s[2] * 1.15, 2.7, -0.6), 2.1, 2.2, 4.6, VIOLET, { rot = rot(0, s[2] * -5, 0) })
		bloc(an, "ElytreHaut" .. s[1], v(s[2] * 0.95, 3.9, -0.6), 1.6, 0.7, 3.4, NUIT2, { rot = rot(0, s[2] * -5, 0) })
		constellation(an, "Flanc", s[2], 2.3, { { 3.2, 0.9, 0.95, 2.12 }, { 2.3, 0.0, 0.7, 2.2 }, { 3.2, -1.0, 1.1, 2.3 }, { 2.4, -2.1, 0.75, 2.36 } }, ETOILE, CYAN)
		A.etoile(an, "EtoileDos" .. s[1], v(s[2] * 0.95, 4.28, 0.2), Vector3.yAxis, 1.0, ETOILE)
		A.etoile(an, "EtoileDosB" .. s[1], v(s[2] * 1.0, 4.28, -1.4), Vector3.yAxis, 0.7, ROSE, true)
		for k, f in { 1.0, -0.3, -1.6 } do
			chaine(an, "Patte" .. s[1] .. k, { v(s[2] * 1.4, 1.5, f), v(s[2] * 2.7, 1.5, f + (2 - k) * 0.3), v(s[2] * 3.0, 0.1, f + (2 - k) * 0.6) }, { 0.5, 0.42, 0.3 }, { 0.5, 0.42, 0.3 }, c("#1C1238"))
		end
	end
	local T = A.repere(v(0, 2.3, 2.3), -4)
	dans(an, "Tete", T, 0, 0, 0, 2.5, 1.9, 1.5, c("#1C1238"))
	dans(an, "Bouche", T, 0, -0.5, 0.76, 0.8, 0.16, 0.12, ROSE, { cube = true })
	for _, s in COTES do
		dans(an, "OeilBlanc" .. s[1], T, s[2] * 0.72, 0.25, 0.72, 0.85, 0.95, 0.24, A.BLANC, { cube = true })
		dans(an, "Pupille" .. s[1], T, s[2] * 0.66, 0.22, 0.84, 0.48, 0.6, 0.14, A.NOIR, { cube = true })
		dans(an, "Joue" .. s[1], T, s[2] * 0.9, -0.42, 0.74, 0.5, 0.34, 0.14, ROSE, { cube = true })
		dans(an, "Reflet" .. s[1], T, s[2] * 0.56, 0.38, 0.93, 0.18, 0.18, 0.08, A.BLANC, { cube = true })
		chaine(an, "Antenne" .. s[1], { p(T, s[2] * 0.5, 0.8, 0.2), p(T, s[2] * 0.9, 2.0, 0.5), p(T, s[2] * 1.5, 2.5, 1.0) }, { 0.24, 0.22, 0.2 }, { 0.24, 0.22, 0.2 }, c("#1C1238"))
		A.etoile(an, "EtoileAntenne" .. s[1], p(T, s[2] * 1.55, 2.55, 1.1), T.LookVector, 0.9, OR)
	end
end)

-- 3. Manchot nébuleuse (Peu commun) : le ventre en nébuleuse, ailerons écartés, houppe d'étoiles filantes
ajouter("ManchotNebuleuse", 3, "PeuCommun", function(an)
	bloc(an, "Corps", v(0, 4.2, -0.1), 4.2, 6.2, 3.6, NUIT)
	bloc(an, "Dos", v(0, 4.4, -0.7), 3.6, 6.4, 3.0, NUIT2)
	-- nébuleuse : nappes de couleur qui se recouvrent
	for i, b in { { 0, 1.9, 2.8, 1.3, VIOLET }, { -0.3, 2.9, 3.0, 1.3, ROSE }, { 0.2, 3.9, 3.1, 1.2, c("#FF8AD0") }, { -0.1, 4.8, 2.9, 1.2, CYAN }, { 0.1, 5.7, 2.5, 1.1, c("#A8F0FF") } } do
		bloc(an, "Nebuleuse" .. i, v(b[1], b[2], 1.75 + (i % 2) * 0.12), b[3], b[4], 0.5, b[5], { cube = true })
	end
	for i, e in { { -0.8, 5.2, 0.9 }, { 0.7, 4.2, 1.2 }, { -0.5, 3.0, 0.7 }, { 0.8, 2.3, 0.8 } } do
		A.etoile(an, "Etoile" .. i, v(e[1], e[2], 2.2), Vector3.new(0, 0, -1), e[3], i % 2 == 0 and ETOILE or A.BLANC, e[3] < 0.85)
	end
	for _, s in COTES do
		bloc(an, "Pied" .. s[1], v(s[2] * 1.1, 0.6, 0.8), 1.5, 1.2, 2.6, OR)
		chaine(an, "Aileron" .. s[1], { v(s[2] * 1.9, 6.2, 0), v(s[2] * 3.5, 5.0, 0.1), v(s[2] * 4.6, 4.6, 0.2) }, { 0.7, 0.6, 0.5 }, { 2.0, 1.7, 1.1 }, NUIT2)
		A.segment(an, "NebuleuseAileron" .. s[1], v(s[2] * 4.1, 4.75, 0.17), v(s[2] * 5.0, 4.5, 0.24), 0.62, 1.1, ROSE, { cube = true })
	end
	bloc(an, "Queue", v(0, 1.2, -2.2), 1.6, 0.6, 1.4, NUIT)
	local T = A.repere(v(0, 8.3, 0.1), 0)
	dans(an, "Tete", T, 0, 0, 0, 3.2, 2.6, 2.8, NUIT)
	for _, s in COTES do
		dans(an, "NebuleuseJoue" .. s[1], T, s[2] * 1.15, -0.2, 0.8, 1.1, 1.5, 1.4, LAIT)
		for k = 0, 2 do
			A.segment(an, "Sourcil" .. s[1] .. k, p(T, s[2] * 1.0, 0.95 + k * 0.12, 1.2 - k * 0.2), p(T, s[2] * (2.0 + k * 0.3), 1.6 + k * 0.65, -0.6 - k * 0.3), 0.3, 0.26 + k * 0.04, ({ OR, ROSE, CYAN })[k + 1], { cube = true })
		end
	end
	chaine(an, "Bec", { p(T, 0, -0.2, 1.2), p(T, 0, -0.35, 2.3) }, { 1.0, 0.5 }, { 0.8, 0.4 }, OR)
	A.yeux(an, T, 1.0, 0.25, 1.62, 0.62)
end)

-- 4. Koala stellaire (Peu commun) : il serre un croissant de lune, grandes oreilles roses à pompons
ajouter("KoalaStellaire", 4, "PeuCommun", function(an)
	local poil, poil2, blanc = c("#6C7CE8"), c("#4C58C0"), c("#FFFFFF")
	bloc(an, "Corps", v(0, 3.4, -0.4), 4.0, 5.0, 3.4, poil, { rot = rot(-4) })
	bloc(an, "Ventre", v(0, 3.2, 1.2), 2.8, 3.8, 0.8, blanc)
	for _, s in COTES do
		chaine(an, "Jambe" .. s[1], { v(s[2] * 1.6, 1.6, 0.2), v(s[2] * 2.2, 1.2, 2.2) }, { 1.6, 1.4 }, { 1.8, 1.5 }, poil)
		bloc(an, "Pied" .. s[1], v(s[2] * 2.2, 1.3, 3.0), 1.4, 1.6, 0.8, poil2)
		for j = -1, 1 do
			bloc(an, "Griffe" .. s[1] .. (j + 2), v(s[2] * 2.2 + j * 0.4, 2.1, 3.3), 0.24, 0.5, 0.3, NUIT, { cube = true })
		end
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.8, 5.2, 0.2), v(s[2] * 2.5, 3.8, 1.4), v(s[2] * 1.2, 3.4, 2.9) }, { 1.4, 1.2, 1.0 }, { 1.4, 1.2, 1.0 }, poil)
		bloc(an, "Main" .. s[1], v(s[2] * 1.0, 3.4, 3.3), 1.0, 1.0, 0.9, poil2)
	end
	-- croissant de lune serré contre le ventre
	local pts = {}
	for i = 0, 7 do
		local a = math.rad(60 + i * 240 / 7)
		table.insert(pts, v(0.4 + 2.3 * math.cos(a), 3.9 + 2.3 * math.sin(a), 2.5))
	end
	for i = 1, 7 do
		local l = ({ 0.6, 1.0, 1.35, 1.5, 1.35, 1.0, 0.6 })[i]
		local d = (pts[i + 1] - pts[i]).Unit * 0.12
		A.plat(an, "LuneTenue" .. i, pts[i] - d, pts[i + 1] + d, l, 0.75 + (i % 2) * 0.14, i % 2 == 0 and OR or ETOILE, Vector3.zAxis)
	end
	local T = A.repere(v(0, 7.3, 0.4), -2)
	dans(an, "Tete", T, 0, 0, 0, 4.0, 3.2, 3.0, poil)
	dans(an, "Nez", T, 0, -0.2, 1.75, 1.0, 1.5, 0.7, NUIT)
	dans(an, "Menton", T, 0, -1.1, 1.2, 2.0, 0.9, 0.9, blanc)
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.4, 1.2, -0.2, 2.2, 2.2, 0.9, poil)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 2.4, 1.15, 0.3, 1.4, 1.4, 0.2, ROSE, { cube = true })
		for k, q in { { 3.3, 0.5 }, { 3.5, 1.4 }, { 3.0, 2.1 } } do
			dans(an, "PoilOreille" .. s[1] .. k, T, s[2] * q[1], q[2], -0.1, 0.7, 0.7, 0.6 + k * 0.08, blanc, { cube = true })
		end
		dans(an, "Joue" .. s[1], T, s[2] * 1.4, -0.6, 1.52, 0.6, 0.36, 0.14, ROSE, { cube = true })
	end
	A.etoile(an, "EtoileFront", p(T, 0, 1.0, 1.56), T.LookVector, 0.9, ETOILE)
	A.yeux(an, T, 1.15, 0.3, 1.85, 0.65)
end)

-- 5. Panda galactique (Rare) : taches violettes pleines d'étoiles, il croque un bambou étoilé
ajouter("PandaGalactique", 5, "Rare", function(an)
	local vert, vert2 = c("#5ADC6A"), c("#34A84A")
	bloc(an, "Corps", v(0, 4.0, -0.4), 5.6, 6.2, 4.6, LAIT)
	bloc(an, "Echarpe", v(0, 6.3, -0.3), 5.8, 1.8, 4.8, NUIT2)
	for _, s in COTES do
		local x = s[2]
		chaine(an, "Jambe" .. s[1], { v(x * 2.0, 1.8, 0.4), v(x * 2.7, 1.4, 3.2) }, { 2.3, 2.1 }, { 2.4, 2.1 }, NUIT2)
		bloc(an, "Plante" .. s[1], v(x * 2.7, 1.5, 4.0), 2.0, 2.4, 1.8, NUIT)
		bloc(an, "Coussinet" .. s[1], v(x * 2.7, 1.3, 4.95), 1.1, 1.0, 0.16, ROSE, { cube = true })
		for j = -1, 1 do
			bloc(an, "Coussinet" .. s[1] .. (j + 2), v(x * 2.7 + j * 0.55, 2.2, 4.95), 0.4, 0.4, 0.16, ROSE, { cube = true })
		end
		A.etoile(an, "EtoileJambe" .. s[1], v(x * 3.65, 1.7, 1.8), Vector3.new(x, 0, 0), 1.2, ETOILE)
		A.etoile(an, "EtoileEpaule" .. s[1], v(x * 3.5, 5.8, 0.5), Vector3.new(x, 0, 0), 1.0, CYAN, true)
	end
	chaine(an, "BrasG", { v(-2.6, 6.2, 0.2), v(-3.4, 4.4, 1.6), v(-1.8, 4.0, 3.0) }, { 1.9, 1.7, 1.4 }, { 1.9, 1.7, 1.4 }, NUIT2)
	chaine(an, "BrasD", { v(2.6, 6.2, 0.2), v(3.5, 5.2, 1.8), v(2.0, 6.0, 3.4) }, { 1.9, 1.7, 1.4 }, { 1.9, 1.7, 1.4 }, NUIT2)
	bloc(an, "MainG", v(-1.6, 4.0, 3.3), 1.3, 1.3, 1.2, NUIT)
	bloc(an, "MainD", v(1.8, 6.2, 3.7), 1.3, 1.3, 1.2, NUIT)
	-- bambou : tige à nœuds, de la main gauche à la bouche, feuilles et étoile au bout
	local a, b = v(-2.4, 3.2, 3.7), v(3.2, 7.2, 4.3)
	for i = 0, 3 do
		local m, n = a:Lerp(b, i / 4), a:Lerp(b, (i + 1) / 4)
		A.segment(an, "Bambou" .. i, m, n, 0.62, 0.62, vert, { cube = true })
		A.segment(an, "BambouNoeud" .. i, n - (b - a).Unit * 0.12, n + (b - a).Unit * 0.12, 0.8, 0.8, vert2, { cube = true })
	end
	A.segment(an, "Feuille1", b, b + v(1.2, 1.3, 0), 0.7, 0.2, vert2, { cube = true })
	A.segment(an, "Feuille2", b, b + v(1.6, 0.1, 0.3), 0.7, 0.26, vert, { cube = true })
	A.etoile(an, "EtoileBambou", b + v(0.3, 1.0, 0.2), Vector3.new(0, 0, -1), 1.5, OR)
	local T = A.repere(v(0, 9.0, 0.6), -2)
	dans(an, "Tete", T, 0, 0, 0, 5.0, 4.0, 3.8, LAIT)
	dans(an, "Museau", T, 0, -0.8, 2.1, 2.2, 1.5, 1.1, c("#FFFFFF"))
	dans(an, "Nez", T, 0, -0.35, 2.7, 0.9, 0.55, 0.24, NUIT, { cube = true })
	dans(an, "Bouche", T, 0, -1.05, 2.68, 0.9, 0.16, 0.1, NUIT, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.9, 2.2, -0.2, 1.7, 1.6, 0.9, NUIT2)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.9, 2.15, 0.3, 1.0, 0.9, 0.16, ROSE, { cube = true })
		dans(an, "TacheOeil" .. s[1], T, s[2] * 1.2, 0.25, 1.92, 1.4, 1.6, 0.2, NUIT2, { cube = true, rot = rot(0, 0, s[2] * -18) })
		dans(an, "OeilBlanc" .. s[1], T, s[2] * 1.1, 0.3, 2.04, 0.75, 0.8, 0.16, A.BLANC, { cube = true })
		dans(an, "Pupille" .. s[1], T, s[2] * 1.04, 0.28, 2.13, 0.48, 0.56, 0.14, A.NOIR, { cube = true })
		dans(an, "Reflet" .. s[1], T, s[2] * 0.94, 0.42, 2.22, 0.18, 0.18, 0.08, A.BLANC, { cube = true })
	end
end)

-- 6. Fennec des étoiles (Rare) : assis, oreilles immenses ouvertes sur la nuit étoilée, queue de comète
ajouter("FennecDesEtoiles", 6, "Rare", function(an)
	local poil, creme, noir = c("#FFB04A"), c("#FFF2DC"), c("#2A1A3A")
	chaine(an, "Corps", { v(0, 2.2, -1.6), v(0, 4.4, -0.4), v(0, 6.2, 0.8) }, { 3.6, 3.2, 2.6 }, { 3.4, 3.0, 2.4 }, poil)
	bloc(an, "Poitrail", v(0, 5.2, 1.6), 2.4, 3.2, 1.2, creme)
	for _, s in COTES do
		local x = s[2]
		bloc(an, "Cuisse" .. s[1], v(x * 1.7, 1.9, -0.8), 1.4, 3.0, 3.2, poil)
		bloc(an, "PiedAr" .. s[1], v(x * 1.8, 0.35, 1.2), 1.1, 0.7, 2.2, creme)
		chaine(an, "Bras" .. s[1], { v(x * 1.0, 5.4, 1.2), v(x * 1.0, 2.8, 1.8), v(x * 1.0, 0.6, 2.1) }, { 1.2, 0.95, 0.85 }, { 1.3, 1.0, 0.9 }, poil)
		bloc(an, "Main" .. s[1], v(x * 1.0, 0.35, 2.5), 1.05, 0.7, 1.4, creme)
		A.etoile(an, "EtoileCuisse" .. s[1], v(x * 2.45, 2.3, -0.8), Vector3.new(x, 0, 0), 1.2, VIOLET)
	end
	-- queue de comète : du poil à l'étoile
	local q = A.courbe(v(0, 2.0, -1.8), v(0, 0.8, -6.8), v(0, 5.4, -7.8), v(0, 8.6, -5.8), 6)
	for i = 1, 6 do
		local l = ({ 1.3, 1.7, 2.0, 2.0, 1.7, 1.2 })[i] * (1 + (i % 2) * 0.06)
		A.segment(an, "Queue" .. i, q[i], q[i + 1], l, l, ({ poil, poil, VIOLET, NUIT2, ROSE, CYAN })[i], { rab = 0.15 })
	end
	A.etoile(an, "EtoileQueue", q[7] + v(0, 0.5, 0.2), Vector3.xAxis, 2.0, ETOILE)
	chaine(an, "Cou", { v(0, 6.2, 0.8), v(0, 7.6, 1.5) }, { 2.2, 2.0 }, { 2.2, 2.0 }, poil)
	local T = A.repere(v(0, 8.6, 1.9), -4)
	dans(an, "Tete", T, 0, 0, 0, 3.0, 2.4, 2.5, poil)
	chaine(an, "Museau", { p(T, 0, -0.45, 0.9), p(T, 0, -0.65, 2.5) }, { 1.6, 0.8 }, { 1.2, 0.65 }, creme)
	dans(an, "Nez", T, 0, -0.5, 2.55, 0.5, 0.42, 0.3, noir, { cube = true })
	for _, s in COTES do
		local x = s[2]
		dans(an, "PoilJoue" .. s[1], T, x * 1.35, -0.55, 0.5, 0.8, 1.0, 1.6, creme)
		-- oreille : grande plaque évasée, intérieur nuit semé d'étoiles
		local o1, o2, o3 = p(T, x * 1.1, 0.8, -0.3), p(T, x * 2.4, 3.0, -0.5), p(T, x * 3.3, 5.4, -0.7)
		chaine(an, "Oreille" .. s[1], { o1, o2, o3 }, { 1.6, 2.6, 0.8 }, { 0.6, 0.55, 0.4 }, poil)
		local av = T.LookVector * 0.32
		chaine(an, "OreilleInt" .. s[1], { o1:Lerp(o2, 0.25) + av, o2 + av, o2:Lerp(o3, 0.75) + av }, { 1.0, 1.75, 0.6 }, { 0.2, 0.2, 0.18 }, NUIT2, { cube = true })
		for k, e in { { 0.55, 0.8 }, { 1.0, 1.0 }, { 1.4, 0.7 } } do
			local o = e[1] <= 1 and o1:Lerp(o2, e[1]) or o2:Lerp(o3, e[1] - 1)
			A.etoile(an, "EtoileOreille" .. s[1] .. k, o + T.LookVector * 0.46 + T.RightVector * x * (k == 2 and 0.25 or -0.1), T.LookVector, e[2], ({ CYAN, ETOILE, ROSE })[k], k ~= 2)
		end
		dans(an, "Moustache" .. s[1], T, x * 1.1, -0.5, 1.7, 1.6, 0.07, 0.07, noir, { cube = true, rot = rot(0, 0, x * 8) })
	end
	A.yeux(an, T, 1.1, 0.25, 1.35, 0.72)
end)

-- 7. Cygne de la Voie lactée (Épique) : ailes levées en corolle, du blanc laiteux au bleu nuit, une rivière d'étoiles
-- du cou à la queue
ajouter("CygneDeLaVoieLactee", 7, "Epique", function(an)
	local blanc, bec = c("#FFFFFF"), c("#FF8A3A")
	bloc(an, "Corps", v(0, 3.2, -0.6), 5.6, 4.4, 9.0, blanc)
	bloc(an, "CorpsBas", v(0, 1.2, -0.6), 4.2, 1.2, 7.2, LAIT)
	bloc(an, "Poitrine", v(0, 3.9, 3.4), 4.6, 4.8, 3.0, blanc)
	for _, s in COTES do
		bloc(an, "Palme" .. s[1], v(s[2] * 1.6, 0.35, 1.8), 1.8, 0.7, 2.6, bec)
		-- deux plans d'aile : grandes plumes du blanc au bleu nuit, puis un second rang plus court devant
		A.aileOuverte(an, s, v(s[2] * 2.4, 5.0, 1.2), v(s[2] * 4.8, 11.4, -1.6), Vector3.new(s[2] * -0.75, 0.25, 0.7), 11, Vector3.new(s[2] * 0.15, 0.05, 1), Vector3.new(s[2] * 0.45, 1, 0.25), 6.4, 6.2, 1.35, 0.2, blanc, { NUIT2, VIOLET, CYAN }, { blanc, LAIT })
		-- rivière laiteuse et étoiles sur le flanc
		A.zigzag(an, "Lait" .. s[1], { v(s[2] * 2.86, 4.6, 2.2), v(s[2] * 2.86, 3.4, 0.8), v(s[2] * 2.86, 3.9, -0.8), v(s[2] * 2.86, 2.7, -2.4), v(s[2] * 2.86, 3.3, -4.2) }, 0.8, 0.24, NUIT2, Vector3.xAxis, 0.5)
		for i, e in { { 4.2, 1.8, 1.2 }, { 3.6, 0.2, 0.8 }, { 3.5, -1.4, 1.1 }, { 2.9, -2.8, 0.8 }, { 3.2, -4.0, 1.0 } } do
			A.etoile(an, "Etoile" .. s[1] .. i, v(s[2] * 3.02, e[1], e[2]), Vector3.new(s[2], 0, 0), e[3], i % 2 == 0 and ROSE or ETOILE, i % 2 == 0)
		end
	end
	for i = -2, 2 do
		A.segment(an, "PlumeQueue" .. (i + 3), v(i * 0.7, 3.8, -4.2), v(i * 1.4, 6.0 - math.abs(i) * 0.5, -8.0 + math.abs(i) * 0.5), 1.4, 0.4 + (i % 2) * 0.16, ({ VIOLET, CYAN, NUIT2, CYAN, VIOLET })[i + 3], { cube = true })
	end
	-- cou en S, semé d'étoiles
	local q = A.courbe(v(0, 5.4, 3.8), v(0, 8.4, 9.6), v(0, 13.4, 1.4), v(0, 15.8, 5.2), 9)
	for i = 1, 9 do
		local l = (2.3 - i * 0.09) * (1 + (i % 2) * 0.07)
		A.segment(an, "Cou" .. i, q[i], q[i + 1], l, l, blanc, { rab = 0.18 })
	end
	for _, s in COTES do
		for i, k in { 3, 5, 7 } do
			A.etoile(an, "EtoileCou" .. s[1] .. i, (q[k] + q[k + 1]) / 2 + Vector3.xAxis * s[2] * (1.3 - k * 0.04), Vector3.xAxis * s[2], 0.9, ({ CYAN, ROSE, ETOILE })[i], true)
		end
	end
	local T = A.repere(v(0, 16.2, 6.0), -8)
	dans(an, "Tete", T, 0, 0, 0, 2.3, 2.1, 2.7, blanc)
	chaine(an, "Bec", { p(T, 0, -0.2, 1.2), p(T, 0, -0.4, 2.6), p(T, 0, -0.6, 3.6) }, { 1.2, 1.1, 0.8 }, { 1.0, 0.75, 0.45 }, bec)
	dans(an, "BecBosse", T, 0, 0.4, 1.4, 0.9, 0.8, 0.7, NUIT)
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 1.12, -0.1, 0.95, 0.2, 0.7, 1.0, NUIT, { cube = true })
	end
	A.regard(an, T, 1.14, 0.3, 1.0, 0.62, CYAN)
	-- diadème d'étoiles
	for i = -1, 1 do
		local o = p(T, i * 0.8, 1.0, 0.1)
		A.segment(an, "Diademe" .. (i + 2), o, o + T.UpVector * (i == 0 and 1.3 or 0.9), 0.26, 0.26 + i * 0.04, OR, { cube = true })
		A.etoile(an, "EtoileDiademe" .. (i + 2), o + T.UpVector * (i == 0 and 1.7 or 1.2), T.LookVector, i == 0 and 1.4 or 0.9, ETOILE)
	end
end)

-- 8. Capricorne stellaire (Mythique, choix de Claude, D-55) : buste de bouc, queue de poisson enroulée vers le haut,
-- cornes annelées d'or et de cristal, constellation sur le flanc
ajouter("CapricorneStellaire", 8, "Mythique", function(an)
	local poil, poil2, barbe = c("#3848C8"), c("#2A349A"), LAIT
	bloc(an, "Corps", v(0, 8.2, 1.0), 4.8, 5.2, 6.4, poil)
	bloc(an, "Poitrail", v(0, 8.8, 4.0), 4.4, 5.8, 2.8, poil)
	bloc(an, "Jabot", v(0, 8.6, 5.5), 3.0, 4.6, 0.9, barbe)
	for _, s in COTES do
		local x = s[2]
		-- antérieur gauche posé, antérieur droit levé
		if x < 0 then
			A.patteAv(an, "PatteAvG", -1.6, 6.8, 3.6, poil, { ep = 1.6, sabot = true, couleurPied = OR })
		else
			chaine(an, "PatteAvD", { v(1.6, 7.2, 4.2), v(1.6, 6.4, 7.0), v(1.6, 3.8, 6.4) }, { 1.8, 1.35, 1.05 }, { 1.9, 1.4, 1.05 }, poil)
			bloc(an, "PatteAvDPied", v(1.6, 3.2, 6.2), 1.2, 1.1, 1.3, OR, { rot = rot(-14) })
		end
		-- nageoires-manchettes aux coudes
		local o = x < 0 and v(-1.6, 4.6, 3.0) or v(1.6, 6.6, 6.4)
		for k = 0, 2 do
			local d = v(x * 0.5, 0.5 - k * 0.5, -1)
			A.segment(an, "NageoireCoude" .. s[1] .. k, o, o + d.Unit * (2.4 - k * 0.3), 0.36 + k * 0.08, 0.8, k % 2 == 0 and CYAN or ROSE, { cube = true })
		end
		constellation(an, "Flanc", x, 2.52, { { 10.0, 2.8, 1.4 }, { 8.4, 1.8, 0.9 }, { 9.6, 0.4, 1.35 }, { 7.6, -0.6, 0.9 }, { 8.8, -1.8, 1.4 } }, ETOILE, CYAN)
	end
	-- queue de poisson : descend au sol puis s'enroule vers le haut
	local q = A.courbe(v(0, 8.0, -1.6), v(0, 1.0, -5.0), v(0, -1.2, -13.6), v(0, 8.6, -13.8), 10)
	local larg = { 4.9, 4.8, 4.6, 4.3, 3.9, 3.5, 3.0, 2.5, 2.0, 1.6 }
	for i = 1, 10 do
		local l = larg[i]
		A.segment(an, "Queue" .. i, q[i], q[i + 1], l * (1 + (i % 2) * 0.05), l, i % 2 == 0 and poil2 or NUIT2, { rab = 0.25 })
		local d = (q[i + 1] - q[i]).Unit
		local n = Vector3.xAxis:Cross(d).Unit
		local m = (q[i] + q[i + 1]) / 2
		for _, s in COTES do
			for k = -1, 1 do
				local e = m + n * k * l * 0.27 + Vector3.xAxis * s[2] * l * 0.52 + d * ((k % 2) * 0.4 - 0.2)
				A.plat(an, "Ecaille" .. s[1] .. i .. (k + 2), e - (d + n).Unit * l * 0.11, e + (d + n).Unit * l * 0.11, l * 0.22, 0.24 + (i % 2) * 0.08, ({ CYAN, VIOLET, ROSE })[(i + k) % 3 + 1], Vector3.xAxis)
			end
		end
		-- nageoire dorsale le long de la queue
		if i > 1 and i < 10 then
			local h = n.Y > 0 and n or -n
			if i > 6 then
				h = n.Z > 0 and n or -n
			end
			A.segment(an, "NageoireDos" .. i, m + h * l * 0.4, m + h * (l * 0.5 + 1.5) - d * -0.5, 0.4 + (i % 2) * 0.14, 1.5, i % 2 == 0 and ROSE or CYAN, { cube = true })
		end
	end
	-- caudale : deux lobes en éventail, une étoile au centre
	local bout = q[11]
	for _, s in COTES do
		for k = 0, 3 do
			local a = math.rad(12 + k * 26)
			local d = v(s[2] * math.sin(a), math.cos(a), -0.15).Unit
			A.segment(an, "NageoireBout" .. s[1] .. k, bout - v(0, 0.4, 0), bout + d * (5.4 - k * 0.5), 1.5, 0.34 + (k % 2) * 0.16, ({ CYAN, VIOLET, ROSE, CYAN })[k + 1], { cube = true })
		end
	end
	A.etoile(an, "EtoileCaudale", bout + v(0, 0.6, 0.5), Vector3.new(0, 0, -1), 2.0, ETOILE)
	chaine(an, "Cou", { v(0, 10.4, 3.8), v(0, 13.2, 5.2), v(0, 14.6, 5.8) }, { 3.4, 2.8, 2.5 }, { 3.6, 2.9, 2.5 }, poil)
	for i = 0, 4 do
		bloc(an, "Criniere" .. i, v(0, 15.4 - i * 1.2, 4.0 - i * 0.62), 1.3 + (i % 2) * 0.16, 1.6, 1.5, i % 2 == 0 and ROSE or VIOLET)
	end
	local T = A.repere(v(0, 15.6, 6.6), -10)
	dans(an, "Tete", T, 0, 0, 0, 3.2, 3.0, 3.4, poil)
	chaine(an, "Museau", { p(T, 0, -0.3, 1.3), p(T, 0, -0.7, 3.8) }, { 2.4, 1.8 }, { 2.1, 1.6 }, poil2)
	dans(an, "Nez", T, 0, -0.3, 3.9, 1.1, 0.6, 0.3, ROSE, { cube = true })
	chaine(an, "Barbe", { p(T, 0, -1.4, 2.6), p(T, 0, -3.0, 2.4), p(T, 0, -4.6, 2.9) }, { 1.5, 1.1, 0.5 }, { 1.2, 0.9, 0.45 }, barbe)
	A.etoile(an, "EtoileFront", p(T, 0, 0.8, 1.78), T.LookVector, 1.5, OR)
	for _, s in COTES do
		A.segment(an, "Oreille" .. s[1], p(T, s[2] * 1.4, 0.5, -0.8), p(T, s[2] * 3.6, 0.1, -1.6), 1.2, 0.5, poil, { cote = T.UpVector })
		A.segment(an, "OreilleInt" .. s[1], p(T, s[2] * 1.7, 0.5, -0.6), p(T, s[2] * 3.2, 0.2, -1.15), 0.7, 0.2, ROSE, { cote = T.UpVector, cube = true })
		-- grandes cornes recourbées, anneaux d'or, pointe de cristal
		local h = A.courbe(p(T, s[2] * 0.9, 1.2, 0), p(T, s[2] * 1.6, 7.0, 0.6), p(T, s[2] * 3.2, 8.6, -4.8), p(T, s[2] * 3.8, 3.8, -6.6), 8)
		for i = 1, 8 do
			local l = (1.75 - i * 0.13) * (1 + (i % 2) * 0.06)
			A.segment(an, "Corne" .. s[1] .. i, h[i], h[i + 1], l, l, i % 2 == 0 and VIOLET or LAIT, { rab = 0.08 })
			local d = (h[i + 1] - h[i]).Unit
			if i < 8 then
				A.segment(an, "LueurCorne" .. s[1] .. i, h[i + 1] - d * 0.16, h[i + 1] + d * 0.16, l * 1.12, l * 1.12, OR, { cube = true })
			end
		end
		A.cristal(an, "CristalCorne" .. s[1], h[9] - (h[9] - h[8]).Unit * 0.3, h[9] - h[8], 0.9, 0.75, CYAN, LAIT)
		dans(an, "Sourcil" .. s[1], T, s[2] * 1.4, 1.0, 1.1, 0.7, 0.36, 1.5, NUIT, { cube = true, rot = rot(-14) })
	end
	A.regard(an, T, 1.6, 0.35, 1.6, 0.95, ETOILE)
end)

-- 9. Dragon galaxie (Secret, choix de Claude, D-55) : grand serpent cosmique lové, le buste dressé, deux ailes verticales
-- où tourne une galaxie, une petite galaxie entre les griffes
ajouter("DragonGalaxie", 0, "Secret", function(an)
	local peau, peau2, ventre = c("#4A2CC8"), c("#341E92"), c("#FF8AD8")
	-- corps : anneau au sol, puis montée en S jusqu'à la tête
	local pts = {}
	for i = 0, 15 do
		local a = math.rad(200 + i * 33)
		local r = 6.6 - i * 0.16
		table.insert(pts, v(r * math.sin(a), 1.7 + i * 0.14, r * math.cos(a) - 1.0))
	end
	local u = pts[#pts]
	local monte = A.courbe(u, u + (u - pts[#pts - 1]).Unit * 5 + v(0, 1.0, 0), v(0, 8.0, -5.0), v(0, 13.0, -0.6), 7)
	for i = 2, 8 do
		table.insert(pts, monte[i])
	end
	local cou = A.courbe(v(0, 13.0, -0.6), v(0, 16.4, 2.2), v(0, 19.0, -2.6), v(0, 22.4, 1.0), 6)
	for i = 2, 7 do
		table.insert(pts, cou[i])
	end
	local n = #pts
	for i = 1, n - 1 do
		local t = (i - 1) / (n - 2)
		local l = (t < 0.35 and 1.3 + t * 7.6 or (t < 0.72 and 3.96 or 3.96 - (t - 0.72) * 4.4)) * (1 + (i % 2) * 0.06)
		local a, b = pts[i], pts[i + 1]
		local d = (b - a).Unit
		local m = (a + b) / 2
		A.segment(an, i == 20 and "Corps" or "Anneau" .. i, a, b, l, l, i % 2 == 0 and peau2 or peau, { rab = 0.3 })
		-- côté ventre : vers l'extérieur en bas, vers l'avant en haut ; crête à l'opposé
		local ext = i <= 16 and Vector3.new(m.X, 0, m.Z - 1.0).Unit or v(0, 0.15, 1)
		local haut = i <= 18 and Vector3.yAxis or v(0, 0.3, -1)
		haut = (haut - d * haut:Dot(d)).Unit
		ext = (ext - d * ext:Dot(d)).Unit
		if i > 18 then
			A.segment(an, "Plastron" .. i, m - d * 0.8 + ext * l * 0.4, m + d * 0.8 + ext * l * 0.4, l * 0.7, l * (0.42 + (i % 2) * 0.03), ventre)
		else
			A.etoile(an, "Etoile" .. i, m + ext * l * 0.54, ext, i % 2 == 0 and 1.5 or 1.0, ({ ETOILE, CYAN, ROSE })[i % 3 + 1], i % 2 == 1)
		end
		A.segment(an, "Crete" .. i, m + haut * l * 0.35, m + haut * (l * 0.5 + 1.1) - d * 0.7, 0.5 + (i % 2) * 0.14, 1.3, i % 2 == 0 and ROSE or CYAN, { cube = true })
	end
	-- bout de la queue : éventail et étoile
	local q0, dq = pts[1], (pts[1] - pts[2]).Unit
	for k = -1, 1 do
		A.segment(an, "QueueLame" .. (k + 2), q0, q0 + (dq + Vector3.yAxis * (0.5 + k * 0.55)).Unit * 3.6, 0.5 + k * 0.1, 1.3, ({ CYAN, VIOLET, ROSE })[k + 2], { cube = true })
	end
	-- bras et galaxie tenue devant la poitrine
	local gal = v(0, 13.0, 6.4)
	for _, s in COTES do
		local x = s[2]
		chaine(an, "Bras" .. s[1], { v(x * 1.6, 14.0, 0.4), v(x * 4.0, 11.8, 2.2), v(x * 3.2, 12.2, 5.4) }, { 2.0, 1.7, 1.4 }, { 2.0, 1.7, 1.4 }, peau)
		bloc(an, "Main" .. s[1], v(x * 3.1, 12.3, 5.9), 1.6, 1.5, 1.6, peau2)
		for j = -1, 1 do
			A.segment(an, "Griffe" .. s[1] .. (j + 2), v(x * 3.0, 12.4 + j * 0.55, 6.2), v(x * 1.9, 12.7 + j * 0.8, 7.2), 0.5, 0.44 + j * 0.05, OR, { cube = true })
		end
	end
	bloc(an, "PlaneteCoeur", gal, 1.7, 1.7, 1.7, ETOILE, { cube = true, rot = rot(20, 30, 45) })
	local ng = Vector3.new(0.15, 0.75, -0.65).Unit
	local ua = ng:Cross(Vector3.xAxis).Unit
	local ub = ng:Cross(ua).Unit
	for k = 0, 2 do
		local a = math.rad(k * 120)
		local e1 = ua * math.cos(a) + ub * math.sin(a)
		local e2 = ub * math.cos(a) - ua * math.sin(a)
		A.spirale(an, "GalaxieTenue" .. k .. "n", gal, e1, e2, 3.1, 0.8, 0.55, 7, 0.5, 1.1, ({ { ROSE, VIOLET }, { CYAN, LAIT }, { VIOLET, ROSE } })[k + 1])
	end
	-- ailes verticales : membranes du violet au cyan, une galaxie en spirale sur chacune
	for _, s in COTES do
		local x = s[2]
		local ep, po = v(x * 1.6, 14.6, -1.4), v(x * 6.2, 21.6, -3.0)
		local bouts = { v(x * 8.0, 30.6, -4.4), v(x * 12.4, 27.4, -4.8), v(x * 14.4, 21.8, -4.8), v(x * 12.4, 15.8, -4.4), v(x * 8.0, 11.6, -3.8) }
		A.aileMembrane(an, s, ep, po, bouts, v(x * 1.8, 11.6, -2.4), 1.3, peau, OR, { NUIT2, VIOLET, c("#B04CE8"), ROSE, VIOLET })
		chaine(an, "AileGriffe" .. s[1], { po + v(0, 0, 0.3), po + v(x * -0.6, 2.2, 1.2) }, { 0.9, 0.4 }, { 0.9, 0.4 }, OR)
		-- galaxie : trois bras spiraux et un cœur, devant et derrière la toile
		local g = v(x * 9.6, 20.8, -4.05)
		local nr = Vector3.new(x * 0.18, 0, 1).Unit
		local h1 = Vector3.yAxis
		local h2 = nr:Cross(h1).Unit
		for k = 0, 1 do
			local a = math.rad(k * 180)
			A.spirale(an, "GalaxieAile" .. s[1] .. k .. "n", g, h1 * math.cos(a) + h2 * math.sin(a), h2 * math.cos(a) - h1 * math.sin(a), 3.7, 0.7, 0.85, 10, 0.9, 1.0, k == 0 and { CYAN, LAIT } or { ETOILE, OR })
		end
		A.etoile(an, "GalaxieCoeur" .. s[1], g, nr, 2.6, ETOILE)
		for k, b in bouts do
			A.etoile(an, "EtoileAile" .. s[1] .. k, b, nr, 1.5, k % 2 == 0 and CYAN or ETOILE)
		end
	end
	-- tête : museau long, moustaches, bois de cristal, crinière de nébuleuse
	local T = A.repere(v(0, 23.6, 2.4), -8)
	dans(an, "Tete", T, 0, 0, 0, 4.2, 3.6, 4.2, peau)
	dans(an, "Front", T, 0, 1.5, 0.6, 3.4, 1.0, 3.2, peau2)
	dans(an, "Museau", T, 0, -0.2, 3.4, 3.0, 1.8, 3.6, peau)
	dans(an, "MuseauBout", T, 0, 0.6, 4.6, 2.6, 0.9, 1.4, peau2)
	dans(an, "BoucheFond", T, 0, -1.3, 3.0, 2.3, 0.7, 3.2, ROSE, { cube = true })
	dans(an, "Machoire", T, 0, -2.0, 2.7, 2.7, 0.8, 4.0, ventre, { rot = rot(-10) })
	dans(an, "Barbe", T, 0, -2.9, 2.2, 1.2, 1.6, 1.4, CYAN, { cube = true, rot = rot(20) })
	A.etoile(an, "EtoileFront", p(T, 0, 2.05, 1.2), T.UpVector, 2.0, OR)
	for _, s in COTES do
		local x = s[2]
		dans(an, "Narine" .. s[1], T, x * 0.75, 0.7, 5.33, 0.6, 0.4, 0.16, CYAN, { cube = true })
		dans(an, "Croc" .. s[1], T, x * 1.15, -1.4, 4.8, 0.42, 1.2, 0.42, A.BLANC, { cube = true })
		dans(an, "CrocB" .. s[1], T, x * 1.2, -1.3, 3.6, 0.34, 0.8, 0.34, A.BLANC, { cube = true })
		dans(an, "Sourcil" .. s[1], T, x * 1.7, 1.2, 1.6, 1.2, 0.7, 2.0, CYAN, { cube = true, rot = rot(-16) })
		local m = A.courbe(p(T, x * 1.5, 0, 4.6), p(T, x * 4.2, 0.6, 6.6), p(T, x * 5.4, -2.6, 5.0), p(T, x * 4.8, -4.6, 6.4), 5)
		chaine(an, "Moustache" .. s[1], m, A.degrade(0.5, 0.24, 5), A.degrade(0.5, 0.24, 5), OR)
		-- bois de cristal à trois branches
		local b = { p(T, x * 1.2, 1.5, -0.8), p(T, x * 2.4, 4.0, -2.2), p(T, x * 2.8, 6.6, -2.8) }
		chaine(an, "Corne" .. s[1], b, { 1.1, 0.9, 0.7 }, { 1.1, 0.9, 0.7 }, OR)
		A.cristal(an, "CristalBois" .. s[1] .. "1", b[3] - v(0, 0.2, 0), b[3] - b[2], 1.2, 0.85, CYAN, LAIT)
		A.cristal(an, "CristalBois" .. s[1] .. "2", b[2], v(x * 1, 0.7, 0.4), 1.8, 0.7, ROSE, LAIT)
		A.cristal(an, "CristalBois" .. s[1] .. "3", b[1]:Lerp(b[2], 0.5), v(x * 0.7, 0.6, 1), 1.5, 0.62, CYAN, LAIT)
		-- crinière en mèches de nébuleuse
		for k = 0, 4 do
			local a = math.rad(70 - k * 34)
			local o = p(T, x * 1.5, math.sin(a) * 1.2, -1.6)
			local d = (T.RightVector * x * (0.25 + math.cos(a) * 0.55) + T.UpVector * math.sin(a) * 0.9 - T.LookVector * 1.1).Unit
			A.flamme(an, "Criniere" .. s[1] .. k, o, d, 4.6 - k * 0.35, 1.5 + (k % 2) * 0.12, k % 2 == 0 and { VIOLET, ROSE, LAIT } or { NUIT2, CYAN, LAIT })
		end
	end
	A.regard(an, T, 2.05, 0.55, 2.1, 1.2, ETOILE, true)
end)

if _G.AnimVers then
	return A.zone(20, ANIMAUX, _G.AnimVers)
end
return A.zone(20, ANIMAUX)
