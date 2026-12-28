--!nocheck
-- Décor des faces des murs du couloir (H-050, 2026-12-28, P3, demande de Mathieu : « sur les côtés le long de la map,
-- des cascades, petites décorations… pour embellir, mais pas trop gros pour ne pas saturer le jeu »).
-- Les corniches et les sommets ont déjà leur décor (99_placement.luau) ; ici, on habille les grandes faces nues :
--   Cascade      : chute du sommet sur la corniche, ruisseau sur la corniche, chute jusqu'au sol, bassins en bas.
--                  Matière du biome : eau, sable, glace figée, lave, eau du marais, lumière, poussière d'étoiles.
--   Liane        : lierre, racines, mousse, stalactites de glace ou de cristal, pendus au bord de la corniche
--                  ou du sommet.
--   Grotte       : ouverture sombre au pied du mur, parfois deux yeux qui brillent ; porte au Royaume des géants,
--                  sas sur la Lune, portail dans la Galaxie.
--   Incrustation : rochers, fleurs, champignons en console, fossiles, strates, glace, cristaux, veines de lave,
--                  bonbons, éclairs, torches, cratères, étoiles, posés contre la face.
--   Oiseaux      : un vol de trois oiseaux qui tourne au-dessus du couloir, dans les biomes où il y en a.
-- Ce qui bouge passe par le tag DecorAnime, déjà lu par le joueur (Controleurs/DecorAnime, Config/Decor) :
-- filets d'eau qui descendent (Navette), yeux et flammes (Pulsation), lucioles (Flottement), oiseaux (Rotation).
-- Aucun code nouveau.
--
-- Budget : au plus ~200 pièces par zone (environ 5 % de la map). Pièces sans collision, sans requête ni contact,
-- sans ombre pour les fines, les transparentes et les lumineuses.
--
-- Après 00_outils.luau, et après 99_placement.luau : les éléments évitent le décor déjà posé (boîtes englobantes).
-- Relancer remplace les dossiers DecorMurs des zones (Map.Couloir.ZoneN.DecorMurs). Relancer 99_placement ne les
-- efface pas, mais ne les évite pas non plus : relancer alors ce fichier.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit).

