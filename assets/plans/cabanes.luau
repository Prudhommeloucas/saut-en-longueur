--!nocheck
-- Cabanes des stands (2026-12-02), d'après les captures de inspiration/ :
--   « Capture d'écran 2026-12-02 182037.png » pour le stand de chaussures,
--   « Capture d'écran 2026-12-02 182107.png » pour le stand de vente.
-- Même charpente pour les deux : quatre gros poteaux de bois carrés, comptoirs en planches claires avec un
-- dessus brun qui déborde, toit en appentis (plus haut au fond) fait de rayures épaisses qui vont de l'avant
-- au fond, et un anneau de tirets lumineux au sol devant le comptoir (là où le joueur se place).
--   - StandChaussures (un par enclos) : store bleu et blanc ; comptoirs bas sur les quatre côtés, celui du
--     fond sert d'étagère avec trois paires de chaussures en cubes ; anneau bleu.
--   - StandVente : store rouge et blanc ; comptoirs bas sur les quatre côtés, un vendeur sur une estrade
--     au milieu (vrai personnage Roblox R6 aux couleurs du noob classique) ; mot « VENDRE » flottant au-dessus du toit ; anneau rouge.
-- Gauche et droite s'entendent vus de face, par le joueur. Studs sur toutes les faces (Direction artistique).
-- Version 2 (2026-12-02, demande de KHALDI) : traits plus fins (poteaux, toit, comptoirs, murs) et cabanes
-- réduites d'un quart : toutes les cotes ci-dessous sont multipliées par ECHELLE.
-- Version 3 (2026-12-02, demande de KHALDI) : largeur réduite d'un tiers, comptoirs bas sur les quatre côtés
-- (plus de murs pleins), « VENDRE » flottant au-dessus du stand de vente.
-- Version 4 (2026-12-02, demande de KHALDI) : le vendeur est un vrai personnage R6 en skin de noob.
-- Version 5 (2026-12-02, d'après la retouche de KHALDI dans Studio sur l'enclos 3) : l'anneau des stands de
-- chaussures est agrandi (échelle 1,1388) et rapproché de la cabane (centre à 1 stud devant, il passe sous
-- le comptoir).
-- Version 6 (2026-12-02, demande de KHALDI) : anneaux plus fluorescents (couleurs pures) et intérieur de
-- l'anneau de la même couleur, en Neon peu opaque.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit), après map.luau. Relancer remplace les cabanes.
-- Chaque Model tagué StandChaussures ou StandVente contient une Part « Emprise » posée par map.luau : carré
-- invisible au sol, dont le LookVector est l'avant du stand. Le script vide le Model (sauf l'Emprise), puis
-- construit la cabane au fond de l'emprise, l'avant vers ce LookVector. Le tag et les attributs du Model restent.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local function rgb(hex)
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16))
end

local BLANC = rgb("#fafcfd")
local BOIS = {
	poteau = rgb("#a27543"),
	dessus = rgb("#b5804a"), -- dessus et montants des comptoirs
	planche = { rgb("#e3bd64"), rgb("#d2a75e") }, -- rangs alternés du bas des comptoirs
}
local CONTOUR_ENSEIGNE = rgb("#7a0a14") -- contour des lettres de l'enseigne
local CHAUSSURES = { rgb("#ff4d4d"), rgb("#45d158"), rgb("#ffd23f") } -- paires de l'étagère
local NOOB = { -- couleurs du noob classique
	tete = BrickColor.new("Bright yellow").Color,
	bras = BrickColor.new("Bright yellow").Color,
	torse = BrickColor.new("Bright blue").Color,
	jambes = BrickColor.new("Br. yellowish green").Color,
}
local OPACITE_DISQUE = 0.22 -- intérieur de l'anneau : sa couleur, en Neon, presque transparent

local ECHELLE = 0.75 -- taille des cabanes : toutes les cotes sont multipliées par ce nombre
local H_COMPTOIR = 3.6 -- dessus des comptoirs
local EP_DESSUS = 0.45 -- épaisseur du dessus brun
local EP_COMPTOIR = 0.8 -- épaisseur des planches des comptoirs
local MONTANT = 0.5 -- largeur des montants aux bouts des comptoirs
local RANGS = 4 -- rangs de planches sous le dessus
local EP_TOIT = 1.4
local DEBORD_TOIT = 1 -- le toit dépasse des poteaux de chaque côté
local RAYURES = 5 -- nombre impair : les deux bords sont de la couleur du store
local RECUL_FOND = 1 -- du bord arrière de l'emprise au dos de la cabane
local TIRETS = 14

