-- Gestes des animaux en cubes (H-017), utilisés par PromenadeAnimaux. Les modèles n'ont pas de squelette : chaque
-- pièce est rangée dans une articulation d'après son nom (Patte…, Queue…, Aile…, Oreille…) et sa place.
--   - Une articulation tourne autour de son attache et suit son parent : les oreilles, les yeux, la mâchoire et la
--     trompe suivent la tête ; chaque tronçon de queue suit le tronçon d'avant, donc la queue ondule.
--   - `reconnaitre` construit les articulations d'un animal, `bouger` calcule leur mouvement à chaque image,
--     `geste` lance un petit geste de pause (s'ébrouer, s'étirer, gratter le sol, ouvrir les ailes, remuer la queue).
-- Repère : celui du pivot du modèle, l'animal regarde vers -Z, sa gauche est vers -X. Réglages : Config/Promenade.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Promenade"))

local Gestes = {}

type Boite = { lo: Vector3, hi: Vector3 }

export type Noeud = {
	sorte: string, -- patte, tete, queue, roue, aile, nageoire, oreille, trompe, antenne, mou, tentacule, machoire, oeil
	parent: Noeud?,
	pivot: Vector3, -- attache, dans le repère du modèle
	cote: number, -- +1 gauche, -1 droite, 0 milieu
	signe: number, -- pattes : +1 / -1 selon la diagonale
	avant: boolean, -- patte avant
	rang: number, -- place dans la chaîne (0 à l'attache)
	nombre: number, -- tronçons de la chaîne
	decal: number, -- décalage de phase
	dir: Vector3, -- de l'attache vers le milieu du tronçon
	axe: Vector3, -- axe du mouvement de côté
	variante: string, -- queue : "courte" ; aile : "repliee" ; oreille : "eventail"
	tic: number, -- temps restant du tic (oreilles)
	prochain: number, -- temps avant le prochain tic
	cf: CFrame, -- mouvement à cette image, dans le repère du modèle
	monde: CFrame, -- le même, dans le monde (calculé par PromenadeAnimaux)
}

export type Rig = {
	noeuds: { Noeud }, -- les parents avant leurs enfants
	membre: { Noeud | false }, -- articulation de chaque pièce (même ordre que parts), false = corps
	lenteur: number, -- un grand animal bouge plus lentement
	temps: number,
	phaseQueue: number,
	remue: number, -- vigueur de la queue
	remueCible: number,
	remueProchain: number,
	cligne: number, -- temps restant du clignement
	cligneProchain: number,
	cri: number, -- temps restant gueule ouverte
	possibles: { string }, -- gestes de pause que cet animal sait faire
	geste: string?,
	gesteTemps: number,
	gesteDuree: number,
	cadenceAiles: number?,
}

export type Signaux = {
	dt: number,
	pause: boolean,
	elan: number, -- 0 à l'arrêt, 1 en pleine marche
	bond: number, -- phase des bonds (un entier par bond)
	etire: number, -- 0 à 1 : saut de joie et chute
	virage: number, -- vitesse de rotation de l'animal (radians/s)
	teteYaw: number,
	tetePitch: number,
	teteRoulis: number,
}

---------------------------------------------------------------- Noms

local function ensemble(mots: string): { [string]: boolean }
	local t = {}
	for m in mots:gmatch("%a+") do
		t[m] = true
	end
	return t
end

-- Premier mot du nom des pièces (« PatteAvG2 » -> « Patte »)
local MEMBRES = ensemble(
	"Patte Pied Sabot Cuisse Main Serre Serres Griffe Griffes Ongle Jambe Bras Botte Chaussette Fer Genou Tibia Orteil Coussinet Hanche Palme Ergot Culotte Manchon Bas"
)
-- membres avant quand le nom ne dit pas Av / Ar (les autres sont des pattes arrière)
local BRAS = ensemble("Main Bras")
local AILES = ensemble("Aile Remige Remiges Plume Nageoire Membrane Elytre")
local QUEUES = ensemble("Queue Caudale Traine")
local TETE = ensemble(
	"Tete Museau Bec Nez Oeil Reflet Oreille Corne Bouche Machoire Machoires Groin Trompe Bois Andouiller Antenne Barbe Joue Joues Moustache Langue Dents Dent Croc Defense Narine Naseau Naseaux Sourcil Sourcils Iris Pupille Larme Front Visage Crane Menton Levre Bajoue Bajoues Cil Ossicone Huppe Aigrette Chanfrein Toupet Favori"
)
-- Pièces du tronc qui touchent la tête, une patte ou la queue mais ne bougent pas avec elles
local TRONC = ensemble(
	"Corps Cou Ventre Poitrine Poitrail Criniere Collier Collerette Echarpe Foulard Bandana Epaules Garrot Croupe"
)
local YEUX = ensemble("Oeil Reflet Iris Pupille")
-- Pièces souples de la tête, une articulation par mot et par côté
local MOUS = ensemble("Huppe Aigrette Houppe Moustache Barbe")

---------------------------------------------------------------- Boîtes

local function boiteDe(cf: CFrame, s: Vector3): Boite
	local x, y, z = cf.XVector, cf.YVector, cf.ZVector
	local e = Vector3.new(
		math.abs(x.X) * s.X + math.abs(y.X) * s.Y + math.abs(z.X) * s.Z,
		math.abs(x.Y) * s.X + math.abs(y.Y) * s.Y + math.abs(z.Y) * s.Z,
		math.abs(x.Z) * s.X + math.abs(y.Z) * s.Y + math.abs(z.Z) * s.Z
	) / 2
	return { lo = cf.Position - e, hi = cf.Position + e }
end

local function unir(b: Boite?, c: Boite): Boite
	return if b then { lo = b.lo:Min(c.lo), hi = b.hi:Max(c.hi) } else c
end

local function dedans(p: Vector3, b: Boite, moins: Vector3, plus: Vector3): boolean
	local lo, hi = b.lo - moins, b.hi + plus
	return p.X >= lo.X and p.X <= hi.X and p.Y >= lo.Y and p.Y <= hi.Y and p.Z >= lo.Z and p.Z <= hi.Z
end

local function plusGrand(v: Vector3): number
	return math.max(v.X, v.Y, v.Z)
end

-- Vide entre deux boîtes (0 si elles se touchent)
local function ecart(a: Boite, b: Boite): number
	return (a.lo - b.hi):Max(b.lo - a.hi):Max(Vector3.zero).Magnitude
end

---------------------------------------------------------------- Articulations

local function nouveau(rig: Rig, sorte: string, parent: Noeud?, pivot: Vector3, cote: number): Noeud
	local n: Noeud = {
		sorte = sorte,
		parent = parent,
		pivot = pivot,
		cote = cote,
		signe = 0,
		avant = false,
		rang = 0,
		nombre = 1,
		decal = 0,
		dir = Vector3.zero,
		axe = Vector3.yAxis,
		variante = "",
		tic = 0,
		prochain = math.random() * Config.OREILLES_TIC_MAX,
		cf = CFrame.identity,
		monde = CFrame.identity,
	}
	table.insert(rig.noeuds, n)
	return n
end

type Unite = {
	boite: Boite,
	centre: Vector3,
	pieces: { number },
	d: number,
	long: number,
	avant: Unite?,
	noeud: Noeud?,
	fini: boolean,
}

-- Découpe un membre (queue, aile, oreille, trompe…) en tronçons qui se suivent à partir de son attache. La distance
-- se compte le long du membre, de pièce en pièce : une queue enroulée se déroule dans le bon ordre, et plusieurs
-- queues (renard à neuf queues) font chacune leur chaîne. Rend les premiers tronçons.
local function chaine(
	rig: Rig,
	sorte: string,
	pieces: { number },
	boites: { Boite },
	offsets: { CFrame },
	ajouts: { [number]: boolean },
	centre: Vector3,
	nMax: number,
	parent: Noeud?,
	cote: number
): { Noeud }
	-- Les blocs d'arrondi (_X, _Z, _R) ont le même centre que leur bloc : une seule unité
	local unites: { Unite } = {}
	local parCentre: { [string]: Unite } = {}
	local tout: Boite? = nil
	local poses: { number } = {}
	for _, i in pieces do
		if ajouts[i] then
			table.insert(poses, i)
			continue
		end
		local c = offsets[i].Position
		local cle = string.format("%d|%d|%d", math.round(c.X * 40), math.round(c.Y * 40), math.round(c.Z * 40))
		local u = parCentre[cle]
		if u then
			u.boite = unir(u.boite, boites[i])
			table.insert(u.pieces, i)
		else
			u = { boite = boites[i], centre = c, pieces = { i }, d = math.huge, long = 0, fini = false }
			parCentre[cle] = u
			table.insert(unites, u)
		end
		tout = unir(tout, boites[i])
	end
	if not tout then
		return {}
	end
	local etendue = plusGrand(tout.hi - tout.lo)
	-- Une pièce qui couvre plusieurs tronçons (motif fusionné) ne peut pas se plier : membre d'un bloc
	local maximum = math.min(nMax, #unites)
	for _, u in unites do
		local couverts = 0
		for _, v in unites do
			if v ~= u and dedans(v.centre, u.boite, Vector3.zero, Vector3.zero) then
				couverts += 1
			end
		end
		if couverts >= 2 and plusGrand(u.boite.hi - u.boite.lo) > 0.6 * etendue then
			maximum = 1
		end
	end
	-- Distance à l'attache, le long du membre
	local proche = math.huge
	for _, u in unites do
		proche = math.min(proche, (centre:Max(u.boite.lo):Min(u.boite.hi) - centre).Magnitude)
	end
	for _, u in unites do
		local d = (centre:Max(u.boite.lo):Min(u.boite.hi) - centre).Magnitude - proche
		if d <= etendue * 0.08 then
			u.d = d
		end
	end
	local ordre: { Unite } = {}
	for _ = 1, #unites do
		local u: Unite? = nil
		for _, v in unites do
			if not v.fini and (not u or v.d < u.d) then
				u = v
			end
		end
		local courant = u :: Unite
		courant.fini = true
		table.insert(ordre, courant)
		for _, v in unites do
			if not v.fini then
				-- au carré : de proche en proche plutôt qu'en sautant une pièce
				local pas = (courant.centre - v.centre).Magnitude
				local d = courant.d + (pas + 8 * ecart(courant.boite, v.boite)) ^ 2
				if d < v.d then
					v.d = d
					v.long = courant.long + pas
					v.avant = courant
				end
			end
		end
	end
	local longueur = 1e-3
	for _, u in unites do
		longueur = math.max(longueur, u.long)
	end
	local function niveau(u: Unite): number
		return math.min(maximum - 1, math.floor(u.long / longueur * maximum * 0.999))
	end
	-- Tronçons
	local noeuds: { Noeud } = {}
	local boiteNoeud: { [Noeud]: Boite } = {}
	local niveauNoeud: { [Noeud]: number } = {}
	local premiers: { Noeud } = {}
	for _, u in ordre do
		local k = niveau(u)
		local avant = u.avant
		local pere = if avant then avant.noeud else nil
		local n: Noeud? = nil
		if pere and niveauNoeud[pere] == k then
			n = pere
		else
			for _, m in noeuds do
				local memePere = if pere then m.parent == pere else m.rang == 0
				if memePere and niveauNoeud[m] == k and ecart(boiteNoeud[m], u.boite) <= 0 then
					n = m
					break
				end
			end
		end
		if not n then
			local pivot
			if avant then
				-- milieu du contact avec la pièce d'avant
				pivot = (u.boite.lo:Max(avant.boite.lo) + u.boite.hi:Min(avant.boite.hi)) / 2
			else
				pivot = centre:Max(u.boite.lo):Min(u.boite.hi)
			end
			local cree = nouveau(rig, sorte, pere or parent, pivot, cote)
			cree.rang = if pere then pere.rang + 1 else 0
			cree.decal = if pere then pere.decal else #premiers * 0.9
			table.insert(noeuds, cree)
			if not pere then
				table.insert(premiers, cree)
			end
			niveauNoeud[cree] = k
			n = cree
		end
		local noeud = n :: Noeud
		u.noeud = noeud
		boiteNoeud[noeud] = unir(boiteNoeud[noeud], u.boite)
		for _, i in u.pieces do
			rig.membre[i] = noeud
		end
	end
	-- Ce qui est posé dessus (écaille, flamme, rayure) suit le tronçon le plus proche
	for _, i in poses do
		local porteur, distance = nil, math.huge
		for _, u in unites do
			local d = ecart(u.boite, boites[i]) * 10 + (u.centre - offsets[i].Position).Magnitude
			if d < distance then
				porteur, distance = u.noeud, d
			end
		end
		rig.membre[i] = porteur or false
	end
	for _, n in noeuds do
		n.nombre = maximum
		local b = boiteNoeud[n]
		local d = (b.lo + b.hi) / 2 - n.pivot
		if d.Magnitude > 1e-3 then
			n.dir = d.Unit
		elseif n.parent then
			n.dir = n.parent.dir
		end
		-- mouvement de côté (vers X) quelle que soit la direction : queue vers l'arrière, dressée ou pendante
		local axe = n.dir:Cross(Vector3.xAxis)
		n.axe = if axe.Magnitude > 0.3 then axe.Unit else Vector3.yAxis
	end
	return premiers
end

type Groupe = { sorte: string, cote: number, signe: number, avant: boolean, boite: Boite, pieces: { number } }
type Crane = { boite: Boite, centre: Vector3, pieces: { number }, noeud: Noeud? }

-- Range chaque pièce dans une articulation. `offsets` : place de chaque pièce par rapport au pivot du modèle.
function Gestes.reconnaitre(parts: { BasePart }, places: { [BasePart]: CFrame }, hauteur: number, espece: string): Rig
	local rig: Rig = {
		noeuds = {},
		membre = table.create(#parts, false),
		lenteur = math.clamp((hauteur / Config.HAUTEUR_REFERENCE) ^ 0.35, 0.8, 2),
		temps = math.random() * 100,
		phaseQueue = math.random() * 6,
		remue = 0.4,
		remueCible = 0.4,
		remueProchain = 0,
		cligne = 0,
		cligneProchain = math.random() * Config.CLIGNE_MAX,
		cri = 0,
		possibles = {},
		geste = nil,
		gesteTemps = 0,
		gesteDuree = 1,
		cadenceAiles = Config.AILES_CADENCE[espece],
	}
	local offsets: { CFrame } = table.create(#parts)
	local boites: { Boite } = table.create(#parts)
	local noms: { string } = table.create(#parts) -- nom sans numéro ni suffixe d'arrondi
	local mots: { string } = table.create(#parts)
	local restes: { string } = table.create(#parts)
	local corps = Vector3.zero
	local boiteCorps: Boite? = nil
	local present: { [string]: boolean } = {}
	for i, p in parts do
		local nom = p.Name:gsub("_[XZR]$", ""):gsub("%d+$", "")
		local mot = nom:match("^%u%l*") or ""
		noms[i], mots[i], restes[i] = nom, mot, nom:sub(#mot + 1)
		offsets[i] = places[p]
		boites[i] = boiteDe(offsets[i], p.Size)
		present[mot] = true
		if nom == "Corps" then
			corps = offsets[i].Position
			boiteCorps = unir(boiteCorps, boites[i])
		end
	end
	local demiCorps = if boiteCorps then (boiteCorps.hi.X - boiteCorps.lo.X) / 2 else 0

	local groupes: { [string]: Groupe } = {}
	local place: { [number]: Groupe } = {}
	local ajouts: { [number]: boolean } = {} -- pièces posées sur un membre, d'après leur place
	local function ranger(i: number, cle: string, sorte: string, cote: number, signe: number, avant: boolean)
		local g = groupes[cle]
		if g then
			g.boite = unir(g.boite, boites[i])
		else
			g = { sorte = sorte, cote = cote, signe = signe, avant = avant, boite = boites[i], pieces = {} }
			groupes[cle] = g
		end
		table.insert(g.pieces, i)
		place[i] = g
	end

	-- 1. D'après le nom : pattes Av / Ar, bras, queue, ailes, tentacules, yeux au bout d'une tige. Les pattes au nom
	-- sans Av / Ar (« PatteG », « GenouD ») sont mises de côté.
	local ambigus: { [number]: number } = {}
	for i in parts do
		local mot, reste = mots[i], restes[i]
		local cote = if offsets[i].Position.X < corps.X then 1 else -1
		if (mot == "Bras" or mot == "Tentacule") and reste:match("^%d") then
			ranger(i, "tentacule" .. reste:match("^%d+"), "tentacule", 0, 0, false)
		elseif QUEUES[mot] or (AILES[mot] and reste:find("Queue")) then
			ranger(i, "queue", "queue", 0, 0, false)
		elseif present.Ocelle and not reste:find("Aigrette") and (mot == "Ocelle" or noms[i]:match("^PlumeB?$")) then
			ranger(i, "roue", "roue", 0, 0, false)
		elseif present.Membrane and not present.Main and (mot == "Bras" or mot == "Doigt") then
			ranger(i, "aile" .. cote, "aile", cote, 0, false) -- chauve-souris : le bras porte la membrane
		elseif MEMBRES[mot] then
			local pos = reste:match("^A[vr]")
			local lettre = reste:sub(if pos then 3 else 1):gsub("^Pied", ""):match("^[GD]")
			if lettre then
				cote = if lettre == "G" then 1 else -1
			end
			if pos then
				ranger(i, pos .. cote, "patte", cote, if pos == "Av" then cote else -cote, pos == "Av")
			elseif BRAS[mot] then
				ranger(i, "Br" .. cote, "patte", cote, cote, true)
			else
				ambigus[i] = cote
			end
		elseif
			(AILES[mot] and reste:find("[GD]") and not reste:find("^Tete"))
			or (mot == "Tache" and reste:find("^Aile"))
		then
			local sorte = if mot == "Nageoire" then "nageoire" else "aile"
			ranger(i, sorte .. (reste:match("A[vr]") or "") .. cote, sorte, cote, 0, reste:find("Av") ~= nil)
		elseif present.Pedoncule and (mot == "Pedoncule" or mot == "Globe" or YEUX[mot]) then
			ranger(i, "tige" .. cote, "antenne", cote, 0, false)
		end
	end
	-- Les pinces suivent le bras qui les porte
	for i in parts do
		if mots[i] == "Pince" and not place[i] then
			local cote = if offsets[i].Position.X < corps.X then 1 else -1
			if groupes["Br" .. cote] then
				ranger(i, "Br" .. cote, "patte", cote, cote, true)
			end
		end
	end

	-- Une main au nom sans Av (« MainG ») rejoint la patte avant qu'elle touche
	for _, cote in { 1, -1 } do
		local main, patte = groupes["Br" .. cote], groupes["Av" .. cote]
		if main and patte and ecart(main.boite, patte.boite) <= 0 then
			groupes["Br" .. cote] = nil
			for _, i in main.pieces do
				ranger(i, "Av" .. cote, "patte", cote, cote, true)
			end
		end
	end

	-- 2. Têtes : blocs « Tete » (ou « TeteG », « TeteD »… pour plusieurs têtes, « Crane » pour les crocodiles) ; ceux qui
	-- se touchent font une seule tête. Chaque tête prend les pièces de tête autour d'elle (par le nom) et les petites
	-- pièces collées à elle.
	local cranes: { Crane } = {}
	for i in parts do
		if noms[i]:match("^Tete[GCD]?$") or noms[i] == "Crane" and not present.Tete then
			local touche: Crane? = nil
			for k = #cranes, 1, -1 do
				local c = cranes[k]
				if ecart(c.boite, boites[i]) <= 0 then
					if touche then
						touche.boite = unir(touche.boite, c.boite)
						table.remove(cranes, k)
					else
						c.boite = unir(c.boite, boites[i])
						touche = c
					end
				end
			end
			if not touche then
				table.insert(cranes, { boite = boites[i], centre = Vector3.zero, pieces = {} })
			end
		end
	end
	for _, c in cranes do
		c.centre = (c.boite.lo + c.boite.hi) / 2
	end
	local tetePiece: { [number]: Crane } = {}
	for i, p in parts do
		if place[i] or ambigus[i] or TRONC[mots[i]] then
			continue
		end
		local c, s = offsets[i].Position, p.Size
		local meilleur, distance = nil, math.huge
		for _, crane in cranes do
			local t = crane.boite.hi - crane.boite.lo
			local d = (c - crane.centre).Magnitude
			if
				d < distance
				and (
					(mots[i] == "Trompe" and #cranes == 1) -- une trompe dépasse loin de la tête
					or (TETE[mots[i]] and dedans(c, crane.boite, t * 1.5, t * 1.5))
					or (
						plusGrand(s) <= plusGrand(t) * 1.5
						and dedans(
							c,
							crane.boite,
							Vector3.new(t.X * 0.5, t.Y * 0.3, t.Z),
							Vector3.new(t.X * 0.5, t.Y * 0.8, t.Z * 0.3)
						)
					)
				)
			then
				meilleur, distance = crane, d
			end
		end
		if meilleur then
			tetePiece[i] = meilleur
			table.insert(meilleur.pieces, i)
		end
	end

	-- Le point est plus près d'une pièce du membre que du corps (une queue enroulée au-dessus du dos a une grande boîte)
	local function plusPresDuMembre(c: Vector3, g: Groupe): boolean
		if not boiteCorps then
			return true
		end
		local auCorps = (c:Max(boiteCorps.lo):Min(boiteCorps.hi) - c).Magnitude
		for _, i in g.pieces do
			if (c:Max(boites[i].lo):Min(boites[i].hi) - c).Magnitude <= auCorps then
				return true
			end
		end
		return false
	end

	-- 3. Les petites pièces posées dans une patte, la queue ou une aile la suivent (rayures, pompons, taches)
	for i in parts do
		if not place[i] and not tetePiece[i] and not TRONC[mots[i]] then
			local c = offsets[i].Position
			local t = boites[i].hi - boites[i].lo
			local dehors = math.abs(c.X - corps.X) > demiCorps
			for _, g in groupes do
				local gt = g.boite.hi - g.boite.lo
				local suit = g.sorte == "patte"
					or g.sorte == "queue"
					or g.sorte == "tentacule"
					or (g.sorte == "aile" and dehors)
				if
					suit
					and plusGrand(t) <= plusGrand(gt)
					and dedans(c, g.boite, gt * 0.15, gt * 0.15)
					and plusPresDuMembre(c, g)
				then
					place[i] = g
					ajouts[i] = true
					table.insert(g.pieces, i)
					ambigus[i] = nil
					break
				end
			end
		end
	end

	-- 4. Pattes au nom ambigu : jointes à la patte Av / Ar du même côté qu'elles chevauchent d'avant en arrière
	-- (cuisse, hanche) ; les autres forment, de chaque côté, une patte par bloc continu d'avant en arrière. D'une
	-- patte à la suivante, le pas s'inverse : marche en diagonale à quatre pattes, en trépied à six.
	local figees: { [string]: Boite } = {}
	for _, cote in { 1, -1 } do
		-- grenouille : des pattes avant nommées, et des cuisses qui sont les pattes arrière
		if groupes["Av" .. cote] and not groupes["Ar" .. cote] then
			local cuisse = false
			for i, c in ambigus do
				cuisse = cuisse or (c == cote and mots[i] == "Cuisse")
			end
			if cuisse then
				for i, c in table.clone(ambigus) do
					if c == cote then
						ranger(i, "Ar" .. cote, "patte", cote, -cote, false)
						ambigus[i] = nil
					end
				end
			end
		end
		for _, pos in { "Av", "Ar" } do
			local g = groupes[pos .. cote]
			if g then
				figees[pos .. cote] = g.boite
			end
		end
	end
	for i, cote in ambigus do
		local b = boites[i]
		local meilleur, recouvre = nil, 0
		for _, pos in { "Av", "Ar" } do
			local g = groupes[pos .. cote]
			local f = figees[pos .. cote]
			local r = if f then math.min(b.hi.Z, f.hi.Z) - math.max(b.lo.Z, f.lo.Z) else 0
			if g and r > recouvre then
				meilleur, recouvre = g, r
			end
		end
		if meilleur then
			place[i] = meilleur
			table.insert(meilleur.pieces, i)
			meilleur.boite = unir(meilleur.boite, b)
			ambigus[i] = nil
		end
	end
	for _, cote in { 1, -1 } do
		local liste = {}
		for i, c in ambigus do
			if c == cote then
				table.insert(liste, i)
			end
		end
		table.sort(liste, function(x, y)
			return boites[x].lo.Z < boites[y].lo.Z
		end)
		local k, fin = 0, -math.huge
		for _, i in liste do
			if boites[i].lo.Z > fin then
				k += 1
			end
			fin = math.max(fin, boites[i].hi.Z)
			ranger(i, "?" .. cote .. "_" .. k, "patte", cote, cote * (-1) ^ k, false)
		end
	end

	-- 5. Articulations de la tête : oreilles, trompe, antennes, yeux, mâchoire, pièces souples
	local eventail = present.Trompe
	for rangTete, crane in cranes do
		local noeud = nouveau(rig, "tete", nil, corps:Max(crane.boite.lo):Min(crane.boite.hi), 0)
		noeud.decal = rangTete - 1
		crane.noeud = noeud
		local sous: { [string]: { number } } = {}
		local sousBoite: { [string]: Boite } = {}
		local libres = {}
		local function mettre(cle: string, i: number)
			sous[cle] = sous[cle] or {}
			table.insert(sous[cle], i)
			sousBoite[cle] = unir(sousBoite[cle], boites[i])
		end
		for _, i in crane.pieces do
			rig.membre[i] = noeud
			local mot, reste = mots[i], restes[i]
			local cote = if offsets[i].Position.X < crane.centre.X then 1 else -1
			if mot == "Oreille" or mot == "Pinceau" then
				mettre("oreille" .. cote, i)
			elseif mot == "Trompe" then
				-- goyave, jet d'eau : au bout de la trompe, sans en faire des tronçons
				if reste ~= "" then
					ajouts[i] = true
				end
				mettre("trompe0", i)
			elseif mot == "Antenne" then
				mettre("antenne" .. cote, i)
			elseif YEUX[mot] then
				mettre("oeil" .. cote, i)
			elseif (mot == "Machoire" or mot == "Bec" or mot == "Dent") and reste:find("^Bas") then
				mettre("machoire0", i)
			elseif MOUS[mot] then
				local c = if reste:find("[GD]") then cote else 0
				mettre("mou" .. mot .. c, i)
			elseif not TETE[mot] then
				table.insert(libres, i)
			end
		end
		-- Ce qui est posé dans une oreille ou tenu par la trompe la suit
		for _, i in libres do
			for cle, b in sousBoite do
				local t = b.hi - b.lo
				if
					(cle:find("^oreille") or cle:find("^trompe"))
					and plusGrand(boites[i].hi - boites[i].lo) < plusGrand(t)
					and dedans(offsets[i].Position, b, t * 0.05, t * 0.05)
				then
					table.insert(sous[cle], i)
					ajouts[i] = true
					break
				end
			end
		end
		for cle, pieces in sous do
			local genre = cle:match("^%l+") :: string
			local cote = tonumber(cle:match("%-?%d+$")) or 0
			local b = sousBoite[cle]
			if genre == "oreille" then
				for _, n in chaine(rig, "oreille", pieces, boites, offsets, ajouts, crane.centre, 2, noeud, cote) do
					n.variante = if eventail then "eventail" else ""
				end
			elseif genre == "trompe" then
				chaine(rig, "trompe", pieces, boites, offsets, ajouts, crane.centre, 4, noeud, 0)
			elseif genre == "antenne" then
				chaine(rig, "antenne", pieces, boites, offsets, ajouts, crane.centre, 2, noeud, cote)
			elseif genre == "oeil" then
				-- Paupière fermée : l'œil rentre dans la tête, de son épaisseur
				local t = b.hi - b.lo
				local n = nouveau(rig, "oeil", noeud, Vector3.zero, cote)
				n.dir = if t.X <= t.Z then Vector3.new(cote * t.X, 0, 0) else Vector3.new(0, 0, t.Z)
				n.dir *= 1.1
				for _, i in pieces do
					rig.membre[i] = n
				end
			else
				local pivot = if genre == "machoire"
					then Vector3.new((b.lo.X + b.hi.X) / 2, b.hi.Y, b.hi.Z)
					else crane.centre:Max(b.lo):Min(b.hi)
				local n = nouveau(rig, genre, noeud, pivot, cote)
				for _, i in pieces do
					rig.membre[i] = n
				end
			end
		end
	end

	-- 6. Pattes, queue, ailes, tentacules, tiges
	local quadrupede = groupes.Av1 and groupes["Av-1"] and groupes.Ar1 and groupes["Ar-1"]
	local ailes, queue = false, false
	for cle, g in groupes do
		local b = g.boite
		if g.sorte == "patte" then
			-- haut de la patte : celui des pièces qui touchent le corps (ni pince levée, ni objet tenu)
			local haut: Boite? = nil
			for _, i in g.pieces do
				if boiteCorps and not ajouts[i] and ecart(boites[i], boiteCorps) <= 0 then
					haut = unir(haut, boites[i])
				end
			end
			local h = haut or b
			local pivot = Vector3.new((h.lo.X + h.hi.X) / 2, h.hi.Y, (h.lo.Z + h.hi.Z) / 2)
			local n = nouveau(rig, "patte", nil, pivot, g.cote)
			-- des pinces levées se balancent peu, sinon elles passent devant les yeux
			n.signe = if present.Pince and cle:sub(1, 2) == "Br" then g.signe * 0.35 else g.signe
			n.avant = if cle:sub(1, 1) == "?" then pivot.Z < corps.Z else g.avant
			for _, i in g.pieces do
				rig.membre[i] = n
			end
		elseif g.sorte == "queue" then
			local premiers =
				chaine(rig, "queue", g.pieces, boites, offsets, ajouts, corps, Config.QUEUE_TRONCONS, nil, 0)
			if plusGrand(b.hi - b.lo) < Config.QUEUE_COURTE * hauteur then
				for _, n in rig.noeuds do
					if n.sorte == "queue" then
						n.variante = "courte"
					end
				end
			elseif #premiers > 0 then
				queue = true
			end
		elseif g.sorte == "roue" then
			local n = nouveau(rig, "roue", nil, corps:Max(b.lo):Min(b.hi), 0)
			for _, i in g.pieces do
				rig.membre[i] = n
			end
			queue = true
		elseif g.sorte == "aile" then
			ailes = true
			if b.hi.X - b.lo.X < Config.AILE_REPLIEE * math.max(b.hi.Y - b.lo.Y, b.hi.Z - b.lo.Z) then
				-- aile repliée sur le flanc : elle s'ouvre autour de l'épaule, en haut
				local epaule = b.hi.Y - 0.1 * (b.hi.Y - b.lo.Y)
				if boiteCorps then
					epaule = math.min(epaule, boiteCorps.hi.Y)
				end
				local interieur = if g.cote == 1 then b.hi.X else b.lo.X
				local n = nouveau(rig, "aile", nil, Vector3.new(interieur, epaule, corps.Z), g.cote)
				n.variante = "repliee"
				for _, i in g.pieces do
					rig.membre[i] = n
				end
			else
				for _, n in chaine(rig, "aile", g.pieces, boites, offsets, ajouts, corps, 2, nil, g.cote) do
					n.avant = g.avant
				end
			end
		elseif g.sorte == "nageoire" then
			local n = nouveau(rig, "nageoire", nil, corps:Max(b.lo):Min(b.hi), g.cote)
			n.avant = g.avant
			for _, i in g.pieces do
				rig.membre[i] = n
			end
		elseif g.sorte == "tentacule" then
			local numero = tonumber(cle:match("%d+$")) or 0
			local avant = #rig.noeuds
			chaine(rig, "tentacule", g.pieces, boites, offsets, ajouts, corps, 4, nil, 0)
			for k = avant + 1, #rig.noeuds do
				local n = rig.noeuds[k]
				n.decal = numero * 0.8
				-- de haut en bas, quelle que soit la direction du tentacule
				local axe = n.dir:Cross(Vector3.yAxis)
				n.axe = if axe.Magnitude > 0.2 then axe.Unit else Vector3.xAxis
			end
		else
			local parent: Noeud? = if cranes[1] then cranes[1].noeud else nil
			chaine(
				rig,
				"antenne",
				g.pieces,
				boites,
				offsets,
				ajouts,
				if cranes[1] then cranes[1].centre else corps,
				1,
				parent,
				g.cote
			)
		end
	end

	table.insert(rig.possibles, "ebroue")
	if quadrupede then
		table.insert(rig.possibles, "etire")
		table.insert(rig.possibles, "gratte")
	end
	if ailes then
		table.insert(rig.possibles, "ailes")
		table.insert(rig.possibles, "ailes")
	end
	if queue then
		table.insert(rig.possibles, "queue")
	end
	return rig
end

---------------------------------------------------------------- Mouvement

-- Lance un geste de pause au hasard (ou `nom`) ; rend sa durée en secondes
function Gestes.geste(rig: Rig, nom: string?): number
	local choix = nom or rig.possibles[math.random(#rig.possibles)]
	rig.geste = choix
	rig.gesteTemps = 0
	rig.gesteDuree = (Config.GESTES_DUREE[choix] or 1) * rig.lenteur
	return rig.gesteDuree
end

-- Ouvre la gueule ou le bec le temps d'un cri
function Gestes.crier(rig: Rig)
	rig.cri = Config.CRI_DUREE
end

local function rad(x: number): number
	return math.rad(x)
end

-- Calcule le mouvement de chaque articulation ; rend le tangage et le roulis que le geste en cours ajoute au corps
function Gestes.bouger(rig: Rig, s: Signaux): (number, number)
	local dt = s.dt
	local lent = rig.lenteur
	rig.temps += dt / lent
	local t = rig.temps
	local tour = 2 * math.pi
	local frac = s.bond % 1
	local elan, etire = s.elan, s.etire

	-- Geste de pause en cours : force de 0 à 1 et retour
	local ebroue, etirement, gratte, gAiles, gQueue = 0, 0, 0, 0, 0
	local secousse, coup = 0, 0
	if rig.geste then
		rig.gesteTemps += dt
		local x = rig.gesteTemps / rig.gesteDuree
		if x >= 1 or not s.pause then
			rig.geste = nil
		else
			local force = math.min(1, math.sin(math.pi * x) * 1.6)
			if rig.geste == "ebroue" then
				ebroue = force
				secousse = force * math.sin(rig.gesteTemps / lent * tour * Config.EBROUE_VITESSE)
			elseif rig.geste == "etire" then
				etirement = force
			elseif rig.geste == "gratte" then
				gratte = force
				coup = force * math.sin(x * tour * 3)
			elseif rig.geste == "ailes" then
				gAiles = force
			else
				gQueue = force
			end
		end
	end

	-- Queue : vigueur qui change de temps en temps, rythme continu (pas de saut quand la vitesse change)
	rig.remueProchain -= dt
	if rig.remueProchain <= 0 then
		rig.remueProchain = 1.5 + math.random() * 3
		rig.remueCible = 0.25 + math.random() * 0.75
	end
	local cible = math.max(if elan > 0.5 then 0.8 else rig.remueCible, etire * 1.3, gQueue * 1.5, ebroue)
	rig.remue += (cible - rig.remue) * math.min(1, dt * 3)
	rig.phaseQueue += dt * tour * Config.QUEUE_VITESSE * (1 + elan + 2 * etire + 2 * gQueue) / lent
	local trainee = math.clamp(-s.virage * Config.QUEUE_VIRAGE, -0.5, 0.5)

	-- Ailes
	local bat = math.max(etire, gAiles)
	local phaseAile = t * tour * Config.AILES_VITESSE
	local leve = 0.25 * elan * math.sin(math.pi * frac)
	local cadence = rig.cadenceAiles or Config.AILES_REPOS_VITESSE
	local ampleur = if rig.cadenceAiles then Config.AILES_CADENCE_ANGLE else Config.AILES_REPOS

	-- Yeux
	rig.cligneProchain -= dt
	if rig.cligneProchain <= 0 then
		rig.cligne = Config.CLIGNE_DUREE
		-- parfois deux clignements de suite
		rig.cligneProchain = if math.random() < 0.2
			then Config.CLIGNE_DUREE * 2.2
			else Config.CLIGNE_MIN + math.random() * (Config.CLIGNE_MAX - Config.CLIGNE_MIN)
	end
	rig.cligne = math.max(0, rig.cligne - dt)
	local ferme = rig.cligne > 0 or ebroue > 0.5 or etirement > 0.6

	-- Gueule
	rig.cri = math.max(0, rig.cri - dt)
	local ouvre = 0
	if rig.cri > 0 then
		ouvre = math.sin(math.pi * rig.cri / Config.CRI_DUREE) * (0.75 + 0.25 * math.sin(rig.cri * 30))
	end

	local rebond = math.sin(tour * frac) * elan -- + en montant, - en retombant
	local pas = rad(Config.PATTES) * elan * math.sin(math.pi * s.bond)
	local tendu = rad(Config.PATTES_ETIRE) * etire

	for _, n in rig.noeuds do
		local sorte = n.sorte
		local rot: CFrame
		if sorte == "patte" then
			local angle = n.signe * pas + (if n.avant then tendu else -tendu)
			if etirement > 0 then
				-- pattes avant loin devant, pattes arrière qui restent droites
				angle += etirement * rad(if n.avant then 38 else Config.ETIRE)
			elseif gratte > 0 and n.avant and n.cote == 1 then
				angle += gratte * rad(12) + coup * rad(Config.GRATTE)
			end
			rot = CFrame.Angles(angle, 0, 0)
		elseif sorte == "tete" then
			-- plusieurs têtes : chacune regarde un peu ailleurs
			local ailleurs = if n.decal > 0 then rad(12) * math.sin(t * 0.9 + n.decal * 2.1) else 0
			local pitch = s.tetePitch
				+ rad(Config.TETE_HOCHE) * rebond
				+ rad(10) * ouvre
				+ rad(14) * etirement
				- rad(14) * gratte
			rot = CFrame.Angles(0, s.teteYaw + ailleurs, 0) * CFrame.Angles(pitch, 0, s.teteRoulis + rad(10) * secousse)
		elseif sorte == "queue" then
			if n.variante == "courte" then
				-- petite queue : frétille par moments
				local force = math.clamp((rig.remue - 0.6) * 3, 0, 1)
				rot = CFrame.fromAxisAngle(n.axe, rad(Config.QUEUE_FRETILLE) * force * math.sin(t * tour * 4.5))
			else
				local k, nb = n.rang, n.nombre
				local poids = if nb > 1 then (0.7 + 0.6 * k / (nb - 1)) / nb else 0.55
				local cote = rad(Config.QUEUE)
					* rig.remue
					* math.sin(rig.phaseQueue + n.decal - k * Config.QUEUE_RETARD)
				local haut = rad(Config.QUEUE_REBOND) * math.sin(tour * frac - k * 0.5) * elan
					+ rad(5) * math.sin(t * 1.3 + n.decal - k * 0.6)
				if n.dir.Y < -0.5 then
					haut = -math.abs(haut) -- queue pendante : se soulève vers l'arrière, jamais dans les pattes
				end
				rot = CFrame.fromAxisAngle(n.axe, (cote + trainee) * poids) * CFrame.Angles(haut * poids, 0, 0)
			end
		elseif sorte == "aile" then
			local angle
			if n.variante == "repliee" then
				angle = rad(Config.AILES) * (bat * (0.6 + 0.4 * math.sin(phaseAile)) + leve)
					+ rad(12) * math.abs(secousse)
					+ rad(1.5) * (1 + math.sin(t * 2.4))
			else
				local retard = n.rang * 0.9 + (if n.avant then 0.6 else 0)
				local part = if n.rang == 0 then 1 else 0.6
				-- une aile déjà levée au repos bat surtout vers le bas
				angle = part
					* (
						rad(Config.AILES)
							* (bat * (math.sin(phaseAile - retard) - 0.9 * math.max(0, n.dir.Y)) + leve)
						+ rad(ampleur) * (1 - bat) * math.sin(t * tour * cadence - retard)
						+ rad(8) * secousse
					)
			end
			rot = CFrame.Angles(0, 0, -n.cote * angle)
		elseif sorte == "nageoire" then
			local angle = rad(Config.AILES) * (bat * (0.5 + 0.5 * math.sin(phaseAile)) + leve)
				+ rad(Config.NAGEOIRES) * (1 + math.sin(t * 2.6 + (if n.avant then 0 else 1.5)))
			rot = CFrame.Angles(0, 0, -n.cote * angle)
		elseif sorte == "oreille" then
			if n.variante == "eventail" then
				-- éléphant : les grandes oreilles s'éventent, bord arrière vers l'extérieur
				local angle = rad(Config.OREILLES_EVENTAIL) * (0.5 + 0.5 * math.sin(t * 2.2))
					+ rad(12) * math.abs(secousse)
				rot = CFrame.Angles(0, -n.cote * angle * (if n.rang == 0 then 1 else 0.4), 0)
			else
				n.prochain -= dt
				if n.prochain <= 0 and n.rang == 0 then
					n.prochain = Config.OREILLES_TIC_MIN
						+ math.random() * (Config.OREILLES_TIC_MAX - Config.OREILLES_TIC_MIN)
					n.tic = Config.OREILLES_TIC_DUREE
				end
				n.tic = math.max(0, n.tic - dt)
				local tic = math.abs(math.sin(tour * n.tic / Config.OREILLES_TIC_DUREE))
				-- vers l'extérieur : le signe dépend du sens de l'oreille (dressée ou tombante)
				local sens = n.cote * (if n.dir.Y < -0.3 then -1 else 1)
				local arriere = rad(Config.OREILLES) * (rebond + 0.8 * etire + 0.8 * etirement) * (1 + 0.5 * n.rang)
				rot = CFrame.Angles(
					arriere,
					0,
					sens * (rad(Config.OREILLES_TIC) * tic + rad(14) * math.abs(secousse)) + rad(8) * secousse
				)
			end
		elseif sorte == "trompe" then
			local k = n.rang
			local poids = (0.6 + 0.5 * k) / n.nombre
			rot = CFrame.Angles(
				rad(Config.TROMPE) * poids * (0.4 + math.sin(t * 1.5 - k * 0.8)) + rad(40) * poids * ouvre,
				0,
				rad(Config.TROMPE) * poids * (math.sin(t * 1.1 - k * 0.7) + 1.2 * secousse)
			)
		elseif sorte == "tentacule" then
			local k = n.rang
			local poids = (0.5 + 0.6 * k) / n.nombre
			local angle = rad(Config.TENTACULES) * poids * (math.sin(t * 2 + n.decal - k * 0.9) - 1.2 * rebond - etire)
			rot = CFrame.fromAxisAngle(n.axe, angle)
		elseif sorte == "antenne" then
			rot = CFrame.Angles(
				rad(Config.ANTENNES) * (math.sin(t * 2.7 + n.cote) + 1.2 * rebond + etire),
				0,
				rad(Config.ANTENNES) * (0.7 * math.sin(t * 3.4 + n.cote * 1.7) + secousse)
			)
		elseif sorte == "mou" then
			rot = CFrame.Angles(
				rad(Config.MOUS) * (rebond + 0.35 * math.sin(t * 2.1) + etire),
				0,
				rad(Config.MOUS) * 1.2 * secousse
			)
		elseif sorte == "roue" then
			-- roue du paon : se balance et frémit
			rot = CFrame.Angles(
				rad(4) * math.sin(t * 1.4) + rad(6) * rebond,
				0,
				rad(3) * math.sin(t * 0.9) + rad(1.5) * gQueue * math.sin(t * 40) + rad(4) * secousse
			)
		elseif sorte == "machoire" then
			rot = CFrame.Angles(-rad(Config.GUEULE) * math.max(ouvre, 0.6 * etirement), 0, 0)
		else -- œil
			rot = if ferme then CFrame.new(n.dir) else CFrame.identity
		end
		local cf = CFrame.new(n.pivot) * rot * CFrame.new(-n.pivot)
		n.cf = if n.parent then n.parent.cf * cf else cf
	end
	return -rad(Config.ETIRE) * etirement, rad(Config.EBROUE) * secousse
end

return Gestes
