--!nocheck
-- Cabanes des stands (2026-12-02), d'après les captures de inspiration/ :
--   « Capture d'écran 2026-12-02 182037.png » pour le stand de chaussures,
--   « Capture d'écran 2026-12-02 182107.png » pour le stand de vente.
-- Même charpente pour les deux : quatre gros poteaux de bois carrés, comptoirs en planches claires avec un
-- dessus brun qui déborde, toit en appentis (plus haut au fond) fait de rayures épaisses qui vont de l'avant
-- au fond, et un anneau de tirets lumineux au sol devant le comptoir (là où le joueur se place).
--   - StandChaussures (un par enclos) : store bleu et blanc, ouvert ; comptoir devant et à gauche,
--     étagère au fond avec trois paires de chaussures en cubes ; anneau bleu.
--   - StandVente : store rouge et blanc, murs de planches au fond et à gauche, comptoir devant et à droite,
--     un vendeur en cubes derrière le comptoir, sur une estrade ; anneau rouge.
-- Gauche et droite s'entendent vus de face, par le joueur. Studs sur toutes les faces (Direction artistique).
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit), après map.luau. Relancer remplace les cabanes.
-- Chaque Model tagué StandChaussures ou StandVente contient une Part « Emprise » posée par map.luau : carré
-- invisible au sol, dont le LookVector est l'avant du stand. Le script vide le Model (sauf l'Emprise), puis
-- construit la cabane au fond de l'emprise, l'avant vers ce LookVector. Le tag et les attributs du Model restent.

local CollectionService = game:GetService("CollectionService")

local function rgb(hex)
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16))
end

local BLANC = rgb("#fafcfd")
local BOIS = {
	poteau = rgb("#a27543"),
	dessus = rgb("#b5804a"), -- dessus et montants des comptoirs
	planche = { rgb("#e3bd64"), rgb("#d2a75e") }, -- rangs alternés du bas des comptoirs
	mur = { rgb("#b07c47"), rgb("#a27243") }, -- planches verticales alternées des murs
}
local CHAUSSURES = { rgb("#ff4d4d"), rgb("#45d158"), rgb("#ffd23f") } -- paires de l'étagère
local PEAU = rgb("#f5cd30")
local PANTALON = rgb("#3c4a6e")
local SOL_ANNEAU = rgb("#fff3a8")

local H_COMPTOIR = 3.6 -- dessus des comptoirs
local EP_DESSUS = 0.7 -- épaisseur du dessus brun
local RANGS = 4 -- rangs de planches sous le dessus
local EP_TOIT = 2.2 -- toit épais, comme sur les captures
local DEBORD_TOIT = 1.2 -- le toit dépasse des poteaux de chaque côté
local RAYURES = 7 -- nombre impair : les deux bords sont de la couleur du store
local RECUL_FOND = 1 -- du bord arrière de l'emprise au dos de la cabane
local TIRETS = 14