local STYLES = {
	StandChaussures = {
		store = rgb("#3aa9ee"),
		anneau = rgb("#00f0ff"), -- cyan fluo
		largeur = 12, -- 18 réduit d'un tiers
		profondeur = 13,
		poteau = 1.5,
		hAvant = 10, -- dessous du toit, à l'avant
		hArriere = 12, -- dessous du toit, au fond
		rayonAnneau = 4.5,
		echelleAnneau = 1.1388, -- agrandi par KHALDI (enclos 3)
		centreAnneau = 4 / 3, -- du bord avant de la cabane au centre de l'anneau (1 stud après ECHELLE)
		etagere = true, -- le comptoir du fond porte des chaussures
		vendeur = false,
	},
	StandVente = {
		store = rgb("#f0233a"),
		anneau = rgb("#ff1030"), -- rouge fluo
		largeur = 14.7, -- 22 réduit d'un tiers
		profondeur = 15,
		poteau = 1.8,
		hAvant = 11,
		hArriere = 13.5,
		rayonAnneau = 5,
		echelleAnneau = 1,
		centreAnneau = 6.5, -- l'anneau est tout entier devant le comptoir
		etagere = false,
		vendeur = true,
		enseigne = "VENDRE", -- mot flottant au-dessus du toit
	},
}

local function studs(p)
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
end

-- Repère de la cabane : origine au sol, au milieu du bord avant ; u vers la gauche (vue de face),
-- y vers le haut, z vers le fond. Une pièce est donnée par ses bornes, dans n'importe quel ordre,
-- en cotes avant ECHELLE.
local function piece(parent, R, nom, ua, ub, ya, yb, za, zb, couleur)
	local u0, u1 = math.min(ua, ub), math.max(ua, ub)
	local y0, y1 = math.min(ya, yb), math.max(ya, yb)
	local z0, z1 = math.min(za, zb), math.max(za, zb)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = Vector3.new(u1 - u0, y1 - y0, z1 - z0) * ECHELLE
	p.CFrame = R * CFrame.new(Vector3.new((u0 + u1) / 2, (y0 + y1) / 2, (z0 + z1) / 2) * ECHELLE)
	p.Color = couleur
	p.Material = Enum.Material.Plastic
	studs(p)
	p.Parent = parent
	return p
end

-- Comptoir le long de l'axe « u » ou « z », de a0 à a1, épaisseur de b0 à b1 sur l'autre axe.
-- Rangs de planches claires, un montant brun à chaque bout, dessus brun qui déborde un peu de chaque côté
-- et davantage du côté `dehors` (+1 ou -1 sur l'autre axe). Renvoie le dessus.
local function comptoir(parent, R, nom, axe, a0, a1, b0, b1, dehors)
	local function boite(n, A0, A1, y0, y1, B0, B1, c)
		if axe == "u" then
			return piece(parent, R, n, A0, A1, y0, y1, B0, B1, c)
		end
		return piece(parent, R, n, B0, B1, y0, y1, A0, A1, c)
	end
	local hP = H_COMPTOIR - EP_DESSUS
	for k = 0, RANGS - 1 do
		boite("Planche", a0, a1, hP * k / RANGS, hP * (k + 1) / RANGS, b0, b1, BOIS.planche[k % 2 + 1])
	end
	boite("Montant", a0, a0 + MONTANT, 0, hP, b0 - 0.1, b1 + 0.1, BOIS.dessus)
	boite("Montant", a1 - MONTANT, a1, 0, hP, b0 - 0.1, b1 + 0.1, BOIS.dessus)
	local d0, d1 = b0 - 0.2, b1 + 0.2
	if dehors > 0 then
		d1 = b1 + 0.4
	else
		d0 = b0 - 0.4
	end
	return boite(nom, a0, a1, hP, H_COMPTOIR, d0, d1, BOIS.dessus)
end

-- Chaussure en cubes, la pointe vers l'avant (-z) : semelle blanche, bout et tige de couleur
local function chaussure(parent, R, u, y, z, couleur)
	piece(parent, R, "Semelle", u - 0.45, u + 0.45, y, y + 0.3, z - 1, z + 1, BLANC)
	piece(parent, R, "Bout", u - 0.45, u + 0.45, y + 0.3, y + 0.7, z - 1, z - 0.1, couleur)
	piece(parent, R, "Tige", u - 0.45, u + 0.45, y + 0.3, y + 1.3, z - 0.1, z + 1, couleur)
end

-- Vendeur : vrai personnage Roblox R6 en skin de noob (tête et bras jaunes, torse bleu, jambes vertes,
-- visage souriant par défaut), figé, sans nom ni barre de vie. Taille réelle d'un joueur (pas d'ECHELLE),
-- pieds à la hauteur y, centré en z (cotes avant ECHELLE), tourné vers l'avant.
local function vendeur(parent, R, y, z)
	local d = Instance.new("HumanoidDescription")
	d.HeadColor = NOOB.tete
	d.LeftArmColor, d.RightArmColor = NOOB.bras, NOOB.bras
	d.TorsoColor = NOOB.torse
	d.LeftLegColor, d.RightLegColor = NOOB.jambes, NOOB.jambes
	local v = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R6)
	v.Name = "Vendeur"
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
	-- Le HumanoidRootPart est au milieu du torse, 3 studs au-dessus des pieds. Hors simulation, les Motor6D
	-- ne placent pas les membres (le rig sort en pièces détachées) : on les pose un à un d'après leur joint.
	local root = v:FindFirstChild("HumanoidRootPart")
	root.CFrame = R * CFrame.new(0, y * ECHELLE + 3, z * ECHELLE)
	local poses = { [root] = true }
	local encore = true
	while encore do
		encore = false
		for _, j in v:GetDescendants() do
			if j:IsA("Motor6D") and poses[j.Part0] and not poses[j.Part1] then
				j.Part1.CFrame = j.Part0.CFrame * j.C0 * j.C1:Inverse()
				poses[j.Part1] = true
				encore = true
			end
		end
	end
	v.PrimaryPart = root -- le rig sort avec la tête comme PrimaryPart
	v.Parent = parent
