--!nocheck
-- Machines à squat, série 2 (demande de KHALDI, 2026-12-09, suite de T-409) : dix nouvelles cages, même
-- charpente et même DA que la série 1 (machines_squat.luau, dont les outils sont repris ici tels quels).
--   Fer        : cage industrielle à quatre montants d'acier, rivets, croix de renfort, bande de danger, gyrophare.
--   Or         : deux colonnes dorées (base, bagues, chapiteau), tapis de velours, couronne, pièces et lingots.
--   Rubis      : cage d'argent, rubis taillés lumineux au sommet, grappes de rubis aux quatre coins.
--   Emeraude   : piliers de temple en pierre, émeraudes qui en sortent, arche de pierre et grand joyau.
--   Saphir     : cage d'argent à flèches gothiques, arc brisé, estrade ronde, saphirs qui flottent.
--   Obsidienne : blocs de verre noir, éclats tranchants, fissures et braises violettes.
--   Lave       : colonnes de basalte hexagonales à veines de lave, rivières de lave, gouttes, braises.
--   ArcEnCiel  : montants à bandes de couleur, arc-en-ciel de sept arcs posé sur des nuages.
--   Cosmique   : plateau rond, montants de cubes qui flottent, comètes, constellation et soleil.
--   Bonbon     : sucres d'orge à crosse, tablette de chocolat, sucettes, beignets.
-- Pas de faces superposées : toute pièce qui en touche une autre diffère d'au moins 0,05 stud (vérifié par
-- verif_faces.luau).
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace ces dix-là seulement :
--   - ServerStorage.MachinesSquat.<Nom> (les cinq de la série 1 sont gardées) ;
--   - Workspace.VitrineSquat2 : les dix côte à côte, à côté de VitrineSquat. La supprimer après usage.

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local ORIGINE = Vector3.new(0, 300, 4260)
local ECART = 20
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

---------------------------------------------------------------- Outils de la série 2
-- Cage à quatre montants (deux si o.deux) : montants, pieds, traverses en retrait, crochets.
-- Traverses plus fines et plus basses que le haut des montants : aucune face dans le même plan.
local function rack(m, base, o)
	local H, l = o.H, o.larg or 0.8
	local zs = o.deux and { 0.8 } or { 0.8, 3.4 }
	for _, s in { -1, 1 } do
		if not o.sansMontants then
			for _, z in zs do
				part(m, "Montant", o.montant, Vector3.new(l, H, l), base * CFrame.new(s * X_MONTANT, H / 2, z))
			end
		end
		if o.pied then
			part(
				m,
				"Pied",
				o.pied,
				Vector3.new(l + 0.1, 0.5, 4.2),
				base * CFrame.new(s * X_MONTANT, 0.25, o.deux and 0.8 or 2.1)
			)
		end
		if not o.deux then
			part(
				m,
				"TraverseCote",
				o.traverse,
				Vector3.new(l - 0.15, 0.36, 2),
				base * CFrame.new(s * X_MONTANT, H - 0.32, 2.1)
			)
		end
		crochet(m, o.crochet, base, s, 0.8 - l / 2)
	end
	local t
	for _, z in zs do
		t = part(m, "Traverse", o.traverse, Vector3.new(7.3, 0.55, l - 0.15), base * CFrame.new(0, H - 0.32, z))
	end
	return t
end

-- Points d'un arc de cercle dans le plan XY (angles en degrés)
local function arc(cx, cy, z, r, a0, a1, n)
	local pts = {}
	for i = 0, n do
		local a = math.rad(a0 + (a1 - a0) * i / n)
		table.insert(pts, Vector3.new(cx + r * math.cos(a), cy + r * math.sin(a), z))
	end
	return pts
end

-- Gemme taillée : cube tourné sur la pointe, cœur en Neon
local function gemme(m, couleur, coeur, cf, t)
	local g = cf * CFrame.Angles(math.rad(45), 0, math.rad(45))
	part(m, "Gemme", couleur, Vector3.new(t, t, t), g, { transparence = 0.2, collision = false })
	part(m, "Coeur", coeur, Vector3.new(t * 0.5, t * 0.5, t * 0.5), g, { materiau = NEON, collision = false })
end

-- Éclat de cristal planté dans le sol : bloc fin et long, penché
local function eclat(m, couleur, base, pied, dir, long, larg, o)
	return segment(m, "Eclat", couleur, base, pied, pied + dir.Unit * long, larg, larg * 0.8, o)
end

-- Montant prisme hexagonal (trois blocs tournés de 60°), faces plates devant et derrière. Hauteurs un peu
-- différentes : les dessus ne sont jamais dans le même plan.
local function hexa(m, nom, couleurs, base, x, z, h, f)
	local a = f / math.sqrt(3)
	local blocs = {}
	for i, r in { 0, 60, 120 } do
		blocs[i] = part(
			m,
			nom,
			couleurs[i],
			Vector3.new(a, h + (i - 1) * 0.07, f),
			base * CFrame.new(x, (h + (i - 1) * 0.07) / 2, z) * CFrame.Angles(0, math.rad(r), 0)
		)
	end
	return blocs
end

