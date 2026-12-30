--!nocheck
-- Décor du ciel et des bords du couloir (H-059, 2026-12-28, P3, demande de Mathieu : « améliorer la map comme les
-- nuages du spawn »). Rien ne touche le sol du couloir ni ne gêne le vol : tout est au-dessus des murs, sur leurs
-- sommets ou hors du couloir, sans collision.
--   Nuages       : nuages de la zone au-dessus des murs : cubes blancs, sable qui flotte (Désert), glaçons (Banquise),
--                  fumée noire (Volcan, Enfers), nuages d'orage, barbe à papa (Bonbons), brume rose ou lilas,
--                  astéroïdes qui tournent sur eux-mêmes (Lune, Planètes, Galaxie).
--   Arc-en-ciel  : un grand arc qui enjambe le couloir, pieds sur les sommets, dans quelques zones (le joueur passe dessous) ;
--                  pas en Plaine, trop près du départ.
--   Montgolfière : se balance doucement (le panier plus que le ballon) ; dirigeable : tourne lentement en grand cercle.
--   Cascade du ciel : un nuage derrière un mur, d'où une chute tombe dans le vide (eau, sable, lave, lumière, étoiles).
--   Pont         : pont de cordes, de pierre, de glace, de cristal, de bonbons, d'obsidienne ou passerelle spatiale,
--                  d'un étage du haut à l'autre, au-dessus du vol.
--   Bannières    : mâts et fanions de la couleur de la zone en haut des murs, qui flottent au vent.
--   Moulin       : moulin à vent ou éolienne sur un sommet, pales qui tournent.
--   Planètes     : planètes géantes à l'horizon (Lune, Planètes, Galaxie), anneau et lune qui tournent lentement.
-- Tout ce qui bouge passe par le tag DecorAnime (Controleurs/DecorAnime, Config/Decor) ; les grands objets lointains
-- portent l'attribut Distance (portée d'animation propre à l'objet, voir Contrats).
--
-- Budget : environ 150 à 300 pièces par zone, sans collision, sans requête ni contact, sans ombre.
-- Après 00_outils.luau (et après 99_placement.luau, 97_murs.luau et 99_surprises.luau : les éléments posés sur les
-- sommets évitent leur décor). Relancer remplace les dossiers DecorCiel des zones (Map.Couloir.ZoneN.DecorCiel).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit).