end

-- Anneau de tirets lumineux au sol, centré en (0, zc), et un disque de sa couleur, peu opaque, dedans :
-- la zone d'interaction
local function anneau(parent, R, zc, rayon, couleur, echelle)
	local a = Instance.new("Model")
	a.Name = "Anneau"
	rayon, zc = rayon * ECHELLE, zc * ECHELLE
	local long = 2 * math.pi * rayon / TIRETS * 0.55
	for k = 0, TIRETS - 1 do
		local ang = (k + 0.5) * 2 * math.pi / TIRETS
		local p = Instance.new("Part")
		p.Name = "Tiret"
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = couleur
		p.Size = Vector3.new(long, 0.15, 0.6 * ECHELLE)
		p.CFrame = R * CFrame.new(rayon * math.sin(ang), 0.08, zc + rayon * math.cos(ang)) * CFrame.Angles(0, ang, 0)
		p.Parent = a
	end
	local zone = Instance.new("Part")
	zone.Name = "ZoneInteraction"
	zone.Shape = Enum.PartType.Cylinder
	zone.Anchored = true
	zone.CanCollide = false
	zone.CanQuery = false
	zone.CastShadow = false
	zone.Material = Enum.Material.Neon
	zone.Color = couleur
	zone.Transparency = 1 - OPACITE_DISQUE
	zone.Size = Vector3.new(0.06, 2 * rayon, 2 * rayon)
	zone.CFrame = R * CFrame.new(0, 0.03, zc) * CFrame.Angles(0, 0, math.pi / 2)
	zone.Parent = a
	a.PrimaryPart = zone
	a:ScaleTo(echelle) -- autour du disque, comme l'outil d'échelle de Studio
	a.Parent = parent
end

-- Mot flottant au-dessus du toit : BillboardGui sur une Part invisible « Enseigne », taille en studs
local function enseigne(parent, R, y, z, texte)
	local p = Instance.new("Part")
	p.Name = "Enseigne"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	p.CFrame = R * CFrame.new(0, y * ECHELLE, z * ECHELLE)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Enseigne"
	gui.Size = UDim2.fromScale(12 * ECHELLE, 3 * ECHELLE)
	gui.LightInfluence = 0
	gui.MaxDistance = 250
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = texte
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = BLANC
	local contour = Instance.new("UIStroke")
	contour.Color = CONTOUR_ENSEIGNE
	contour.Thickness = 3
	contour.Parent = t
	t.Parent = gui
	gui.Parent = p
	p.Parent = parent
end

