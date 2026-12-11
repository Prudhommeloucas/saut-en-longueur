--!nocheck
-- Machines à squat : échantillon de cinq cages (demande de KHALDI, 2026-12-04), début de T-409.
--   1 Simple   : cage de bois à deux montants, barre d'acier, un disque noir de chaque côté. Aucune fantaisie.
--   2 Diamant  : cage complète à quatre montants blanc nacré, sécurités et liserés en cristal bleu,
--                diamants lumineux sur les montants, disques bleus et blancs, disques de rechange au dos, paillettes.
--   3 Galaxie  : socle à trois marches bordé de Neon, montants nuit à bandes lumineuses, étoiles d'or au sommet,
--                planète à anneau qui flotte au-dessus de la cage, disques en planètes à anneau, cristaux qui
--                flottent autour, cercle de lumière sous le joueur, poussière d'étoiles.
--   4 Foret    : (organique) troncs noueux à racines, arche de branches, feuillage en cubes fleuri, lianes,
--                champignons, lucioles ; barre de bois clair, disques en rondins.
--   5 Recif    : (organique) troncs de corail rose à branches, arche de corail orange, coraux en tubes,
--                gorgone, algues, sable, rochers, étoiles de mer, bulles ; barre en os, disques en coquillages perlés.
-- Toutes ont un fin contour noir discret : un Highlight « Contour » sans remplissage (FillTransparency 1,
-- contour noir opaque, caché derrière les murs). Son épaisseur est fixe (1 à 2 pixels) ; Roblox n'en affiche
-- que 31 à la fois.
--
-- Repère commun : pivot au sol, au centre ; le joueur se tient au centre, sous la barre, tourné vers -Z.
-- La barre et ses disques forment un Model « Barre » (PrimaryPart « Axe ») que le code pourra poser sur les
-- épaules du joueur pendant les squats (T-302) ; au repos elle est sur les crochets, à 4,7 au-dessus du socle.
-- Studs sur toutes les faces des blocs (Direction artistique) ; barre et disques en cylindres, le Neon lisse.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace tout. Construit :
--   - ServerStorage.MachinesSquat.<Nom> (attributs Style, Niveau) ;
--   - Workspace.VitrineSquat : les cinq côte à côte, loin de la map, avec un mannequin R15 sous chaque barre.
--     La supprimer après usage.

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local ORIGINE = Vector3.new(0, 300, 4200)
local ECART = 22
local MANNEQUINS = true

local function rgb(h)
	return Color3.fromHex(h)
end

local S = Enum.SurfaceType
local NEON = Enum.Material.Neon
local CYL = Enum.PartType.Cylinder
local BOULE = Enum.PartType.Ball
local ETINCELLE = "rbxasset://textures/particles/sparkles_main.dds"

-- Une Part ancrée. o : materiau, transparence, collision (false), forme, ombre (false).
local function part(parent, nom, couleur, taille, cf, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = taille
	p.CFrame = cf
	p.Color = rgb(couleur)
	p.Material = o.materiau or Enum.Material.Plastic
	p.Transparency = o.transparence or 0
	p.CanCollide = o.collision ~= false
	p.CastShadow = o.ombre ~= false
	if o.forme then
		p.Shape = o.forme
	end
	local avecStuds = p.Material ~= NEON and not o.forme
	for _, face in { "Top", "Front", "Back", "Left", "Right" } do
		p[face .. "Surface"] = avecStuds and S.Studs or S.Smooth
	end
	p.BottomSurface = avecStuds and S.Inlet or S.Smooth
	p.Parent = parent
	return p
end

-- Cylindre dont l'axe suit X (barre, disques vus de face sur la barre)
local function cyl(parent, nom, couleur, long, diam, cf, o)
	o = o or {}
	o.forme = CYL
	return part(parent, nom, couleur, Vector3.new(long, diam, diam), cf, o)
end

-- Cylindre posé à plat (axe vertical)
local function disqueSol(parent, nom, couleur, diam, epais, cf, o)
	o = o or {}
	o.forme = CYL
	return part(parent, nom, couleur, Vector3.new(epais, diam, diam), cf * CFrame.Angles(0, 0, math.rad(90)), o)
end

local function contour(m)
	local h = Instance.new("Highlight")
	h.Name = "Contour"
	h.FillTransparency = 1
	h.OutlineColor = Color3.new(0, 0, 0)
	h.OutlineTransparency = 0 -- le trait ne fait que 1 à 2 pixels : à 0,35 il ne se voyait presque plus
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = m
end

local function paillettes(p, couleurs, taux, o)
	o = o or {}
	local e = Instance.new("ParticleEmitter")
	e.Name = "Paillettes"
	e.Texture = ETINCELLE
	e.Color = ColorSequence.new(rgb(couleurs[1]), rgb(couleurs[2] or couleurs[1]))
	e.LightEmission = 1
	e.Rate = taux
	e.Lifetime = NumberRange.new(o.vieMin or 1, o.vieMax or 2)
	e.Speed = NumberRange.new(o.vitesse or 0.6)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, o.taille or 0.35),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Acceleration = o.acceleration or Vector3.zero
	e.Parent = p
	return e
end

-- Cotes communes (au-dessus du socle) ----------------------------------------------------------------------
local X_MONTANT = 3.4 -- demi-écart des montants
local Y_CROCHET = 4.4 -- milieu des crochets
local Y_BARRE = 4.7 -- axe de la barre au repos
local Z_BARRE = -0.05