local STYLES = {
	StandChaussures = {
		store = rgb("#3aa9ee"),
		anneau = rgb("#33d6ff"),
		largeur = 18,
		profondeur = 13,
		poteau = 2.2,
		hAvant = 10, -- dessous du toit, à l'avant
		hArriere = 12, -- dessous du toit, au fond
		rayonAnneau = 4.5,
		murFond = false,
		murGauche = false,
		comptoirGauche = true,
		comptoirDroit = false,
		etagere = true,
		vendeur = false,
	},
	StandVente = {
		store = rgb("#f0233a"),
		anneau = rgb("#ff2b2b"),
		largeur = 22,
		profondeur = 15,
		poteau = 2.6,
		hAvant = 11,
		hArriere = 13.5,
		rayonAnneau = 5,
		murFond = true,
		murGauche = true,
		comptoirGauche = false,
		comptoirDroit = true,
		etagere = false,
		vendeur = true,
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
-- y vers le haut, z vers le fond. Une pièce est donnée par ses bornes, dans n'importe quel ordre.
local function piece(parent, R, nom, ua, ub, ya, yb, za, zb, couleur)
	local u0, u1 = math.min(ua, ub), math.max(ua, ub)
	local y0, y1 = math.min(ya, yb), math.max(ya, yb)
	local z0, z1 = math.min(za, zb), math.max(za, zb)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = Vector3.new(u1 - u0, y1 - y0, z1 - z0)
	p.CFrame = R * CFrame.new((u0 + u1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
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
	boite("Montant", a0, a0 + 0.8, 0, hP, b0 - 0.1, b1 + 0.1, BOIS.dessus)
	boite("Montant", a1 - 0.8, a1, 0, hP, b0 - 0.1, b1 + 0.1, BOIS.dessus)
	local d0, d1 = b0 - 0.3, b1 + 0.3
	if dehors > 0 then
		d1 = b1 + 0.6
	else
		d0 = b0 - 0.6
	end
	return boite(nom, a0, a1, hP, H_COMPTOIR, d0, d1, BOIS.dessus)
end

-- Mur de planches verticales alternées (environ 2 studs de large), le long de « u » ou « z ».
-- hautPour(a) donne la hauteur du haut d'une planche qui finit en a (elle rentre dans l'épaisseur du toit).
local function murPlanches(parent, R, axe, a0, a1, b0, b1, hautPour)
	local n = math.max(1, math.round((a1 - a0) / 2))
	local pas = (a1 - a0) / n
	for k = 0, n - 1 do
		local p0, p1 = a0 + pas * k, a0 + pas * (k + 1)
		local h = hautPour(math.max(p0, p1))
		local c = BOIS.mur[k % 2 + 1]
		if axe == "u" then
			piece(parent, R, "Mur", p0, p1, 0, h, b0, b1, c)
		else
			piece(parent, R, "Mur", b0, b1, 0, h, p0, p1, c)
		end
	end
end

-- Chaussure en cubes, la pointe vers l'avant (-z) : semelle blanche, bout et tige de couleur
local function chaussure(parent, R, u, y, z, couleur)
	piece(parent, R, "Semelle", u - 0.45, u + 0.45, y, y + 0.3, z - 1, z + 1, BLANC)
	piece(parent, R, "Bout", u - 0.45, u + 0.45, y + 0.3, y + 0.7, z - 1, z - 0.1, couleur)
	piece(parent, R, "Tige", u - 0.45, u + 0.45, y + 0.3, y + 1.3, z - 0.1, z + 1, couleur)
end

-- Vendeur en cubes, tourné vers l'avant, debout à la hauteur y, centré en z
local function vendeur(parent, R, y, z, couleur)
	local v = Instance.new("Model")
	v.Name = "Vendeur"
	piece(v, R, "Jambe", -1, 0, y, y + 2, z - 0.5, z + 0.5, PANTALON)
	piece(v, R, "Jambe", 0, 1, y, y + 2, z - 0.5, z + 0.5, PANTALON)
	piece(v, R, "Torse", -1, 1, y + 2, y + 4, z - 0.5, z + 0.5, couleur)
	piece(v, R, "Bras", -2, -1, y + 2, y + 4, z - 0.5, z + 0.5, PEAU)
	piece(v, R, "Bras", 1, 2, y + 2, y + 4, z - 0.5, z + 0.5, PEAU)
	local tete = piece(v, R, "Tete", -0.8, 0.8, y + 4, y + 5.6, z - 0.8, z + 0.8, PEAU)
	tete.FrontSurface = Enum.SurfaceType.Smooth
	local visage = Instance.new("Decal")
	visage.Name = "Visage"
	visage.Face = Enum.NormalId.Front
	visage.Texture = "rbxasset://textures/face.png"
	visage.Parent = tete
	piece(v, R, "Casquette", -0.85, 0.85, y + 5.6, y + 6.1, z - 0.85, z + 0.85, couleur)
	piece(v, R, "Visiere", -0.8, 0.8, y + 5.6, y + 5.8, z - 1.6, z - 0.85, BLANC)
	for _, p in v:GetChildren() do
		p.CanCollide = false
	end
	v.PrimaryPart = tete
	v.Parent = parent
end

-- Anneau de tirets lumineux au sol, centré en (0, zc), et un disque clair dedans : la zone d'interaction
local function anneau(parent, R, zc, rayon, couleur)
	local a = Instance.new("Model")
	a.Name = "Anneau"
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
		p.Size = Vector3.new(long, 0.15, 0.6)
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
	zone.Material = Enum.Material.SmoothPlastic
	zone.Color = SOL_ANNEAU
	zone.Transparency = 0.55
	zone.Size = Vector3.new(0.06, 2 * rayon, 2 * rayon)
	zone.CFrame = R * CFrame.new(0, 0.03, zc) * CFrame.Angles(0, 0, math.pi / 2)
	zone.Parent = a
	a.PrimaryPart = zone
	a.Parent = parent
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
	local R = emprise.CFrame * CFrame.new(0, -emprise.Size.Y / 2, cote / 2 - RECUL_FOND - D)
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

	-- Comptoirs
	local mi = P / 2 -- axe des comptoirs et des murs, au milieu des poteaux
	comptoir(m, R, "Comptoir", "u", d + P, g - P, mi - 0.6, mi + 0.6, -1)
	if s.comptoirGauche then
		comptoir(m, R, "ComptoirCote", "z", P, D - P, g - mi - 0.6, g - mi + 0.6, 1)
	end
	if s.comptoirDroit then
		comptoir(m, R, "ComptoirCote", "z", P, D - P, d + mi - 0.6, d + mi + 0.6, -1)
	end

	-- Murs
	if s.murFond then
		murPlanches(m, R, "u", d + P, g - P, D - mi - 0.5, D - mi + 0.5, function()
			return hToit(D)
		end)
	end
	if s.murGauche then
		murPlanches(m, R, "z", P, D - P, g - mi - 0.5, g - mi + 0.5, hToit)
	end

	-- Étagère du fond et chaussures
	if s.etagere then
		local zE = D - mi
		comptoir(m, R, "Etagere", "u", d + P, g - P, zE - 0.6, zE + 0.6, -1)
		for i, couleur in CHAUSSURES do
			local u = (i - 2) * 4.5
			chaussure(m, R, u - 0.55, H_COMPTOIR, zE - 0.15, couleur)
			chaussure(m, R, u + 0.55, H_COMPTOIR, zE - 0.15, couleur)
		end
	end

	-- Vendeur sur une estrade, derrière le comptoir
	if s.vendeur then
		local zV = P + 0.9
		piece(m, R, "Estrade", -2.5, 2.5, 0, 1.2, zV - 1.2, zV + 1.2, BOIS.dessus)
		vendeur(m, R, 1.2, zV, s.store)
	end

	-- Toit en appentis : dessous à hToit(z), rayures de l'avant au fond
	local ang = math.atan2(hB - hF, D)
	local long = (D + 2 * DEBORD_TOIT) / math.cos(ang)
	local larg = W + 2 * DEBORD_TOIT
	local centre = R * CFrame.new(0, hToit(D / 2), D / 2) * CFrame.Angles(-ang, 0, 0) * CFrame.new(0, EP_TOIT / 2, 0)
	local toit = Instance.new("Model")
	toit.Name = "Toit"
	for k = 0, RAYURES - 1 do
		local p = Instance.new("Part")
		p.Name = "Rayure"
		p.Anchored = true
		p.Size = Vector3.new(larg / RAYURES, EP_TOIT, long)
		p.CFrame = centre * CFrame.new(-larg / 2 + larg / RAYURES * (k + 0.5), 0, 0)
		p.Color = (k % 2 == 0) and s.store or BLANC
		p.Material = Enum.Material.Plastic
		studs(p)
		p.Parent = toit
	end
	toit.Parent = m

	anneau(m, R, -(s.rayonAnneau + 1.5), s.rayonAnneau, s.anneau)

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