local D = _G.Decor
assert(D, "Lancer d'abord decor/00_outils.luau")
local E, V, N = D.entre, D.varie, D.nuance
local CollectionService = game:GetService("CollectionService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local map = workspace.Map
local NEON, LISSE, GLACE, SABLE = Enum.Material.Neon, Enum.Material.SmoothPlastic, Enum.Material.Ice, Enum.Material.Sand

-- Réglages du décor (quantité et place, pas d'équilibrage du jeu). Valeurs de la zone 1 (couloir de 80) :
-- ailleurs, la taille des éléments suit la largeur du couloir, comme le reste du décor.
local LARGEUR_ZONE_1 = 80
local R = {
	lianes = 4, -- par mur : moitié sous la corniche, moitié sous le sommet
	incrustations = 3, -- par mur, plus une s'il n'y a pas de lianes, plus une s'il n'y a pas de cascade
	marge = 14, -- distance mini aux bouts du mur
	ecart = 4, -- espace mini entre deux éléments de ce fichier, le long du mur
	essais = 14,
	vitesseChute = 26, -- studs par seconde des filets qui descendent (zone 1)
	echelle = { incrustation = 1.8, grotte = 1.25 }, -- les murs sont hauts : plus petit, on ne les voit pas
	oiseaux = { nombre = 3, rayon = 0.28, hauteur = 0.6, vitesse = 16 }, -- rayon : part de la largeur ; hauteur :
	-- entre la corniche (0) et le sommet (1) ; vitesse : degrés par seconde
}

-- Matières des cascades
local CHUTES = {
	eau = { eau = "#5ac8f0", transp = 0.25, filet = "#c8f0ff", tFilet = 0.25, ecume = "#ffffff", tEcume = 0.1 },
	glaciale = { eau = "#8fd8ff", transp = 0.2, filet = "#ffffff", tFilet = 0.2, ecume = "#ffffff", tEcume = 0.1 },
	marais = { eau = "#6fae8a", transp = 0.3, filet = "#b8e0c0", tFilet = 0.3, ecume = "#d8efd0", tEcume = 0.15 },
	douves = {
		eau = "#4a90c8",
		transp = 0.2,
		filet = "#a8d4f0",
		tFilet = 0.2,
		ecume = "#e8f6ff",
		tEcume = 0.1,
		roche = "#8f8f8f",
	},
	sable = { eau = "#e3c48a", mat = SABLE, filet = "#f5deb0", ecume = "#d9b77a" },
	glace = { -- blanche, filets bleus : sur les murs bleu glace de la Banquise, une glace bleue ne se voit pas
		eau = "#f2fbff",
		transp = 0.05,
		mat = GLACE,
		filet = "#8fd0f0",
		tFilet = 0.1,
		ecume = "#eef9ff",
		fige = true,
	},
	lave = { eau = "#ff6a1a", neon = true, filet = "#ffd23a", ecume = "#ffb03a", roche = "#2a2422" },
	lumiere = {
		eau = "#5ff3ff",
		neon = true,
		transp = 0.45,
		filet = "#e0ffff",
		ecume = "#bffcff",
		tEcume = 0.3,
		roche = "#5a2e8a",
	},
	rose = {
		eau = "#ff7ad9",
		neon = true,
		transp = 0.45,
		filet = "#ffd6f3",
		ecume = "#ffc0ec",
		tEcume = 0.3,
		roche = "#3a5a3a",
	},
	etoiles = {
		eau = "#9b7bff",
		neon = true,
		transp = 0.55,
		filet = "#ffffff",
		ecume = "#d9c8ff",
		tEcume = 0.3,
		roche = "#2a1f4a",
	},
}

-- Oiseaux : corps, ailes, tête, bec (bec long pour le héron)
local OISEAUX = {
	hirondelle = { corps = "#24324a", ailes = "#1b2538", tete = "#24324a", bec = "#e0a030" },
	vautour = { corps = "#4a3a2e", ailes = "#2e241c", tete = "#d9b8a0", bec = "#c8b070", grand = true },
	mouette = { corps = "#f4f4f4", ailes = "#b8c2cc", tete = "#f4f4f4", bec = "#f0c030" },
	perroquet = { corps = "#e02a3a", ailes = "#2a6ae0", tete = "#e02a3a", bec = "#f0e0a0", bout = "#2fae4a" },
	heron = { corps = "#dfe6ea", ailes = "#9aa8b2", tete = "#dfe6ea", bec = "#e0b030", long = true, grand = true },
	aigle = { corps = "#5a3a22", ailes = "#3e2816", tete = "#f2f0e8", bec = "#f0c030", grand = true },
}

-- Biomes : ce que chacun reçoit (absent = rien de ce genre). Les biomes qui ont déjà des cascades ou des lianes sur
-- leurs faces (Jungle, Nuages, Bonbons, Orage, Forêt enchantée, Enfers de lave) n'en reçoivent pas d'autres.
local THEMES = {
	Plaine = {
		chute = "eau",
		liane = "lierre",
		grotte = "terrier",
		yeux = "#ffe14a",
		incrust = { "rochers", "fleurs" },
		oiseau = "hirondelle",
		fleurs = { "#ffe14a", "#ffffff", "#ff8ad0" },
	},
	Desert = {
		chute = "sable",
		liane = "racines",
		grotte = "terrier",
		yeux = "#ffe14a",
		incrust = { "fossile", "rochers" },
		oiseau = "vautour",
	},
	Banquise = {
		chute = "glace",
		liane = "stalactites",
		grotte = "glace",
		yeux = "#8ff0ff",
		incrust = { "glace", "glace", "rochers" },
		oiseau = "mouette",
	},
	Volcan = { chute = "lave", grotte = "lave", incrust = { "veines", "veines", "fossile" } },
	Foret = {
		chute = "eau",
		liane = "lierre",
		grotte = "terrier",
		yeux = "#ffe14a",
		incrust = { "champignons", "rochers" },
		oiseau = "hirondelle",
		mousse = true,
	},
	Savane = {
		chute = "eau",
		liane = "racines",
		grotte = "terrier",
		yeux = "#ffd23a",
		incrust = { "rochers", "fossile" },
		oiseau = "vautour",
	},
	Jungle = {
		liane = "lierre",
		grotte = "terrier",
		yeux = "#b8ff4a",
		incrust = { "fleurs", "champignons" },
		oiseau = "perroquet",
		fleur = "#e02a3a",
		fleurs = { "#e02a3a", "#ff9a1a", "#ff5ab0" },
	},
	Marais = {
		chute = "marais",
		liane = "mousse",
		grotte = "terrier",
		yeux = "#9aff6a",
		incrust = { "champignons" },
		oiseau = "heron",
		champignon = "#b5b07a",
	},
	Canyon = {
		chute = "eau",
		liane = "racines",
		grotte = "terrier",
		yeux = "#ffd23a",
		incrust = { "strates", "fossile" },
		oiseau = "aigle",
	},
	Montagne = {
		chute = "glaciale",
		liane = "stalactites",
		grotte = "terrier",
		yeux = "#ffe14a",
		incrust = { "rochers", "cristaux" },
		oiseau = "aigle",
		cristal = "#9fe3ff",
		glace = "#d8f3ff", -- stalactites bleutées : sur la roche grise, elles se voient
	},
	Nuages = { incrust = { "etincelles" }, oiseau = "mouette" },
	Bonbons = { grotte = "chocolat", incrust = { "bonbons" } },
	Cristaux = {
		chute = "lumiere",
		liane = "cristaux",
		grotte = "cristaux",
		incrust = { "cristaux" },
		cristal = "#b57bff",
	},
	Orage = { grotte = "terrier", yeux = "#fff04a", incrust = { "eclairs" } },
	ForetEnchantee = {
		chute = "rose",
		grotte = "lucioles",
		incrust = { "champignons", "fleurs" },
		lumineux = true,
		champignon = "#ff7ad9",
		fleurs = { "#ff7ad9", "#7af0ff", "#fff07a" },
	},
	RoyaumeGeants = { chute = "douves", liane = "lierre", grotte = "porte", incrust = { "torches" }, vert = "#2f7a35" },
	EnfersLave = { grotte = "lave", incrust = { "veines" } },
	Lune = { grotte = "hublot", incrust = { "crateres" } },
	Planetes = { incrust = { "crateres", "cristaux" }, cristal = "#c27bff" },
	Galaxie = { chute = "etoiles", grotte = "portail", incrust = { "etoiles" } },
}

---------------------------------------------------------------------------------------------------------------------
-- Outils

local anims = {} -- { pièce, Type, Vitesse, Amplitude, AxeRotation } posés une fois l'élément gardé

-- Cube à l'échelle k : tailles et position en unités de la zone 1. y = BAS du cube (comme D.cube).
local function bloc(m, k, sx, sy, sz, x, y, z, couleur, o)
	o = o or {}
	local p = D.cube(m, sx * k, sy * k, sz * k, x * k, y * k, z * k, couleur, o)
	local s = p.Size
	if
		o.ombre == false
		or p.Transparency > 0
		or p.Material == NEON
		or math.min(s.X, s.Y, s.Z) < 0.3
		or math.max(s.X, s.Y, s.Z) < 0.8
	then
		p.CastShadow = false
	end
	return p
end

local function anime(p, typ, vitesse, amplitude, axe)
	table.insert(anims, { p, typ, vitesse, amplitude, axe })
end

local function poserAnims(liste)
	for _, a in liste do
		local p = a[1]
		CollectionService:AddTag(p, "DecorAnime")
		p:SetAttribute("Type", a[2])
		if a[3] then
			p:SetAttribute("Vitesse", a[3])
		end
		if a[4] then
			p:SetAttribute("Amplitude", a[4])
		end
		if a[5] then
			p:SetAttribute("AxeRotation", a[5])
		end
	end
end

local function aabb(p)
	local h = p.Size / 2
	return p.Position - h, p.Position + h
end

local function boite(m)
	local cf, s = m:GetBoundingBox()
	local h = s / 2
	local rx, uy, lz = cf.RightVector, cf.UpVector, cf.LookVector
	local e = Vector3.new(
		math.abs(rx.X) * h.X + math.abs(uy.X) * h.Y + math.abs(lz.X) * h.Z,
		math.abs(rx.Y) * h.X + math.abs(uy.Y) * h.Y + math.abs(lz.Y) * h.Z,
		math.abs(rx.Z) * h.X + math.abs(uy.Z) * h.Y + math.abs(lz.Z) * h.Z
	)
	return cf.Position - e, cf.Position + e
end

local function chevauche(a0, a1, b0, b1)
	return a0.X < b1.X and b0.X < a1.X and a0.Y < b1.Y and b0.Y < a1.Y and a0.Z < b1.Z and b0.Z < a1.Z
end

local function reduite(a0, a1, f)
	local c, h = (a0 + a1) / 2, (a1 - a0) / 2
	h = Vector3.new(h.X * f, h.Y, h.Z * f)
	return c - h, c + h
end

---------------------------------------------------------------------------------------------------------------------
-- Éléments. Repère : origine contre la face du mur, -Z vers le couloir, +Y en haut, X le long du mur.

-- Une chute : origine au bord du haut (o = décalage), tombe de h (unités zone 1)
local function chute(m, r, k, h, st, ox, oy, oz, bassin)
	local L = E(r, 7.5, 10)
	local mat = st.neon and NEON or st.mat or LISSE
	local matFilet = st.neon and NEON or LISSE
	local roche = st.roche
	bloc(m, k, 1.5, 1.5, 1.8, ox - L / 2 - 0.6, oy - 1, oz - 1, V(r, roche, 0.06))
	bloc(m, k, 1.3, 1.2, 1.8, ox + L / 2 + 0.5, oy - 1, oz - 1, V(r, roche, 0.06))
	bloc(m, k, L + 0.4, 0.6, 1.6, ox, oy - 0.6, oz - 0.9, st.eau, { mat = mat, transp = st.transp, ombre = false })
	bloc(m, k, L, h, 0.5, ox, oy - h, oz - 0.85, st.eau, { mat = mat, transp = st.transp, ombre = false })
	for _, fx in { -L * 0.3, L * 0.22 } do
		bloc(
			m,
			k,
			0.3,
			h,
			0.1,
			ox + fx,
			oy - h,
			oz - 1.15,
			st.filet,
			{ mat = matFilet, transp = st.tFilet, ombre = false }
		)
	end
	if not st.fige and h > 8 then
		-- Filets qui descendent : un trait clair va du haut au bas de la chute, puis repart (Navette)
		local amp = (h / 2 - 2.5) * k
		for _, fx in { -L * 0.12, L * 0.36 } do
			local p = bloc(m, k, 0.5, 3.5, 0.12, ox + fx, oy - h / 2 - 1.75, oz - 1.2, st.filet, { mat = matFilet })
			anime(p, "Navette", R.vitesseChute * k / (2 * amp), amp, Vector3.new(0, -1, 0))
		end
	end
	if bassin then
		local y = oy - h
		bloc(m, k, L + 2.4, 0.4, 4, ox, y, oz - 2.2, st.eau, { mat = mat, transp = st.transp, ombre = false })
		bloc(m, k, L + 1, 0.8, 2, ox, y, oz - 1.3, st.ecume, { mat = matFilet, transp = st.tEcume or 0 })
		for _, s in { -1, 1 } do
			bloc(m, k, 1.4, 1, 1.4, ox + s * (L / 2 + 1.6), y, oz - 2.4, V(r, roche, 0.08))
		end
		bloc(m, k, 0.7, 0.7, 0.7, ox + E(r, -L / 3, L / 3), y + 0.5, oz - E(r, 2.2, 3.2), st.ecume, {
			mat = matFilet,
			transp = st.tEcume or 0,
		})
	end
	return L
end

-- Cascade complète : origine au bord de la corniche. hHaut = hauteur de l'étage du haut, d = largeur de la corniche,
-- hBas = de la corniche au sol (unités zone 1). Sans étage du haut (hHaut = nil) : seulement la chute du bas.
local function cascade(r, k, st, hHaut, d, hBas)
	local m = D.modele("Cascade")
	if hHaut then
		local L = chute(m, r, k, hHaut, st, 0, hHaut, d, true)
		-- ruisseau sur la corniche, de la face du haut au bord
		local mat = st.neon and NEON or st.mat or LISSE
		bloc(m, k, L * 0.8, 0.3, d, 0, 0, d / 2, st.eau, { mat = mat, transp = st.transp, ombre = false })
		bloc(m, k, 1, 0.6, 1, -L * 0.5, 0, d * 0.45, V(r, st.roche, 0.08))
		bloc(m, k, 0.8, 0.5, 0.8, L * 0.45, 0, d * 0.3, V(r, st.roche, 0.08))
	end
	chute(m, r, k, hBas, st, 0, 0, 0, true)
	return D.finir(m)
end

-- Liane pendue : origine au bord du haut de la face
local function liane(r, k, genre, th)
	local m = D.modele("Liane")
	if genre == "lierre" then
		local vert = th.vert or "#2f9e3a"
		local n = r:NextInteger(5, 9)
		local x = 0
		for i = 1, n do
			x += E(r, -0.6, 0.6)
			bloc(m, k, E(r, 1.3, 2.1), 1.8, 0.6, x, -i * 1.7, -0.85, V(r, vert, 0.12))
		end
		if th.fleur then
			for _ = 1, 2 do
				bloc(m, k, 0.7, 0.7, 0.5, E(r, -0.8, 0.8), -r:NextInteger(2, n) * 1.7 + 0.6, -1.3, th.fleur)
			end
		end
	elseif genre == "racines" then
		local x, y = 0, 0
		local bois = "#6b4a2e"
		for _ = 1, r:NextInteger(3, 5) do
			local l = E(r, 2, 3.2)
			y -= l * 0.85
			x += E(r, -0.5, 0.5)
			bloc(m, k, 0.55, l, 0.5, x, y, -0.8, V(r, bois, 0.1), { rot = { 0, 0, E(r, -18, 18) } })
		end
		bloc(m, k, 0.35, 2, 0.35, x + E(r, -0.8, 0.8), y - 1.4, -0.8, N(bois, 0.1), { rot = { 0, 0, E(r, -25, 25) } })
	elseif genre == "mousse" then
		local gris = "#7a8a5a"
		local w = E(r, 2.5, 3.5)
		bloc(m, k, w, 0.8, 0.8, 0, -0.8, -0.9, V(r, gris, 0.08))
		for i = 1, 4 do
			local l = E(r, 2.5, 6)
			bloc(m, k, 0.35, l, 0.3, -w / 2 + i * w / 5, -0.8 - l, -0.9, V(r, gris, 0.12))
		end
	elseif genre == "stalactites" or genre == "cristaux" then
		local cristal = genre == "cristaux"
		local couleur = cristal and (th.cristal or "#b57bff") or (th.glace or "#f2fbff")
		local o = cristal and { mat = LISSE } or { mat = GLACE, transp = 0.15 }
		local largeur = 0
		for _ = 1, r:NextInteger(3, 4) do
			local w = E(r, 0.6, 1.3)
			local l = E(r, 2, 4.5) * w + 1
			local x = largeur + w / 2
			largeur += w + E(r, 0.2, 0.6)
			bloc(m, k, w, l, w, x, -l, -1, V(r, couleur, 0.06), o)
			bloc(m, k, w * 0.5, l * 0.4, w * 0.5, x, -l * 1.4, -1, N(couleur, 0.25), cristal and { mat = NEON } or o)
		end
		if not cristal then
			bloc(m, k, largeur + 0.4, 0.6, 1.4, largeur / 2 - 0.2, -0.6, -0.9, "#f4fbff")
		end
		for _, p in m:GetChildren() do
			p.Position -= Vector3.new(largeur * k / 2, 0, 0)
		end
	end
	return D.finir(m)
end

-- Grotte : origine au pied du mur, au niveau du sol
local function grotte(r, k, genre, th, roche)
	local m = D.modele("Grotte")
	local w, h = E(r, 6, 7.5), E(r, 7, 8.5)
	local function cadre(couleur)
		bloc(m, k, 1.6, h + 0.6, 1.8, -w / 2 - 0.6, 0, -0.9, V(r, couleur, 0.06))
		bloc(m, k, 1.6, h + 0.2, 1.8, w / 2 + 0.6, 0, -0.9, V(r, couleur, 0.06))
		bloc(m, k, w + 3, 1.8, 2, 0, h, -1, V(r, couleur, 0.06))
	end
	if genre == "porte" then
		local pierre = "#9a9a9a"
		cadre(pierre)
		bloc(m, k, w + 1.4, 1, 2.4, 0, h + 1.8, -1.2, N(pierre, 0.1))
		bloc(m, k, w, h, 0.5, 0, 0, -0.6, "#7a4a26")
		for _, y in { h * 0.22, h * 0.7 } do
			bloc(m, k, w, 0.45, 0.2, 0, y, -0.95, "#3a3a3a")
		end
		bloc(m, k, 0.6, 0.6, 0.35, w * 0.28, h * 0.45, -1.05, "#d4a017")
		return D.finir(m)
	elseif genre == "hublot" then
		local metal = "#d0d4da"
		cadre(metal)
		bloc(m, k, w, h, 0.5, 0, 0, -0.6, "#9aa0aa")
		bloc(m, k, w * 0.45, w * 0.45, 0.2, 0, h * 0.5, -0.95, "#1a2a4a", { mat = LISSE })
		bloc(m, k, w * 0.9, 0.3, 0.2, 0, h * 0.25, -0.95, N(metal, -0.25))
		local p = bloc(m, k, 1.2, 0.6, 0.6, 0, h + 1.8, -1.2, "#7fd4ff", { mat = NEON })
		anime(p, "Pulsation", 0.5, 0.25)
		return D.finir(m)
	elseif genre == "portail" then
		bloc(m, k, w, h, 0.4, 0, 0, -0.4, "#0a0618")
		local lueur = "#b07bff"
		bloc(m, k, 1, h + 1, 1, -w / 2 - 0.5, 0, -0.8, lueur, { mat = NEON })
		bloc(m, k, 1, h + 1, 1, w / 2 + 0.5, 0, -0.8, lueur, { mat = NEON })
		bloc(m, k, w + 2, 1, 1, 0, h, -0.8, lueur, { mat = NEON })
		local p = bloc(m, k, w * 0.55, h * 0.6, 0.2, 0, h * 0.2, -0.75, "#e0c8ff", { mat = NEON, transp = 0.3 })
		anime(p, "Pulsation", 0.3, 0.12)
		for _ = 1, 2 do
			bloc(m, k, 0.4, 0.4, 0.2, E(r, -w / 3, w / 3), E(r, h * 0.15, h * 0.85), -0.95, "#ffffff", { mat = NEON })
		end
		return D.finir(m)
	end
	local fond, creux, matFond = "#2a2018", "#0f0b08", Enum.Material.Plastic
	if genre == "glace" then
		fond, creux, roche = "#1d3d5c", "#0c1c2e", "#cfefff"
	elseif genre == "lave" then
		fond, creux, matFond = "#a02800", "#ff6a00", NEON
		roche = "#2a2422"
	elseif genre == "chocolat" then
		fond, creux = "#3b1f10", "#1f0f06"
	elseif genre == "cristaux" or genre == "lucioles" then
		fond, creux = "#1b0f2e", "#0a0614"
		if genre == "lucioles" then
			fond, creux = "#0e1f1c", "#061010"
		end
	end
	bloc(m, k, w, h, 0.4, 0, 0, -0.4, fond, { mat = matFond })
	bloc(m, k, w * 0.7, h * 0.75, 0.2, 0, 0, -0.7, creux, { mat = matFond })
	cadre(roche)
	bloc(m, k, E(r, 1.4, 2), E(r, 1, 1.6), 1.6, E(r, -w / 2, w / 2), h + 1.4, -0.9, N(roche, 0.1))
	bloc(m, k, 1.4, 1, 1.4, -w / 2 + 0.6, 0, -2, N(roche, -0.08))
	bloc(m, k, 1, 0.7, 1, w / 2 - 1, 0, -2.4, N(roche, 0.05))
	if genre == "glace" then
		for _, x in { -w / 4, w / 5 } do
			bloc(m, k, 0.6, 1.6, 0.6, x, h - 1.6, -1.5, "#e8f8ff", { mat = GLACE, transp = 0.15 })
		end
	elseif genre == "chocolat" then
		bloc(m, k, w + 3.2, 0.6, 2.2, 0, h + 1.8, -1.1, "#ffd1e8")
		for _, x in { -w / 3, w / 6 } do
			bloc(m, k, 0.8, 1.4, 0.4, x, h + 0.6, -2.1, "#ffd1e8")
		end
	elseif genre == "cristaux" then
		for _, x in { -1.4, 0.2, 1.5 } do
			bloc(m, k, 0.6, E(r, 1.2, 2.2), 0.6, x, 0, -0.95, "#5ff3ff", { mat = NEON, rot = { 0, 0, E(r, -15, 15) } })
		end
	elseif genre == "lucioles" then
		for _ = 1, 4 do
			local p =
				bloc(m, k, 0.35, 0.35, 0.35, E(r, -w / 3, w / 3), E(r, 1, h * 0.8), -1.1, "#d8ff6a", { mat = NEON })
			anime(p, "Flottement", E(r, 0.25, 0.45), 0.7 * k)
		end
	end
	if th.yeux and genre ~= "lave" then
		for _, s in { -1, 1 } do
			local p = bloc(m, k, 0.65, 0.45, 0.2, s * 0.75, h * 0.4, -0.95, th.yeux, { mat = NEON })
			anime(p, "Pulsation", 0.35, 0.3)
		end
	end
	return D.finir(m)
end

-- Incrustation : origine sur la face, au centre de l'élément
local function etoile(m, k, x, y, z, t, couleur)
	bloc(m, k, t, t * 0.3, 0.2, x, y - t * 0.15, z, couleur, { mat = NEON })
	bloc(m, k, t * 0.3, t, 0.2, x, y - t / 2, z, couleur, { mat = NEON })
end

local function incrustation(r, k, genre, th, roche, couleurMur)
	local m = D.modele("Incrustation")
	if genre == "rochers" then
		local base = th.chute == "glace" and "#9aa8b4" or N(roche, 0.05)
		for _ = 1, r:NextInteger(2, 3) do
			local s = E(r, 1.4, 3)
			bloc(m, k, s, s * E(r, 0.6, 1), E(r, 0.8, 1.5), E(r, -2.5, 2.5), E(r, -1.5, 0.5), -0.5, V(r, base, 0.1))
		end
		if th.mousse then
			bloc(m, k, 3, 0.5, 1.6, 0, 0.6, -0.8, V(r, "#3f8a3a", 0.08))
		end
	elseif genre == "fleurs" then
		local o = th.lumineux and { mat = NEON } or nil
		bloc(m, k, E(r, 3, 4), E(r, 1.8, 2.4), 0.6, 0, -1, -0.8, V(r, th.vert or "#3aa845", 0.1))
		for _ = 1, 3 do
			bloc(m, k, 0.8, 0.8, 0.6, E(r, -1.6, 1.6), E(r, -0.8, 1), -1.3, D.choix(r, th.fleurs or { "#ffe14a" }), o)
		end
	elseif genre == "champignons" then
		local c = th.champignon or "#c8873a"
		local o = th.lumineux and { mat = NEON } or nil
		local y = 0
		for _ = 1, r:NextInteger(2, 3) do
			local w = E(r, 1.8, 3)
			bloc(m, k, w, 0.5, E(r, 1.4, 2.2), E(r, -1, 1), y, -0.9, V(r, c, 0.08), o)
			y += E(r, 1.2, 1.8)
		end
	elseif genre == "fossile" then
		local os = "#efe6cf"
		bloc(m, k, 9, 4.5, 0.3, 0, -2.25, -0.4, N(couleurMur, -0.12))
		bloc(m, k, 6, 0.4, 0.3, 0, -0.2, -0.65, os)
		for i = 1, 4 do
			bloc(m, k, 0.3, 2.4 - i * 0.3, 0.3, -2.2 + i * 1.1, -1.2 + i * 0.15, -0.65, os)
		end
		bloc(m, k, 1.4, 1.4, 0.3, 3.6, -0.7, -0.65, os)
		bloc(m, k, 0.4, 0.4, 0.2, 3.8, -0.2, -0.85, "#3a3026")
	elseif genre == "strates" then
		for i = 1, 2 do
			local l = E(r, 20, 35)
			bloc(m, k, l, E(r, 1.5, 3), 0.4, E(r, -6, 6), (i - 1.5) * 6, -0.45, N(couleurMur, i == 1 and 0.18 or -0.15))
		end
	elseif genre == "glace" then
		for _ = 1, 3 do
			local s = E(r, 1.5, 3)
			bloc(m, k, s, s, E(r, 0.8, 1.4), E(r, -2.5, 2.5), E(r, -1.5, 0.5), -0.5, V(r, "#bfe9ff", 0.06), {
				mat = GLACE,
				transp = 0.2,
			})
		end
	elseif genre == "cristaux" then
		local c = th.cristal or "#b57bff"
		for _ = 1, 3 do
			local x = E(r, -1.5, 1.5)
			local l = E(r, 1.8, 3)
			bloc(
				m,
				k,
				0.8,
				l,
				0.8,
				x,
				-l / 2,
				-0.7,
				V(r, c, 0.06),
				{ mat = LISSE, rot = { E(r, -20, 0), 0, E(r, -25, 25) } }
			)
		end
		bloc(m, k, 0.5, 0.5, 0.5, 0, 0.6, -1.1, N(c, 0.4), { mat = NEON })
	elseif genre == "veines" then
		local x, y = E(r, -1, 1), 2
		for _ = 1, 4 do
			local l = E(r, 2.5, 4)
			y -= l * 0.8
			bloc(m, k, 0.5, l, 0.2, x, y, -0.15, "#ff7a1a", { mat = NEON, rot = { 0, 0, E(r, -35, 35) } })
			x += E(r, -1.2, 1.2)
		end
	elseif genre == "bonbons" then
		local couleurs = { "#ff5ab0", "#7ad8ff", "#ffe14a", "#8aff9a", "#ffffff" }
		for _ = 1, 5 do
			bloc(m, k, 0.9, 0.9, 0.5, E(r, -3, 3), E(r, -2, 2), -0.4, D.choix(r, couleurs))
		end
	elseif genre == "etincelles" then
		for _ = 1, 3 do
			etoile(m, k, E(r, -3, 3), E(r, -2, 2), -0.2, E(r, 1, 1.6), "#ffd24a")
		end
	elseif genre == "eclairs" then
		local x, y = 0, 3
		for i = 1, 4 do
			local l = E(r, 2.5, 3.5)
			y -= l * 0.8
			bloc(m, k, 0.6, l, 0.2, x, y, -0.15, "#fff04a", { mat = NEON, rot = { 0, 0, (i % 2 == 0) and 30 or -30 } })
			x += (i % 2 == 0) and -1 or 1
		end
	elseif genre == "torches" then
		bloc(m, k, 0.6, 0.6, 1.6, 0, -0.3, -0.8, "#3a3a3a")
		bloc(m, k, 1.2, 1, 1.2, 0, 0, -1.6, "#4a4a4a")
		local f = bloc(m, k, 0.8, 1.3, 0.8, 0, 1, -1.6, "#ff8a1a", { mat = NEON })
		anime(f, "Pulsation", 1.6, 0.15)
		bloc(m, k, 0.4, 0.9, 0.4, 0, 1.1, -1.6, "#ffe14a", { mat = NEON })
	elseif genre == "crateres" then
		local g = N(couleurMur, -0.1)
		local s = E(r, 3, 4.5)
		bloc(m, k, s, s, 0.25, 0, -s / 2, -0.3, N(g, -0.15))
		bloc(m, k, s + 1, 0.8, 0.8, 0, s / 2, -0.6, N(g, 0.1))
		bloc(m, k, s + 1, 0.8, 0.8, 0, -s / 2 - 0.8, -0.6, N(g, 0.05))
		bloc(m, k, 0.8, s, 0.8, -s / 2 - 0.5, -s / 2, -0.6, N(g, 0.08))
		bloc(m, k, 0.8, s, 0.8, s / 2 + 0.5, -s / 2, -0.6, N(g, 0.08))
	elseif genre == "etoiles" then
		for _ = 1, 3 do
			etoile(m, k, E(r, -3, 3), E(r, -2, 2), -0.2, E(r, 1, 1.8), D.choix(r, { "#ffffff", "#cfe0ff", "#e8d8ff" }))
		end
	end
	return D.finir(m)
end

-- Vol d'oiseaux : pivot au centre du cercle, les oiseaux sur le cercle (rayon rw en studs), regard dans le sens
-- de la Rotation de DecorAnime (+X part vers -Z)
local function oiseaux(r, k, genre, rw)
	local m = D.modele("Oiseaux")
	local o = OISEAUX[genre]
	local t = k * (o.grand and 1.4 or 1)
	for i = 1, R.oiseaux.nombre do
		local a = (i - 1) * 0.45 + E(r, -0.08, 0.08)
		local p = Vector3.new(rw * math.cos(a), E(r, -3, 3) * k, -rw * math.sin(a))
		local cf = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, -math.cos(a)))
		local function b(sx, sy, sz, x, y, z, c, rz)
			local pc = cf * CFrame.new(x * t, y * t, z * t) * CFrame.Angles(0, 0, math.rad(rz or 0))
			local q = D.bloc(m, Vector3.new(sx, sy, sz) * t, pc, c, { ombre = false })
			return q
		end
		b(1.2, 1, 2.4, 0, 0, 0, o.corps)
		b(0.9, 0.9, 0.9, 0, 0.35, -1.5, o.tete)
		b(0.3, 0.3, o.long and 1.4 or 0.6, 0, 0.3, o.long and -2.6 or -2.2, o.bec)
		b(2.8, 0.25, 1.3, -1.9, 0.35, 0, o.ailes, 14)
		b(2.8, 0.25, 1.3, 1.9, 0.35, 0, o.ailes, -14)
		b(0.9, 0.2, 0.9, 0, 0.1, 1.5, o.bout or o.ailes)
	end
	m.PrimaryPart = nil
	m.WorldPivot = CFrame.new()
	return m