-- Crochet en J sur la face avant d'un montant (face à z = zFace), du côté s
local function crochet(m, couleur, base, s, zFace)
	part(m, "Crochet", couleur, Vector3.new(0.6, 0.3, 0.75), base * CFrame.new(s * X_MONTANT, Y_CROCHET, zFace - 0.375))
	part(
		m,
		"Butee",
		couleur,
		Vector3.new(0.6, 0.55, 0.2),
		base * CFrame.new(s * X_MONTANT, Y_CROCHET + 0.27, zFace - 0.85)
	)
end

-- Barre : axe, manchons, colliers et disques. disques = { { couleur, diametre, epaisseur, o }, ... } du
-- collier vers l'extérieur.
local function barre(m, base, o)
	local b = Instance.new("Model")
	b.Name = "Barre"
	local c = base * CFrame.new(0, Y_BARRE, Z_BARRE)
	local axe = cyl(b, "Axe", o.axe, 8.2, 0.28, c)
	b.PrimaryPart = axe
	for _, s in { -1, 1 } do
		cyl(b, "Manchon", o.manchon, 1.5, 0.42, c * CFrame.new(s * 4.75, 0, 0))
		cyl(b, "Collier", o.collier, 0.16, 0.62, c * CFrame.new(s * 3.95, 0, 0), o.collierO)
		local x = 4.05
		for _, d in o.disques do
			local cf = c * CFrame.new(s * (x + d[3] / 2), 0, 0)
			if d.planete then
				part(b, "Planete", d[1], Vector3.new(d[2], d[2], d[2]), cf, { forme = BOULE })
				cyl(b, "Anneau", d.anneau, 0.12, d[2] * 1.45, cf, { materiau = NEON, collision = false })
			elseif d.coquille then
				-- coquillage : boule aplatie, bord rose et perle sur la face extérieure
				part(b, "Coquille", d[1], Vector3.new(d[3], d[2], d[2]), cf, { forme = BOULE })
				cyl(b, "Bord", d.bord, 0.1, d[2] + 0.06, cf)
				part(b, "Perle", "#FFFFFF", Vector3.new(0.6, 0.6, 0.6), cf * CFrame.new(s * d[3] * 0.42, 0, 0), {
					forme = BOULE,
					materiau = Enum.Material.SmoothPlastic,
				})
			else
				-- couches : cernes concentriques un peu plus épais que le disque (rondin vu de face)
				for _, k in d.couches or {} do
					cyl(b, "Cerne", k[1], d[3] + k[3], k[2], cf)
				end
				cyl(b, "Disque", d[1], d[3], d[2], cf, d[4])
			end
			x += d[3] + 0.02
		end
	end
	b.Parent = m
	return b
end

local function socleModele(m, nom, couleur, taille, cf)
	local s = part(m, nom, couleur, taille, cf)
	m.PrimaryPart = s
	return s
end

---------------------------------------------------------------- 1. Simple
local function simple(cf)
	local m = Instance.new("Model")
	m.Name = "Simple"
	local BOIS, BOIS_CLAIR, SOL = "#B88A4A", "#C59C59", "#5A5E66"
	socleModele(m, "Socle", SOL, Vector3.new(9, 0.5, 7), cf * CFrame.new(0, 0.25, 0))
	local base = cf * CFrame.new(0, 0.5, 0)
	local zM = 0.8 -- centre des montants
	for _, s in { -1, 1 } do
		part(m, "Montant", BOIS, Vector3.new(0.8, 8.6, 0.8), base * CFrame.new(s * X_MONTANT, 4.3, zM))
		part(m, "Pied", BOIS, Vector3.new(0.9, 0.6, 4), base * CFrame.new(s * X_MONTANT, 0.3, zM))
		crochet(m, "#6E747C", base, s, zM - 0.4)
	end
	-- traverse plus courte, plus fine et plus basse que les montants : aucune face dans le même plan
	part(m, "Traverse", BOIS_CLAIR, Vector3.new(7.4, 0.7, 0.65), base * CFrame.new(0, 8.15, zM))
	barre(m, base, {
		axe = "#9AA0A6",
		manchon = "#B4BAC1",
		collier = "#6E747C",
		disques = { { "#2B2B2E", 2.4, 0.35 } },
	})
	return m
end

