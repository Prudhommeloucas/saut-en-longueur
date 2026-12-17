--!nocheck
-- Animaux, étape 0 : outils communs (refonte « anatomie naturelle », demande de KHALDI, 2026-12-10).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit), puis un fichier de zone (zone_01.luau…).
-- Les fichiers se passent les outils par _G.Anim. Relancer un fichier de zone remplace ses 9 modèles.
--
-- Repère d'écriture : x = côté (x > 0 à droite de l'animal), y = hauteur, f = vers l'avant. A.v(x, y, f) donne
-- le point du monde (l'animal regarde vers -Z). Les unités sont libres (des « cm » de l'animal) : A.construire
-- remet l'animal à la hauteur voulue en studs, pose le plus bas point sur y = 0 et arrondit les gros blocs.
--
-- Anatomie (les mêmes règles pour toutes les zones) :
--  - corps en tonneau : un bloc `Corps` (la PrimaryPart) et des volumes qui se chevauchent (poitrine, croupe) ;
--  - membres en segments inclinés de plus en plus fins (A.chaine) : épaule, coude, genou ; hanche, grasset, jarret ;
--    les pattes arrière plient vers l'arrière au jarret, les pattes avant restent presque droites ;
--  - cou incliné, tête dans son propre repère (A.repere) : museau, oreilles, cornes et yeux suivent son inclinaison ;
--  - yeux `OeilG`/`OeilD` (noir) avec reflet `RefletG`/`RefletD` (blanc Neon), noms lus par HabillageAnimal.

local A = {}
_G.Anim = A

-- Plus de Neon sur les animaux (D-49, demande de KHALDI, 2026-12-12) : les pièces « NEON » restent des cubes, en Plastic
A.NEON = Enum.Material.Plastic
A.METAL = Enum.Material.Metal
A.NOIR = Color3.fromRGB(27, 27, 34)
A.BLANC = Color3.fromRGB(255, 255, 255)

-- Hauteur du modèle en studs selon le rang (D-60, remplace D-49 ; × 10 du premier au secret) ; la zone et la taille
-- tirée multiplient ensuite.
A.HAUTEUR_RANG = { [1] = 3, [2] = 4, [3] = 5.5, [4] = 7.5, [5] = 10, [6] = 13, [7] = 17, [8] = 22, [0] = 30 }
-- Hauteur à laquelle le modèle est construit et contrôlé (celle de D-49), avant d'être mis à A.HAUTEUR_RANG : l'arrondi
-- et les écarts entre faces sont en studs, construire à une autre hauteur ferait revenir des faces superposées.
A.HAUTEUR_PLAN = { [1] = 4, [2] = 5, [3] = 6.5, [4] = 8, [5] = 10, [6] = 12, [7] = 14, [8] = 16, [0] = 20 }

-- Arrondi en escalier (D-44) : appliqué après la mise à l'échelle, en studs
local ARRONDI_MIN = 0.28 -- plus petite dimension sous laquelle un bloc reste un cube
local ARRONDI_DOUBLE = 0.5 -- au-dessus, une seconde marche (_R)
local ARRONDI_PART = 0.22
-- Écart entre deux faces parallèles proches, proportionnel à la hauteur de l'animal : 0,06 stud pour un animal
-- de 10 studs (règle « au moins 0,05 » de Direction artistique), 0,025 au moins pour les petits. Un écart fixe de
-- 0,06 faisait trop grossir les yeux et les pieds d'un lapin de 2,5 studs.
local ECART_PAR_STUD, ECART_MIN = 0.006, 0.025 -- au-dessus de ECART_PLAN (0,02)

function A.c(x)
	if typeof(x) == "Color3" then
		return x
	end
	return Color3.fromHex(x)
end

-- t > 0 éclaircit, t < 0 assombrit
function A.nuance(c, t)
	c = A.c(c)
	if t > 0 then
		return c:Lerp(Color3.new(1, 1, 1), t)
	end
	return c:Lerp(Color3.new(0, 0, 0), -t)
end

function A.v(x, y, f)
	return Vector3.new(x, y, -f)
end
local v = A.v

function A.nouveau(id)
	return { id = id, pieces = {} }
end

-- o : { matiere, cube = true (jamais arrondi), rot = CFrame }
local function ajouter(an, nom, cf, taille, couleur, o)
	o = o or {}
	table.insert(an.pieces, {
		nom = nom,
		cf = cf,
		taille = Vector3.new(math.abs(taille.X), math.abs(taille.Y), math.abs(taille.Z)),
		couleur = A.c(couleur),
		matiere = o.matiere,
		cube = o.cube,
	})
end

-- Bloc droit : centre (A.v), taille (largeur, hauteur, longueur avant-arrière)
function A.bloc(an, nom, centre, lx, ly, lf, couleur, o)
	local cf = CFrame.new(centre) * ((o and o.rot) or CFrame.identity)
	ajouter(an, nom, cf, Vector3.new(lx, ly, lf), couleur, o)
end