local function construire(stand, emprise, s)
	for _, c in stand:GetChildren() do
		if c ~= emprise then
			c:Destroy()
		end
	end
	local W, D, P = s.largeur, s.profondeur, s.poteau
	local hF, hB = s.hAvant, s.hArriere
	local cote = emprise.Size.Z
	local R = emprise.CFrame * CFrame.new(0, -emprise.Size.Y / 2, cote / 2 - RECUL_FOND - D * ECHELLE)
	local function hToit(z)
		return hF + (hB - hF) * z / D
	end
	local g, d = W / 2, -W / 2 -- bords gauche et droit (vus de face)

	local m = Instance.new("Model")
	m.Name = "Cabane"

	-- Poteaux : le haut rentre dans l'épaisseur du toit
	for _, u in { d, g - P } do
		piece(m, R, "Poteau", u, u + P, 0, hToit(P), 0, P, BOIS.poteau)
		piece(m, R, "Poteau", u, u + P, 0, hToit(D), D - P, D, BOIS.poteau)
	end

	local mi = P / 2 -- axe des comptoirs, au milieu des poteaux
	-- Comptoirs bas sur les quatre côtés, entre les poteaux ; celui du fond est l'étagère des chaussures
	local ec = EP_COMPTOIR / 2
	local zE = D - mi
	comptoir(m, R, "Comptoir", "u", d + P, g - P, mi - ec, mi + ec, -1)
	comptoir(m, R, "ComptoirCote", "z", P, D - P, g - mi - ec, g - mi + ec, 1)
	comptoir(m, R, "ComptoirCote", "z", P, D - P, d + mi - ec, d + mi + ec, -1)
	comptoir(m, R, s.etagere and "Etagere" or "ComptoirFond", "u", d + P, g - P, zE - ec, zE + ec, -1)

	-- Chaussures sur l'étagère du fond
	if s.etagere then
		local pas = (W - 2 * P) / 3
		for i, couleur in CHAUSSURES do
			local u = (i - 2) * pas
			chaussure(m, R, u - 0.55, H_COMPTOIR, zE - 0.15, couleur)
			chaussure(m, R, u + 0.55, H_COMPTOIR, zE - 0.15, couleur)
		end
	end

	-- Vendeur sur une estrade, derrière le comptoir
	if s.vendeur then
		local zV = P + 0.9
		piece(m, R, "Estrade", -2.5, 2.5, 0, 1.2, zV - 1.2, zV + 1.2, BOIS.dessus)
		vendeur(m, R, 1.2, zV)
	end

	-- Toit en appentis : dessous à hToit(z), rayures de l'avant au fond
	local ang = math.atan2(hB - hF, D)
	local long = (D + 2 * DEBORD_TOIT) / math.cos(ang)
	local larg = W + 2 * DEBORD_TOIT
	local centre = R
		* CFrame.new(0, hToit(D / 2) * ECHELLE, D / 2 * ECHELLE)
		* CFrame.Angles(-ang, 0, 0)
		* CFrame.new(0, EP_TOIT / 2 * ECHELLE, 0)
	local toit = Instance.new("Model")
	toit.Name = "Toit"
	for k = 0, RAYURES - 1 do
		local p = Instance.new("Part")
		p.Name = "Rayure"
		p.Anchored = true
		p.Size = Vector3.new(larg / RAYURES, EP_TOIT, long) * ECHELLE
		p.CFrame = centre * CFrame.new((-larg / 2 + larg / RAYURES * (k + 0.5)) * ECHELLE, 0, 0)
		p.Color = (k % 2 == 0) and s.store or BLANC
		p.Material = Enum.Material.Plastic
		studs(p)
		p.Parent = toit
	end
	toit.Parent = m

	anneau(m, R, -s.centreAnneau, s.rayonAnneau, s.anneau, s.echelleAnneau)
	if s.enseigne then
		enseigne(m, R, hB + EP_TOIT + 3.5, D / 2, s.enseigne)
	end

	m.Parent = stand
	local n = 0
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

local total, cabanes = 0, 0
for tag, style in STYLES do
	for _, stand in CollectionService:GetTagged(tag) do
		if stand:IsDescendantOf(workspace) then
			local emprise = stand:FindFirstChild("Emprise")
			if emprise then
				total += construire(stand, emprise, style)
				cabanes += 1
				task.wait()
			else
				warn("Pas d'Emprise dans " .. stand:GetFullName() .. " : relancer map.luau")
			end
		end
	end
end
return string.format("%d cabanes, %d Parts", cabanes, total)