---------------------------------------------------------------- 6. Fer
local function fer(cf)
	local m = Instance.new("Model")
	m.Name = "Fer"
	local ACIER, CLAIR, NOIR, JAUNE, ROUGE = "#5B6470", "#7D8794", "#2A2C30", "#F2C230", "#C0392B"
	socleModele(m, "Socle", "#454B54", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	-- bande de danger jaune et noire au bord avant
	for i = 0, 9 do
		part(
			m,
			"Danger",
			i % 2 == 0 and JAUNE or NOIR,
			Vector3.new(1, 0.1, 0.6),
			base * CFrame.new(-4.5 + i, 0.05, -4.05)
		)
	end
	local H = 9
	local haut = rack(m, base, { H = H, larg = 0.85, montant = ACIER, traverse = CLAIR, pied = NOIR, crochet = NOIR })
	for _, s in { -1, 1 } do
		-- rivets sur la face avant des montants de devant, loin des crochets
		for _, y in { 1.4, 2.7, 6.3, 7.6 } do
			for _, dx in { -0.22, 0.22 } do
				part(
					m,
					"Rivet",
					CLAIR,
					Vector3.new(0.2, 0.2, 0.2),
					base * CFrame.new(s * X_MONTANT + dx, y, 0.8 - 0.425 - 0.06)
				)
			end
		end
		-- croix de renfort sur les côtés
		segment(
			m,
			"Renfort",
			CLAIR,
			base,
			Vector3.new(s * X_MONTANT, 1, 0.8),
			Vector3.new(s * X_MONTANT, 6.6, 3.4),
			0.3
		)
		segment(
			m,
			"Renfort",
			CLAIR,
			base,
			Vector3.new(s * X_MONTANT, 6.6, 0.8),
			Vector3.new(s * X_MONTANT, 1, 3.4),
			0.2
		)
		-- sécurité
		part(m, "Securite", NOIR, Vector3.new(0.4, 0.4, 4.6), base * CFrame.new(s * 2.85, 2.4, 1.7))
		-- disques rangés à plat derrière la cage
		disqueSol(m, "DisqueRange", NOIR, 2.1, 0.3, base * CFrame.new(s * 4.45, 0.15, 3.3))
		disqueSol(m, "DisqueRange", "#3A3D42", 1.6, 0.3, base * CFrame.new(s * 4.45, 0.45, 3.3))
	end
	-- gyrophare au milieu de la traverse avant
	part(m, "Support", NOIR, Vector3.new(0.9, 0.3, 0.6), base * CFrame.new(0, H + 0.105, 0.8))
	local lampe = part(m, "Gyrophare", "#FF8A1E", Vector3.new(0.6, 0.6, 0.6), base * CFrame.new(0, H + 0.55, 0.8), {
		materiau = NEON,
		forme = BOULE,
		collision = false,
	})
	paillettes(lampe, { "#FFB04D", "#FF8A1E" }, 2, { vitesse = 0.4, taille = 0.25 })
	barre(m, base, {
		axe = "#B8BEC6",
		manchon = "#C9CED6",
		collier = NOIR,
		disques = {
			{ NOIR, 2.6, 0.5 },
			{ "#3A3D42", 2.1, 0.35 },
			{ ROUGE, 1.6, 0.25 },
		},
	})
	return m
end

---------------------------------------------------------------- 7. Or
local function orCage(cf)
	local m = Instance.new("Model")
	m.Name = "Or"
	local OR, FONCE, CLAIR, VELOURS = "#FFC93C", "#D99A1E", "#FFE27A", "#B3123A"
	socleModele(m, "Socle", "#F2EEE6", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	-- tapis de velours bordé d'or (bordures plus épaisses que le tapis)
	part(m, "Tapis", VELOURS, Vector3.new(7.4, 0.1, 6.4), base * CFrame.new(0, 0.05, -0.6))
	part(m, "Frange", OR, Vector3.new(7.8, 0.14, 0.2), base * CFrame.new(0, 0.07, -3.9))
	part(m, "Frange", OR, Vector3.new(7.8, 0.14, 0.2), base * CFrame.new(0, 0.07, 2.7))
	part(m, "Frange", OR, Vector3.new(0.2, 0.14, 6.4), base * CFrame.new(-3.8, 0.07, -0.6))
	part(m, "Frange", OR, Vector3.new(0.2, 0.14, 6.4), base * CFrame.new(3.8, 0.07, -0.6))
	local H = 9
	local haut = rack(m, base, { H = H, larg = 0.8, deux = true, montant = OR, traverse = OR, crochet = FONCE })
	for _, s in { -1, 1 } do
		-- colonne : base, bagues et chapiteau plus larges que le fût
		local x = s * X_MONTANT
		part(m, "BaseColonne", FONCE, Vector3.new(1.2, 0.6, 1.2), base * CFrame.new(x, 0.3, 0.8))
		part(m, "Pied", FONCE, Vector3.new(1.06, 0.35, 4), base * CFrame.new(x, 0.175, 1.6))
		for _, y in { 2.4, 6.8 } do
			part(m, "Bague", CLAIR, Vector3.new(0.95, 0.25, 0.95), base * CFrame.new(x, y, 0.8))
		end
		part(m, "Chapiteau", FONCE, Vector3.new(1.2, 0.5, 1.2), base * CFrame.new(x, H + 0.15, 0.8))
		gemme(m, VELOURS, "#FF6A8C", base * CFrame.new(x, H + 0.85, 0.8), 0.6)
		-- piles de pièces et lingots
		for k, d in { 0.9, 0.86, 0.9, 0.86, 0.9 } do
			disqueSol(
				m,
				"Piece",
				k % 2 == 1 and OR or CLAIR,
				d,
				0.14,
				base * CFrame.new(s * 4.6, 0.07 + (k - 1) * 0.14, -3)
			)
		end
		for k, d in { 0.9, 0.86, 0.9 } do
			disqueSol(
				m,
				"Piece",
				k % 2 == 1 and OR or CLAIR,
				d,
				0.14,
				base * CFrame.new(s * 4.4, 0.07 + (k - 1) * 0.14, -1.9)
			)
		end
		part(m, "Lingot", OR, Vector3.new(1.2, 0.35, 0.6), base * CFrame.new(s * 4.6, 0.175, 2.6))
		part(m, "Lingot", OR, Vector3.new(1.2, 0.35, 0.6), base * CFrame.new(s * 4.6, 0.175, 3.3))
		part(m, "Lingot", CLAIR, Vector3.new(1.1, 0.33, 0.55), base * CFrame.new(s * 4.6, 0.515, 2.95))
	end
	-- couronne posée sur la traverse
	local c = base * CFrame.new(0, H - 0.045 + 0.3, 0.8)
	part(m, "Couronne", OR, Vector3.new(2.2, 0.6, 1), c)
	part(m, "Rubis", VELOURS, Vector3.new(0.35, 0.35, 0.1), c * CFrame.new(0, 0, -0.55))
	for _, dx in { -0.75, 0, 0.75 } do
		part(
			m,
			"Pointe",
			dx == 0 and CLAIR or OR,
			Vector3.new(0.45, 0.45, 0.45 + math.abs(dx) * 0.1),
			c * CFrame.new(dx, 0.35 + (dx == 0 and 0.12 or 0), 0) * CFrame.Angles(0, 0, math.rad(45))
		)
	end
	paillettes(haut, { "#FFF3B0", OR }, 4, { vitesse = 0.5, taille = 0.3 })
	barre(m, base, {
		axe = CLAIR,
		manchon = OR,
		collier = VELOURS,
		disques = {
			{ OR, 2.7, 0.5 },
			{ FONCE, 2.1, 0.35 },
			{ CLAIR, 1.5, 0.25 },
		},
	})
	return m
end

---------------------------------------------------------------- 8. Rubis
local function rubis(cf)
	local m = Instance.new("Model")
	m.Name = "Rubis"
	local RUBIS, CLAIR, FONCE, ARGENT = "#D41A3C", "#FF5C7A", "#7A0A20", "#D9DDE3"
	local verre = { transparence = 0.15 }
	socleModele(m, "Socle", "#2B0F17", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	part(m, "Plateau", FONCE, Vector3.new(8.6, 0.2, 7.4), base * CFrame.new(0, 0.1, 0.3))
	local H = 8.8
	local haut =
		rack(m, base, { H = H, larg = 0.75, montant = ARGENT, traverse = ARGENT, pied = FONCE, crochet = FONCE })
	for _, s in { -1, 1 } do
		for _, z in { 0.8, 3.4 } do
			gemme(m, RUBIS, CLAIR, base * CFrame.new(s * X_MONTANT, H + 0.6, z), 0.8)
			-- rainure rouge sur la face extérieure
			part(
				m,
				"Rainure",
				RUBIS,
				Vector3.new(0.06, H - 1.6, 0.3),
				base * CFrame.new(s * (X_MONTANT + 0.4), H / 2, z)
			)
		end
		-- grappes de rubis aux quatre coins
		for _, z in { -3.6, 3.7 } do
			local p = Vector3.new(s * 4.6, 0, z)
			eclat(m, RUBIS, base, p, Vector3.new(s * 0.3, 1, 0.1), 2.2, 0.6, verre)
			eclat(m, CLAIR, base, p + Vector3.new(-s * 0.5, 0, 0.2), Vector3.new(-s * 0.4, 1, -0.3), 1.5, 0.45, verre)
			eclat(
				m,
				FONCE,
				base,
				p + Vector3.new(0, 0, -0.45 * math.sign(z)),
				Vector3.new(0.2, 1, -0.5 * math.sign(z)),
				1.2,
				0.4
			)
		end
	end
	-- grand rubis au milieu de la traverse avant, monté sur argent
	part(m, "Monture", ARGENT, Vector3.new(1.4, 0.3, 0.5), base * CFrame.new(0, H + 0.105, 0.8))
	gemme(m, RUBIS, CLAIR, base * CFrame.new(0, H + 0.95, 0.8), 1.1)
	paillettes(haut, { "#FFB3C1", "#FFFFFF" }, 3, { vitesse = 0.5, taille = 0.3 })
	barre(m, base, {
		axe = ARGENT,
		manchon = "#EEF1F4",
		collier = RUBIS,
		disques = {
			{ RUBIS, 2.6, 0.45 },
			{ CLAIR, 2, 0.3 },
			{ ARGENT, 1.4, 0.2 },
		},
	})
	return m
end

---------------------------------------------------------------- 9. Émeraude
local function emeraude(cf)
	local m = Instance.new("Model")
	m.Name = "Emeraude"
	local rng = Random.new(11)
	local EMER, CLAIR, FONCE, OR = "#16B86A", "#5CF0A6", "#0B6B3E", "#FFD24A"
	local PIERRE = { "#5F6B64", "#6E7B73", "#55615A" }
	local verre = { transparence = 0.15 }
	socleModele(m, "Socle", "#3A4540", Vector3.new(10.4, 0.6, 8.4), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	-- dalles de temple, de hauteurs différentes
	for i, d in { { -2.6, -2.2, 3.4, 2.6 }, { 1.2, -2.5, 3.6, 2.2 }, { -0.4, 2.4, 4.2, 2.4 }, { 3.4, 1.6, 2.2, 2.8 } } do
		local e = 0.08 + i * 0.03
		part(
			m,
			"Dalle",
			PIERRE[i % 3 + 1],
			Vector3.new(d[3], e, d[4]),
			base * CFrame.new(d[1], e / 2, d[2]) * CFrame.Angles(0, math.rad(rng:NextNumber(-6, 6)), 0)
		)
	end
	local zM = 0.8
	for _, s in { -1, 1 } do
		tronc(m, "Pilier", PIERRE, base, s * X_MONTANT, zM, 8.4, 1.1, 5, rng)
		crochet(m, FONCE, base, s, zM - 0.52)
		part(m, "Chapiteau", OR, Vector3.new(1.4, 0.4, 1.4), base * CFrame.new(s * X_MONTANT, 8.65, zM))
		-- émeraudes qui sortent du pilier et du sol
		local p = Vector3.new(s * X_MONTANT, 0, zM)
		eclat(m, EMER, base, p + Vector3.new(s * 0.5, 2.6, 0.3), Vector3.new(s, 0.7, 0.2), 1.4, 0.45, verre)
		eclat(m, CLAIR, base, p + Vector3.new(s * 0.5, 6.4, 0.6), Vector3.new(s, 1, 0.4), 1.1, 0.38, verre)
		eclat(m, EMER, base, p + Vector3.new(s * 1.3, 0, 2.5), Vector3.new(s * 0.35, 1, 0.2), 2.4, 0.6, verre)
		eclat(m, CLAIR, base, p + Vector3.new(s * 1.9, 0, 1.6), Vector3.new(s * 0.6, 1, -0.3), 1.6, 0.45, verre)
		eclat(m, FONCE, base, p + Vector3.new(s * 1.6, 0, -2.6), Vector3.new(s * 0.4, 1, -0.4), 1.3, 0.42)
		-- mousse sur le pied du pilier
		part(
			m,
			"Mousse",
			"#3FAE3A",
			Vector3.new(1.45, 0.3, 1.35),
			base * CFrame.new(s * X_MONTANT, 0.15, zM) * CFrame.Angles(0, math.rad(8 * s), 0)
		)
	end
	-- arche de pierre, grande émeraude taillée au sommet
	ligne(
		m,
		"Arche",
		PIERRE,
		base,
		courbe(Vector3.new(-X_MONTANT, 8.2, zM), Vector3.new(0, 10.6, zM), Vector3.new(X_MONTANT, 8.2, zM), 6),
		0.85
	)
	local g = base * CFrame.new(0, 10.4, zM)
	part(m, "Joyau", EMER, Vector3.new(0.9, 1.6, 0.9), g * CFrame.Angles(0, math.rad(45), 0), verre)
	part(
		m,
		"Joyau",
		CLAIR,
		Vector3.new(0.6, 2.1, 0.6),
		g * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, math.rad(20), 0),
		{ transparence = 0.3, collision = false }
	)
	part(m, "Coeur", "#B8FFD9", Vector3.new(0.3, 1, 0.3), g, { materiau = NEON, collision = false })
	local zone = zoneParticules(m, "Lumieres", base, Vector3.new(9, 6, 6), Vector3.new(0, 4, 0.8))
	paillettes(
		zone,
		{ CLAIR, "#FFFFFF" },
		5,
		{ vitesse = 0.2, vieMin = 2, vieMax = 3, taille = 0.25, acceleration = Vector3.new(0, 0.5, 0) }
	)
	barre(m, base, {
		axe = "#E7E2D3",
		manchon = OR,
		collier = EMER,
		disques = {
			{ EMER, 2.6, 0.45 },
			{ OR, 2, 0.25 },
			{ CLAIR, 1.5, 0.25, { transparence = 0.15 } },
		},
	})
	return m
end

---------------------------------------------------------------- 10. Saphir
local function saphir(cf)
	local m = Instance.new("Model")
	m.Name = "Saphir"
	local SAPHIR, CLAIR, NUIT, ARGENT = "#1E4FD8", "#5B8CFF", "#13235C", "#E3E8F0"
	socleModele(m, "Socle", NUIT, Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	-- estrade ronde sous le joueur : argent, cœur saphir plus épais
	disqueSol(m, "Estrade", ARGENT, 4.6, 0.2, base * CFrame.new(0, 0.1, -0.2))
	disqueSol(m, "Estrade", SAPHIR, 3.6, 0.32, base * CFrame.new(0, 0.16, -0.2))
	local H = 8.8
	local haut = rack(m, base, { H = H, larg = 0.8, montant = ARGENT, traverse = ARGENT, pied = NUIT, crochet = NUIT })
	for _, s in { -1, 1 } do
		for _, z in { 0.8, 3.4 } do
			-- flèche gothique : blocs de plus en plus fins, tournés d'un huitième de tour sur deux
			local y = H
			for k, t in { 0.95, 0.7, 0.5, 0.3 } do
				local h = 0.55 - k * 0.05
				part(
					m,
					"Fleche",
					k % 2 == 1 and SAPHIR or CLAIR,
					Vector3.new(t, h, t),
					base
						* CFrame.new(s * X_MONTANT, y + h / 2, z)
						* CFrame.Angles(0, math.rad(k % 2 == 0 and 45 or 0), 0)
				)
				y += h
			end
			part(m, "Pointe", "#CFE0FF", Vector3.new(0.14, 0.8, 0.14), base * CFrame.new(s * X_MONTANT, y + 0.4, z), {
				materiau = NEON,
				collision = false,
			})
		end
		part(m, "Bande", SAPHIR, Vector3.new(0.06, H - 1.6, 0.3), base * CFrame.new(s * (X_MONTANT + 0.42), H / 2, 0.8))
	end
	-- arc brisé au-dessus de la cage, saphir à la pointe
	local zA = 0.8
	segment(m, "Ogive", SAPHIR, base, Vector3.new(-X_MONTANT, H + 0.2, zA), Vector3.new(0, H + 2.6, zA), 0.5)
	segment(m, "Ogive", SAPHIR, base, Vector3.new(X_MONTANT, H + 0.2, zA), Vector3.new(0, H + 2.6, zA), 0.44)
	gemme(m, SAPHIR, "#BFD4FF", base * CFrame.new(0, H + 2.9, zA), 0.9)
	-- saphirs qui flottent
	for i, p in
		{ Vector3.new(-5, 6, -1), Vector3.new(5.2, 3.4, -0.6), Vector3.new(-4.8, 2.4, 2.8), Vector3.new(4.9, 7.2, 2.6) }
	do
		part(
			m,
			"Flottant",
			i % 2 == 0 and CLAIR or SAPHIR,
			Vector3.new(0.5, 0.5, 0.5),
			base * CFrame.new(p) * CFrame.Angles(math.rad(35 + i * 10), math.rad(i * 25), math.rad(45)),
			{ transparence = 0.15, collision = false }
		)
	end
	paillettes(haut, { "#CFE0FF", "#FFFFFF" }, 4, { vitesse = 0.5, taille = 0.3 })
	barre(m, base, {
		axe = ARGENT,
		manchon = "#F4F6FA",
		collier = SAPHIR,
		disques = {
			{ SAPHIR, 2.7, 0.5 },
			{ ARGENT, 2.1, 0.3 },
			{ CLAIR, 1.5, 0.25, { transparence = 0.2 } },
		},
	})
	return m
end

---------------------------------------------------------------- 11. Obsidienne
local function obsidienne(cf)
	local m = Instance.new("Model")
	m.Name = "Obsidienne"
	local rng = Random.new(23)
	local NOIR = { "#1B1622", "#2A2233", "#231C2C" }
	local VIOLET, LILAS = "#9B4DFF", "#C9A2FF"
	local neon = { materiau = NEON, collision = false }
	socleModele(m, "Socle", "#15111B", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	-- fissures lumineuses dans le socle
	for _, f in
		{
			{ -3.8, -3.2, 2.4, 30 },
			{ 2.6, -3.6, 1.8, -20 },
			{ 4.2, 1.2, 2.6, 75 },
			{ -4.4, 2.2, 2, 100 },
			{ 0.6, 3.6, 2.2, 10 },
		}
	do
		part(
			m,
			"Fissure",
			VIOLET,
			Vector3.new(f[3], 0.04, 0.12),
			base * CFrame.new(f[1], 0.02, f[2]) * CFrame.Angles(0, math.rad(f[4]), 0),
			neon
		)
	end
	local zM = 0.8
	for _, s in { -1, 1 } do
		tronc(m, "Bloc", NOIR, base, s * X_MONTANT, zM, 8.6, 1.2, 5, rng)
		crochet(m, NOIR[2], base, s, zM - 0.55)
		-- éclats tranchants qui sortent du montant
		for _, e in
			{
				{ 1.6, Vector3.new(s, 0.9, -0.3), 1.6, 0.4 },
				{ 3.2, Vector3.new(s, 0.4, 0.6), 1.3, 0.35 },
				{ 6.2, Vector3.new(s, 1.1, -0.2), 1.9, 0.42 },
				{ 7.4, Vector3.new(s * 0.6, 1, 0.8), 1.4, 0.34 },
			}
		do
			local p = Vector3.new(s * (X_MONTANT + 0.35), e[1], zM)
			segment(m, "Eclat", NOIR[(math.floor(e[1]) % 3) + 1], base, p, p + e[2].Unit * e[3], e[4], e[4] * 0.6)
		end
		-- veine violette sur la face extérieure du montant
		part(
			m,
			"Veine",
			VIOLET,
			Vector3.new(0.05, 1.4, 0.14),
			base * CFrame.new(s * (X_MONTANT + 0.575), 4.3, zM) * CFrame.Angles(math.rad(8), 0, 0),
			neon
		)
		-- éclats plantés dans le sol
		for _, e in
			{
				{ Vector3.new(s * 4.6, 0, -3.4), Vector3.new(s * 0.3, 1, -0.3), 2.2, 0.55 },
				{ Vector3.new(s * 4.3, 0, 3.6), Vector3.new(s * 0.4, 1, 0.3), 1.8, 0.5 },
			}
		do
			segment(m, "Pic", NOIR[2], base, e[1], e[1] + e[2].Unit * e[3], e[4], e[4] * 0.7)
		end
	end
	-- linteau de blocs et couronne de pics
	ligne(
		m,
		"Linteau",
		NOIR,
		base,
		courbe(
			Vector3.new(-X_MONTANT - 0.3, 8.4, zM),
			Vector3.new(0, 9.1, zM),
			Vector3.new(X_MONTANT + 0.3, 8.4, zM),
			4
		),
		0.9
	)
	for i, x in { -2.4, -1.2, 0, 1.2, 2.4 } do
		local p = Vector3.new(x, 8.95 - math.abs(x) * 0.12, zM)
		local d = Vector3.new(x * 0.25, 1, (i % 2 == 0 and 0.25 or -0.2))
		segment(m, "Pic", NOIR[i % 3 + 1], base, p, p + d.Unit * (x == 0 and 2.2 or 1.4 + (i % 2) * 0.3), 0.36, 0.26)
	end
	local zone = zoneParticules(m, "Braises", base, Vector3.new(10, 0.4, 8), Vector3.new(0, 0.3, 0))
	paillettes(
		zone,
		{ VIOLET, LILAS },
		6,
		{ vitesse = 0.2, vieMin = 2.5, vieMax = 3.5, taille = 0.22, acceleration = Vector3.new(0, 1.2, 0) }
	)
	barre(m, base, {
		axe = "#3A2F47",
		manchon = "#4A3D5A",
		collier = VIOLET,
		collierO = { materiau = NEON },
		disques = {
			{ NOIR[2], 2.7, 0.5 },
			{ VIOLET, 2.2, 0.12, { materiau = NEON } },
			{ "#3A2F47", 1.8, 0.35 },
		},
	})
	return m
end

---------------------------------------------------------------- 12. Lave
local function lave(cf)
	local m = Instance.new("Model")
	m.Name = "Lave"
	local rng = Random.new(41)
	local BASALTE = { "#3B3330", "#4A403C", "#2E2826" }
	local LAVE, JAUNE, CROUTE = "#FF6A00", "#FFB21E", "#5A2A18"
	local neon = { materiau = NEON, collision = false }
	socleModele(m, "Socle", "#2A2422", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	local H = 9
	local zM = 0.8
	for _, s in { -1, 1 } do
		-- colonnes de basalte hexagonales : la grande porte le crochet, deux petites à côté
		local grande = hexa(m, "Basalte", BASALTE, base, s * X_MONTANT, zM, H, 1.1)
		hexa(m, "Basalte", { BASALTE[2], BASALTE[3], BASALTE[1] }, base, s * 4.35, 2.1, 3.3, 0.9)
		hexa(m, "Basalte", { BASALTE[3], BASALTE[1], BASALTE[2] }, base, s * 3.5, 3.45, 5.2, 1)
		crochet(m, BASALTE[3], base, s, zM - 0.55)
		-- veines de lave sur les faces obliques de la grande colonne
		for k = 2, 3 do
			for _, y in { 2.2, 6.6 } do
				part(
					m,
					"Veine",
					k == 2 and LAVE or JAUNE,
					Vector3.new(0.12, 1.4, 0.06),
					grande[k].CFrame * CFrame.new(0, y - H / 2, -0.55 - 0.02) * CFrame.Angles(0, 0, math.rad(12 * s)),
					neon
				)
				part(
					m,
					"Veine",
					LAVE,
					Vector3.new(0.12, 1.1, 0.06),
					grande[k].CFrame
						* CFrame.new(0, y + 0.4 - H / 2, 0.55 + 0.02)
						* CFrame.Angles(0, 0, math.rad(-10 * s)),
					neon
				)
			end
		end
		-- rivière de lave le long du socle, croûtes qui flottent
		part(m, "Riviere", LAVE, Vector3.new(0.8, 0.06, 8.2), base * CFrame.new(s * 4.95, 0.03, 0), neon)
		for _, z in { -2.8, 0.4 } do
			part(
				m,
				"Croute",
				CROUTE,
				Vector3.new(0.5, 0.14, 0.6),
				base
					* CFrame.new(s * 4.95, 0.07, z + rng:NextNumber(-0.3, 0.3))
					* CFrame.Angles(0, math.rad(rng:NextNumber(-30, 30)), 0)
			)
		end
		-- rochers
		part(
			m,
			"Rocher",
			BASALTE[2],
			Vector3.new(1, 0.7, 0.9),
			base * CFrame.new(s * 3.6, 0.3, -3.4) * CFrame.Angles(math.rad(8), math.rad(25 * s), math.rad(6))
		)
	end
	-- dalle de basalte en haut, gouttes de lave qui pendent dessous
	local haut = part(m, "Traverse", BASALTE[1], Vector3.new(7.3, 0.6, 0.9), base * CFrame.new(0, H - 0.345, zM))
	for i, x in { -2.2, -0.9, 0.5, 1.8 } do
		local l = 0.4 + (i % 2) * 0.35
		part(
			m,
			"Goutte",
			i % 2 == 0 and JAUNE or LAVE,
			Vector3.new(0.18, l, 0.18),
			base * CFrame.new(x, H - 0.645 - l / 2, zM),
			neon
		)
	end
	part(m, "Fente", LAVE, Vector3.new(6.2, 0.1, 0.06), base * CFrame.new(0, H - 0.35, zM - 0.47), neon)
	local zone = zoneParticules(m, "Braises", base, Vector3.new(10, 0.3, 8), Vector3.new(0, 0.2, 0))
	paillettes(
		zone,
		{ JAUNE, LAVE },
		8,
		{ vitesse = 0.3, vieMin = 1.5, vieMax = 2.5, taille = 0.25, acceleration = Vector3.new(0, 2, 0) }
	)
	barre(m, base, {
		axe = "#6B5E58",
		manchon = "#7E706A",
		collier = LAVE,
		collierO = { materiau = NEON },
		disques = {
			{ BASALTE[1], 2.7, 0.5 },
			{ LAVE, 2.25, 0.15, { materiau = NEON } },
			{ BASALTE[3], 1.9, 0.35 },
		},
	})
	return m
end

---------------------------------------------------------------- 13. Arc-en-ciel
local function arcEnCiel(cf)
	local m = Instance.new("Model")
	m.Name = "ArcEnCiel"
	local rng = Random.new(5)
	local ARC = { "#FF4B4B", "#FF9A3C", "#FFE14D", "#4CD964", "#3CB8FF", "#5B6CFF", "#B45BFF" }
	local NUAGE = { "#FFFFFF", "#EEF5FF", "#F7FAFF" }
	socleModele(m, "Socle", "#DCEBFF", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	-- nuages : touffes de blocs blancs, hauteurs toutes différentes
	local function nuage(c, n, t)
		for i = 1, n do
			local h = t * (0.55 + i * 0.07)
			part(
				m,
				"Nuage",
				NUAGE[i % 3 + 1],
				Vector3.new(t * (1.3 - i * 0.12), h, t * (1 - i * 0.08)),
				c
					* CFrame.new((i - (n + 1) / 2) * t * 0.55, h / 2, rng:NextNumber(-0.15, 0.15) * t)
					* CFrame.Angles(0, math.rad(rng:NextNumber(-15, 15)), 0),
				{ collision = false }
			)
		end
	end
	nuage(base * CFrame.new(-4.2, 0, -3.3), 3, 1.1)
	nuage(base * CFrame.new(4.1, 0, -3.1), 3, 1)
	nuage(base * CFrame.new(-4.3, 0, 3.2), 2, 1.2)
	nuage(base * CFrame.new(4.2, 0, 3.3), 3, 1.15)
	local H = 8.4
	local zM = 0.8
	for _, s in { -1, 1 } do
		-- montant à bandes de couleur
		local h = H / #ARC
		for k, c in ARC do
			part(m, "Bande", c, Vector3.new(0.8, h, 0.8), base * CFrame.new(s * X_MONTANT, (k - 0.5) * h, zM))
		end
		part(m, "Pied", "#FFFFFF", Vector3.new(0.9, 0.5, 4), base * CFrame.new(s * X_MONTANT, 0.25, zM))
		crochet(m, "#FFFFFF", base, s, zM - 0.4)
		-- nuage au sommet, où se pose l'arc-en-ciel
		nuage(base * CFrame.new(s * 3.6, H, zM), 3, 0.9)
	end
	part(m, "Traverse", "#FFFFFF", Vector3.new(7.3, 0.55, 0.65), base * CFrame.new(0, H - 0.32, zM))
	-- arc-en-ciel : sept arcs de cercle concentriques, du rouge (dehors) au violet (dedans)
	for k, c in ARC do
		local r = 4.6 - (k - 1) * 0.4
		ligne(m, "Arc", { c }, base, arc(0, H + 0.75, zM, r, 0, 180, 8), 0.36)
	end
	local zone = zoneParticules(m, "Etincelles", base, Vector3.new(9, 4, 2), Vector3.new(0, H + 2.5, zM))
	paillettes(zone, { "#FF9AD5", "#7FE7FF" }, 6, { vitesse = 0.3, taille = 0.3 })
	barre(m, base, {
		axe = "#FFFFFF",
		manchon = "#F2F2F2",
		collier = ARC[7],
		disques = {
			{ ARC[1], 2.7, 0.3 },
			{ ARC[3], 2.3, 0.3 },
			{ ARC[5], 1.9, 0.3 },
			{ ARC[7], 1.5, 0.25 },
		},
	})
	return m
end

---------------------------------------------------------------- 14. Cosmique
local function cosmique(cf)
	local m = Instance.new("Model")
	m.Name = "Cosmique"
	local NUIT, BLEU, BLEU2 = "#0B1030", "#16205A", "#2B3A8F"
	local TURQUOISE, ROSE, SOLEIL = "#3EF2D0", "#FF6FB5", "#FFB830"
	local neon = { materiau = NEON, collision = false }
	-- plateau rond, bord turquoise plus mince
	disqueSol(m, "Plateau", NUIT, 10.4, 0.6, cf * CFrame.new(0, 0.3, 0))
	-- Socle de repère : bloc invisible de l'empreinte du plateau. Le code lit la PrimaryPart « Socle » dans son
	-- propre repère (joueur au-dessus du socle, pivot) : un cylindre couché le fausse.
	local socle = part(
		m,
		"Socle",
		NUIT,
		Vector3.new(10.4, 0.6, 10.4),
		cf * CFrame.new(0, 0.3, 0),
		{ transparence = 1, collision = false, ombre = false }
	)
	m.PrimaryPart = socle
	disqueSol(m, "Bord", TURQUOISE, 10.7, 0.2, cf * CFrame.new(0, 0.3, 0), neon)
	local base = cf * CFrame.new(0, 0.6, 0)
	disqueSol(
		m,
		"Cercle",
		ROSE,
		3.2,
		0.06,
		base * CFrame.new(0, 0.03, -0.2),
		{ materiau = NEON, collision = false, transparence = 0.4 }
	)
	local zM = 0.8
	local H = 9
	local yFin = H
	for _, s in { -1, 1 } do
		part(m, "Pied", BLEU, Vector3.new(1, 0.5, 3.6), base * CFrame.new(s * X_MONTANT, 0.25, zM + 0.6))
		-- montant de cubes qui flottent les uns au-dessus des autres, joints de lumière
		local y = 0.62
		local k = 0
		while y < H - 0.5 do
			k += 1
			local h = (y > 3.5 and y < 5.3) and 1.7 or 0.95 -- le bloc des crochets est droit et plus haut
			local tourne = not (y > 3 and y < 5.3) and k % 2 == 0
			part(
				m,
				"Cube",
				k % 2 == 0 and BLEU2 or BLEU,
				Vector3.new(0.8, h, 0.8),
				base * CFrame.new(s * X_MONTANT, y + h / 2, zM) * CFrame.Angles(0, tourne and math.rad(45) or 0, 0)
			)
			part(
				m,
				"Joint",
				k % 2 == 0 and ROSE or TURQUOISE,
				Vector3.new(0.5, 0.06, 0.5),
				base * CFrame.new(s * X_MONTANT, y + h + 0.06, zM),
				neon
			)
			y += h + 0.12
		end
		crochet(m, BLEU2, base, s, zM - 0.4)
		-- comète au sommet
		yFin = y + 0.4
		local c = base * CFrame.new(s * X_MONTANT, yFin, zM)
		part(
			m,
			"Comete",
			"#FFFFFF",
			Vector3.new(0.6, 0.6, 0.6),
			c,
			{ materiau = NEON, forme = BOULE, collision = false }
		)
		segment(
			m,
			"Queue",
			TURQUOISE,
			base,
			Vector3.new(s * X_MONTANT, y + 0.4, zM),
			Vector3.new(s * (X_MONTANT + 1.6), y + 1.3, zM + 0.4),
			0.3,
			0.12,
			neon
		)
	end
	-- constellation en arche : étoiles reliées par des traits de lumière
	local etoiles = {
		Vector3.new(-X_MONTANT, yFin, zM),
		Vector3.new(-2.4, H + 1.6, zM - 0.2),
		Vector3.new(-1.1, H + 2.1, zM + 0.1),
		Vector3.new(0, H + 2.8, zM),
		Vector3.new(1.3, H + 2, zM - 0.1),
		Vector3.new(2.5, H + 1.5, zM + 0.2),
		Vector3.new(X_MONTANT, yFin, zM),
	}
	for i, p in etoiles do
		if i > 1 then
			segment(
				m,
				"Trait",
				TURQUOISE,
				base,
				etoiles[i - 1],
				p,
				i % 2 == 0 and 0.06 or 0.16,
				i % 2 == 0 and 0.06 or 0.16,
				{ materiau = NEON, collision = false, transparence = 0.3 }
			)
		end
		if i > 1 and i < #etoiles then
			part(
				m,
				"Etoile",
				"#FFFFFF",
				Vector3.new(0.28, 0.28, 0.28),
				base * CFrame.new(p) * CFrame.Angles(math.rad(45), 0, math.rad(45)),
				neon
			)
		end
	end
	-- soleil à la pointe : étoile à quatre branches
	local sol = base * CFrame.new(0, H + 2.8, zM)
	part(m, "Soleil", SOLEIL, Vector3.new(0.8, 0.8, 0.8), sol, { materiau = NEON, forme = BOULE, collision = false })
	part(m, "Rayon", "#FFE08A", Vector3.new(2.4, 0.16, 0.1), sol, neon)
	part(m, "Rayon", "#FFE08A", Vector3.new(0.16, 2.4, 0.2), sol, neon)
	local zone = zoneParticules(m, "Etoiles", base, Vector3.new(12, 10, 9), Vector3.new(0, 5, 0.8))
	paillettes(zone, { "#FFFFFF", TURQUOISE }, 8, { vitesse = 0, vieMin = 1, vieMax = 2, taille = 0.3 })
	barre(m, base, {
		axe = "#D8E0FF",
		manchon = "#AFC0FF",
		collier = TURQUOISE,
		collierO = { materiau = NEON },
		disques = {
			{ BLEU, 2.6, 0.45 },
			{ TURQUOISE, 2.05, 0.12, { materiau = NEON } },
			{ BLEU2, 1.7, 0.3 },
			{ ROSE, 1.2, 0.12, { materiau = NEON } },
		},
	})
	return m
end

---------------------------------------------------------------- 15. Bonbon
local function bonbon(cf)
	local m = Instance.new("Model")
	m.Name = "Bonbon"
	local ROUGE, BLANC, ROSE, MENTHE = "#FF3B5C", "#FFFFFF", "#FF9AD5", "#7FF0C8"
	local CHOCO, CHOCO2, PATE, JAUNE, BLEU = "#6B3A22", "#8A4E2E", "#E0A868", "#FFE066", "#7EC8FF"
	socleModele(m, "Socle", CHOCO, Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	-- tablette de chocolat : carrés séparés par des rainures
	for i = -1, 1 do
		for j = -1, 1 do
			part(m, "Carre", CHOCO2, Vector3.new(3.3, 0.2, 2.75), base * CFrame.new(i * 3.5, 0.1, j * 2.95))
		end
	end
	local b = base * CFrame.new(0, 0.2, 0)
	local H = 8.2
	local zM = 0.8
	for _, s in { -1, 1 } do
		-- sucre d'orge : bandes rouges et blanches, crosse en haut
		local n = 14
		for k = 1, n do
			local h = H / n
			part(
				m,
				"Sucre",
				k % 2 == 0 and ROUGE or BLANC,
				Vector3.new(0.8, h, 0.8),
				b * CFrame.new(s * X_MONTANT, (k - 0.5) * h, zM)
			)
		end
		crochet(m, ROUGE, b, s, zM - 0.4)
		local pts = courbe(
			Vector3.new(s * X_MONTANT, H - 0.1, zM),
			Vector3.new(s * 3.8, H + 2.6, zM),
			Vector3.new(s * 5.4, H + 0.6, zM),
			6
		)
		-- profondeurs qui changent d'un segment à l'autre : pas de faces superposées dans les coudes
		local profondeurs = { 0.7, 0.58, 0.46 }
		for i = 1, #pts - 1 do
			segment(m, "Crosse", i % 2 == 0 and ROUGE or BLANC, b, pts[i], pts[i + 1], profondeurs[(i - 1) % 3 + 1])
		end
		-- sucette au dos : bâton blanc, disques roses et blancs concentriques d'épaisseurs différentes
		local c = b * CFrame.new(s * 4.4, 3.6, 3.6)
		part(m, "Baton", BLANC, Vector3.new(0.2, 3.6, 0.2), b * CFrame.new(s * 4.4, 1.8, 3.6))
		for k, d in { { ROSE, 2.2, 0.3 }, { BLANC, 1.6, 0.42 }, { ROSE, 1, 0.54 } } do
			cyl(m, "Sucette", d[1], d[3], d[2], c * CFrame.Angles(0, math.rad(90), 0), { collision = k == 1 })
		end
		-- bonbons gélifiés
		for i, g in { { -2.6, JAUNE }, { -1.5, MENTHE }, { 2.2, BLEU } } do
			local p = b * CFrame.new(s * (4 + (i % 2) * 0.6), 0, g[1]) * CFrame.Angles(0, math.rad(i * 20), 0)
			part(m, "Gomme", g[2], Vector3.new(0.7, 0.45, 0.7), p * CFrame.new(0, 0.225, 0))
			part(m, "GommeHaut", g[2], Vector3.new(0.45, 0.25, 0.45), p * CFrame.new(0, 0.575, 0))
		end
	end
	part(m, "Traverse", ROSE, Vector3.new(7.3, 0.55, 0.65), b * CFrame.new(0, H - 0.32, zM))
	-- gros bonbon emballé au milieu de la traverse
	local e = b * CFrame.new(0, H + 0.35, zM)
	part(m, "Bonbon", MENTHE, Vector3.new(1.3, 0.8, 0.8), e, { forme = BOULE, collision = false })
	for _, s in { -1, 1 } do
		part(
			m,
			"Papillote",
			MENTHE,
			Vector3.new(0.5, 0.6, 0.12),
			e * CFrame.new(s * 0.7, 0, 0) * CFrame.Angles(0, math.rad(90), math.rad(s * 15)),
			{ collision = false }
		)
	end
	paillettes(m.PrimaryPart, { ROSE, JAUNE }, 3, { vitesse = 0.8, taille = 0.25 })
	barre(m, b, {
		axe = BLANC,
		manchon = ROSE,
		collier = ROUGE,
		disques = {
			{ PATE, 2.6, 0.5, couches = { { ROSE, 2.2, 0.1 }, { CHOCO, 0.8, 0.2 } } },
			{ MENTHE, 1.9, 0.35, couches = { { BLANC, 1.3, 0.1 } } },
		},
	})
	return m
end

---------------------------------------------------------------- Construction (série 2)
local MACHINES = {
	{ nom = "Fer", style = "Fer", niveau = 4, f = fer, socle = 0.6 },
	{ nom = "Or", style = "Or", niveau = 7, f = orCage, socle = 0.7 },
	{ nom = "Rubis", style = "Rubis", niveau = 25, f = rubis, socle = 0.8 },
	{ nom = "Emeraude", style = "Émeraude", niveau = 31, f = emeraude, socle = 0.6 },
	{ nom = "Saphir", style = "Saphir", niveau = 37, f = saphir, socle = 0.92 },
	{ nom = "Obsidienne", style = "Obsidienne", niveau = 40, f = obsidienne, socle = 0.6 },
	{ nom = "Lave", style = "Lave", niveau = 43, f = lave, socle = 0.6 },
	{ nom = "ArcEnCiel", style = "Arc-en-ciel", niveau = 52, f = arcEnCiel, socle = 0.6 },
	{ nom = "Cosmique", style = "Cosmique", niveau = 55, f = cosmique, socle = 0.6 },
	{ nom = "Bonbon", style = "Bonbon", niveau = 34, f = bonbon, socle = 0.8 },
}

-- Le dossier garde les cinq premières machines (utilisées en jeu) : on ne remplace que celles de cette série.
local dossier = ServerStorage:FindFirstChild("MachinesSquat")
if not dossier then
	dossier = Instance.new("Folder")
	dossier.Name = "MachinesSquat"
	dossier.Parent = ServerStorage
end

local ancienne = workspace:FindFirstChild("VitrineSquat2")
if ancienne then
	ancienne:Destroy()
end
local vitrine = Instance.new("Model")
vitrine.Name = "VitrineSquat2"
local sol = part(
	vitrine,
	"Sol",
	"#1FD40C",
	Vector3.new(ECART * #MACHINES + 10, 1, 30),
	CFrame.new(ORIGINE + Vector3.new((3 - #MACHINES) * ECART / 2, -0.5, 4))
)

local n = {}
for i, def in MACHINES do
	local vieille = dossier:FindFirstChild(def.nom)
	if vieille then
		vieille:Destroy()
	end
	local m = def.f(CFrame.new())
	m:SetAttribute("Style", def.style)
	m:SetAttribute("Niveau", def.niveau)
	contour(m)
	-- pivot au sol, au centre, droit : avec une PrimaryPart, WorldPivot est ignoré (et le socle peut être un cylindre couché)
	m.PrimaryPart.PivotOffset = m.PrimaryPart.CFrame:Inverse()
	m.Parent = dossier
	local copie = m:Clone()
	local cf = CFrame.new(ORIGINE + Vector3.new((2 - i) * ECART, 0, 0))
	copie:PivotTo(cf)
	copie.Parent = vitrine
	if MANNEQUINS then
		mannequin(cf * CFrame.new(0, def.socle, -0.2), vitrine)
	end
	local c = 0
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			c += 1
		end
	end
	table.insert(n, m.Name .. " " .. c)
end
vitrine.PrimaryPart = sol
vitrine.Parent = workspace
return table.concat(n, ", ")