---------------------------------------------------------------- 2. Diamant
local function diamant(cf)
	local m = Instance.new("Model")
	m.Name = "Diamant"
	local NACRE, BLEU_GRIS, CRISTAL, GEMME = "#E8F3F8", "#A8C4D4", "#7DE6FF", "#8EF1FF"
	local verre = { transparence = 0.25 }
	socleModele(m, "Socle", "#3A4250", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	-- liseré de cristal sur le bord du socle
	part(m, "Lisere", CRISTAL, Vector3.new(11, 0.12, 0.4), base * CFrame.new(0, 0.06, -4.3), verre)
	part(m, "Lisere", CRISTAL, Vector3.new(11, 0.12, 0.4), base * CFrame.new(0, 0.06, 4.3), verre)
	part(m, "Lisere", CRISTAL, Vector3.new(0.4, 0.12, 8.2), base * CFrame.new(-5.3, 0.06, 0), verre)
	part(m, "Lisere", CRISTAL, Vector3.new(0.4, 0.12, 8.2), base * CFrame.new(5.3, 0.06, 0), verre)
	local zAv, zAr, H = 0.8, 3.4, 8.8
	for _, s in { -1, 1 } do
		for _, z in { zAv, zAr } do
			part(m, "Montant", NACRE, Vector3.new(0.75, H, 0.75), base * CFrame.new(s * X_MONTANT, H / 2, z))
			-- diamant au sommet : cube de cristal tourné, cœur en Neon
			local g = base * CFrame.new(s * X_MONTANT, H + 0.55, z) * CFrame.Angles(math.rad(45), 0, math.rad(45))
			part(m, "Gemme", GEMME, Vector3.new(0.7, 0.7, 0.7), g, { transparence = 0.3, collision = false })
			part(m, "Coeur", "#C8FAFF", Vector3.new(0.35, 0.35, 0.35), g, { materiau = NEON, collision = false })
		end
		-- rangée de trous (bande) sur la face avant des montants de devant
		part(m, "Trous", BLEU_GRIS, Vector3.new(0.25, 6.4, 0.06), base * CFrame.new(s * X_MONTANT, 4.4, zAv - 0.43))
		part(m, "Pied", BLEU_GRIS, Vector3.new(0.85, 0.5, 4.2), base * CFrame.new(s * X_MONTANT, 0.25, (zAv + zAr) / 2))
		part(
			m,
			"TraverseCote",
			NACRE,
			Vector3.new(0.65, 0.5, 2),
			base * CFrame.new(s * X_MONTANT, H - 0.36, (zAv + zAr) / 2) -- dessus plus bas que les traverses avant
		)
		-- sécurité en cristal, à hauteur de squat profond
		part(
			m,
			"Securite",
			CRISTAL,
			Vector3.new(0.4, 0.4, 4.6),
			base * CFrame.new(s * (X_MONTANT - 0.6), 2.4, (zAv + zAr) / 2 - 0.4),
			verre
		)
		crochet(m, BLEU_GRIS, base, s, zAv - 0.375)
		-- range-disques au dos : cheville et disque de rechange
		cyl(m, "Cheville", BLEU_GRIS, 0.9, 0.3, base * CFrame.new(s * (X_MONTANT + 0.8), 2, zAr))
		cyl(
			m,
			"DisqueRechange",
			"#2F8BFF",
			0.4,
			2.6,
			base * CFrame.new(s * (X_MONTANT + 0.75), 2, zAr),
			{ collision = false }
		)
	end
	-- traverses en retrait des montants (dessus, bouts et faces) : pas de faces superposées
	local haut = part(m, "TraverseAvant", NACRE, Vector3.new(7.3, 0.55, 0.65), base * CFrame.new(0, H - 0.32, zAv))
	part(m, "TraverseArriere", NACRE, Vector3.new(7.3, 0.55, 0.65), base * CFrame.new(0, H - 0.32, zAr))
	part(m, "Plaque", CRISTAL, Vector3.new(3.2, 1, 0.2), base * CFrame.new(0, H + 0.2, zAv - 0.25), verre)
	part(
		m,
		"PlaqueCoeur",
		"#C8FAFF",
		Vector3.new(0.5, 0.5, 0.1),
		base * CFrame.new(0, H + 0.2, zAv - 0.36) * CFrame.Angles(0, 0, math.rad(45)),
		{ materiau = NEON, collision = false }
	)
	paillettes(haut, { "#C8FAFF", "#FFFFFF" }, 3, { vieMin = 1.5, vieMax = 2.5, taille = 0.3 })
	barre(m, base, {
		axe = "#C9D1D9",
		manchon = "#E8F3F8",
		collier = CRISTAL,
		collierO = { transparence = 0.2 },
		disques = {
			{ "#2F8BFF", 2.6, 0.45 },
			{ "#F4F8FB", 1.9, 0.3 },
			{ CRISTAL, 1.4, 0.2, { transparence = 0.2 } },
		},
	})
	return m
end

---------------------------------------------------------------- 3. Galaxie
local function galaxie(cf)
	local m = Instance.new("Model")
	m.Name = "Galaxie"
	local NUIT, VIOLET, ORCHIDEE = "#1A0F3A", "#2A1860", "#3B2390"
	local MAGENTA, CYAN, OR = "#FF3DF2", "#33E6FF", "#FFD84A"
	local neon = { materiau = NEON, collision = false }
	-- socle en trois marches, bord de la dernière en Neon
	socleModele(m, "Socle", NUIT, Vector3.new(13, 0.5, 11), cf * CFrame.new(0, 0.25, 0))
	part(m, "Marche", VIOLET, Vector3.new(11.4, 0.4, 9.4), cf * CFrame.new(0, 0.7, 0))
	part(m, "Marche", ORCHIDEE, Vector3.new(10, 0.3, 8), cf * CFrame.new(0, 1.05, 0))
	local base = cf * CFrame.new(0, 1.2, 0)
	part(m, "Bord", MAGENTA, Vector3.new(10.1, 0.1, 0.2), base * CFrame.new(0, 0, -4), neon)
	part(m, "Bord", MAGENTA, Vector3.new(10.1, 0.1, 0.2), base * CFrame.new(0, 0, 4), neon)
	part(m, "Bord", MAGENTA, Vector3.new(0.2, 0.1, 7.8), base * CFrame.new(-5, 0, 0), neon)
	part(m, "Bord", MAGENTA, Vector3.new(0.2, 0.1, 7.8), base * CFrame.new(5, 0, 0), neon)
	-- cercle de lumière sous le joueur
	local cercle = disqueSol(
		m,
		"Cercle",
		CYAN,
		3.4,
		0.06,
		base * CFrame.new(0, 0.03, -0.2),
		{ materiau = NEON, collision = false, transparence = 0.35 }
	)
	paillettes(
		cercle,
		{ CYAN, MAGENTA },
		6,
		{ acceleration = Vector3.new(0, 1.5, 0), vitesse = 0.3, vieMin = 1.5, vieMax = 2.5, taille = 0.25 }
	)
	local zAv, zAr, H = 0.8, 3.4, 9.2
	for _, s in { -1, 1 } do
		for _, z in { zAv, zAr } do
			part(m, "Montant", VIOLET, Vector3.new(0.8, H, 0.8), base * CFrame.new(s * X_MONTANT, H / 2, z))
			-- bande lumineuse sur la face extérieure
			part(
				m,
				"Bande",
				z == zAv and CYAN or MAGENTA,
				Vector3.new(0.06, H - 1.2, 0.25),
				base * CFrame.new(s * (X_MONTANT + 0.42), H / 2, z),
				neon
			)
			-- étoile d'or à huit branches au sommet
			local e = base * CFrame.new(s * X_MONTANT, H + 0.6, z)
			part(m, "Etoile", OR, Vector3.new(0.85, 0.85, 0.25), e, neon)
			part(m, "Etoile", OR, Vector3.new(0.85, 0.85, 0.32), e * CFrame.Angles(0, 0, math.rad(45)), neon)
		end
		part(m, "Pied", NUIT, Vector3.new(0.9, 0.5, 4.3), base * CFrame.new(s * X_MONTANT, 0.25, (zAv + zAr) / 2))
		part(
			m,
			"TraverseCote",
			NUIT,
			Vector3.new(0.7, 0.5, 2),
			base * CFrame.new(s * X_MONTANT, H - 0.36, (zAv + zAr) / 2) -- dessus plus bas que les traverses avant
		)
		part(
			m,
			"Securite",
			CYAN,
			Vector3.new(0.35, 0.35, 4.6),
			base * CFrame.new(s * (X_MONTANT - 0.6), 2.4, (zAv + zAr) / 2 - 0.4),
			{ materiau = NEON, transparence = 0.15 }
		)
		crochet(m, OR, base, s, zAv - 0.4)
		-- cristaux qui flottent à l'extérieur
		for i, c in { { 3.2, 0.2, MAGENTA, 0.7 }, { 6, -0.4, CYAN, 0.5 } } do
			local cc = base
				* CFrame.new(s * (X_MONTANT + 1.6 + i * 0.3), c[1], 2.1 + c[2])
				* CFrame.Angles(math.rad(45), math.rad(20 * s), math.rad(45))
			part(
				m,
				"Cristal",
				c[3],
				Vector3.new(c[4], c[4] * 1.8, c[4]),
				cc,
				{ materiau = NEON, collision = false, transparence = 0.1 }
			)
		end
	end
	local avant = part(m, "TraverseAvant", NUIT, Vector3.new(7.4, 0.55, 0.7), base * CFrame.new(0, H - 0.32, zAv))
	part(m, "TraverseArriere", NUIT, Vector3.new(7.4, 0.55, 0.7), base * CFrame.new(0, H - 0.32, zAr))
	part(m, "Filet", CYAN, Vector3.new(7.6, 0.08, 0.06), base * CFrame.new(0, H - 0.45, zAv - 0.43), neon)
	-- planète à anneau au-dessus de la cage, sur une colonne de lumière
	local zP = (zAv + zAr) / 2
	part(m, "Colonne", MAGENTA, Vector3.new(0.2, 1.3, 0.2), base * CFrame.new(0, H + 0.65, zP), neon)
	local pc = base * CFrame.new(0, H + 2.4, zP)
	local planete = part(m, "Planete", "#6A3DFF", Vector3.new(2.6, 2.6, 2.6), pc, { forme = BOULE, collision = false })
	part(
		m,
		"Bande",
		"#9C7BFF",
		Vector3.new(2.7, 0.5, 2.7),
		pc * CFrame.new(0, 0.45, 0),
		{ forme = BOULE, collision = false, transparence = 0.4 }
	)
	cyl(
		m,
		"Anneau",
		MAGENTA,
		0.1,
		4.6,
		pc * CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(math.rad(20), 0, 0),
		neon
	)
	part(
		m,
		"Lune",
		"#F4F0FF",
		Vector3.new(0.6, 0.6, 0.6),
		pc * CFrame.new(2.4, 0.9, -0.6),
		{ forme = BOULE, collision = false }
	)
	paillettes(planete, { "#FFFFFF", OR }, 5, { vitesse = 1.2, vieMin = 1, vieMax = 2, taille = 0.4 })
	paillettes(avant, { MAGENTA, CYAN }, 3, { vitesse = 0.5, taille = 0.3 })
	barre(m, base, {
		axe = "#E9E4FF",
		manchon = OR,
		collier = MAGENTA,
		collierO = { materiau = NEON },
		disques = {
			{ "#6A3DFF", 2.3, 2.3, planete = true, anneau = CYAN },
		},
	})
	return m
end

---------------------------------------------------------------- Outils des machines organiques
-- Bloc tendu entre deux points a et b (Vector3 dans le repère base), section l × e
local function segment(m, nom, couleur, base, a, b, l, e, o)
	local d = (b - a).Magnitude
	return part(m, nom, couleur, Vector3.new(l, e or l, d + 0.25), base * CFrame.lookAt((a + b) / 2, b), o)
end

-- Points d'une courbe de Bézier quadratique
local function courbe(p0, p1, p2, n)
	local pts = {}
	for i = 0, n do
		local t = i / n
		local u = 1 - t
		table.insert(pts, p0 * u * u + p1 * 2 * u * t + p2 * t * t)
	end
	return pts
end

-- Suite de segments le long d'une ligne de points, couleurs en alternance
local function ligne(m, nom, couleurs, base, pts, l)
	for i = 1, #pts - 1 do
		-- un segment sur deux plus fin : les bouts qui se recouvrent n'ont pas de face dans le même plan
		segment(m, nom, couleurs[(i - 1) % #couleurs + 1], base, pts[i], pts[i + 1], i % 2 == 0 and l * 0.86 or l)
	end
end

-- Montant noueux : n blocs empilés, un peu décalés et tournés, de plus en plus fins
local function tronc(m, nom, couleurs, base, x, z, h, larg, n, rng)
	local dh, y = h / n, 0
	for i = 1, n do
		-- un bloc sur deux plus fin (nœuds) et des décalages plus petits que l'écart des largeurs :
		-- deux blocs voisins n'ont jamais de faces dans le même plan
		local w = larg * (1 - 0.14 * (i - 1) / n) * (i % 2 == 0 and 0.84 or 1)
		local r = math.rad(rng:NextNumber(-4, 4))
		local cf = base
			* CFrame.new(x + rng:NextNumber(-0.03, 0.03), y + dh / 2, z + rng:NextNumber(-0.03, 0.03))
			* CFrame.Angles(0, r * 3, r)
		part(m, nom, couleurs[(i - 1) % #couleurs + 1], Vector3.new(w, dh + 0.12, w), cf)
		y += dh
	end
end

-- Part invisible qui ne sert qu'à émettre des particules dans son volume
local function zoneParticules(m, nom, base, taille, pos)
	local p =
		part(m, nom, "#FFFFFF", taille, base * CFrame.new(pos), { transparence = 1, collision = false, ombre = false })
	p.CanQuery = false
	p.CanTouch = false
	return p
end

---------------------------------------------------------------- 4. Forêt
local function foret(cf)
	local m = Instance.new("Model")
	m.Name = "Foret"
	local rng = Random.new(7)
	local HERBE = { "#4CC23A", "#62D447", "#3DAE33" }
	local ECORCE = { "#7B4E2E", "#8E5E36", "#6E4428" }
	local FEUILLES = { "#3FAE3A", "#5BC94A", "#2E8F34", "#74D957" }
	socleModele(m, "Socle", "#8A5A3B", Vector3.new(10, 0.5, 8), cf * CFrame.new(0, 0.25, 0))
	part(m, "Herbe", HERBE[1], Vector3.new(9.4, 0.3, 7.2), cf * CFrame.new(0, 0.65, 0))
	local base = cf * CFrame.new(0, 0.8, 0)
	-- touffes d'herbe en relief, irrégulières
	for i, t in
		{
			{ -2.8, 1.8, 3.6, 2.8 },
			{ 2.6, -1.9, 3.8, 2.6 },
			{ 3, 2.3, 2.6, 2.2 },
			{ -3.2, -2.4, 2.6, 1.8 },
			{ 0.6, 2.9, 2.8, 1.2 },
		}
	do
		part(
			m,
			"Touffe",
			HERBE[i % 3 + 1],
			Vector3.new(t[3], 0.1 + i * 0.03, t[4]), -- épaisseurs différentes : dessus jamais au même niveau
			base * CFrame.new(t[1], (0.1 + i * 0.03) / 2, t[2]) * CFrame.Angles(0, math.rad(rng:NextNumber(-12, 12)), 0)
		)
	end
	local zM = 0.8
	for _, s in { -1, 1 } do
		tronc(m, "Tronc", ECORCE, base, s * X_MONTANT, zM, 8.2, 1.15, 5, rng)
		-- racines qui plongent dans la terre
		for _, d in { Vector3.new(s, 0, -0.5), Vector3.new(s * 0.7, 0, 0.8), Vector3.new(-s * 0.3, 0, -1) } do
			local a = Vector3.new(s * X_MONTANT, 0.9, zM) + d.Unit * 0.35
			segment(m, "Racine", ECORCE[3], base, a, a + d.Unit * 1.7 - Vector3.new(0, 0.85, 0), 0.45)
		end
		-- marques d'écorce sur la face avant (loin des crochets)
		for _, y in { 1.6, 3.1, 6.4 } do
			part(
				m,
				"Ecorce",
				"#563520",
				Vector3.new(0.3, 0.55, 0.08),
				base * CFrame.new(s * X_MONTANT + rng:NextNumber(-0.25, 0.25), y, zM - 0.58)
			)
		end
		crochet(m, ECORCE[3], base, s, zM - 0.55)
		-- petites branches qui sortent du haut des troncs
		segment(m, "Branche", ECORCE[2], base, Vector3.new(s * X_MONTANT, 7.4, zM), Vector3.new(s * 5, 9.2, 0.3), 0.5)
		segment(
			m,
			"Branche",
			ECORCE[1],
			base,
			Vector3.new(s * X_MONTANT, 7.8, zM),
			Vector3.new(s * 2.3, 9.7, 2.1),
			0.45
		)
	end
	-- arche de branches entre les deux troncs
	ligne(
		m,
		"Arche",
		ECORCE,
		base,
		courbe(Vector3.new(-X_MONTANT, 7.9, zM), Vector3.new(0, 10.3, zM), Vector3.new(X_MONTANT, 7.9, zM), 5),
		0.8
	)
	-- feuillage en touffes de cubes, dessus plus clair
	local touffes = {
		{ -4.7, 9.5, 0.4, 2.2 },
		{ -2.6, 10.5, 1.2, 2.6 },
		{ 0, 11.1, 0.7, 2.9 },
		{ 2.6, 10.5, 1.1, 2.5 },
		{ 4.8, 9.6, 0.4, 2.1 },
		{ -1.3, 10.3, -0.4, 1.8 },
		{ 1.5, 10.4, -0.3, 1.9 },
		{ 0.4, 10.2, 2.2, 2.3 },
	}
	for i, t in touffes do
		local c = base
			* CFrame.new(t[1], t[2], t[3])
			* CFrame.Angles(
				math.rad(rng:NextNumber(-10, 10)),
				math.rad(rng:NextNumber(-25, 25)),
				math.rad(rng:NextNumber(-10, 10))
			)
		part(m, "Feuillage", FEUILLES[(i - 1) % 3 + 1], Vector3.new(t[4], t[4] * 0.85, t[4]), c, { collision = false })
		part(
			m,
			"FeuillageHaut",
			FEUILLES[4],
			Vector3.new(t[4] * 0.7, 0.3, t[4] * 0.7),
			c * CFrame.new(0, t[4] * 0.425 + 0.1, 0),
			{ collision = false }
		)
		if i % 2 == 1 then
			-- une fleur sur le dessus
			part(
				m,
				"Fleur",
				i % 4 == 1 and "#FF7AB6" or "#FFE14D",
				Vector3.new(0.4, 0.4, 0.4),
				c * CFrame.new(rng:NextNumber(-0.5, 0.5), t[4] * 0.425 + 0.4, rng:NextNumber(-0.5, 0.5)),
				{ collision = false }
			)
		end
	end
	-- lianes qui pendent de l'arche, au-dessus de la tête du joueur
	for _, l in { { -2.2, 2.2 }, { -0.8, 1.6 }, { 1, 2 }, { 2.4, 2.3 } } do
		local yh = 7.9 + 1.2 * (1 - (l[1] / X_MONTANT) ^ 2) -- hauteur de l'arche à cet endroit
		part(
			m,
			"Liane",
			"#2E8F34",
			Vector3.new(0.14, l[2], 0.14),
			base * CFrame.new(l[1], yh - l[2] / 2, zM - 0.45),
			{ collision = false }
		)
		for k = 1, 2 do
			part(
				m,
				"Feuille",
				"#5BC94A",
				Vector3.new(0.45, 0.1, 0.3),
				base
					* CFrame.new(l[1] + (k == 1 and 0.22 or -0.22), yh - l[2] * k / 2.6, zM - 0.45)
					* CFrame.Angles(0, 0, math.rad(k == 1 and -25 or 25)),
				{ collision = false }
			)
		end
	end
	-- champignons au pied
	for _, c in { { -4.3, -2.8, 1 }, { 4.2, -3.1, 0.75 }, { -4.4, 3, 0.85 } } do
		local k = c[3]
		part(
			m,
			"Pied",
			"#F4EBDD",
			Vector3.new(0.35, 0.55, 0.35) * k,
			base * CFrame.new(c[1], 0.275 * k, c[2]),
			{ collision = false }
		)
		local ch = base * CFrame.new(c[1], (0.55 + 0.17) * k, c[2])
		part(m, "Chapeau", "#E8413A", Vector3.new(1, 0.35, 1) * k, ch, { collision = false })
		part(
			m,
			"Point",
			"#FFFFFF",
			Vector3.new(0.18, 0.06, 0.18) * k,
			ch * CFrame.new(0.22 * k, 0.2 * k, -0.15 * k),
			{ collision = false }
		)
		part(
			m,
			"Point",
			"#FFFFFF",
			Vector3.new(0.18, 0.06, 0.18) * k,
			ch * CFrame.new(-0.2 * k, 0.2 * k, 0.2 * k),
			{ collision = false }
		)
	end
	-- lucioles autour de la cage
	paillettes(
		zoneParticules(m, "Lucioles", base, Vector3.new(11, 7, 6), Vector3.new(0, 5, 0.8)),
		{ "#FFF27A", "#C8FF6A" },
		4,
		{ vitesse = 0.3, vieMin = 2, vieMax = 3, taille = 0.22 }
	)
	barre(m, base, {
		axe = "#C9A06A",
		manchon = "#7B4E2E",
		collier = "#5C3A22",
		disques = {
			{
				"#8E5E36",
				2.5,
				0.45,
				couches = { { "#D9B27A", 2.15, 0.08 }, { "#B8874F", 1.4, 0.16 }, { "#D9B27A", 0.75, 0.24 } },
			},
		},
	})
	return m
end

---------------------------------------------------------------- 5. Récif
local function recif(cf)
	local m = Instance.new("Model")
	m.Name = "Recif"
	local rng = Random.new(11)
	local CORAIL = { "#FF6F91", "#FF5C83", "#FF86A3" }
	local POINTE = "#FFC2D1"
	local ORANGE = { "#FF9A3D", "#FF8A2A", "#FFAE5C" }
	socleModele(m, "Socle", "#E0BB72", Vector3.new(10, 0.5, 8), cf * CFrame.new(0, 0.25, 0))
	part(m, "Sable", "#F2D38A", Vector3.new(9.4, 0.3, 7.2), cf * CFrame.new(0, 0.65, 0))
	local base = cf * CFrame.new(0, 0.8, 0)
	for i, t in { { -2.6, 2, 3.4, 2.4 }, { 2.8, -2, 3.2, 2.2 }, { 1.2, 2.6, 2.4, 1.4 } } do
		part(
			m,
			"SableClair",
			"#F8E4AE",
			Vector3.new(t[3], 0.07 + i * 0.03, t[4]),
			base
				* CFrame.new(t[1], (0.07 + i * 0.03) / 2, t[2])
				* CFrame.Angles(0, math.rad(rng:NextNumber(-15, 15)), 0)
		)
	end
	-- rochers
	for _, r in { { 4.2, 2.6, 1.3 }, { -4.3, -2.4, 0.9 }, { 3.6, 3.3, 0.7 } } do
		part(
			m,
			"Rocher",
			"#6F8FA6",
			Vector3.new(r[3], r[3] * 0.7, r[3] * 1.1),
			base
				* CFrame.new(r[1], r[3] * 0.3, r[2])
				* CFrame.Angles(0, math.rad(rng:NextNumber(0, 90)), math.rad(rng:NextNumber(-10, 10)))
		)
	end
	local zM = 0.8
	for _, s in { -1, 1 } do
		tronc(m, "Corail", CORAIL, base, s * X_MONTANT, zM, 8, 1.1, 5, rng)
		-- branches de corail en bois de cerf, pointes claires (pas devant les disques)
		for _, br in
			{
				{ 2, Vector3.new(s * 0.9, 1, 1.1) },
				{ 6.4, Vector3.new(s * 1.3, 1.1, -0.2) },
				{ 7.4, Vector3.new(s * 0.4, 1.2, 1) },
			}
		do
			local a = Vector3.new(s * X_MONTANT, br[1], zM)
			local b = a + br[2]
			segment(m, "Branche", CORAIL[2], base, a, b, 0.45)
			local c = b + Vector3.new(s * 0.25, 0.75, 0)
			segment(m, "Branche", CORAIL[3], base, b, c, 0.35)
			part(m, "Pointe", POINTE, Vector3.new(0.42, 0.42, 0.42), base * CFrame.new(c), { collision = false })
			local c2 = b + Vector3.new(-s * 0.1, 0.4, 0.5)
			segment(m, "Branche", CORAIL[1], base, b, c2, 0.3)
			part(m, "Pointe", POINTE, Vector3.new(0.34, 0.34, 0.34), base * CFrame.new(c2), { collision = false })
		end
		crochet(m, ORANGE[2], base, s, zM - 0.55)
		-- algue qui ondule au fond
		local pts, x = {}, s * 4.3
		for k = 0, 6 do
			table.insert(
				pts,
				Vector3.new(x + (k % 2 == 0 and 0 or s * 0.35), k * 1.05, 3.1 + (k % 2 == 0 and 0 or 0.2))
			)
		end
		ligne(m, "Algue", { "#3BAA5C", "#52C46F" }, base, pts, 0.32)
	end
	-- arche de corail orange
	local arche = courbe(Vector3.new(-X_MONTANT, 7.7, zM), Vector3.new(0, 10.5, zM), Vector3.new(X_MONTANT, 7.7, zM), 6)
	ligne(m, "Arche", ORANGE, base, arche, 0.85)
	-- coraux en tubes sur l'arche
	for i, t in { { -1.6, 0.9 }, { -1.1, 1.4 }, { 0.2, 1.1 }, { 0.7, 1.6 }, { 1.2, 0.8 } } do
		local yh = 7.7 + 1.4 * (1 - (t[1] / X_MONTANT) ^ 2) + 0.25 -- dessus de l'arche à cet endroit
		part(
			m,
			"Tube",
			i % 2 == 0 and "#FFD84A" or "#FFE98A",
			Vector3.new(0.36, t[2], 0.36),
			base * CFrame.new(t[1], yh + t[2] / 2, zM + rng:NextNumber(-0.2, 0.2)),
			{ collision = false }
		)
	end
	-- gorgone violette derrière l'arche : éventail de cinq lames à pointe claire
	local g = base * CFrame.new(-1.7, 9, zM + 0.6) * CFrame.Angles(0, 0, math.rad(15))
	for k = -2, 2 do
		local r = g * CFrame.Angles(0, 0, math.rad(k * 24))
		local long = 2.3 - math.abs(k) * 0.25
		local teinte = k % 2 == 0 and "#9B5CFF" or "#B37BFF"
		-- chaque lame un peu décalée en profondeur : elles se croisent à la base sans faces confondues
		local lame = r * CFrame.new(0, 0, k * 0.04)
		part(
			m,
			"Gorgone",
			teinte,
			Vector3.new(0.3, long, 0.1),
			lame * CFrame.new(0, long / 2, 0),
			{ collision = false }
		)
		part(m, "Gorgone", "#D9B8FF", Vector3.new(0.4, 0.4, 0.22), lame * CFrame.new(0, long, 0), { collision = false })
	end
	-- étoiles de mer et coquillages sur le sable
	for _, e in { { -3.4, -2.9, "#FF7A3D" }, { 2.6, 0.4, "#FFC43D" } } do -- hors des plaques de sable clair
		local c = base * CFrame.new(e[1], 0.06, e[2]) * CFrame.Angles(0, math.rad(rng:NextNumber(0, 72)), 0)
		-- centre plus large et plus haut que les bras : il couvre l'endroit où les bras se croisent
		part(m, "Etoile", e[3], Vector3.new(0.42, 0.12, 0.42), c, { collision = false })
		for k = 0, 4 do
			part(
				m,
				"Bras",
				e[3],
				Vector3.new(0.22, 0.08, 0.5),
				c * CFrame.Angles(0, math.rad(72 * k), 0) * CFrame.new(0, -0.01, -0.46), -- part du bord du centre
				{ collision = false }
			)
		end
	end
	for _, c in { { -1.8, -3.1, "#FFD6E0" }, { 4.1, 0.6, "#FFF4E6" }, { -4.2, 1.2, "#FFB8C8" } } do
		part(
			m,
			"Coquillage",
			c[3],
			Vector3.new(0.6, 0.25, 0.5),
			base * CFrame.new(c[1], 0.1, c[2]),
			{ forme = BOULE, collision = false }
		)
	end
	-- bulles immobiles et bulles qui montent
	for _, b in
		{
			{ -4.8, 3.2, -0.6, 0.5 },
			{ -5.2, 5.6, 0.2, 0.3 },
			{ 4.9, 2.6, -0.8, 0.4 },
			{ 5.3, 6.8, 1.4, 0.55 },
			{ 4.6, 9.2, 0.4, 0.3 },
			{ -4.6, 8.4, 1.5, 0.4 },
		}
	do
		part(
			m,
			"Bulle",
			"#CFF6FF",
			Vector3.new(b[4], b[4], b[4]),
			base * CFrame.new(b[1], b[2], b[3]),
			{ forme = BOULE, transparence = 0.45, collision = false, ombre = false }
		)
	end
	paillettes(
		zoneParticules(m, "Bulles", base, Vector3.new(9, 0.5, 6), Vector3.new(0, 0.5, 0.8)),
		{ "#CFF6FF", "#FFFFFF" },
		5,
		{
			vitesse = 0.4,
			vieMin = 3,
			vieMax = 4,
			taille = 0.25,
			acceleration = Vector3.new(0, 1.2, 0),
		}
	)
	barre(m, base, {
		axe = "#F4EFE3",
		manchon = "#E4D9C3",
		collier = CORAIL[2],
		disques = {
			{ "#FFD6E0", 2.5, 0.9, coquille = true, bord = "#FF9FB8" },
		},
	})
	return m
end

---------------------------------------------------------------- Mannequin (gris, figé)
local function mannequin(cfSol, parent)
	local d = Instance.new("HumanoidDescription")
	local gris = rgb("#8c929c")
	d.HeadColor, d.TorsoColor = gris, gris
	d.LeftArmColor, d.RightArmColor, d.LeftLegColor, d.RightLegColor = gris, gris, gris, gris
	local v = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	local animate = v:FindFirstChild("Animate")
	if animate then
		animate:Destroy()
	end
	local h = v:FindFirstChildOfClass("Humanoid")
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	for _, p in v:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
		end
	end
	local root = v:FindFirstChild("HumanoidRootPart")
	root.CFrame = cfSol * CFrame.new(0, h.HipHeight + root.Size.Y / 2, 0)
	local poses = { [root] = true }
	local encore = true
	while encore do
		encore = false
		for _, a in v:GetDescendants() do
			if a:IsA("Attachment") and a.Name:match("RigAttachment$") and poses[a.Parent] then
				for _, p in v:GetChildren() do
					local b = p:IsA("BasePart") and not poses[p] and p:FindFirstChild(a.Name)
					if b and b:IsA("Attachment") then
						p.CFrame = a.WorldCFrame * b.CFrame:Inverse()
						poses[p] = true
						encore = true
					end
				end
			end
		end
	end
	v.Name = "Mannequin"
	v.Parent = parent
	return v
end

---------------------------------------------------------------- Construction
local MACHINES = {
	{ nom = "Simple", style = "Bois", niveau = 1, f = simple, socle = 0.5 },
	{ nom = "Diamant", style = "Diamant", niveau = 19, f = diamant, socle = 0.6 },
	{ nom = "Galaxie", style = "Galaxie", niveau = 58, f = galaxie, socle = 1.2 },
	{ nom = "Foret", style = "Forêt", niveau = 10, f = foret, socle = 0.8 },
	{ nom = "Recif", style = "Récif", niveau = 13, f = recif, socle = 0.8 },
}

local dossier = ServerStorage:FindFirstChild("MachinesSquat")
if dossier then
	dossier:Destroy()
end
dossier = Instance.new("Folder")
dossier.Name = "MachinesSquat"

local ancienne = workspace:FindFirstChild("VitrineSquat")
if ancienne then
	ancienne:Destroy()
end
local vitrine = Instance.new("Model")
vitrine.Name = "VitrineSquat"
local sol = part(
	vitrine,
	"Sol",
	"#1FD40C",
	Vector3.new(ECART * #MACHINES + 10, 1, 30),
	CFrame.new(ORIGINE + Vector3.new((3 - #MACHINES) * ECART / 2, -0.5, 4))
)

for i, def in MACHINES do
	local m = def.f(CFrame.new())
	m:SetAttribute("Style", def.style)
	m:SetAttribute("Niveau", def.niveau)
	contour(m)
	-- pivot au sol, au centre, droit : avec une PrimaryPart, WorldPivot est ignoré (et le socle peut être un cylindre couché)
	m.PrimaryPart.PivotOffset = m.PrimaryPart.CFrame:Inverse()
	m.Parent = dossier
	local copie = m:Clone()
	-- vue depuis -Z, +X est à gauche : la 1 à gauche, la 3 à droite
	local cf = CFrame.new(ORIGINE + Vector3.new((2 - i) * ECART, 0, 0))
	copie:PivotTo(cf)
	copie.Parent = vitrine
	if MANNEQUINS then
		mannequin(cf * CFrame.new(0, def.socle, -0.2), vitrine) -- tourné vers -Z, comme le joueur
	end
end
dossier.Parent = ServerStorage
vitrine.PrimaryPart = sol
vitrine.Parent = workspace

local n = {}
for _, m in dossier:GetChildren() do
	local c = 0
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			c += 1
		end
	end
	table.insert(n, m.Name .. " " .. c)
end
return table.concat(n, ", ")