end

---------------------------------------------------------------------------------------------------------------------
-- Murs d'une zone : pour chaque côté à deux étages, ses faces, sa corniche, son sommet

local function lireZone(zone)
	local z0, z1 = math.huge, -math.huge
	for _, p in zone.Sol:GetChildren() do
		if p:IsA("BasePart") then
			local a0, a1 = aabb(p)
			z0, z1 = math.min(z0, a0.Z), math.max(z1, a1.Z)
		end
	end
	local zc = (z0 + z1) / 2
	local cotes = {}
	for _, nom in { "MurGauche", "MurDroit" } do
		local M = zone.Murs
		local bas, basH = M:FindFirstChild(nom .. "Bas"), M:FindFirstChild(nom .. "BasHerbe")
		local haut, hautH = M:FindFirstChild(nom .. "Haut"), M:FindFirstChild(nom .. "HautHerbe")
		if bas and basH and haut and hautH then
			local b0, b1 = aabb(bas)
			local h0, h1 = aabb(haut)
			local sens = (bas.Position.Z < zc) and 1 or -1
			local _, c1 = aabb(basH)
			local _, s1 = aabb(hautH)
			table.insert(cotes, {
				nom = nom,
				normale = Vector3.new(0, 0, sens),
				faceBas = sens == 1 and b1.Z or b0.Z,
				faceHaut = sens == 1 and h1.Z or h0.Z,
				yC = c1.Y,
				yS = s1.Y,
				xb0 = b0.X,
				xb1 = b1.X,
				xh0 = h0.X,
				xh1 = h1.X,
				couleur = bas.Color,
			})
		end
	end
	return cotes, z1 - z0, zc
