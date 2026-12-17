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
-- zones reprises (D-62) : écart de 1 à 18 au lieu de 1 à 10
A.HAUTEUR_RANG_REPRISE = { [1] = 2, [2] = 3, [3] = 4.5, [4] = 6.5, [5] = 9.5, [6] = 13.5, [7] = 19, [8] = 26, [0] = 36 }
A.ZONES_REPRISES = { [6] = true, [7] = true, [11] = true, [12] = true, [14] = true, [17] = true, [18] = true, [20] = true }
function A.hauteur(zone, rang)
	return (A.ZONES_REPRISES[zone] and A.HAUTEUR_RANG_REPRISE or A.HAUTEUR_RANG)[rang]
end
-- Hauteur à laquelle le modèle est construit et contrôlé (celle de D-49), avant d'être mis à A.hauteur : l'arrondi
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
-- épaisseur dans l'autre sens. o.rab allonge le segment aux deux bouts (pour fermer les coudes) ; o.roulis (degrés) le
-- tourne un peu sur lui-même : ses faces ne sont plus dans le plan de celles du voisin, donc rien ne clignote.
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
	local cf = CFrame.fromMatrix((a + b) / 2, x, y, z) * CFrame.Angles(0, math.rad(o.roulis or 0), 0)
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
			roulis = i % 2 == 0 and 1 or -1,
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
				s[2] * (x + t * 0.19),
				y + t * 0.2,
				f - t * 0.05,
				t * 0.46,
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