local D = _G.Decor
assert(D, "Lancer d'abord decor/00_outils.luau")
local E, V, N = D.entre, D.varie, D.nuance
local CollectionService = game:GetService("CollectionService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local map = workspace.Map
local NEON, LISSE, GLACE, SABLE, ARDOISE, BOIS =
	Enum.Material.Neon,
	Enum.Material.SmoothPlastic,
	Enum.Material.Ice,
	Enum.Material.Sand,
	Enum.Material.Slate,
	Enum.Material.WoodPlanks

-- Réglages (quantité et place, pas d'équilibrage du jeu). Tailles en unités de la zone 1 (couloir de 80 de large) ;
-- ailleurs elles suivent la largeur du couloir, comme le reste du décor.
local LARGEUR_ZONE_1 = 80
local R = {
	nuages = 6, -- par zone (le thème peut changer ce nombre)
	hauteurNuages = { 18, 75 }, -- au-dessus du sommet des murs
	ecartNuages = { 0, 190 }, -- de côté, depuis le bord extérieur des murs (0 : au-dessus des murs)
	bannieres = 5, -- par mur
	porteeLointaine = 2500, -- attribut Distance des planètes
	porteeSommets = 700, -- attribut Distance des moulins, bannières, ballons et nuages
}

-- Couleurs et choix par biome
local ARC = { "#ff4d4d", "#ff9a2e", "#ffe14d", "#5fdc5a", "#4db8ff", "#9a6bff" }
local NUAGES = {
	blanc = { couleurs = { "#f4f8fc", "#e6eef6" }, transp = 0.06 },
	sable = { couleurs = { "#e8cc94", "#d9b77a" }, mat = SABLE, transp = 0.1, petit = true },
	glace = { couleurs = { "#e8f8ff", "#bfe6ff" }, mat = GLACE, transp = 0.2, petit = true },
	fumee = { couleurs = { "#3a3333", "#4a4242" }, transp = 0.15 },
	orage = { couleurs = { "#4a5060", "#3a3f4c" }, transp = 0.05 },
	barbe = { couleurs = { "#ffb3d9", "#b3e0ff", "#e0c3ff" }, transp = 0 },
	brume = { couleurs = { "#d8c4e8", "#c8b4dc" }, transp = 0.25 },
	rose = { couleurs = { "#ffd6ec", "#f2c4e0" }, transp = 0.15 },
	marais = { couleurs = { "#c4ccbc", "#b4bcac" }, transp = 0.2 },
	asteroide = { couleurs = { "#7a7a80", "#5e5e66" }, mat = ARDOISE, asteroide = true },
	asteroideOcre = { couleurs = { "#9a6a4a", "#7a5038" }, mat = ARDOISE, asteroide = true },
	asteroideViolet = { couleurs = { "#5a4a7a", "#3e3458" }, mat = ARDOISE, asteroide = true },
}
local CHUTES = {
	eau = { eau = "#5ac8f0", transp = 0.25, filet = "#e0f8ff" },
	glaciale = { eau = "#9fdcff", transp = 0.2, filet = "#ffffff" },
	sable = { eau = "#e3c48a", mat = SABLE, filet = "#f5deb0" },
	lave = { eau = "#ff6a1a", neon = true, filet = "#ffd23a" },
	marais = { eau = "#6fae8a", transp = 0.3, filet = "#c8e8d0" },
	sirop = { eau = "#ff8ac8", transp = 0.15, filet = "#ffe0f0" },
	lumiere = { eau = "#5ff3ff", neon = true, transp = 0.45, filet = "#e0ffff" },
	rose = { eau = "#ff7ad9", neon = true, transp = 0.45, filet = "#ffe0f6" },
	etoiles = { eau = "#b9a8ff", neon = true, transp = 0.5, filet = "#ffffff" },
}
local PONTS = {
	corde = { genre = "corde", planche = "#a0703e", corde = "#d8c08a" },
	vieux = { genre = "corde", planche = "#6e5a3e", corde = "#8a8a5a" },
	bonbon = { genre = "corde", planche = "#ff9ad0", planche2 = "#ffffff", corde = "#7fe0c0" },
	obsidienne = { genre = "corde", planche = "#2a2226", corde = "#ff6a1a", cordeNeon = true },
	pierre = { genre = "pierre", pierre = "#9a9690" },
	pierreRouge = { genre = "pierre", pierre = "#b5694a" },
	glace = { genre = "dalle", dalle = "#dff4ff", mat = GLACE, transp = 0.15, bord = "#ffffff", pics = "#f2fbff" },
	cristal = {
		genre = "dalle",
		dalle = "#b57bff",
		mat = LISSE,
		transp = 0.2,
		bord = "#5ff3ff",
		bordNeon = true,
		pics = "#d8b8ff",
	},
	espace = { genre = "dalle", dalle = "#c8ccd4", mat = Enum.Material.DiamondPlate, bord = "#5fb8ff", bordNeon = true },
	galaxie = { genre = "dalle", dalle = "#3a3458", mat = LISSE, bord = "#ffffff", bordNeon = true },
}

-- Thème de chaque biome : nuages (style, nombre), arc, ballons, dirigeable, chute, pont, bannière, moulin,
-- planètes
local THEMES = {
	Plaine = {
		nuage = "blanc",
		ballons = 2,
		chute = "eau",
		pont = "corde",
		drapeau = { "#ffd23a", "#ffffff" },
		moulin = "moulin",
	},
	Desert = {
		nuage = "sable",
		nNuages = 8,
		ballons = 1,
		dirigeable = true,
		chute = "sable",
		pont = "corde",
		drapeau = { "#2ec4b6", "#f5deb0" },
	},
	Banquise = {
		nuage = "glace",
		nNuages = 8,
		chute = "glaciale",
		pont = "glace",
		drapeau = { "#1d3a7a", "#ffffff" },
	},
	Volcan = { nuage = "fumee", chute = "lave", pont = "obsidienne", drapeau = { "#ff6a1a", "#2a2422" } },
	Foret = {
		nuage = "blanc",
		ballons = 1,
		chute = "eau",
		pont = "corde",
		drapeau = { "#7a4a26", "#e8c890" },
		moulin = "moulin",
	},
	Savane = {
		nuage = "blanc",
		ballons = 2,
		chute = "eau",
		pont = "corde",
		drapeau = { "#ff8a1a", "#ffe0a0" },
		moulin = "moulin",
	},
	Jungle = {
		nuage = "blanc",
		arc = true,
		ballons = 1,
		chute = "eau",
		pont = "corde",
		drapeau = { "#e8303a", "#ffd23a" },
	},
	Marais = { nuage = "marais", chute = "marais", pont = "vieux", drapeau = { "#4ac8b0", "#3a4a2a" } },
	Canyon = {
		nuage = "blanc",
		ballons = 3,
		chute = "eau",
		pont = "pierreRouge",
		drapeau = { "#e8cc94", "#b5694a" },
		moulin = "eolienne",
	},
	Montagne = {
		nuage = "blanc",
		dirigeable = true,
		chute = "glaciale",
		pont = "corde",
		drapeau = { "#8fd0f0", "#ffffff" },
		moulin = "eolienne",
	},
	Nuages = {
		nuage = "blanc",
		nNuages = 11,
		arc = true,
		ballons = 3,
		dirigeable = true,
		chute = "eau",
		pont = "corde",
		drapeau = { "#ffc21a", "#ffffff" },
	},
	Bonbons = {
		nuage = "barbe",
		nNuages = 9,
		arc = true,
		ballons = 2,
		chute = "sirop",
		pont = "bonbon",
		drapeau = { "#7fe0c0", "#ff9ad0" },
	},
	Cristaux = {
		nuage = "brume",
		chute = "lumiere",
		pont = "cristal",
		drapeau = { "#5ff3ff", "#b57bff" },
	},
	Orage = {
		nuage = "orage",
		nNuages = 9,
		chute = "eau",
		pont = "corde",
		drapeau = { "#ffe14d", "#2a3040" },
		moulin = "eolienne",
	},
	ForetEnchantee = {
		nuage = "rose",
		arc = true,
		ballons = 1,
		chute = "rose",
		pont = "corde",
		drapeau = { "#ff6ad5", "#ffe0f6" },
	},
	RoyaumeGeants = {
		nuage = "blanc",
		ballons = 1,
		dirigeable = true,
		chute = "eau",
		pont = "pierre",
		drapeau = { "#d02a2a", "#ffd23a" },
		moulin = "moulin",
	},
	EnfersLave = {
		nuage = "fumee",
		nNuages = 8,
		chute = "lave",
		pont = "obsidienne",
		drapeau = { "#ff8a1a", "#1a1416" },
	},
	Lune = { nuage = "asteroide", pont = "espace", drapeau = { "#9fd0ff", "#ffffff" }, planetes = 1 },
	Planetes = { nuage = "asteroideOcre", pont = "espace", drapeau = { "#9a5aff", "#ffffff" }, planetes = 2 },
	Galaxie = {
		nuage = "asteroideViolet",
		chute = "etoiles",
		pont = "galaxie",
		drapeau = { "#ffffff", "#9a6bff" },
		planetes = 2,
	},
}

---------------------------------------------------------------------------------------------------------------------
-- Outils

local function anime(objet, typ, attributs)
	for nom, v in attributs or {} do
		objet:SetAttribute(nom, v)
	end
	objet:SetAttribute("Type", typ)
	if objet:IsA("Model") then
		objet.ModelStreamingMode = Enum.ModelStreamingMode.Atomic -- jamais animé à moitié chargé
	end
	CollectionService:AddTag(objet, "DecorAnime")
end

-- Cube sans ombre (tout ce décor est en l'air ou fin)
local function cube(m, sx, sy, sz, x, y, z, couleur, o)
	o = o or {}
	o.ombre = false
	return D.cube(m, sx, sy, sz, x, y, z, couleur, o)
end
local function poutre(m, a, b, l, e, couleur, o)
	o = o or {}
	o.ombre = false
	return D.poutre(m, a, b, l, e, couleur, o)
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

---------------------------------------------------------------------------------------------------------------------
-- Éléments (construits autour de l'origine, en studs déjà mis à l'échelle par s)

-- Nuage : grappe de cubes ; astéroïde : rochers tournés. Pivot au centre.
local function nuage(r, s, st)
	local m = D.modele(st.asteroide and "Asteroide" or "Nuage")
	local c = st.couleurs
	if st.asteroide then
		local t = E(r, 6, 12) * s
		cube(
			m,
			t,
			t * 0.8,
			t * 0.9,
			0,
			-t * 0.4,
			0,
			V(r, c[1], 0.06),
			{ mat = st.mat, rot = { E(r, 0, 40), E(r, 0, 90), E(r, 0, 40) } }
		)
		for _ = 1, r:NextInteger(2, 3) do
			local u = t * E(r, 0.35, 0.6)
			cube(
				m,
				u,
				u,
				u,
				E(r, -t, t) * 0.5,
				E(r, -t, t) * 0.4 - u / 2,
				E(r, -t, t) * 0.5,
				V(r, D.choix(r, c), 0.08),
				{
					mat = st.mat,
					rot = { E(r, 0, 90), E(r, 0, 90), 0 },
				}
			)
		end
		cube(m, t * 0.3, t * 0.3, t * 0.3, t * 0.4, t * 0.2, -t * 0.3, N(c[1], -0.25), { mat = st.mat })
		return D.finir(m)
	end
	local f = st.petit and 0.55 or 1
	local blocs = {
		{ 26, 7, 14, 0, 0, 0 },
		{ 14, 7, 11, -5, 4, 1 },
		{ 12, 5, 10, 8, 4, -1 },
		{ 10, 5, 9, -16, 1, 0 },
		{ 9, 4, 9, 16, 1, 1 },
	}
	for i, b in blocs do
		cube(
			m,
			b[1] * s * f,
			b[2] * s * f,
			b[3] * s * f,
			b[4] * s * f,
			(b[5] - 3.5) * s * f,
			b[6] * s * f,
			V(r, c[(i - 1) % #c + 1], 0.03),
			{
				mat = st.mat or LISSE,
				transp = st.transp,
				rot = st.petit and { E(r, -15, 15), E(r, 0, 90), E(r, -15, 15) } or nil,
			}
		)
	end
	return D.finir(m)
end

-- Arc-en-ciel dans le plan YZ : rayon intérieur ri, bandes d'épaisseur t ; origine au centre, au niveau des pieds
local function arcEnCiel(ri, t, profondeur)
	local m = D.modele("ArcEnCiel")
	local n = 16
	for b, couleur in ARC do
		local rb = ri + (#ARC - b + 0.5) * t -- rouge à l'extérieur
		local corde = 2 * rb * math.sin(math.pi / n / 2) * 1.08
		for i = 0, n - 1 do
			local a = (i + 0.5) / n * math.pi
			local cf = CFrame.new(0, math.sin(a) * rb, math.cos(a) * rb) * CFrame.Angles(-a - math.pi / 2, 0, 0) -- long côté le long de l'arc
			D.bloc(m, Vector3.new(profondeur, t, corde), cf, couleur, { mat = NEON, transp = 0.35, ombre = false })
		end
	end
	return D.finir(m)
end

-- Montgolfière : pivot en haut du ballon (elle se balance autour) ; s : échelle
local function montgolfiere(r, s)
	local m = D.modele("Montgolfiere")
	local palette = {
		{ "#ff4d4d", "#ffe14d" },
		{ "#4db8ff", "#ffffff" },
		{ "#9a6bff", "#ff9ad0" },
		{ "#5fdc5a", "#ffe14d" },
		{ "#ff9a2e", "#ffffff" },
	}
	local c = D.choix(r, palette)
	local couches = { 6, 9.5, 11.5, 12, 11.5, 9.5, 6 }
	local y = -2.2 * #couches
	for i, w in couches do
		local p = cube(m, w * s, 2.2 * s, w * s, 0, y * s, 0, c[(i % 2) + 1], { mat = LISSE })
		if i == 1 then
			m.PrimaryPart = p
		end
		-- bandes verticales sur deux faces
		cube(m, 1.4 * s, 2.2 * s, w * s + 0.2, 0, y * s, 0, c[((i + 1) % 2) + 1], { mat = LISSE })
		y += 2.2
	end
	local bas = -2.2 * #couches
	cube(m, 3.5 * s, 1.5 * s, 3.5 * s, 0, (bas - 1.5) * s, 0, N(c[1], -0.2), { mat = LISSE })
	local panier = bas - 9
	for _, d in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		poutre(
			m,
			Vector3.new(d[1] * 1.6, bas - 1.5, d[2] * 1.6) * s,
			Vector3.new(d[1] * 1.3, panier + 2.4, d[2] * 1.3) * s,
			0.15 * s,
			nil,
			"#5a4630"
		)
	end
	cube(m, 3 * s, 2.4 * s, 3 * s, 0, panier * s, 0, "#a0703e", { mat = BOIS })
	cube(m, 3.3 * s, 0.4 * s, 3.3 * s, 0, (panier + 2.2) * s, 0, "#6e4a26")
	cube(m, 0.8 * s, 1 * s, 0.8 * s, 0, (bas - 2.6) * s, 0, "#ffb03a", { mat = NEON })
	return D.finir(m)
end

-- Dirigeable : construit le long de Z, décalé de « rayon » en X ; pivot au centre du cercle (il tourne autour)
local function dirigeable(r, s, rayon)
	local m = D.modele("Dirigeable")
	local c = D.choix(r, { "#d8dce4", "#ffd23a", "#ff6a5a", "#7fc8ff" })
	local x = rayon
	local corps = { { 4, 8 }, { 10, 6 }, { 12, 8 }, { 12, 12 }, { 12, 8 }, { 10, 6 }, { 6, 5 }, { 3, 3 } }
	local z = -30
	for i, t in corps do
		local p =
			cube(m, t[1] * s, t[1] * s, t[2] * s, x, -t[1] / 2 * s, (z + t[2] / 2) * s, V(r, c, 0.04), { mat = LISSE })
		if i == 1 then
			m.PrimaryPart = p
		end
		z += t[2]
	end
	-- ailerons à l'arrière (+Z), nacelle, hélice
	cube(m, 0.6 * s, 9 * s, 6 * s, x, -4.5 * s, (z - 6) * s, N(c, -0.25), { mat = LISSE })
	cube(m, 13 * s, 0.6 * s, 6 * s, x, -0.3 * s, (z - 6) * s, N(c, -0.25), { mat = LISSE })
	cube(m, 3.5 * s, 2.6 * s, 10 * s, x, -8.6 * s, 2 * s, "#6e4a26", { mat = BOIS })
	cube(m, 3.7 * s, 0.8 * s, 3 * s, x, -7.6 * s, -1 * s, "#bfe6ff", { mat = LISSE })
	cube(m, 0.5 * s, 4 * s, 0.4 * s, x, -9 * s, 7.4 * s, "#3a3a3a")
	return D.finir(m)
end

-- Cascade du ciel : nuage, chute verticale de hauteur h, filets qui descendent. Origine au bas du nuage.
local function cascadeCiel(r, s, h, st, stNuage)
	local m = D.modele("CascadeCiel")
	local n = nuage(r, s * 1.3, stNuage)
	n:PivotTo(CFrame.new(0, 3.5 * s * 1.3, 0))
	for _, p in n:GetChildren() do
		p.Parent = m
	end
	n:Destroy()
	local mat = st.neon and NEON or st.mat or LISSE
	local l = 8 * s
	cube(m, l, h, 2 * s, 0, -h, 0, st.eau, { mat = mat, transp = st.transp })
	for _, fx in { -0.3, 0.25 } do
		cube(m, 0.4 * s, h, 0.3 * s, fx * l, -h, -1.1 * s, st.filet, { mat = st.neon and NEON or LISSE, transp = 0.2 })
	end
	local filets = {}
	local amp = h / 2 - 4 * s
	for _, fx in { -0.1, 0.35 } do
		local p = cube(
			m,
			0.7 * s,
			6 * s,
			0.3 * s,
			fx * l,
			-h / 2 - 3 * s,
			-1.2 * s,
			st.filet,
			{ mat = st.neon and NEON or LISSE }
		)
		table.insert(filets, { p, amp })
	end
	return D.finir(m), filets
end

-- Pont d'une face à l'autre, le long de Z, de -L/2 à L/2 ; origine au milieu, au niveau du tablier aux bouts
local function pont(r, s, L, st)
	local m = D.modele("Pont")
	if st.genre == "corde" then
		local fleche = L * 0.07
		local n = math.floor(L / (4 * s))
		for i = 0, n do
			local u = i / n
			local z = -L / 2 + u * L
			local y = -fleche * 4 * u * (1 - u)
			local couleur = st.planche2 and (i % 2 == 0 and st.planche or st.planche2) or V(r, st.planche, 0.08)
			cube(
				m,
				7 * s,
				0.5 * s,
				3 * s,
				E(r, -0.3, 0.3) * s,
				y,
				z,
				couleur,
				{ mat = st.planche2 and LISSE or BOIS, rot = { 0, E(r, -3, 3), 0 } }
			)
		end
		-- cordes : main courante et cordes du bas, en segments qui suivent la flèche
		local seg = 10
		for _, cote in { -1, 1 } do
			for k = 0, 1 do
				local dy = k == 0 and 0.4 * s or 3.4 * s
				for i = 0, seg - 1 do
					local u0, u1 = i / seg, (i + 1) / seg
					local a = Vector3.new(
						cote * 3.6 * s,
						-fleche * 4 * u0 * (1 - u0) * (k == 0 and 1 or 0.85) + dy,
						-L / 2 + u0 * L
					)
					local b = Vector3.new(
						cote * 3.6 * s,
						-fleche * 4 * u1 * (1 - u1) * (k == 0 and 1 or 0.85) + dy,
						-L / 2 + u1 * L
					)
					poutre(m, a, b, 0.3 * s, nil, st.corde, { mat = st.cordeNeon and NEON or LISSE })
				end
			end
			-- poteaux aux deux bouts
			for _, bout in { -1, 1 } do
				cube(
					m,
					0.9 * s,
					5 * s,
					0.9 * s,
					cote * 3.6 * s,
					-1 * s,
					bout * (L / 2 - 0.5 * s),
					N(st.planche, -0.2),
					{ mat = BOIS }
				)
			end
		end
	elseif st.genre == "pierre" then
		-- arche de pierre : tablier légèrement bombé, parapets, voûte en dessous
		local n = 12
		for i = 0, n - 1 do
			local u0, u1 = i / n, (i + 1) / n
			local y0, y1 = 3 * s * 4 * u0 * (1 - u0), 3 * s * 4 * u1 * (1 - u1)
			local a = Vector3.new(0, y0, -L / 2 + u0 * L)
			local b = Vector3.new(0, y1, -L / 2 + u1 * L)
			poutre(m, a, b, 9 * s, 1.6 * s, V(r, st.pierre, 0.06))
			for _, cote in { -1, 1 } do
				poutre(
					m,
					a + Vector3.new(cote * 4.1 * s, 1.5 * s, 0),
					b + Vector3.new(cote * 4.1 * s, 1.5 * s, 0),
					0.9 * s,
					1.6 * s,
					N(st.pierre, -0.1)
				)
			end
			-- voûte : plus épaisse vers les bouts
			local ep = (1 - math.sin(math.pi * (u0 + u1) / 2)) * 10 * s + 1.5 * s
			cube(m, 8 * s, ep, L / n * 1.02, 0, (y0 + y1) / 2 - 0.8 * s - ep, (a.Z + b.Z) / 2, N(st.pierre, -0.15))
		end
	else
		-- dalle droite (glace, cristal, passerelle spatiale) avec bordures et pics ou supports
		cube(m, 8 * s, 1 * s, L, 0, -1 * s, 0, st.dalle, { mat = st.mat, transp = st.transp })
		for _, cote in { -1, 1 } do
			cube(m, 0.6 * s, 0.6 * s, L, cote * 4 * s, 0, 0, st.bord, { mat = st.bordNeon and NEON or LISSE })
			cube(m, 0.3 * s, 0.3 * s, L, cote * 4 * s, 3 * s, 0, st.bord, { mat = st.bordNeon and NEON or LISSE })
			for i = 0, 5 do
				local z = -L / 2 + (i + 0.5) * L / 6
				cube(m, 0.4 * s, 3 * s, 0.4 * s, cote * 4 * s, 0, z, N(st.dalle, -0.2), { mat = LISSE })
			end
		end
		if st.pics then
			for _ = 1, 7 do
				local l = E(r, 3, 8) * s
				cube(
					m,
					1.2 * s,
					l,
					1.2 * s,
					E(r, -3, 3) * s,
					-1 * s - l,
					E(r, -L * 0.42, L * 0.42),
					st.pics,
					{ mat = st.mat, transp = st.transp }
				)
			end
		end
	end
	return D.finir(m)
end

-- Bannière : mât et fanion ; le fanion (modèle à part) flotte autour du mât. Origine au pied du mât.
local function banniere(s, couleur, accent)
	local mat = D.modele("Mat")
	cube(mat, 0.8 * s, 16 * s, 0.8 * s, 0, 0, 0, "#6e5a46", { mat = BOIS })
	cube(mat, 1.4 * s, 1.4 * s, 1.4 * s, 0, 16 * s, 0, accent, { mat = LISSE })
	D.finir(mat)
	local f = D.modele("Fanion")
	cube(f, 9 * s, 5 * s, 0.3 * s, 4.9 * s, 10.5 * s, 0, couleur, { mat = LISSE })
	cube(f, 9 * s, 1 * s, 0.32 * s, 4.9 * s, 10.5 * s, 0, accent, { mat = LISSE })
	cube(f, 3 * s, 3 * s, 0.3 * s, 10.4 * s, 11.5 * s, 0, couleur, { mat = LISSE, rot = { 0, 0, 45 } })
	D.finir(f)
	f.PrimaryPart.PivotOffset = f.PrimaryPart.CFrame:Inverse() -- pivot au mât (origine)
	return mat, f
end

-- Moulin à vent ou éolienne ; renvoie la tour et les pales (modèle à part, pivot au moyeu, tourne autour de Z)
local function moulin(r, s, genre)
	local tour = D.modele(genre == "eolienne" and "Eolienne" or "Moulin")
	local pales = D.modele("Pales")
	local hMoyeu
	if genre == "eolienne" then
		cube(tour, 2.4 * s, 34 * s, 2.4 * s, 0, 0, 0, "#f2f4f6", { mat = LISSE })
		cube(tour, 3.4 * s, 3 * s, 7 * s, 0, 34 * s, 1 * s, "#e6e8ec", { mat = LISSE })
		hMoyeu = 35.5 * s
		cube(pales, 2 * s, 2 * s, 2 * s, 0, -1 * s, 0, "#d8dce4", { mat = LISSE })
		for i = 0, 2 do
			local a = math.rad(i * 120)
			local d = Vector3.new(math.cos(a), math.sin(a), 0)
			poutre(pales, d * 1 * s, d * 17 * s, 1.6 * s, 0.4 * s, "#ffffff", { mat = LISSE })
		end
	else
		local pierre = V(r, "#e8dcc4", 0.05)
		cube(tour, 10 * s, 8 * s, 10 * s, 0, 0, 0, pierre)
		cube(tour, 8.5 * s, 8 * s, 8.5 * s, 0, 8 * s, 0, N(pierre, -0.05))
		cube(tour, 7 * s, 5 * s, 7 * s, 0, 16 * s, 0, pierre)
		cube(tour, 8 * s, 2.5 * s, 8 * s, 0, 21 * s, 0, "#a04a32")
		cube(tour, 5 * s, 2.5 * s, 5 * s, 0, 23.5 * s, 0, "#8a3e2a")
		cube(tour, 2.5 * s, 4 * s, 0.4 * s, 0, 0, -5.1 * s, "#6e4a26", { mat = BOIS })
		cube(tour, 1.8 * s, 1.8 * s, 0.4 * s, 0, 10 * s, -4.4 * s, "#3a5a8a", { mat = LISSE })
		hMoyeu = 19 * s
		cube(pales, 2 * s, 2 * s, 2.2 * s, 0, -1 * s, 0, "#6e4a26", { mat = BOIS })
		for i = 0, 3 do
			local a = math.rad(i * 90 + 45)
			local d = Vector3.new(math.cos(a), math.sin(a), 0)
			local t = Vector3.new(-d.Y, d.X, 0)
			poutre(pales, d * 1 * s, d * 15 * s, 0.6 * s, 0.6 * s, "#6e4a26", { mat = BOIS })
			poutre(
				pales,
				d * 4 * s + t * 1.9 * s,
				d * 15 * s + t * 1.9 * s,
				3.2 * s,
				0.2 * s,
				"#f4eee0",
				{ mat = LISSE }
			)
		end
	end
	D.finir(tour)
	D.finir(pales)
	return tour, pales, hMoyeu
end

-- Planète en cubes (couches carrées tournées de 45°), anneau et petite lune. Pivot au centre.
local function planete(r, d, st)
	local m = D.modele("Planete")
	local couches = { 0.55, 0.82, 0.96, 1, 0.96, 0.82, 0.55 }
	local h = d / #couches
	for i, w in couches do
		local y = -d / 2 + (i - 1) * h
		local c = st.bandes[(i - 1) % #st.bandes + 1]
		cube(m, d * w, h, d * w, 0, y, 0, c, { mat = LISSE })
		cube(m, d * w * 0.82, h, d * w * 0.82, 0, y, 0, N(c, -0.06), { mat = LISSE, rot = { 0, 45, 0 } })
	end
	D.finir(m)
	local anneau
	if st.anneau then
		anneau = D.modele("Anneau")
		local n = 28
		local ra = d * 0.95
		for i = 0, n - 1 do
			if i % 9 ~= 4 then -- quelques trous : on voit l'anneau tourner
				local a = (i + 0.5) / n * math.pi * 2
				local corde = 2 * ra * math.sin(math.pi / n) * 1.05
				local cf = CFrame.new(math.cos(a) * ra, 0, math.sin(a) * ra) * CFrame.Angles(0, -a, 0)
				local c = i % 3 == 0 and N(st.anneau, 0.2) or st.anneau
				D.bloc(anneau, Vector3.new(d * 0.3, 1.5, corde), cf, c, { mat = LISSE, transp = 0.1, ombre = false })
			end
		end
		-- petite lune qui fait le tour avec l'anneau
		local l = d * 0.12
		D.bloc(
			anneau,
			Vector3.new(l, l, l),
			CFrame.new(d * 1.35, 0, 0) * CFrame.Angles(0.4, 0.6, 0),
			st.lune or "#d8d8e0",
			{ mat = ARDOISE, ombre = false }
		)
		D.finir(anneau)
	end
	return m, anneau
end
local PLANETES = {
	{ bandes = { "#e8b06a", "#d89a5a", "#f0c890", "#c8844a" }, anneau = "#e8d8b0" },
	{ bandes = { "#6a9aff", "#5a84e8", "#8ab4ff" }, anneau = "#c8e0ff", lune = "#f0f0f0" },
	{ bandes = { "#c85a4a", "#b04a3e", "#d8786a" } },
	{ bandes = { "#9a6bff", "#7a50e0", "#b89aff", "#6a40c8" }, anneau = "#ffd6f6" },
	{ bandes = { "#5fdcb0", "#4ac8a0", "#8af0cc" }, anneau = "#ffffff" },
}

---------------------------------------------------------------------------------------------------------------------
-- Zone

local function lireZone(zone)
	local x0, x1, z0, z1, sol = math.huge, -math.huge, math.huge, -math.huge, -math.huge
	for _, p in zone.Sol:GetChildren() do
		if p:IsA("BasePart") then
			local a, b = aabb(p)
			x0, x1, z0, z1, sol =
				math.min(x0, a.X), math.max(x1, b.X), math.min(z0, a.Z), math.max(z1, b.Z), math.max(sol, b.Y)
		end
	end
	local M = zone.Murs
	local gb0, gb1 = aabb(M.MurGaucheBas)
	local gh0, gh1 = aabb(M.MurGaucheHaut)
	local _, db1 = aabb(M.MurDroitBas)
	local dh0, dh1 = aabb(M.MurDroitHaut)
	return {
		x0 = x0,
		x1 = x1,
		zc = (z0 + z1) / 2,
		largeur = z1 - z0,
		sol = sol,
		yC = gb1.Y, -- corniche
		yS = gh1.Y, -- sommet
		gFace = gh1.Z, -- face de l'étage du haut, côté gauche (z le plus grand)
		gDos = math.min(gh0.Z, gb0.Z), -- bord extérieur gauche
		dFace = dh0.Z,
		dDos = math.max(dh1.Z, db1.Z),
	}
end

local function decorerZone(zone, i, th)
	local g = lireZone(zone)
	local k = g.largeur / LARGEUR_ZONE_1
	local r = Random.new(9100 + i)
	local L = g.x1 - g.x0
	local H = g.yS - g.yC
	local dossier = Instance.new("Folder")
	dossier.Name = "DecorCiel"
	local n = {}
	local function compte(nom)
		n[nom] = (n[nom] or 0) + 1
	end
	local function ranger(m, cf)
		m:PivotTo(cf)
		m.Parent = dossier
		return m
	end

	-- Décor déjà posé sur les sommets : les éléments posés dessus l'évitent
	local occupes = {}
	for _, nom in { "Decor", "DecorMurs", "Surprises" } do
		local d = zone:FindFirstChild(nom)
		if d then
			for _, m in d:GetChildren() do
				if m:IsA("Model") then
					local a0, a1 = boite(m)
					if a1.Y > g.yS - 2 then
						table.insert(occupes, { a0, a1 })
					end
				end
			end
		end
	end
	local function libre(m)
		local a0, a1 = boite(m)
		for _, o in occupes do
			if chevauche(a0, a1, o[1], o[2]) then
				return false
			end
		end
		table.insert(occupes, { a0, a1 })
		return true
	end
	local cotes = {
		{ face = g.gFace, dos = g.gDos, sens = -1 }, -- sens : vers l'extérieur du couloir
		{ face = g.dFace, dos = g.dDos, sens = 1 },
	}
	local function milieuSommet(c)
		return (c.face + c.dos) / 2
	end

	-- Nuages
	local stN = NUAGES[th.nuage]
	for _ = 1, th.nNuages or R.nuages do
		local s = E(r, 0.8, 1.5) * k
		local m = nuage(r, s, stN)
		local c = D.choix(r, cotes)
		local z = c.dos + c.sens * E(r, R.ecartNuages[1], R.ecartNuages[2]) * k
		if r:NextNumber() < 0.25 then
			z = g.zc + E(r, -0.3, 0.3) * g.largeur -- quelques-uns au-dessus du couloir
		end
		local y = g.yS + E(r, R.hauteurNuages[1], R.hauteurNuages[2]) * k
		ranger(m, CFrame.new(E(r, g.x0, g.x1), y, z) * CFrame.Angles(0, math.rad(E(r, -20, 20)), 0))
		if stN.asteroide then
			anime(m, "Rotation", {
				Vitesse = E(r, 4, 10),
				AxeRotation = Vector3.new(E(r, -1, 1), 1, E(r, -1, 1)),
				Distance = R.porteeSommets,
			})
		else
			anime(
				m,
				"Flottement",
				{ Vitesse = E(r, 0.04, 0.08), Amplitude = E(r, 2, 4) * k, Distance = R.porteeSommets }
			)
		end
		compte("Nuages")
	end

	-- Arc-en-ciel : pieds au milieu des sommets, au milieu de la zone
	local xArc
	if th.arc then
		xArc = g.x0 + L * E(r, 0.4, 0.6)
		local zc = (milieuSommet(cotes[1]) + milieuSommet(cotes[2])) / 2
		local rayonInt = (milieuSommet(cotes[2]) - milieuSommet(cotes[1])) / 2 - 3 * #ARC * k / 2
		local arc = ranger(arcEnCiel(rayonInt, 3 * k, 4 * k), CFrame.new(xArc, g.yS, zc))
		arc.LevelOfDetail = Enum.ModelLevelOfDetail.SLIM -- vu de loin (95_lointain.luau)
		compte("ArcEnCiel")
	end

	-- Montgolfières : au-dessus des murs ou du couloir, haut
	for _ = 1, th.ballons or 0 do
		local s = E(r, 1.1, 1.6) * k
		local m = montgolfiere(r, s)
		local c = D.choix(r, cotes)
		local z = r:NextNumber() < 0.4 and g.zc + E(r, -0.3, 0.3) * g.largeur or c.dos + c.sens * E(r, 10, 120) * k
		ranger(
			m,
			CFrame.new(E(r, g.x0 + 20, g.x1 - 20), g.yS + E(r, 45, 90) * k, z)
				* CFrame.Angles(0, math.rad(E(r, 0, 90)), 0)
		)
		anime(m, "Balancement", {
			Vitesse = E(r, 0.12, 0.2),
			Amplitude = E(r, 3, 5),
			AxeRotation = Vector3.new(1, 0, 0.4),
			Distance = R.porteeSommets,
		})
		compte("Montgolfieres")
	end
	-- Dirigeable : tourne lentement en grand cercle au-dessus d'un côté
	if th.dirigeable then
		local s = E(r, 1.3, 1.8) * k
		local rayonCercle = E(r, 70, 110) * k
		local m = dirigeable(r, s, rayonCercle)
		local c = D.choix(r, cotes)
		ranger(
			m,
			CFrame.new(E(r, g.x0 + L * 0.3, g.x1 - L * 0.3), g.yS + E(r, 60, 100) * k, c.dos + c.sens * 60 * k)
				* CFrame.Angles(0, math.rad(E(r, 0, 360)), 0)
		)
		anime(m, "Rotation", { Vitesse = E(r, 2, 3.5), Distance = R.porteeSommets + rayonCercle })
		compte("Dirigeable")
	end

	-- Cascade du ciel : derrière un mur, tombe dans le vide
	if th.chute then
		local c = cotes[(i % 2) + 1]
		local yNuage = g.yS + E(r, 35, 55) * k
		local h = yNuage - (g.sol - 260 * k)
		local stNuage = (stN.asteroide and NUAGES.brume) or stN
		local m, filets = cascadeCiel(r, k, h, CHUTES[th.chute], stNuage)
		local x = g.x0 + L * E(r, 0.2, 0.8)
		if xArc and math.abs(x - xArc) < 40 * k then
			x = xArc + (x < xArc and -50 or 50) * k
		end
		ranger(
			m,
			CFrame.new(x, yNuage, c.dos + c.sens * E(r, 25, 45) * k) * CFrame.Angles(0, c.sens > 0 and 0 or math.pi, 0)
		)
		for _, f in filets do
			anime(f[1], "Navette", {
				Vitesse = 45 * k / (2 * f[2]),
				Amplitude = f[2],
				AxeRotation = Vector3.new(0, -1, 0),
				Distance = R.porteeSommets,
			})
		end
		compte("CascadeCiel")
	end

	-- Pont : d'une face du haut à l'autre, au-dessus du vol
	if th.pont then
		local x = g.x0 + L * E(r, 0.2, 0.8)
		if xArc and math.abs(x - xArc) < 50 * k then
			x = xArc + (x < xArc and -70 or 70) * k
		end
		local span = g.dFace - g.gFace
		local y = g.yC + H * 0.72
		local p = ranger(pont(r, k, span + 2 * k, PONTS[th.pont]), CFrame.new(x, y, (g.gFace + g.dFace) / 2))
		p.LevelOfDetail = Enum.ModelLevelOfDetail.SLIM
		compte("Pont")
	end

	-- Bannières : en haut des murs, au bord qui donne sur le couloir
	local couleur, accent = th.drapeau[1], th.drapeau[2]
	for _, c in cotes do
		for j = 1, R.bannieres do
			local x = g.x0 + L * (j - 0.5) / R.bannieres + E(r, -0.05, 0.05) * L
			local mat, fanion = banniere(k, couleur, accent)
			local cf = CFrame.new(x, g.yS, c.face + c.sens * 3 * k) * CFrame.Angles(0, c.sens > 0 and math.pi or 0, 0)
			mat:PivotTo(cf)
			if libre(mat) then
				mat.Parent = dossier
				ranger(fanion, cf)
				anime(fanion, "Balancement", {
					Vitesse = E(r, 0.5, 0.8),
					Amplitude = E(r, 10, 18),
					AxeRotation = Vector3.yAxis,
					Distance = R.porteeSommets,
				})
				compte("Bannieres")
			else
				mat:Destroy()
				fanion:Destroy()
			end
		end
	end

	-- Moulin ou éolienne : sur un sommet, pales tournées vers le couloir
	if th.moulin then
		for essai = 1, 8 do
			local c = cotes[((i + essai) % 2) + 1]
			local tour, pales, hMoyeu = moulin(r, k * 1.3, th.moulin)
			local cf = CFrame.new(E(r, g.x0 + 25 * k, g.x1 - 25 * k), g.yS, milieuSommet(c))
				* CFrame.Angles(0, c.sens > 0 and 0 or math.pi, 0)
			tour:PivotTo(cf)
			if libre(tour) then
				tour.Parent = dossier
				local devant = th.moulin == "eolienne" and -2.6 or -5.6
				ranger(pales, cf * CFrame.new(0, hMoyeu, devant * k * 1.3))
				anime(pales, "Rotation", {
					Vitesse = th.moulin == "eolienne" and 45 or 28,
					AxeRotation = Vector3.zAxis,
					Distance = R.porteeSommets,
				})
				compte(th.moulin == "eolienne" and "Eolienne" or "Moulin")
				break
			end
			tour:Destroy()
			pales:Destroy()
		end
	end

	-- Planètes géantes à l'horizon, de part et d'autre du couloir
	for j = 1, th.planetes or 0 do
		local st = PLANETES[((i + j) % #PLANETES) + 1]
		local d = E(r, 120, 200) * k
		local m, anneau = planete(r, d, st)
		local c = cotes[(j % 2) + 1]
		-- au-dessus des murs, de côté et devant : on la voit dans le ciel pendant le vol
		local cf = CFrame.new(
			g.x0 + L * (j == 1 and 0.75 or 0.35),
			g.yS + d * 0.6 + E(r, 30, 80) * k,
			c.dos + c.sens * (d * 0.5 + E(r, 20, 80) * k)
		) * CFrame.Angles(0, math.rad(E(r, 0, 90)), 0)
		ranger(m, cf)
		anime(m, "Rotation", { Vitesse = E(r, 1, 2), Distance = R.porteeLointaine })
		m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- toujours chargée : on la voit de très loin
		if anneau then
			ranger(anneau, cf * CFrame.Angles(math.rad(E(r, 15, 28)), 0, math.rad(E(r, -12, 12))))
			anime(anneau, "Rotation", { Vitesse = E(r, 4, 7), Distance = R.porteeLointaine })
			anneau.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		end
		compte("Planetes")
	end

	local ancien = zone:FindFirstChild("DecorCiel")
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

local enregistrement = ChangeHistoryService:TryBeginRecording("Décor du ciel (H-059)")
local zones = {}
for _, z in map.Couloir:GetChildren() do
	local i = tonumber(z.Name:match("^Zone(%d+)$"))
	if i then
		zones[i] = z
	end
end
local total, detail = 0, {}
local SEULES = _G.DecorCielZones -- facultatif : { [1] = true, … } pour ne refaire que certaines zones
for i = 1, #zones do
	local zone = zones[i]
	local th = zone and THEMES[zone:GetAttribute("Biome")]
	if th and (not SEULES or SEULES[i]) then
		local n, parts = decorerZone(zone, i, th)
		total += parts
		local t = {}
		for nom, v in n do
			table.insert(t, nom .. " " .. v)
		end
		table.sort(t)
		table.insert(detail, ("Zone%d : %d pièces (%s)"):format(i, parts, table.concat(t, ", ")))
		task.wait()
	end
end
if enregistrement then
	ChangeHistoryService:FinishRecording(enregistrement, Enum.FinishRecordingOperation.Commit)
end
return ("Décor du ciel : %d pièces\n%s"):format(total, table.concat(detail, "\n"))