end

---------------------------------------------------------------------------------------------------------------------
-- Pose

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include

local function solEn(zone, x, z, yHaut)
	params.FilterDescendantsInstances = { zone.Sol }
	local res = workspace:Raycast(Vector3.new(x, yHaut + 5, z), Vector3.new(0, -2000, 0), params)
	return res and res.Position.Y
end

local function decorerZone(zone, i, th)
	local cotes, largeur, zc = lireZone(zone)
	if #cotes == 0 then
		return nil
	end
	local k = largeur / LARGEUR_ZONE_1
	local r = Random.new(5000 + i)
	local dossier = Instance.new("Folder")
	dossier.Name = "DecorMurs"
	local occupes, miens = {}, {}
	local decor = zone:FindFirstChild("Decor")
	if decor then
		for _, m in decor:GetChildren() do
			if m:IsA("Model") then
				local a0, a1 = boite(m)
				table.insert(occupes, { reduite(a0, a1, 0.8) })
			end
		end
	end
	local n = {}
	-- Construit puis pose ; garde l'élément s'il ne heurte ni le décor ni un élément déjà posé ici
	local function placer(nom, construire, tirage)
		for _ = 1, R.essais do
			local cf, args = tirage()
			if cf then
				anims = {}
				local m = construire(args)
				m:PivotTo(cf)
				local a0, a1 = boite(m)
				local r0, r1 = reduite(a0, a1, 0.9)
				local libre = true
				for _, o in occupes do
					if chevauche(r0, r1, o[1], o[2]) then
						libre = false
						break
					end
				end
				if libre then
					local marge = Vector3.new(R.ecart * k, 0, R.ecart * k)
					for _, o in miens do
						if chevauche(a0 - marge, a1 + marge, o[1], o[2]) then
							libre = false
							break
						end
					end
				end
				if libre then
					poserAnims(anims)
					m.Parent = dossier
					table.insert(miens, { a0, a1 })
					n[nom] = (n[nom] or 0) + 1
					return m
				end
				m:Destroy()
			end
		end
		return nil
	end
	local marge = R.marge * k
	local function surFace(c, haut, x, y)
		local p = Vector3.new(x, y, haut and c.faceHaut or c.faceBas)
		return CFrame.lookAt(p, p + c.normale)
	end
	local function roche(c)
		return N(c.couleur, -0.2)
	end
	local incrustParMur = R.incrustations + (th.liane and 0 or 1) + (th.chute and 0 or 1)

	for ci, c in cotes do
		local x0, x1 = math.max(c.xb0, c.xh0) + marge, math.min(c.xb1, c.xh1) - marge
		local longueur = x1 - x0
		-- Cascade : côté gauche dans la première moitié, côté droit dans la seconde ; sans place libre, n'importe où
		if th.chute then
			local st = table.clone(CHUTES[th.chute])
			st.roche = st.roche or roche(c)
			local d = math.abs(c.faceBas - c.faceHaut)
			local deb = x0 + longueur * (ci == 1 and 0.1 or 0.5)
			local function construire(a)
				return cascade(r, k, st, (c.yS - c.yC) / k, d / k, a.hBas / k)
			end
			local function entre(a, b)
				return function()
					local x = E(r, a, b)
					local sol = solEn(zone, x, c.faceBas + c.normale.Z * 4, c.yC)
					if not sol then
						return nil
					end
					return surFace(c, false, x, c.yC), { hBas = c.yC - sol }
				end
			end
			-- Corniche trop encombrée pour le ruisseau : seulement la chute du bas
			if
				not placer("Cascade", construire, entre(deb, deb + longueur * 0.4))
				and not placer("Cascade", construire, entre(x0, x1))
			then
				placer("Cascade", function(a)
					return cascade(r, k, st, nil, d / k, a.hBas / k)
				end, entre(x0, x1))
			end
		end
		-- Grotte : un seul côté par zone, en alternance
		if th.grotte and (ci % 2) == (i % 2) then
			placer("Grotte", function()
				return grotte(r, k * R.echelle.grotte, th.grotte, th, roche(c))
			end, function()
				local x = E(r, x0 + longueur * 0.15, x1 - longueur * 0.15)
				local sol = solEn(zone, x, c.faceBas + c.normale.Z * 4, c.yC)
				if not sol then
					return nil
				end
				return surFace(c, false, x, sol)
			end)
		end
		-- Lianes : sous le bord de la corniche, puis sous le bord du sommet
		if th.liane then
			for j = 1, R.lianes do
				local haut = j > R.lianes / 2
				placer("Liane", function()
					return liane(r, k, th.liane, th)
				end, function()
					local a, b = haut and c.xh0 or c.xb0, haut and c.xh1 or c.xb1
					local x = E(r, a + marge, b - marge)
					return surFace(c, haut, x, (haut and c.yS or c.yC) - 0.05)
				end)
			end
		end
		-- Incrustations : plutôt sur la face du bas (plus près du joueur)
		for _ = 1, incrustParMur do
			local genre = D.choix(r, th.incrust)
			placer("Incrustation", function()
				return incrustation(r, k * R.echelle.incrustation, genre, th, roche(c), c.couleur)
			end, function()
				local haut = genre ~= "torches" and r:NextNumber() < 0.4
				local a, b = haut and c.xh0 or c.xb0, haut and c.xh1 or c.xb1
				local x = E(r, a + marge, b - marge)
				local y
				if haut then
					y = c.yC + (c.yS - c.yC) * E(r, 0.3, 0.75)
				else
					local sol = solEn(zone, x, c.faceBas + c.normale.Z * 4, c.yC)
					if not sol then
						return nil
					end
					y = sol + (c.yC - sol) * (genre == "torches" and E(r, 0.3, 0.4) or E(r, 0.3, 0.8))
				end
				return surFace(c, haut, x, y)
			end)
		end
	end
	-- Oiseaux : un vol par zone, au-dessus du milieu du couloir
	if th.oiseau then
		local c = cotes[1]
		local x0 = math.max(c.xb0, c.xh0)
		local x1 = math.min(c.xb1, c.xh1)
		anims = {}
		local m = oiseaux(r, k, th.oiseau, largeur * R.oiseaux.rayon)
		local y = c.yC + (c.yS - c.yC) * R.oiseaux.hauteur
		m:PivotTo(CFrame.new(E(r, x0 + (x1 - x0) * 0.3, x1 - (x1 - x0) * 0.3), y, zc))
		CollectionService:AddTag(m, "DecorAnime")
		m:SetAttribute("Type", "Rotation")
		m:SetAttribute("Vitesse", R.oiseaux.vitesse)
		m.Parent = dossier
		n.Oiseaux = 1
	end
	local ancien = zone:FindFirstChild("DecorMurs")
	if ancien then
		ancien:Destroy()
	end
	dossier.Parent = zone
	local parts = 0
	for _, d in dossier:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
	return n, parts
end

local enregistrement = ChangeHistoryService:TryBeginRecording("Décor des murs du couloir (H-050)")
local zones = {}
for _, z in map.Couloir:GetChildren() do
	local i = tonumber(z.Name:match("^Zone(%d+)$"))
	if i then
		zones[i] = z
	end
end
local total, detail = 0, {}
local SEULES = _G.DecorMursZones -- facultatif : { [1] = true, … } pour ne refaire que certaines zones
for i = 1, #zones do
	local zone = zones[i]
	local th = zone and THEMES[zone:GetAttribute("Biome")]
	if th and (not SEULES or SEULES[i]) then
		local n, parts = decorerZone(zone, i, th)
		if n then
			total += parts
			local t = {}
			for nom, v in n do
				table.insert(t, nom .. " " .. v)
			end
			table.sort(t)
			table.insert(detail, ("Zone%d : %d pièces (%s)"):format(i, parts, table.concat(t, ", ")))
		end
		task.wait()
	end
end
if enregistrement then
	ChangeHistoryService:FinishRecording(enregistrement, Enum.FinishRecordingOperation.Commit)
end
return ("Décor des murs : %d pièces\n%s"):format(total, table.concat(detail, "\n"))