-- Repère orienté : origine (A.v) ; tangage (degrés, > 0 lève l'avant) ; lacet (degrés, > 0 tourne vers la gauche
-- de l'animal) ; roulis (degrés). Ses points locaux s'écrivent aussi en (x, y, f).
function A.repere(origine, tangage, lacet, roulis)
	return CFrame.new(origine)
		* CFrame.Angles(0, math.rad(lacet or 0), 0)
		* CFrame.Angles(math.rad(tangage or 0), 0, 0)
		* CFrame.Angles(0, 0, math.rad(roulis or 0))
end

-- Point d'un repère
function A.p(R, x, y, f)
	return R:PointToWorldSpace(v(x, y, f))
end

-- Bloc posé dans un repère (il en suit l'orientation) ; o.rot tourne encore le bloc autour de son centre
function A.dans(an, nom, R, x, y, f, lx, ly, lf, couleur, o)
	local cf = R * CFrame.new(v(x, y, f)) * ((o and o.rot) or CFrame.identity)
	ajouter(an, nom, cf, Vector3.new(lx, ly, lf), couleur, o)
end

-- Rotation d'un bloc en degrés (tangage, lacet, roulis), pour o.rot
function A.rot(tangage, lacet, roulis)
	return CFrame.Angles(0, math.rad(lacet or 0), 0)
		* CFrame.Angles(math.rad(tangage or 0), 0, 0)
		* CFrame.Angles(0, 0, math.rad(roulis or 0))
end

-- Segment tendu de a à b (points du monde) : largeur le long de l'axe « côté » (o.cote, x par défaut),
-- épaisseur dans l'autre sens. o.rab allonge le segment aux deux bouts (pour fermer les coudes).
function A.segment(an, nom, a, b, larg, ep, couleur, o)
	o = o or {}
	local d = b - a
	local y = d.Unit
	local ref = o.cote or Vector3.xAxis
	local x = ref - y * ref:Dot(y)
	if x.Magnitude < 1e-4 then
		x = Vector3.zAxis - y * y.Z
	end
	x = x.Unit
	local z = x:Cross(y)
	local cf = CFrame.fromMatrix((a + b) / 2, x, y, z)
	ajouter(an, nom, cf, Vector3.new(larg, d.Magnitude + 2 * (o.rab or 0), ep), couleur, o)
end

-- Chaîne de segments par les points pts (monde), largeurs et épaisseurs données à chaque point (dégressives).
-- Le premier segment porte le nom, les suivants nom2, nom3… Les coudes sont fermés par un léger recouvrement.
function A.chaine(an, nom, pts, largs, eps, couleur, o)
	o = o or {}
	for i = 1, #pts - 1 do
		local l = (largs[i] + largs[i + 1]) / 2
		local e = (eps[i] + eps[i + 1]) / 2
		-- un segment sur deux un peu plus épais : jamais deux faces dans le même plan quand la chaîne est droite
		if i % 2 == 0 then
			l, e = l * 1.06, e * 1.06
		end
		local rab = (i < #pts - 1 or o.rabFin) and math.min(l, e) * 0.3 or 0
		local a, b = pts[i], pts[i + 1]
		if i > 1 then
			a = a - (b - a).Unit * math.min(l, e) * 0.3
		end
		A.segment(an, i == 1 and nom or (nom .. i), a, b + (b - a).Unit * rab, l, e, couleur, {
			cote = o.cote,
			matiere = o.matiere,
			cube = o.cube,
		})
	end
end

-- Courbe de Bézier (monde) échantillonnée en n + 1 points
function A.courbe(p0, p1, p2, p3, n)
	local pts = {}
	for i = 0, n do
		local t = i / n
		local u = 1 - t
		table.insert(pts, p0 * u * u * u + p1 * 3 * u * u * t + p2 * 3 * u * t * t + p3 * t * t * t)
	end
	return pts
end

-- Liste de valeurs de a à b en n + 1 pas
function A.degrade(a, b, n)
	local t = {}
	for i = 0, n do
		table.insert(t, a + (b - a) * i / n)
	end
	return t
end

-- Patte avant d'un quadrupède, de l'épaule (x, y, f) au sol. o : ep (épaisseur en haut), pied (hauteur du sabot
-- ou de la patte), couleur du pied, plie (avance du coude, < 0 = recule), sabot = true (sabot) ou patte (doigts).
function A.patteAv(an, nom, x, y, f, couleur, o)
	o = o or {}
	local ep = o.ep or y * 0.16
	local pied = o.pied or ep * 0.55
	local pts = {
		v(x, y, f),
		v(x, y * 0.52, f - ep * 0.35 + (o.plie or 0)),
		v(x, pied * 0.9, f - ep * 0.05),
	}
	A.chaine(an, nom, pts, { ep * 1.05, ep * 0.72, ep * 0.6 }, { ep * 1.25, ep * 0.78, ep * 0.6 }, couleur)
	A.bloc(
		an,
		nom .. "Pied",
		v(x, pied / 2, f + ep * 0.08),
		ep * 0.72,
		pied,
		ep * (o.sabot and 0.8 or 1.05),
		o.couleurPied or couleur
	)
end

-- Patte arrière : hanche (x, y, f) -> grasset (en avant) -> jarret (en arrière) -> canon presque droit -> pied.
-- o : ep, cuisse (épaisseur relative de la cuisse), jarret (hauteur relative du jarret), pied, couleurPied, sabot.
function A.patteAr(an, nom, x, y, f, couleur, o)
	o = o or {}
	local ep = o.ep or y * 0.18
	local pied = o.pied or ep * 0.5
	local jarret = (o.jarret or 0.36) * y
	local pts = {
		v(x, y, f),
		v(x, y * 0.66, f + ep * 0.55),
		v(x, jarret, f - ep * 0.55),
		v(x, pied * 0.9, f - ep * 0.4),
	}
	local cu = o.cuisse or 1.5
	A.chaine(
		an,
		nom,
		pts,
		{ ep * cu, ep * 0.95, ep * 0.62, ep * 0.55 },
		{ ep * cu * 1.15, ep * 1.0, ep * 0.6, ep * 0.55 },
		couleur
	)
	A.bloc(
		an,
		nom .. "Pied",
		v(x, pied / 2, f - ep * 0.25),
		ep * 0.68,
		pied,
		ep * (o.sabot and 0.78 or 1.1),
		o.couleurPied or couleur
	)
end

-- Deux yeux sur une tête de repère R : (x, y, f) = coin avant de l'œil gauche dans R (le droit est symétrique),
-- t = taille. Œil noir qui dépasse de la joue, reflet blanc en haut et vers l'avant. couleur : œil brillant (Neon).
function A.yeux(an, R, x, y, f, t, couleur)
	for _, s in { { "G", -1 }, { "D", 1 } } do
		A.dans(an, "Oeil" .. s[1], R, s[2] * x, y, f - t * 0.5, t * 0.62, t, t, couleur or A.NOIR, {
			matiere = couleur and A.NEON or nil,
			cube = true,
		})
		if not couleur then
			A.dans(
				an,
				"Reflet" .. s[1],
				R,
				s[2] * (x + t * 0.08),
				y + t * 0.24,
				f - t * 0.2,
				t * 0.5,
				t * 0.32,
				t * 0.32,
				A.BLANC,
				{
					matiere = A.NEON,
					cube = true,
				}
			)
		end
	end
end

-- Plumes d'une aile repliée (D-53) : l'aile est le bloc (centre o, tangage, épaisseur ex, hauteur hy, longueur lf) du
-- côté s. Rangées de plumes en tuiles sur sa face extérieure, plus épaisses en haut ; rangées et colonnes voisines
-- décalées pour qu'aucune face ne se superpose. pointes : rémiges qui dépassent derrière, en bas.
function A.plumesRepliees(an, nom, s, o, tangage, ex, hy, lf, couleurs, rangs, colonnes, pointes, couleurPointe)
	-- écarts d'au moins 0,06 (plan) entre faces parallèles : ils restent au-dessus de ECART_PLAN une fois réduits
	local R = CFrame.new(o) * A.rot(tangage)
	local py, pf = (hy - 0.3) / (rangs + 0.15), (lf - 0.3) / (colonnes + 0.1)
	for r = 1, rangs do
		for k = 1, colonnes do
			local e = 0.12 + (rangs - r) * 0.14 + (k % 2) * 0.08
			local y = hy / 2 - 0.1 - py * 0.575 - (r - 1) * py - (k % 2) * 0.1
			local f = lf / 2 - 0.1 - pf * 0.55 - (k - 1) * pf - (r % 2) * 0.1
			A.dans(an, nom .. r .. k, R, s * (ex / 2 + e / 2 - 0.1), y, f, e, py * 1.15, pf * 1.1, couleurs[(r - 1) % #couleurs + 1], { cube = true })
		end
	end
	local nx = R:VectorToWorldSpace(Vector3.xAxis)
	for k = 1, pointes or 0 do
		local x = s * (ex / 2 - 0.24)
		local a = A.p(R, x, -hy * 0.15 - (k - 1) * hy * 0.1, -lf / 2 + lf * 0.2)
		local b = A.p(R, x, -hy * 0.45 - (k - 1) * hy * 0.06, -lf / 2 - lf * 0.3 - (k - 1) * lf * 0.08)
		A.segment(an, nom .. "Pointe" .. k, a, b, hy * 0.18, 0.04 + 0.12 * k, couleurPointe, { cote = (b - a).Unit:Cross(nx), cube = true })
	end
end

-- Plumes d'une aile plate (D-53) : aile de a à b, largeur larg, plan de normale nrm ; n plumes accrochées à retrait du
-- bord bas, penchées vers le bout de l'aile (incl). Grand retrait et plumes courtes : rangée de couvertures.
function A.plumesAile(an, nom, a, b, larg, nrm, n, long, ep, couleurs, retrait, incl)
	local dir = (b - a).Unit
	local bas = dir:Cross(nrm).Unit
	if bas.Y > 0 then
		bas = -bas
	end
	local pas = (b - a).Magnitude / n
	for i = 1, n do
		local base = a + (b - a) * ((i - 0.5) / n) + bas * (larg / 2 - retrait)
		local bout = base + (bas + dir * incl).Unit * long
		A.segment(an, nom .. i, base, bout, pas * 1.15, ep * (i % 2 == 0 and 1.15 or 1), couleurs[(i - 1) % #couleurs + 1], {
			cote = (bout - base).Unit:Cross(nrm),
		})
	end
end

-- Aides des zones 14 à 20 (T-410, 2026-12-17) ------------------------------------------------------------------

-- Plaque de a à b (monde) dans le plan de normale nrm
function A.plat(an, nom, a, b, larg, ep, couleur, nrm)
	A.segment(an, nom, a, b, larg, ep, couleur, { cote = (b - a).Unit:Cross(nrm), cube = true })
end

-- Ligne brisée de plaques par les points pts (monde), dans le plan de normale nrm ; largeur dégressive si larg2
function A.zigzag(an, nom, pts, larg, ep, couleur, nrm, larg2)
	for i = 1, #pts - 1 do
		local l = larg + ((larg2 or larg) - larg) * (i - 1) / math.max(1, #pts - 2)
		local d = (pts[i + 1] - pts[i]).Unit * l * 0.25
		A.plat(an, nom .. i, pts[i] - d, pts[i + 1] + d, l, ep * (i % 2 == 0 and 1.35 or 1), couleur, nrm)
	end
end

-- Éclair sur un flanc (côté s, à la distance x de l'axe), centré en (y, f), de demi-hauteur t
function A.eclair(an, nom, s, x, y, f, t, couleur)
	local pts = {}
	for _, q in { { 0.4, 1 }, { -0.3, 0.08 }, { 0.3, -0.05 }, { -0.3, -1 } } do
		table.insert(pts, v(s * x, y + q[2] * t, f + q[1] * t))
	end
	A.zigzag(an, nom, pts, t * 0.34, t * 0.2, couleur, Vector3.xAxis, t * 0.2)
end

-- Étoile posée en o sur une face de normale nrm : losange seul (simple) ou quatre branches
function A.etoile(an, nom, o, nrm, t, couleur, simple)
	local ref = math.abs(nrm.Y) > 0.9 and Vector3.zAxis or Vector3.yAxis
	local h = (ref - nrm * nrm:Dot(ref)).Unit
	local l = h:Cross(nrm)
	local d = (h + l).Unit
	local k = simple and 0.35 or 0.38
	A.plat(an, nom, o - d * t * k, o + d * t * k, t * k * 2, t * 0.3, couleur, nrm)
	if not simple then
		A.plat(an, nom .. "V", o - h * t * 0.68, o + h * t * 0.68, t * 0.17, t * 0.2, couleur, nrm)
		A.plat(an, nom .. "H", o - l * t * 0.68, o + l * t * 0.68, t * 0.17, t * 0.25, couleur, nrm)
	end
end

-- Flamme : trois blocs de plus en plus fins et clairs, la pointe remonte
function A.flamme(an, nom, base, dir, long, larg, couleurs)
	local d = dir.Unit
	local d2 = (d + Vector3.yAxis * 0.5).Unit
	local m = base + d * long * 0.45
	local n = m + d2 * long * 0.33
	A.segment(an, nom, base - d * larg * 0.3, m, larg, larg, couleurs[1], { cube = true })
	A.segment(an, nom .. "Milieu", m - d * larg * 0.25, n, larg * 0.7, larg * 0.7, couleurs[2], { cube = true })
	A.segment(an, nom .. "Pointe", n - d2 * larg * 0.2, n + d2 * long * 0.25, larg * 0.38, larg * 0.38, couleurs[3], { cube = true })
end

-- Oreille pointue sur la tête T, côté s = { "G", -1 } : couleur, intérieur et bout facultatifs
function A.oreille(an, s, T, x, y, f, haut, larg, couleur, int, bout)
	local base = A.p(T, s[2] * x, y, f)
	local sommet = A.p(T, s[2] * (x + haut * 0.16), y + haut, f - haut * 0.1)
	A.chaine(an, "Oreille" .. s[1], { base, (base + sommet) / 2, sommet }, { larg, larg * 0.65, larg * 0.22 }, { larg * 0.36, larg * 0.3, larg * 0.22 }, couleur)
	if int then
		local a = A.p(T, s[2] * x, y + haut * 0.12, f + larg * 0.17)
		local b = A.p(T, s[2] * (x + haut * 0.1), y + haut * 0.66, f - haut * 0.06 + larg * 0.14)
		A.chaine(an, "OreilleInt" .. s[1], { a, b }, { larg * 0.6, larg * 0.25 }, { larg * 0.12, larg * 0.1 }, int)
	end
	if bout then
		local d = (sommet - base).Unit
		A.segment(an, "OreilleBout" .. s[1], sommet - d * haut * 0.26, sommet + d * haut * 0.06, larg * 0.48, larg * 0.36, bout, { cube = true })
	end
end

-- Aile repliée d'oiseau (D-53) : le bloc de l'aile et ses rangées de plumes
function A.aileRepliee(an, s, o, tangage, ex, hy, lf, couleur, couleurs, rangs, colonnes, pointes, couleurPointe)
	A.bloc(an, "Aile" .. s[1], o, ex, hy, lf, couleur, { rot = A.rot(tangage) })
	A.plumesRepliees(an, "Plume" .. s[1], s[2], o, tangage, ex, hy, lf, couleurs, rangs, colonnes, pointes, couleurPointe)
end

-- Aile de chauve-souris ou de dragon : bras jusqu'au poignet, doigts vers les bouts (monde, du haut vers le bas),
-- toiles en éventail entre les doigts et jusqu'à l'attache au corps
function A.aileMembrane(an, s, epaule, poignet, bouts, attache, ep, bras, doigt, toiles)
	A.chaine(an, "AileBras" .. s[1], { epaule, poignet }, { ep * 1.3, ep }, { ep * 1.3, ep }, bras)
	for i, b in bouts do
		A.chaine(an, "AileDoigt" .. s[1] .. i, { poignet, b }, { ep * 0.65, ep * 0.35 }, { ep * 0.65, ep * 0.35 }, doigt)
	end
	local bords = table.clone(bouts)
	table.insert(bords, attache)
	for i = 1, #bords - 1 do
		local a, b = bords[i], bords[i + 1]
		local m, larg, cote = (a + b) / 2, (a - b).Magnitude, (a - b).Unit
		local d = (m - poignet).Unit
		local base, mil = poignet + (m - poignet) * 0.08, poignet + (m - poignet) * 0.55
		local col = toiles[(i - 1) % #toiles + 1]
		local e = ep * (0.26 + (i % 2) * 0.08)
		A.segment(an, "AileToile" .. s[1] .. i, base, mil, larg * 0.34, e * 1.25, col, { cote = cote, cube = true })
		A.segment(an, "AileToileBord" .. s[1] .. i, mil - d * ep, m - d * ep * 0.6, larg * 0.78, e, col, { cote = cote, cube = true })
	end
end

-- Aile d'oiseau ouverte (D-53) : bras de l'épaule au poignet, n grandes plumes en éventail de dir0 (près du corps) à dir1
-- (bout de l'aile), longueurs long0 à long1, et une rangée de couvertures ; tout est dans le plan de normale nrm
function A.aileOuverte(an, s, epaule, poignet, nrm, n, dir0, dir1, long0, long1, larg, ep, bras, couleurs, couv)
	nrm = nrm.Unit
	A.segment(an, "AileBras" .. s[1], epaule, poignet, larg * 0.95, ep * 5.5, bras, { cote = (poignet - epaule).Unit:Cross(nrm), rab = larg * 0.2 })
	for i = 1, n do
		local t = (i - 1) / (n - 1)
		local base = epaule:Lerp(poignet, 0.08 + 0.92 * t)
		local d = dir0:Lerp(dir1, t).Unit
		local l = long0 + (long1 - long0) * t
		local k = i % 3
		A.plat(an, "Plume" .. s[1] .. i, base, base + d * l, larg, ep * (1 + k * 0.4), couleurs[(i - 1) % #couleurs + 1], nrm)
		A.plat(an, "PlumeC" .. s[1] .. i, base, base + d * l * 0.5, larg * 1.05, ep * (2.4 + k * 0.4), couv[(i - 1) % #couv + 1], nrm)
	end
end

-- Anneau plat de planète dans le plan de normale nrm : n plaques tangentes au cercle de rayon r, largeur larg
function A.anneau(an, nom, centre, nrm, r, larg, ep, n, couleurs)
	nrm = nrm.Unit
	local ref = math.abs(nrm.Y) < 0.9 and Vector3.yAxis or Vector3.xAxis
	local a = nrm:Cross(ref).Unit
	local b = nrm:Cross(a).Unit
	local demi = (r + larg / 2) * math.tan(math.pi / n)
	for i = 1, n do
		local th = (i - 0.5) / n * 2 * math.pi
		local d, t = a * math.cos(th) + b * math.sin(th), b * math.cos(th) - a * math.sin(th)
		local o = centre + d * r
		A.plat(an, nom .. i, o - t * demi, o + t * demi, larg, ep * (1 + (i % 2) * 0.3), couleurs[(i - 1) % #couleurs + 1], nrm)
	end
end

-- Yeux colorés (mêmes repères que A.yeux) avec pupille et reflet ; fente = pupille étroite (chat, reptile)
function A.regard(an, R, x, y, f, t, couleur, fente)
	A.yeux(an, R, x, y, f, t, couleur)
	for _, s in { { "G", -1 }, { "D", 1 } } do
		A.dans(an, "Pupille" .. s[1], R, s[2] * (x + t * 0.31), y, f - t * 0.42, t * 0.16, t * (fente and 0.85 or 0.62), t * (fente and 0.26 or 0.56), A.NOIR, { cube = true })
		A.dans(an, "Reflet" .. s[1], R, s[2] * (x + t * 0.4), y + t * 0.18, f - t * 0.3, t * 0.12, t * 0.22, t * 0.22, A.BLANC, { cube = true })
	end
end

-- Cristal (zone 13) : prisme tourné d'un huitième de tour et sa pointe, blocs simples
function A.cristal(an, nom, base, dir, long, larg, couleur, pointe)
	dir = dir.Unit
	local ref = math.abs(dir.Y) < 0.9 and Vector3.yAxis or Vector3.xAxis
	local x = dir:Cross(ref).Unit
	local cote = (x + dir:Cross(x)).Unit
	local bout = base + dir * long
	A.segment(an, nom, base, bout, larg, larg, couleur, { cote = cote, cube = true })
	A.segment(an, nom .. "Pointe", bout - dir * larg * 0.25, bout + dir * larg * 0.9, larg * 0.55, larg * 0.55, pointe or couleur, { cote = cote, cube = true })
end

-- Spirale (corne, coquille) dans le plan (ua, ub), du rayon r0 au rayon r1 ; blocs simples (zone 13)
local GL = { 1, 1.13, 1.06 }
function A.spirale(an, nom, centre, ua, ub, r0, r1, tours, n, larg, ep, couleurs)
	local nrm = ua:Cross(ub).Unit
	local pts = {}
	for i = 0, n do
		local t = i / n
		local th = t * tours * 2 * math.pi
		local r = r0 + (r1 - r0) * t
		table.insert(pts, centre + ua * (r * math.cos(th)) + ub * (r * math.sin(th)))
	end
	for i = 1, n do
		local a, b = pts[i], pts[i + 1]
		local d = (b - a).Unit
		local k = 1 - 0.45 * (i - 1) / n
		A.segment(an, nom .. i, a - d * ep * k * 0.3, b + d * ep * k * 0.3, larg * k * GL[i % 3 + 1], ep * k * GL[(i + 1) % 3 + 1], couleurs[(i - 1) % #couleurs + 1], {
			cote = nrm,
			cube = true,
		})
	end
	return pts
end

-- Grenouille ou crapaud assis ; C = { peau, sombre, ventre, bouche, iris }. Renvoie le repère de la tête.
function A.batracien(an, C)
	A.bloc(an, "Corps", v(0, 2.3, -0.5), 4.2, 2.6, 4.4, C.peau, { rot = A.rot(14) })
	A.bloc(an, "Ventre", v(0, 1.9, 1.5), 3.2, 2.0, 1.2, C.ventre)
	local T = A.repere(v(0, 3.6, 1.7), 4)
	A.dans(an, "Tete", T, 0, 0, 0, 4.4, 1.9, 2.9, C.peau)
	A.dans(an, "Gorge", T, 0, -0.95, 0.1, 3.7, 0.7, 2.5, C.ventre)
	A.dans(an, "Bouche", T, 0, -0.5, 1.46, 3.6, 0.16, 0.12, C.bouche, { cube = true })
	for _, s in { { "G", -1 }, { "D", 1 } } do
		A.dans(an, "Bosse" .. s[1], T, s[2] * 1.35, 1.15, 0.3, 1.5, 1.4, 1.5, C.peau)
		A.dans(an, "Iris" .. s[1], T, s[2] * 1.35, 1.2, 1.08, 1.1, 1.0, 0.16, C.iris, { cube = true })
		A.dans(an, "Pupille" .. s[1], T, s[2] * 1.35, 1.2, 1.18, 0.75, 0.6, 0.14, A.NOIR, { cube = true })
		A.dans(an, "Reflet" .. s[1], T, s[2] * 1.18, 1.36, 1.27, 0.24, 0.24, 0.08, A.BLANC, { cube = true })
		A.chaine(an, "Bras" .. s[1], { v(s[2] * 1.5, 2.0, 1.0), v(s[2] * 2.2, 1.2, 1.5), v(s[2] * 2.0, 0.3, 2.2) }, { 0.9, 0.8, 0.7 }, { 0.9, 0.8, 0.7 }, C.peau)
		A.bloc(an, "Main" .. s[1], v(s[2] * 2.0, 0.17, 2.6), 1.4, 0.34, 1.2, C.sombre)
		A.bloc(an, "Cuisse" .. s[1], v(s[2] * 2.3, 1.5, -1.5), 1.4, 2.0, 3.0, C.peau, { rot = A.rot(-18) })
		A.bloc(an, "Pied" .. s[1], v(s[2] * 2.7, 0.2, 0.1), 1.3, 0.4, 3.0, C.sombre)
	end
	return T
end

-- Met en Parts : hauteur (studs) du modèle fini, attributs { Zone, Rang, Rarete }
local function bloc(modele, nom, taille, cf, p)
	local part = Instance.new("Part")
	part.Name = nom
	part.Size = taille
	part.CFrame = cf
	part.Color = p.couleur
	part.Material = p.matiere or Enum.Material.Plastic
	-- studs sur toutes les faces, Inlet dessous, comme les briques classiques et le décor (2026-12-11)
	part.TopSurface = Enum.SurfaceType.Studs
	part.FrontSurface = Enum.SurfaceType.Studs
	part.BackSurface = Enum.SurfaceType.Studs
	part.LeftSurface = Enum.SurfaceType.Studs
	part.RightSurface = Enum.SurfaceType.Studs
	part.BottomSurface = Enum.SurfaceType.Inlet
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = true
	part.CastShadow = math.max(taille.X, taille.Z) > 0.3
	part.Parent = modele
	return part
end

-- Faces superposées (z-fighting, même méthode que assets/plans/verif_faces.luau) : deux faces de blocs tournées
-- du même côté, dans le même plan, qui se recouvrent. Avec des studs sur les côtés, elles clignotent.
local ECART_PLAN, RECOUVREMENT = 0.02, 0.01

local function faces(p)
	local cf, s = p.CFrame, p.Size / 2
	local R, U, L = cf.RightVector, cf.UpVector, -cf.LookVector
	local t = {}
	for _, a in { { R, s.X, U, s.Y, L, s.Z }, { U, s.Y, R, s.X, L, s.Z }, { L, s.Z, R, s.X, U, s.Y } } do
		for _, sg in { 1, -1 } do
			local n = a[1] * sg
			table.insert(t, { n = n, c = cf.Position + n * a[2], u = a[3], hu = a[4], v = a[5], hv = a[6] })
		end
	end
	return t
end

local function proj(f, ax)
	local c = f.c:Dot(ax)
	local r = math.abs(f.u:Dot(ax)) * f.hu + math.abs(f.v:Dot(ax)) * f.hv
	return c - r, c + r
end

local function recouvre(a, b)
	for _, ax in { a.u, a.v, b.u, b.v } do
		local a0, a1 = proj(a, ax)
		local b0, b1 = proj(b, ax)
		if math.min(a1, b1) - math.max(a0, b0) < RECOUVREMENT then
			return false
		end
	end
	return true
end

-- Paires (part, normale) en conflit dans un modèle
local function conflits(parts)
	local liste = {}
	local fs = {}
	for i, p in parts do
		fs[i] = faces(p)
	end
	for i = 1, #parts do
		for j = i + 1, #parts do
			for _, a in fs[i] do
				for _, b in fs[j] do
					if a.n:Dot(b.n) > 0.9999 and math.abs((b.c - a.c):Dot(a.n)) < ECART_PLAN and recouvre(a, b) then
						table.insert(liste, { parts[i], parts[j], a.n })
					end
				end
			end
		end
	end
	return liste
end
A.conflits = conflits -- pour les vérifications à la main

-- Sépare les faces superposées. Une « unité » = un bloc et ses blocs d'arrondi (_X, _Z, _R), qui bougent
-- ensemble. Pour chaque paire d'unités en conflit, on essaie sur la plus petite puis sur l'autre : grandir le long
-- de la normale, se décaler d'un côté ou de l'autre, grossir sur les 3 axes, rétrécir ; par pas croissants. On garde
-- l'essai qui laisse le moins de conflits entre cette unité et TOUT le modèle (sinon on en crée ailleurs).
-- Chaque unité a RETOUCHES_MAX essais au plus, pour qu'aucune ne gonfle à vue.
local RETOUCHES_MAX, PASSES = 10, 12
local PAS = { 1.25, 1.6, 2, 2.5, 3.2, 4, 5, 6.4, 8 } -- en multiples de ECART_PLAN

local function conflit(fa, fb)
	for _, a in fa do
		for _, b in fb do
			if a.n:Dot(b.n) > 0.9999 and math.abs((b.c - a.c):Dot(a.n)) < ECART_PLAN and recouvre(a, b) then
				return a.n
			end
		end
	end
	return nil
end

local function axeDe(p, nrm)
	local l = p.CFrame:VectorToObjectSpace(nrm)
	return math.abs(l.X) > 0.99 and "X" or math.abs(l.Y) > 0.99 and "Y" or "Z"
end

local function separerFaces(m)
	local parts, unites = {}, {}
	for _, p in m:GetChildren() do
		if p:IsA("Part") then
			table.insert(parts, p)
			local base = p.Name:gsub("_[XZR]$", "")
			unites[base] = unites[base] or { parts = {}, volume = 0, n = 0 }
			local u = unites[base]
			table.insert(u.parts, p)
			u.volume += p.Size.X * p.Size.Y * p.Size.Z
		end
	end
	local uniteDe, fs = {}, {}
	for _, u in unites do
		for _, p in u.parts do
			uniteDe[p] = u
		end
	end
	for _, p in parts do
		fs[p] = faces(p)
	end
	local function compte(u)
		for _, p in u.parts do
			fs[p] = faces(p)
		end
		local n = 0
		for _, p in u.parts do
			for _, q in parts do
				if uniteDe[q] ~= u and conflit(fs[p], fs[q]) then
					n += 1
				end
			end
		end
		return n
	end
	-- sorte : "g" grandir (ou rétrécir si d < 0) sur l'axe de la normale, "t" décaler, "u" grossir sur 3 axes
	local function appliquer(u, nrm, sorte, d)
		for _, p in u.parts do
			if sorte == "t" then
				p.CFrame += nrm * d
			elseif sorte == "u" then
				p.Size += Vector3.one * 2 * d
			else
				p.Size += Vector3.FromAxis(Enum.Axis[axeDe(p, nrm)]) * 2 * d
			end
		end
	end
	local function minAxe(u, nrm)
		local mini = math.huge
		for _, p in u.parts do
			mini = math.min(mini, p.Size[axeDe(p, nrm)])
		end
		return mini
	end
	for _ = 1, PASSES do
		local total = 0
		for i = 1, #parts do
			for j = i + 1, #parts do
				local ua, ub = uniteDe[parts[i]], uniteDe[parts[j]]
				local nrm = ua ~= ub and conflit(fs[parts[i]], fs[parts[j]])
				if nrm then
					total += 1
					if ua.volume > ub.volume then
						ua, ub = ub, ua
					end
					for _, u in { ua, ub } do
						if u.n < RETOUCHES_MAX then
							local meilleur, choix = compte(u), nil
							for _, k in PAS do
								local d = ECART_PLAN * k
								local essais = { { "g", d }, { "t", d }, { "t", -d }, { "u", d } }
								if minAxe(u, nrm) > 2 * d + 0.1 then
									table.insert(essais, { "g", -d })
								end
								for _, e in essais do
									appliquer(u, nrm, e[1], e[2])
									local c = compte(u)
									appliquer(u, nrm, e[1], -e[2])
									if c < meilleur then
										meilleur, choix = c, e
									end
									if c == 0 then
										break
									end
								end
								if meilleur == 0 then
									break
								end
							end
							compte(u)
							if choix then
								appliquer(u, nrm, choix[1], choix[2])
								compte(u)
								u.n += 1
								break
							end
						end
					end
				end
			end
			if i % 20 == 0 then
				task.wait()
			end
		end
		if total == 0 then
			return 0
		end
	end
	local reste = 0
	for _, c in conflits(parts) do
		if uniteDe[c[1]] ~= uniteDe[c[2]] then
			reste += 1
		end
	end
	return reste
end

-- Faces superposées qu'on voit : on échantillonne la face, et un point juste devant qui n'est dans aucune autre
-- pièce est visible. Un recouvrement enfoui dans le corps ne clignote pas : on le laisse.
local function dedans(q, pt)
	local l = q.CFrame:PointToObjectSpace(pt)
	local h = q.Size / 2
	return math.abs(l.X) < h.X and math.abs(l.Y) < h.Y and math.abs(l.Z) < h.Z
end

local function visibles(parts)
	local res = {}
	for _, c in conflits(parts) do
		local a, b, n = c[1], c[2], c[3]
		local s, l = a.Size / 2, a.CFrame:VectorToObjectSpace(n)
		local vu = false
		for i = 0, 7 do
			for j = 0, 7 do
				local u, w = -1 + i / 3.5, -1 + j / 3.5
				local loc
				if math.abs(l.X) > 0.99 then
					loc = Vector3.new(s.X * math.sign(l.X), u * s.Y, w * s.Z)
				elseif math.abs(l.Y) > 0.99 then
					loc = Vector3.new(u * s.X, s.Y * math.sign(l.Y), w * s.Z)
				else
					loc = Vector3.new(u * s.X, w * s.Y, s.Z * math.sign(l.Z))
				end
				local pt = a.CFrame:PointToWorldSpace(loc * 0.999)
				local lb, hb = b.CFrame:PointToObjectSpace(pt), b.Size / 2 + Vector3.one * ECART_PLAN
				if math.abs(lb.X) <= hb.X and math.abs(lb.Y) <= hb.Y and math.abs(lb.Z) <= hb.Z then
					local cache = false
					for _, q in parts do
						if q ~= a and q ~= b and dedans(q, pt + n * 0.03) then
							cache = true
							break
						end
					end
					vu = vu or not cache
				end
			end
		end
		if vu then
			table.insert(res, a.Name .. "/" .. b.Name)
		end
	end
	return res
end

-- Pièces d'un modèle (placé dans Workspace) qui ne touchent pas le groupe de la plus grande pièce, à 0,05 stud
-- près : une corne ou un pied décollé du corps. Demande de KHALDI (2026-12-12) : à vérifier avant chaque pose.
function A.decolles(m)
	local parts = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { m }
	local sonde = Instance.new("Part")
	sonde.Anchored, sonde.CanCollide, sonde.CanQuery = true, false, false
	sonde.Parent = workspace
	local voisins, grand = {}, parts[1]
	for _, pt in parts do
		sonde.Size = pt.Size + Vector3.new(0.1, 0.1, 0.1)
		sonde.CFrame = pt.CFrame
		voisins[pt] = workspace:GetPartsInPart(sonde, params)
		if pt.Size.Magnitude > grand.Size.Magnitude then
			grand = pt
		end
	end
	sonde:Destroy()
	local vu, file = { [grand] = true }, { grand }
	while #file > 0 do
		for _, q in voisins[table.remove(file)] do
			if not vu[q] then
				vu[q] = true
				table.insert(file, q)
			end
		end
	end
	local seuls = {}
	for _, pt in parts do
		if not vu[pt] then
			table.insert(seuls, pt.Name)
		end
	end
	return seuls
end

function A.visibles(m)
	local parts = {}
	for _, p in m:GetChildren() do
		if p:IsA("Part") then
			table.insert(parts, p)
		end
	end
	return visibles(parts)
end

-- Détails lisses (D-51, demande de KHALDI, 2026-12-12) : les détails des animaux n'ont pas de studs, pour rester
-- lisibles ; le corps (même fin : pattes, oreilles, cornes, queue, bec) et les objets gardent les leurs. Une pièce est
-- un détail si son nom contient un des mots de A.DETAILS, sauf exception de l'animal (moins), ou commence par un nom
-- ajouté pour lui (plus). Liste revue animal par animal sur les zones 1 à 9. Une pièce et ses blocs d'arrondi
-- (_X, _Z, _R) forment une unité. Sert aussi à repasser un modèle déjà posé.
-- Rien autour des animaux (demande de KHALDI, 2026-12-12) : ils sont animés dans l'enclos, donc aucun objet posé au sol à
-- côté d'eux ; seul ce qu'ils portent ou tiennent contre eux reste (collier, fleur à l'oreille, objet dans les pattes).
A.DETAILS = {
	"Oeil", "Reflet", "Iris", "Pupille", "Sourcil", "Cil", "Larme", "Joue", "Nez", "Narine", "Bouche", "Langue",
	"Dent", "Croc", "Moustache", "Griffe", "Ongle", "Coussinet", "Raie", "Rayure", "Tache", "Bande", "Rosette",
	"Etoile", "Coeur", "Verrue", "Int", "Eclair", "Lueur", "Fissure", "Cristal",
}
A.DETAILS_CAS = {
	-- zone 1
	Ane = { plus = { "Croix", "Fleur", "OreilleBout" } },
	Cerf = { plus = { "Fleur", "Gorge", "QueueDessous" } },
	Cheval = { plus = { "Rivet", "MecheBraise", "Bas", "Fer" } },
	Cochon = { plus = { "BandanaPois" } },
	Lapin = { plus = { "Fanes" } },
	LapinCornu = { plus = { "Lune" } },
	Mouton = { plus = { "Fleur" } },
	Vache = { plus = { "ClocheBattant", "Trayon" } },
	-- zone 2
	Caracal = { plus = { "Medaille" } },
	Dromadaire = { plus = { "Motif", "Bordure" } },
	Lezard = { plus = { "Verre", "Pont", "Branche", "Eclat" } },
	Scorpion = { moins = { "PinceDoigtInt" } },
	SerpentASonnette = { plus = { "Losange" } },
	Sphinx = { plus = { "Uraeus" } },
	-- zone 3
	LievreArctique = { plus = { "BonnetFlocon", "OreilleBout" } },
	LoupBlanc = { plus = { "Pendentif" } },
	Manchot = { plus = { "EcharpeFrange", "Visage" } },
	Morse = { plus = { "Pli", "Point", "Lunette", "Verre" } },
	Orque = { plus = { "CouronneGemme" } },
	Phoque = { plus = { "BalleHaut" } },
	RenardPolaire = { plus = { "Barrette" }, moins = { "TouffeJoue" } },
	-- zone 4
	BelierDeCendre = { plus = { "Braise" } },
	CrabeDesBraises = { plus = { "Braise" } },
	GolemDeLave = { plus = { "Fissure" } },
	LionDeMagma = { plus = { "Goutte" } },
	Phenix = { plus = { "Sourire", "Ecaille" } },
	TortueVolcanique = { plus = { "Coulee" } },
	-- zone 5
	Blaireau = { plus = { "Graine", "OreilleBord" } },
	CerfBlanc = { plus = { "Luciole" } },
	Herisson = { plus = { "FeuilleNervure" } },
	Lynx = { plus = { "Papillon" } },
	OursBrun = { plus = { "Alveole", "Coulee" } },
	RenardRoux = { plus = { "OreilleBout" } },
	Sanglier = { plus = { "Boue" } },
	-- zone 6
	Elephant = { plus = { "Goutte", "PliTrompe" } },
	ElephantBlanc = { plus = { "Fleur", "Pampille" } },
	Gazelle = { plus = { "Masque", "Fleur" } },
	Leopard = { plus = { "Fleur" } },
	Rhinoceros = { plus = { "Pli" } },
	Suricate = { plus = { "Lunette" } },
	-- zone 7
	Gorille = { plus = { "BambouNoeud" } },
	GrenouilleDoree = { plus = { "Goutte" } },
	Paresseux = { plus = { "Masque", "Fleur" } },
	PerroquetAra = { plus = { "NoixPoint", "Plume" } },
	SingeCapucin = { plus = { "BananeBout" } },
	Tapir = { plus = { "OreilleBord" } },
	-- zone 8
	CanardColvert = { plus = { "Miroir", "Lentille", "Plume" } },
	Castor = { plus = { "Ecaille" } },
	Libellule = { plus = { "Anneau" } },
	TortueDesMarais = { plus = { "Point", "Petale" } },
	-- zone 10
	Marmotte = { plus = { "Edel" } },
	Chamois = { plus = { "Flocon" } },
	Bouquetin = { plus = { "CorneNoeud" } },
	GypaeteBarbu = { plus = { "Masque", "Barbe", "Plume" } },
	LynxBoreal = { plus = { "Neige" } },
	OursNoir = { plus = { "PommePinEcaille" } },
	LoupArgente = { plus = { "Lune" } },
	-- plumes aux ailes (D-53)
	Poussin = { plus = { "Plume" } },
	HibouGrandDuc = { plus = { "Plume" } },
	Toucan = { plus = { "Plume" } },
	Heron = { plus = { "Plume" } },
	Vautour = { plus = { "Plume" } },
	Lagopede = { plus = { "Plume" } },
	AigleRoyalDore = { plus = { "Plume" } },
	-- zone 11
	Colombe = { plus = { "Olivier", "Plume" } },
	HibouDuCiel = { plus = { "Plume" } },
	Pegase = { plus = { "AileBord", "Plume" } },
	AigleTempete = { plus = { "Eclair", "Plume" } },
	DragonCerfVolant = { plus = { "Ruban", "Ecaille", "Baguette" } },
	ColosseDeNuage = { plus = { "Rayon" } },
	-- zone 12
	EcureuilCaramel = { plus = { "Noisette" } },
	DragonReglisse = { plus = { "AileBonbon", "QueueBonbon" } },
	GolemPieceMontee = { plus = { "Coulure", "Vermicelle", "Flamme", "Meche", "BougieBande", "CeriseQueue" } },
	-- zone 13 : les cristaux sont lisses
	TaupeDeQuartz = { plus = { "Cristal", "NezEtoile" } },
	HerissonCristal = { plus = { "Cristal" } },
	LezardAmethyste = { plus = { "Cristal" } },
	TortueGeode = { plus = { "Cristal", "Geode" } },
	ChauveSourisPrisme = { plus = { "Veine" } },
	BelierAmethyste = { plus = { "Paillette" } },
	CerfDeCristal = { plus = { "Cristal" } },
	LionPrisme = { plus = { "Cristal" } },
	HydreDeCristal = { plus = { "Cristal", "Geode" } },
	-- zone 14
	CorbeauDOrage = { plus = { "Plume" } },
	CoqGirouette = { plus = { "Plume", "Girouette" } },
	KirinDOrage = { plus = { "Ecaille" } },
	ManticoreDOrage = { plus = { "AileDoigt" } },
	-- zone 15
	SourisDesMousses = { plus = { "ChampiPoint" } },
	LucioleGeante = { plus = { "Aile" } },
	CrapaudChampignon = { plus = { "ChampiPoint" } },
	RatonLanterne = { plus = { "Masque", "Vitre" } },
	BicheDeMousse = { plus = { "ChampiPoint", "Petale" } },
	PaonTurquoise = { plus = { "Plume", "Ocelle" } },
	ElanDesRacines = { plus = { "ChampiPoint" } },
	RenardNeufQueues = { plus = { "Marque", "QueueBout" } },
	TortueArbreMonde = { plus = { "Fruit", "ChampiPoint" } },
	-- zone 16
	PigeonMessager = { plus = { "Plume", "Ruban", "Cire" } },
	LapinEcuyer = { plus = { "Rivet", "Fente" } },
	ChevreDesRemparts = { plus = { "Bord" } },
	FauconRoyal = { plus = { "Plume", "Bord" } },
	OursPorteBanniere = { plus = { "Embleme", "Plante" } },
	SanglierCuirasse = { plus = { "Rivet" } },
	ChevalDeJoute = { plus = { "Bord", "Ecu" } },
	AigleADeuxTetes = { plus = { "Plume", "Joyau", "Ecu" } },
	MammouthCitadelle = { plus = { "Fenetre", "Porte", "Bord", "Motif" } },
	-- zone 17
	LoupDesEnfers = { plus = { "Flamme" } },
	RatDesCendres = { plus = { "Flamme" } },
	TaureauDeLave = { plus = { "Flamme" } },
	Cerbere = { plus = { "Flamme", "Pointe" } },
	BehemothDeLave = { plus = { "Flamme" } },
	-- zone 18
	ChienDeLEspace = { plus = { "Ecran", "Drapeau", "Bouton" } },
	GrueLunaire = { plus = { "Plume" } },
	ChatDeLEclipse = { plus = { "Couronne", "Lune" } },
	MeduseDeLune = { plus = { "Ruban" } },
	-- zone 19
	EscargotPlanete = { plus = { "Anneau" } },
	TatouComete = { plus = { "Trainee" } },
	FlamantDeVenus = { plus = { "Plume" } },
	LemurienDesAnneaux = { plus = { "Anneau", "Masque" } },
	HippocampeDeNeptune = { plus = { "Anneau", "Nageoire", "Bulle" } },
	PieuvreDeSaturne = { plus = { "Anneau", "Ventouse" } },
	-- zone 20
	CoccinelleConstellation = { plus = { "Trait" } },
	ManchotNebuleuse = { plus = { "Nebuleuse" } },
	CygneDeLaVoieLactee = { plus = { "Plume", "Lait" } },
	CapricorneStellaire = { plus = { "Ecaille", "Nageoire", "Trait" } },
	DragonGalaxie = { plus = { "Ecaille", "Galaxie", "AileDoigt", "Planete" } },
}

local function commencePar(base, liste)
	for _, n in liste or {} do
		if base:sub(1, #n) == n then
			return true
		end
	end
	return false
end

function A.estDetail(id, base)
	local cas = A.DETAILS_CAS[id] or {}
	if commencePar(base, cas.plus) then
		return true
	end
	if commencePar(base, cas.moins) then
		return false
	end
	for _, mot in A.DETAILS do
		if base:find(mot, 1, true) then
			return true
		end
	end
	return false
end

-- Applique la règle à tout le modèle : détails lisses, le reste à studs (Inlet dessous). Renvoie le nombre de pièces lisses.
function A.lisser(m)
	local id = m:GetAttribute("Espece") or m.Name
	local n = 0
	for _, q in m:GetDescendants() do
		if q:IsA("BasePart") then
			local lisse = A.estDetail(id, (q.Name:gsub("_[XZR]$", "")))
			local s = lisse and Enum.SurfaceType.Smooth or Enum.SurfaceType.Studs
			q.TopSurface, q.FrontSurface, q.BackSurface, q.LeftSurface, q.RightSurface = s, s, s, s, s
			q.BottomSurface = lisse and Enum.SurfaceType.Smooth or Enum.SurfaceType.Inlet
			if lisse then
				n += 1
			end
		end
	end
	return n
end

-- Agrandit (ou réduit) un modèle fini autour de son pivot. À la main et pas par ScaleTo, qui changerait l'échelle de
-- référence lue par le jeu (HabillageAnimal.echelle).
function A.retailler(m, k)
	local pivot = m:GetPivot()
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local cf = pivot:ToObjectSpace(p.CFrame)
			p.Size *= k
			p.PivotOffset = p.PivotOffset.Rotation + p.PivotOffset.Position * k
			p.CFrame = pivot * (cf.Rotation + cf.Position * k)
		end
	end
end

function A.construire(an, hauteur, attributs)
	local minY, maxY = math.huge, -math.huge
	for _, p in an.pieces do
		local h = p.taille / 2
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local y = p.cf:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)).Y
					minY, maxY = math.min(minY, y), math.max(maxY, y)
				end
			end
		end
	end
	local k = hauteur / (maxY - minY)
	local ecart = math.max(ECART_MIN, hauteur * ECART_PAR_STUD)
	local m = Instance.new("Model")
	m.Name = an.id
	local corps
	for _, p in an.pieces do
		local pos = (p.cf.Position - Vector3.new(0, minY, 0)) * k
		local cf = p.cf.Rotation + pos
		local t = p.taille * k
		local mini = math.min(t.X, t.Y, t.Z)
		local part
		if p.cube or p.matiere == A.NEON or mini < ARRONDI_MIN then
			part = bloc(m, p.nom, t, cf, p)
		else
			local r = mini * ARRONDI_PART
			-- faces de _X et _Z décalées d'un écart (taille - 2 écarts) : sinon ils partagent des plans de faces avec le bloc d'origine et entre
			-- eux, et les studs de ces faces superposées clignotent
			part = bloc(m, p.nom, Vector3.new(t.X - 2 * r, t.Y, t.Z - 2 * r), cf, p)
			bloc(m, p.nom .. "_X", Vector3.new(t.X, t.Y - 2 * r, t.Z - 2 * r - 2 * ecart), cf, p)
			bloc(m, p.nom .. "_Z", Vector3.new(t.X - 2 * r - 2 * ecart, t.Y - 2 * r - 2 * ecart, t.Z), cf, p)
			if mini >= ARRONDI_DOUBLE then
				bloc(m, p.nom .. "_R", Vector3.new(t.X - r, t.Y - r, t.Z - r), cf, p)
			end
		end
		if p.nom == "Corps" and not corps then
			corps = part
		end
	end
	assert(corps, an.id .. " : pas de bloc Corps")
	separerFaces(m)
	A.lisser(m)
	local reste = #A.visibles(m) -- faces superposées visibles restantes : doit valoir 0
	m.PrimaryPart = corps
	-- Pivot au sol sous le centre du corps : PivotTo pose l'animal sur ses pattes
	corps.PivotOffset = corps.CFrame:Inverse() * CFrame.new(corps.Position.X, 0, corps.Position.Z)
	m:SetAttribute("Espece", an.id)
	for cle, val in attributs do
		m:SetAttribute(cle, val)
	end
	return m, reste
end

-- Construit une zone : animaux = { { id, rang, rarete, f = function(an) } } ; remplace les modèles de
-- ReplicatedStorage.Assets.Animaux, ou, si vers est un dossier, les y range (vitrine).
function A.zone(zone, animaux, vers)
	local RS = game:GetService("ReplicatedStorage")
	local dossier = vers or RS.Assets.Animaux
	local bilan = {}
	for _, d in animaux do
		local an = A.nouveau(d.id)
		d.f(an)
		local m, reste = A.construire(an, A.HAUTEUR_PLAN[d.rang], { Zone = zone, Rang = d.rang, Rarete = d.rarete })
		A.retailler(m, A.HAUTEUR_RANG[d.rang] / A.HAUTEUR_PLAN[d.rang])
		local ancien = dossier:FindFirstChild(d.id)
		if ancien then
			ancien:Destroy()
		end
		m.Parent = dossier
		-- nombre de Parts, puis faces superposées visibles restantes (doit valoir 0)
		table.insert(bilan, d.id .. "=" .. #m:GetChildren() .. (reste > 0 and (" (faces " .. reste .. ")") or ""))
		task.wait()
	end
	return table.concat(bilan, ", ")
end

return "outils prêts"