-- Modelé et motifs (T-410, règle de KHALDI du 2026-12-17) : pour des joueurs sur mobile, silhouette juste et reconnaissable,
-- peu de motifs, grands, courbes, inégaux, différents à gauche et à droite. Un motif habille une « surface » : un bloc
-- arrondi { R = repère au centre, W, H, L = largeur, hauteur, longueur, r = arrondi }. Il dépasse de an.e (0,07 par défaut ;
-- plus pour un animal dessiné en grand et construit petit : il faut au moins 0,025 stud une fois à l'échelle).
A.CUBE = { cube = true }

function A.surface(R, W, H, L)
	return { R = R, W = W, H = H, L = L, r = ARRONDI_PART * math.min(W, H, L) }
end

-- Bloc du tronc, centre (0, y, f) ; renvoie sa surface
function A.tronc(an, nom, y, f, lx, ly, lf, couleur, tangage)
	A.bloc(an, nom, v(0, y, f), lx, ly, lf, couleur, { rot = A.rot(tangage) })
	return A.surface(CFrame.new(v(0, y, f)) * A.rot(tangage), lx, ly, lf)
end

-- Os de a à b ; sa surface a y vers l'arrière de l'animal et f vers b (os couché : y vers le haut)
local ROULIS = { 1, -1, 2.1, -2.1 }
function A.os(an, nom, a, b, larg, ep, couleur)
	an.nOs = (an.nOs or 0) % 4 + 1
	local roulis = ROULIS[an.nOs]
	A.segment(an, nom, a, b, larg, ep, couleur, { roulis = roulis })
	local d = (b - a).Unit
	local ref = math.abs(d.Z) > 0.75 and Vector3.yAxis or Vector3.zAxis
	local y = (ref - d * d:Dot(ref)).Unit
	-- même petit tour que le bloc (son axe long est d)
	local R = CFrame.fromAxisAngle(d, math.rad(roulis)) * CFrame.fromMatrix(Vector3.zero, y:Cross(-d), y, -d)
	return A.surface(R + (a + b) / 2, larg, ep, (b - a).Magnitude)
end

-- Pièce à plat sur un côté (cote -1 ou 1 ; 0 : les deux, d'un seul tenant) : place (y, f), taille (ly, lf), ang (degrés, > 0
-- lève l'avant), relief e
function A.flanc(an, nom, S, cote, y, f, ly, lf, ang, e, couleur)
	local x1 = S.W / 2 + e
	local x0 = cote == 0 and -x1 or x1 - 0.1 * S.W
	A.dans(an, nom, S.R, (cote == 0 and 1 or cote) * (x0 + x1) / 2, y, f, x1 - x0, ly, lf, couleur, { cube = true, rot = A.rot(ang) })
end

-- Pièce à plat sur le dessus ; ang > 0 tourne l'avant vers la droite
function A.dessus(an, nom, S, x, f, lx, lf, ang, e, couleur)
	local p = 0.1 * S.H
	A.dans(an, nom, S.R, x, S.H / 2 + e - p / 2, f, lx, p, lf, couleur, { cube = true, rot = A.rot(0, -ang) })
end

-- Tache aux coins en escalier, comme l'arrondi des blocs ; coeur (facultatif) : couleur du centre, la tache devient une
-- rosette. cote : -1, 1 ou 0 (A.flanc), ou "dos" (A.dessus : u est alors x)
function A.tache(an, nom, S, cote, u, f, lu, lf, ang, couleur, coeur)
	local e = an.e or 0.07
	local function pose(suite, pu, pf, l1, l2, k, col)
		if cote == "dos" then
			A.dessus(an, nom .. suite, S, pu, pf, l1, l2, ang, e * k, col)
		else
			A.flanc(an, nom .. suite, S, cote, pu, pf, l1, l2, ang, e * k, col)
		end
	end
	pose("a", u, f, lu, lf * 0.62, 1, couleur)
	pose("b", u, f, lu * 0.62, lf, 1.43, couleur)
	if coeur then
		pose("Coeur", u - 0.05, f + (ang > 0 and 0.07 or -0.07), lu * 0.46, lf * 0.5, 2, coeur)
	end
end

-- Tache à cheval sur l'arête du dos ; etage 1 = bord du dos, 2 = marche du milieu
function A.arete(an, nom, S, cote, etage, f, l, couleur)
	local e = an.e or 0.07
	local x1 = S.W / 2 - S.r + (etage - 1) * S.r / 2 + e
	local y1 = S.H / 2 - (etage - 1) * S.r / 2 + e
	A.dans(an, nom, S.R, cote * (x1 - S.r * 0.4), y1 - S.r / 4, f, S.r * 0.8, S.r / 2, l, couleur, A.CUBE)
end

-- Bande qui fait le tour d'une surface, à la place f, longue de l ; y0 : ne descend que jusqu'à y0 (bande du dos) ;
-- ang la penche ; k multiplie le relief
function A.bague(an, nom, S, f, l, couleur, y0, ang, k)
	local e = 2 * (an.e or 0.07) * (k or 1)
	local R = S.R * CFrame.new(v(0, 0, f)) * A.rot(ang)
	local function pose(suite, lx, haut, lf)
		local bas = y0 or -haut
		A.dans(an, nom .. suite, R, 0, (haut + bas) / 2, 0, lx, haut - bas, lf, couleur, A.CUBE)
	end
	pose("a", S.W - S.r + e, (S.H + e) / 2, l)
	pose("b", S.W + e, (S.H - S.r + e) / 2, l * 0.86)
end

-- Tracé d'une rayure : points { d, f, l } dans l'ordre des d croissants. d : distance sous le haut du flanc (< 0 : sur les
-- marches de l'arrondi puis sur le dos, dont le milieu est à -W/2) ; f : position vers l'avant ; l : largeur.
-- Renvoie f et l à la distance d, par une courbe lissée qui passe par les points.
local function lire(pts, d)
	local i = 1
	while i < #pts - 1 and d > pts[i + 1][1] do
		i += 1
	end
	local function pente(j)
		local a, b = pts[math.max(j - 1, 1)], pts[math.min(j + 1, #pts)]
		return (b[2] - a[2]) / (b[1] - a[1])
	end
	local a, b = pts[i], pts[i + 1]
	local h = b[1] - a[1]
	local t = math.clamp((d - a[1]) / h, 0, 1)
	local t2, t3 = t * t, t * t * t
	local f = (2 * t3 - 3 * t2 + 1) * a[2] + (t3 - 2 * t2 + t) * h * pente(i) + (3 * t2 - 2 * t3) * b[2] + (t3 - t2) * h * pente(i + 1)
	return f, a[3] + (b[3] - a[3]) * t
end

-- Rayure courbe dessinée à la main sur une surface : elle suit les marches de l'arrondi, en courts segments tournés dans le
-- plan de la face. cote : -1 ou 1 (un flanc), 0 (les deux, d'un seul tenant).
function A.trait(an, nom, S, cote, pts, couleur)
	local e0 = an.e or 0.07
	local R, W, H, r = S.R, S.W, S.H, S.r
	local d0, d1 = pts[1][1], pts[#pts][1]
	local n = 0
	-- segment de a à b ; un sur deux un peu plus bas, pour que deux voisins n'aient pas de face commune
	local function suivant(a, b)
		n += 1
		local fa, fb = lire(pts, a), lire(pts, b)
		local _, l = lire(pts, (a + b) / 2)
		return nom .. n, (fa + fb) / 2, fb - fa, l, n % 2 == 0 and e0 * 0.57 or e0
	end
	if d0 < -r then
		if cote == 0 then
			local id, f, _, l, e = suivant(-r - 0.01, -r)
			A.dans(an, id, R, 0, H / 2 + e - r / 4, f, W - 2 * r + 2 * e, r / 2, l, couleur, A.CUBE)
		else
			local id, f, df, l, e = suivant(d0, -r)
			local o = { cube = true, rot = A.rot(0, cote * math.deg(math.atan2(df, -r - d0))) }
			A.dans(an, id, R, cote * (W / 2 + (d0 - r + e) / 2), H / 2 + e - r / 4, f, math.sqrt((-r - d0 + e) ^ 2 + df ^ 2), r / 2, l, couleur, o)
		end
	end
	if d0 < -r / 2 then
		local id, f, df, l, e = suivant(-r, 0)
		local x1 = W / 2 - r / 2 + e
		local x0 = cote == 0 and -x1 or W / 2 - r * 1.2
		local o = { cube = true, rot = A.rot(math.deg(math.atan2(df, 2 * r))) }
		A.dans(an, id, R, (cote == 0 and 1 or cote) * (x0 + x1) / 2, H / 2 - r * 0.75 + e, f, x1 - x0, r / 2, l, couleur, o)
	end
	local haut = math.max(d0, 0)
	local k = math.max(2, math.ceil((d1 - haut) / (0.15 * W)))
	for i = 1, k do
		local a, b = haut + (d1 - haut) * (i - 1) / k, haut + (d1 - haut) * i / k
		local id, f, df, l, e = suivant(a, b)
		local x1 = W / 2 + e
		local x0 = cote == 0 and -x1 or x1 - 0.11 * W
		local o = { cube = true, rot = A.rot(math.deg(math.atan2(df, b - a))) }
		A.dans(an, id, R, (cote == 0 and 1 or cote) * (x0 + x1) / 2, H / 2 - r - (a + b) / 2, f, x1 - x0, math.sqrt((b - a) ^ 2 + df ^ 2) + 0.02 * W, l, couleur, o)
	end
end

-- Deux yeux de face, cernés, sur une tête de repère T (f = face avant de la tête) ; t = hauteur du cerne ;
-- ronde = pupille ronde, sinon fendue
function A.oeil(an, T, x, y, f, t, iris, cerne, ronde)
	for _, s in { { "G", -1 }, { "D", 1 } } do
		local g, n = s[2], s[1]
		local xp = g * (x - 0.08 * t)
		A.dans(an, "OeilContour" .. n, T, g * x, y, f, t * 1.22, t, t * 0.25, cerne, A.CUBE)
		A.dans(an, "Oeil" .. n, T, g * x, y, f + t * 0.1, t * 0.93, t * 0.7, t * 0.22, iris, A.CUBE)
		A.dans(an, "Pupille" .. n, T, xp, y, f + t * 0.21, t * (ronde and 0.52 or 0.37), t * (ronde and 0.6 or 0.69), t * 0.18, A.NOIR, A.CUBE)
		A.dans(an, "Reflet" .. n, T, xp + t * (ronde and 0.08 or 0.16), y + t * (ronde and 0.1 or 0.18), f + t * 0.31, t * 0.21, t * 0.21, t * 0.17, A.BLANC, A.CUBE)
	end
end

-- Formes du 2026-12-17 (zones de fantaisie) : le thème se lit dans la silhouette, pas dans des motifs collés ------------

-- Membre en os articulés : pts = { { y, f, largeur, épaisseur, couleur? }, …, { y, f } }, x = côté (pt.x pour l'écarter).
-- Renvoie les surfaces des os.
function A.jambe(an, nom, x, pts, couleur)
	local S = {}
	for i = 1, #pts - 1 do
		local q, r = pts[i], pts[i + 1]
		local a, b = v(q.x or x, q[1], q[2]), v(r.x or x, r[1], r[2])
		if i > 1 then
			a += (a - b).Unit * q[4] * 0.3
		end
		S[i] = A.os(an, i == 1 and nom or (nom .. i), a, b, q[3], q[4], q[5] or couleur)
	end
	return S
end

-- Éclair de a (large) à b (pointe), dans le plan de normale nrm : deux lames décalées et une pointe effilée
function A.foudre(an, nom, a, b, larg, ep, couleur, nrm)
	local d = b - a
	local w = d.Unit:Cross(nrm) * larg
	for i, t in { { 0, 0.28, 0.5, -0.12, 1, 1 }, { 0.4, 0.42, 0.78, 0.02, 0.8, 1.25 }, { 0.7, 0.16, 0.92, -0.08, 0.48, 1 }, { 0.86, -0.05, 1, -0.14, 0.22, 1.2 } } do
		A.plat(an, nom .. i, a + d * t[1] + w * t[2], a + d * t[3] + w * t[4], larg * t[5], ep * t[6], couleur, nrm)
	end
end

-- Étoile à cinq branches de rayon t dans le plan (x, y) du repère R, tournée vers l'avant de R
function A.astre(an, nom, R, t, ep, couleur)
	for i = 0, 4 do
		local F = R * CFrame.Angles(0, 0, math.rad(72 * i))
		A.dans(an, nom .. i .. "a", F, 0, t * 0.24, 0, t * 0.62, t * 0.48, ep, couleur, A.CUBE)
		A.dans(an, nom .. i .. "b", F, 0, t * 0.5, 0, t * 0.42, t * 0.44, ep, couleur, A.CUBE)
		A.dans(an, nom .. i .. "c", F, 0, t * 0.8, 0, t * 0.2, t * 0.4, ep, couleur, A.CUBE)
	end
end

-- Croissant de lune effilé de rayon t dans le plan (x, y) du repère R, ouvert vers x > 0
function A.croissant(an, nom, R, t, ep, couleur)
	local n, pts = 7, {}
	for i = 0, n do
		local th = math.rad(48 + 264 * i / n)
		table.insert(pts, A.p(R, math.cos(th) * t * 0.74, math.sin(th) * t * 0.74, 0))
	end
	for i = 1, n do
		local d = (pts[i + 1] - pts[i]).Unit * t * 0.07
		local larg = t * (0.12 + 0.44 * math.sin(math.pi * (i - 0.5) / n))
		A.plat(an, nom .. i, pts[i] - d, pts[i + 1] + d, larg, ep, couleur, R.LookVector)
	end
end

-- Disque en escalier d'axe y, rayon r, hauteur h, centré dans le repère R
function A.disque(an, nom, R, r, h, couleur)
	local e = 2 * (an.e or 0.07)
	A.dans(an, nom .. "a", R, 0, 0, 0, 2 * r, h, r * 0.9, couleur, A.CUBE)
	A.dans(an, nom .. "b", R, 0, 0, 0, r * 0.9, h - e, 2 * r, couleur, A.CUBE)
	A.dans(an, nom .. "c", R, 0, 0, 0, r * 1.58, h + e, r * 1.58, couleur, A.CUBE)
end

-- Langue de feu (ou mèche) de plus en plus fine : part de base dans la direction dir et se courbe vers `courbe` (vecteur)
function A.langue(an, nom, base, dir, courbe, long, larg, ep, couleurs)
	local d = dir.Unit * long
	local pts = A.courbe(base, base + d * 0.4, base + d * 0.75 + courbe * 0.3, base + d + courbe, 6)
	local k = { 0.8, 1.08, 0.98, 0.8, 0.58, 0.36, 0.14 }
	for i = 1, 6 do
		local u = (pts[i + 1] - pts[i]).Unit
		local l = (k[i] + k[i + 1]) / 2
		A.segment(an, nom .. i, pts[i] - u * ep * l * 0.2, pts[i + 1] + u * ep * l * 0.2, larg * l, ep * l, couleurs[math.ceil(i * #couleurs / 6)], {
			cube = true,
			roulis = i % 2 == 0 and 1 or -1,
		})
	end
end

-- Aile de toile (dragon, chauve-souris) du côté s : bord d'attaque épaule -> poignet -> bout, bord de fuite courbe de
-- `attache` (contre le corps) à `bout` en passant près de `ventre` ; n lés de toile et deux doigts. Noms « AileG… ».
function A.voile(an, s, epaule, poignet, bout, attache, ventre, n, ep, bras, toiles)
	local nrm = (poignet - epaule):Cross(attache - epaule).Unit
	local nom = "Aile" .. s
	local l1, l2 = (poignet - epaule).Magnitude, (bout - poignet).Magnitude
	local function haut(t)
		local d = t * (l1 + l2)
		return d < l1 and epaule:Lerp(poignet, d / l1) or poignet:Lerp(bout, (d - l1) / l2)
	end
	local function bas(t)
		return attache * (1 - t) ^ 2 + ventre * 2 * t * (1 - t) + bout * t * t
	end
	A.chaine(an, nom .. "Bras", { epaule, poignet, bout }, { ep * 1.5, ep * 1.2, ep * 0.6 }, { ep * 1.5, ep * 1.2, ep * 0.6 }, bras)
	for i = 1, n do
		local t0, t1 = (i - 1) / n, i / n
		local tm = (t0 + t1) / 2
		local a, b = haut(tm), bas(tm)
		local u = (b - a).Unit
		local cote = u:Cross(nrm)
		local larg = math.max(math.abs((haut(t1) - haut(t0)):Dot(cote)), math.abs((bas(t1) - bas(t0)):Dot(cote))) * 1.12
		A.plat(an, nom .. "Toile" .. i, a, b, larg, ep * (0.3 + (i % 3) * 0.12), toiles[(i - 1) % #toiles + 1], nrm)
	end
	for i, t in { 0.34, 0.67 } do
		local b = bas(t)
		A.chaine(an, nom .. "Doigt" .. i, { poignet, b + (b - poignet).Unit * ep * 0.8 }, { ep * 0.8, ep * 0.45 }, { ep * 0.8, ep * 0.45 }, bras)
	end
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

-- Deux détails lisses de la même couleur : leurs faces superposées ne se voient pas. Les séparer ferait gonfler le bloc
-- du corps qui les porte, jusqu'à les recouvrir.
local function indifferent(p, q)
	local lisse = Enum.SurfaceType.Smooth
	return p.TopSurface == lisse and q.TopSurface == lisse and p.Color == q.Color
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
			if indifferent(parts[i], parts[j]) then
				continue
			end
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
-- Chaque unité a RETOUCHES_MAX essais au plus, et ses retouches ne dépassent pas RETOUCHE_TOTALE studs (ni un dixième de sa longueur) en tout, pour
-- qu'aucune ne gonfle à vue (des yeux avaient doublé).
local RETOUCHES_MAX, PASSES = 10, 12
local RETOUCHE_TOTALE = 0.13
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
			unites[base] = unites[base] or { parts = {}, volume = 0, n = 0, total = 0, grand = 0, mini = math.huge }
			local u = unites[base]
			table.insert(u.parts, p)
			u.volume += p.Size.X * p.Size.Y * p.Size.Z
			u.grand = math.max(u.grand, p.Size.X, p.Size.Y, p.Size.Z)
			u.mini = math.min(u.mini, p.Size.X, p.Size.Y, p.Size.Z)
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
				if uniteDe[q] ~= u and not indifferent(p, q) and conflit(fs[p], fs[q]) then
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
				local nrm = ua ~= ub and not indifferent(parts[i], parts[j]) and conflit(fs[parts[i]], fs[parts[j]])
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
								if u.total + d > math.min(RETOUCHE_TOTALE, 0.1 * u.grand) then
									break
								end
								local essais = { { "g", d }, { "t", d }, { "t", -d }, { "u", d } }
								if minAxe(u, nrm) > 2 * d + 0.1 then
									table.insert(essais, { "g", -d })
								end
								if u.mini > 2 * RETOUCHE_TOTALE + 0.1 then
									table.insert(essais, { "u", -d })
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
								u.total += math.abs(choix[2])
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
	"Etoile", "Coeur", "Verrue", "Int", "Eclair", "Lueur", "Fissure", "Cristal", "Croissant", "Flamme", "Toile",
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
	Elephant = { plus = { "TrompeGoutte" } },
	ElephantBlanc = { plus = { "Fleur", "Tapis" } },
	Gazelle = { plus = { "Masque", "Fleur" } },
	Girafe = { plus = { "MuseauFeuille" } },
	Leopard = { plus = { "Fleur" } },
	Rhinoceros = { plus = { "LevreHerbe" } },
	Suricate = { plus = { "Lunette" } },
	-- zone 7
	Gorille = { plus = { "BambouNoeud" } },
	GrenouilleDoree = { plus = { "Goutte" } },
	JaguarNoir = { plus = { "Collier", "Medaille" } },
	Paresseux = { plus = { "Masque", "Fleur" } },
	PerroquetAra = { plus = { "Plume" } },
	SingeCapucin = { plus = { "PatteAvDBananeBout", "CalottePointe" } },
	Tapir = { plus = { "OreilleBord" } },
	Tigre = { plus = { "Favori", "PoissonQueue" } },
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
	Toucan = { plus = { "Plume", "BecHaut", "BecBase" } },
	Heron = { plus = { "Plume" } },
	Vautour = { plus = { "Plume" } },
	Lagopede = { plus = { "Plume" } },
	AigleRoyalDore = { plus = { "Plume" } },
	-- zone 11
	Colombe = { plus = { "Olivier", "Plume" } },
	HibouDuCiel = { plus = { "Plume" } },
	Pegase = { plus = { "AileBord", "Plume" } },
	AigleTempete = { plus = { "Eclair", "Plume" } },
	DragonCerfVolant = { plus = { "AileGBaguette", "AileDBaguette", "AileGRuban", "AileDRuban", "QueueNoeud" } },
	ColosseDeNuage = { plus = { "Rayon", "Soleil" } },
	-- zone 12
	EcureuilCaramel = { plus = { "Noisette" } },
	DragonReglisse = { plus = { "Bonbon" } },
	GolemPieceMontee = { plus = { "Nappe1Coulure", "Nappe2Coulure", "TeteCoulure", "CeriseQueue", "PatteAvGGraine", "PatteAvDGraine" } },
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
	CoqGirouette = { plus = { "Plume", "QueuePlume", "BecFleche", "Barbillon", "Crete" } },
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
	IguaneDObsidienne = { plus = { "Crete" } },
	TaureauDeLave = { plus = { "EpaulesCoulee", "CorpsCoulee", "MuseauAnneau" } },
	RhinocerosDObsidienne = { plus = { "Corne" } },
	Cerbere = { plus = { "Collier" } },
	BehemothDeLave = { plus = { "Coulee", "Lave", "PoitrailLave" } },
	-- zone 18
	TardigradeLunaire = { plus = { "Cratere" } },
	ChienDeLEspace = { plus = { "Ecran", "Bouton", "Visiere" } },
	GrueLunaire = { plus = { "Plume" } },
	LamaDesEtoiles = { plus = { "Tapis" } },
	MeduseDeLune = { plus = { "Ruban" } },
	ChatDeLEclipse = { plus = { "Couronne", "Collier", "Medaille" } },
	AxolotlCosmique = { plus = { "BranchieFrange" } },
	-- zone 19
	EscargotPlanete = { plus = { "Anneau" } },
	TatouComete = { plus = { "Trainee" } },
	FlamantDeVenus = { plus = { "Plume" } },
	LemurienDesAnneaux = { plus = { "Anneau", "Masque" } },
	HippocampeDeNeptune = { plus = { "Anneau", "Nageoire", "Bulle" } },
	PieuvreDeSaturne = { plus = { "Anneau", "Ventouse" } },
	-- zone 20
	ManchotNebuleuse = { plus = { "Nebuleuse" } },
	PandaGalactique = { plus = { "PatteAvDBambouNoeud" } },
	CygneDeLaVoieLactee = { plus = { "Plume", "Couronne" } },
	CapricorneStellaire = { plus = { "Nageoire", "CorneAnneau" } },
	DragonGalaxie = { plus = { "QueuePlanete", "QueueAnneau" } },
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

-- Fusionne les petites pièces lisses (A.lisser) d'un modèle fini : une pièce par membre et par couleur. Le rendu ne
-- change pas, l'animal pèse beaucoup moins. Les blocs à studs restent (une fusion perd les studs), les yeux aussi (les
-- mutations les reconnaissent par leur nom). À faire en dernier, après A.visibles et A.decolles, modèle dans Workspace.
-- Noms : « PatteAvGMotif1_R »… : le premier mot range la pièce dans le bon membre (PromenadeAnimaux.reconnaitre), le
-- « _R » évite qu'une mutation y pose ses particules (HabillageAnimal.creer).
local MOTS_PATTE = { Patte = true, Pied = true, Cuisse = true, Jambe = true, Sabot = true, Griffe = true, Genou = true }
local MOTS_TRONC = { Corps = true, Cou = true, Ventre = true, Poitrine = true, Poitrail = true, Epaules = true, Croupe = true, Garrot = true }

-- ce qui est tenu au bout du museau ou de la trompe porte leur nom (« TrompeGoutte ») : trop loin de la tête, il n'en ferait
-- pas partie et resterait sur place quand elle bouge
local MOTS_TETE = { Tete = true, Museau = true, Trompe = true, Levre = true, Bec = true }

local function membreDe(m, p)
	local mot = p.Name:match("^%u%l*") or ""
	local reste = p.Name:sub(#mot + 1)
	if MOTS_PATTE[mot] and reste:find("^A[vr][GD]") then
		return "Patte" .. reste:sub(1, 3)
	elseif mot == "Queue" then
		return "Queue"
	elseif MOTS_TRONC[mot] then
		return "Corps"
	elseif MOTS_TETE[mot] then
		return "Tete"
	elseif (mot == "Aile" or mot == "Plume") and reste:find("^[GD]") then
		return "Aile" .. reste:sub(1, 1)
	end
	-- le reste suit la tête s'il est autour d'elle, sinon le corps
	local tete = m:FindFirstChild("Tete")
	if tete then
		local l, h = tete.CFrame:PointToObjectSpace(p.Position), tete.Size
		if math.abs(l.X) < h.X * 1.2 and math.abs(l.Y) < h.Y * 1.5 and math.abs(l.Z) < h.Z * 1.5 then
			return "Tete"
		end
	end
	return "Corps"
end

function A.fusionner(m)
	local groupes, avant = {}, #m:GetChildren()
	for _, p in m:GetChildren() do
		local oeil = p.Name:find("^Oeil") or p.Name:find("^Reflet")
		if p:IsA("Part") and p ~= m.PrimaryPart and p.TopSurface == Enum.SurfaceType.Smooth and not oeil then
			local membre = membreDe(m, p)
			local cle = membre .. p.Color:ToHex() .. p.Material.Name
			groupes[cle] = groupes[cle] or { membre = membre, parts = {} }
			table.insert(groupes[cle].parts, p)
		end
	end
	local rang = {}
	for _, g in groupes do
		local un = g.parts[1]
		rang[g.membre] = (rang[g.membre] or 0) + 1
		if #g.parts > 1 then
			-- la fusion prend l'orientation de sa première pièce : un grain droit, noyé dans un morceau. Sans lui, la boîte
			-- du motif est penchée et l'animation place mal les articulations
			local grain = Instance.new("Part")
			grain.Size = Vector3.one * 0.05
			grain.CFrame = m:GetPivot().Rotation + un.Position
			grain.Parent = m
			local u = grain:UnionAsync(g.parts, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
			grain:Destroy()
			u.Name = g.membre .. "Motif" .. rang[g.membre] .. "_R"
			u.UsePartColor = true
			u.Color, u.Material = un.Color, un.Material
			u.Anchored, u.CanCollide, u.CanQuery, u.CastShadow = true, false, true, false
			for _, p in g.parts do
				p:Destroy()
			end
			u.Parent = m
		end
	end
	return avant, #m:GetChildren()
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
	A.lisser(m) -- avant de séparer : les détails lisses d'une même couleur peuvent se recouvrir
	local avant = {}
	for _, q in m:GetChildren() do
		avant[q] = q.Size
	end
	separerFaces(m)
	-- pièces que la séparation a trop gonflées : à corriger dans le plan (une face tombe dans le plan d'une autre)
	local gonfles = {}
	for q, t in avant do
		local d = q.Size - t
		if math.max(d.X, d.Y, d.Z) > 0.012 * hauteur and not q.Name:find("_[XZR]$") then
			table.insert(gonfles, string.format("%s+%.2f", q.Name, math.max(d.X, d.Y, d.Z) / k))
		end
	end
	local reste = #A.visibles(m) -- faces superposées visibles restantes : doit valoir 0
	m.PrimaryPart = corps
	-- Pivot au sol sous le centre du corps : PivotTo pose l'animal sur ses pattes
	corps.PivotOffset = corps.CFrame:Inverse() * CFrame.new(corps.Position.X, 0, corps.Position.Z)
	m:SetAttribute("Espece", an.id)
	for cle, val in attributs do
		m:SetAttribute(cle, val)
	end
	return m, reste, gonfles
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
		local m, reste, gonfles = A.construire(an, A.HAUTEUR_PLAN[d.rang], { Zone = zone, Rang = d.rang, Rarete = d.rarete })
		A.retailler(m, A.hauteur(zone, d.rang) / A.HAUTEUR_PLAN[d.rang])
		local ancien = dossier:FindFirstChild(d.id)
		if ancien then
			ancien:Destroy()
		end
		m.Parent = dossier
		-- nombre de Parts, puis faces superposées visibles restantes (doit valoir 0) et pièces gonflées (unités du plan)
		table.insert(
			bilan,
			d.id
				.. "="
				.. #m:GetChildren()
				.. (reste > 0 and (" (faces " .. reste .. ")") or "")
				.. (#gonfles > 0 and (" (gonflées " .. table.concat(gonfles, " ") .. ")") or "")
		)
		task.wait()
	end
	return table.concat(bilan, ", ")
end

return "outils prêts"
