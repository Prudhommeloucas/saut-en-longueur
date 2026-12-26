--!nocheck
-- Cabanes des stands, version à nous (H-048, 2026-12-27, P2) : PROPOSITION, à valider par KHALDI avant la place partagée.
-- Remplace le dessin de cabanes.luau, trop proche de la référence (Liste de contrôle). Rien n'est repris des captures :
--   - StandVente, le « marché » : toit vert en gradins à deux pentes, patte dorée au fronton, comptoir à panneaux,
--     kangourou marchand (cubes, sans Humanoid), pièces et caisse, bottes de foin ; patte dorée au sol.
--   - StandChaussures, le kiosque : ouvert devant, deux colonnes rondes, gradin de chaussures, basket géante sur le
--     toit plat bordé d'ampoules ; deux semelles violettes au sol.
-- Gardé tel quel : l'Emprise, le tag et les attributs du Model, les noms Cabane, Comptoir, Anneau.ZoneInteraction,
-- Cabane.Enseigne et Cabane.Vendeur (Contrats). ZoneInteraction a exactement la même place et la même taille qu'avant.
-- À coller dans execute_luau (contexte Edit), après map.luau. Relancer remplace les cabanes ; cabanes.luau les remet
-- comme avant. Ensuite, relancer optimisation_map.luau.
-- Repère : origine au sol, au milieu du bord avant ; u vers la gauche (vue de face), y vers le haut, z vers le fond ; studs.

local CollectionService = game:GetService("CollectionService")

local function rgb(hex)
	return Color3.fromHex(hex)
end

local BLANC, CREME, NOIR = rgb("fafcfd"), rgb("f6e7c1"), rgb("23202b")
local OR, OR_FONCE = rgb("ffc52e"), rgb("dd9a1c")
local BOIS, BOIS_CLAIR = rgb("6e4528"), rgb("9a6638")
local VERT, VERT_CLAIR, VERT_FONCE = rgb("1f9d62"), rgb("35bd78"), rgb("14633f")
local VIOLET, VIOLET_CLAIR, VIOLET_FONCE = rgb("6a3fd1"), rgb("8f63f0"), rgb("37236f")
local ORANGE, ROSE = rgb("ff8a1f"), rgb("f29aa8")
local POIL, POIL_CLAIR = rgb("b9703c"), rgb("f0cf9f")
local LUEUR_VENTE, LUEUR_CHAUSSURES = rgb("ffc21a"), rgb("b45cff")
local PLASTIQUE, NEON = Enum.Material.Plastic, Enum.Material.Neon

local RECUL_FOND = 1 -- du bord arrière de l'emprise au dos de la cabane
local STYLES -- plus bas

local function studs(p)
	for _, f in { "TopSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" } do
		p[f] = Enum.SurfaceType.Studs
	end
	p.BottomSurface = Enum.SurfaceType.Inlet
end

local function boite(m, R, nom, u0, u1, y0, y1, z0, z1, couleur, matiere)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = Vector3.new(u1 - u0, y1 - y0, z1 - z0)
	p.CFrame = R * CFrame.new((u0 + u1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p.Color = couleur
	p.Material = matiere or PLASTIQUE
	if math.min(p.Size.X, p.Size.Y, p.Size.Z) >= 0.4 and p.Material == PLASTIQUE then
		studs(p)
	else
		p.CastShadow = false
	end
	p.Parent = m
	return p
end

-- Cylindre de rayon r et de longueur h, centré en (u, y, z) ; axe « y » (debout) ou « z » (face au joueur)
local function rond(m, R, nom, u, y, z, r, h, axe, couleur, matiere)
	local p = Instance.new("Part")
	p.Name = nom
	p.Shape = Enum.PartType.Cylinder
	p.Anchored = true
	p.Size = Vector3.new(h, 2 * r, 2 * r)
	p.CFrame = R
		* CFrame.new(u, y, z)
		* (if axe == "y" then CFrame.Angles(0, 0, math.pi / 2) else CFrame.Angles(0, math.pi / 2, 0))
	p.Color = couleur
	p.Material = matiere or PLASTIQUE
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CastShadow = h > 1
	p.Parent = m
	return p
end

local function sansContact(p)
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	return p
end

-- Disque d'interaction, même place et même taille qu'avant, et le motif lumineux posé dessus
local function zone(m, R, zc, rayon, couleur, teinte, motif)
	local a = Instance.new("Model")
	a.Name = "Anneau"
	local d = rond(a, R, "ZoneInteraction", 0, 0.03, zc, rayon, 0.06, "y", couleur, NEON)
	d.CanCollide, d.CanQuery, d.CastShadow = false, false, false
	d.Transparency = 0.86
	a.PrimaryPart = d
	for _, f in motif do -- { u, z, rayon }
		sansContact(rond(a, R, "Motif", f[1], 0.08, zc + f[2], f[3], 0.2, "y", teinte))
	end
	a.Parent = m
end

local function enseigne(m, R, y, z, texte)
	local p = sansContact(boite(m, R, "Enseigne", -0.5, 0.5, y - 0.5, y + 0.5, z - 0.5, z + 0.5, BLANC))
	p.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.Name = "Enseigne"
	gui.Size = UDim2.fromScale(9, 2.25)
	gui.LightInfluence = 0
	gui.MaxDistance = 250
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = texte
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = OR
	local c = Instance.new("UIStroke")
	c.Color, c.Thickness = VERT_FONCE, 3
	c.Parent = t
	t.Parent = gui
	gui.Parent = p
end

-- Kangourou marchand, debout au point (0, y, z), tourné vers l'avant (-z)
local function kangourou(parent, R, y, z)
	local v = Instance.new("Model")
	v.Name = "Vendeur"
	local O = R * CFrame.new(0, y, z)
	local function b(nom, ...)
		return sansContact(boite(v, O, nom, ...))
	end
	for _, s in { -1, 1 } do
		local function c(nom, a0, a1, ...) -- symétrique : a0 < a1 du côté gauche
			return if s > 0 then b(nom, a0, a1, ...) else b(nom, -a1, -a0, ...)
		end
		c("Pied", 0.35, 1.05, 0, 0.4, -1.3, 0.7, POIL)
		c("Cuisse", 0.55, 1.4, 0.4, 2, -0.6, 0.9, POIL)
		c("Bras", 1.12, 1.62, 2.7, 3.2, -1.9, 0.2, POIL)
		c("Main", 1.1, 1.64, 2.62, 3.26, -2.35, -1.9, POIL_CLAIR)
		c("Oreille", 0.3, 0.78, 6.1, 7.7, -0.35, 0.05, POIL)
		c("OreilleDedans", 0.42, 0.66, 6.25, 7.45, -0.42, -0.35, ROSE)
		c("Oeil", 0.5, 0.86, 5.35, 5.85, -1.16, -1.05, NOIR)
		c("Reflet", 0.62, 0.76, 5.62, 5.78, -1.2, -1.16, BLANC)
	end
	b("Corps", -1.1, 1.1, 1.2, 3.9, -0.8, 0.8, POIL)
	b("Ventre", -0.75, 0.75, 1.3, 3.5, -0.92, -0.8, POIL_CLAIR)
	b("Foulard", -0.95, 0.95, 3.9, 4.35, -0.85, 0.75, VERT_CLAIR)
	b("Noeud", -0.3, 0.3, 3.35, 3.95, -1.12, -0.93, VERT_CLAIR)
	b("Tete", -0.9, 0.9, 4.35, 6.1, -1.05, 0.65, POIL)
	b("Museau", -0.5, 0.5, 4.5, 5.3, -1.95, -1.05, POIL_CLAIR)
	b("Nez", -0.25, 0.25, 5.02, 5.36, -2.08, -1.8, NOIR)
	b("Queue1", -0.45, 0.45, 0.7, 1.6, 0.8, 1.8, POIL)
	b("Queue2", -0.3, 0.3, 0.3, 0.9, 1.8, 3, POIL)
	v.PrimaryPart = v:FindFirstChild("Corps")
	v.Parent = parent
end

local function marche(m, R)
	boite(m, R, "Socle", -5.7, 5.7, 0, 0.5, 0, 9.6, BOIS)
	-- mur du fond : planches crème entre deux montants
	for k = 0, 3 do
		boite(
			m,
			R,
			"Planche",
			-4.9,
			4.9,
			0.5 + 1.95 * k,
			2.45 + 1.95 * k,
			8.7,
			9.3,
			if k % 2 == 0 then CREME else rgb("ead6a6")
		)
	end
	for _, s in { -1, 1 } do
		local u = 5.25 * s
		boite(m, R, "Montant", u - 0.4, u + 0.4, 0.5, 8.3, 8.6, 9.4, BOIS)
		boite(m, R, "Poteau", u - 0.4, u + 0.4, 1.1, 7.8, 0.5, 1.3, BOIS)
		boite(m, R, "Pied", u - 0.55, u + 0.55, 0.5, 1.1, 0.35, 1.45, OR_FONCE)
		boite(m, R, "Chapiteau", u - 0.55, u + 0.55, 7.8, 8.3, 0.35, 1.45, OR_FONCE)
		-- muret de côté
		boite(m, R, "ComptoirCote", u - 0.25, u + 0.25, 0.5, 2.3, 1.3, 8.6, VERT_FONCE)
	end
	-- comptoir : caisson vert, trois panneaux crème, dessus doré
	boite(m, R, "Caisson", -4.85, 4.85, 0.5, 2.6, 0.55, 1.6, VERT_FONCE)
	for k = -1, 1 do
		boite(m, R, "Panneau", 3.1 * k - 1.3, 3.1 * k + 1.3, 0.85, 2.3, 0.42, 0.55, CREME)
		rond(m, R, "Piece", 3.1 * k, 1.57, 0.36, 0.5, 0.14, "z", OR)
	end
	boite(m, R, "Comptoir", -4.85, 4.85, 2.6, 3, 0.2, 1.95, OR_FONCE)
	-- sur le comptoir : pièces empilées et caisse
	for _, p in { { 3.6, 0.9, 3 }, { 2.75, 1.2, 1 } } do
		rond(m, R, "Pieces", p[1], 3 + 0.22 * p[3], p[2], 0.42, 0.44 * p[3], "y", OR)
	end
	boite(m, R, "Caisse", -4.1, -2.5, 3, 3.7, 0.6, 1.75, VIOLET)
	boite(m, R, "CaisseHaut", -4, -2.6, 3.7, 4.4, 1.2, 1.7, VIOLET_FONCE)
	boite(m, R, "Ecran", -3.8, -2.8, 3.85, 4.25, 1.12, 1.2, rgb("7dffb0"), NEON)
	boite(m, R, "Estrade", -2, 2, 0.5, 1.1, 2.4, 7, BOIS_CLAIR)
	kangourou(m, R, 1.1, 4.1)
	-- toit en gradins, triangle vu de face, bord doré
	local demi = { 6.4, 5.2, 4, 2.8, 1.6 }
	for k, w in demi do
		local y = 8.3 + 0.9 * (k - 1)
		boite(m, R, "Gradin", -w, w, y, y + 0.9, -0.5, 10, if k % 2 == 1 then VERT else VERT_CLAIR)
	end
	boite(m, R, "Faitage", -0.6, 0.6, 12.8, 13.3, -0.8, 10.3, OR)
	boite(m, R, "Bandeau", -6.4, 6.4, 8.3, 8.75, -0.75, -0.5, OR)
	-- patte du fronton
	boite(m, R, "Patte", -0.85, 0.85, 9.35, 10.45, -0.85, -0.5, OR)
	for _, d in { { -1.35, 10.35 }, { -0.5, 11.05 }, { 0.5, 11.05 }, { 1.35, 10.35 } } do
		boite(m, R, "Doigt", d[1] - 0.32, d[1] + 0.32, d[2] - 0.32, d[2] + 0.42, -0.85, -0.5, OR)
	end
	-- bottes de foin contre le côté gauche
	boite(m, R, "Foin", 5.75, 7.35, 0, 1.4, 4.2, 7, rgb("f0c94a"))
	boite(m, R, "Lien", 5.7, 7.4, 0, 1.45, 5.35, 5.75, BOIS_CLAIR)
	enseigne(m, R, 15.1, 4.5, "MARCHÉ")
	-- même disque que dans la place (retouché par KHALDI : à 0,375 du centre de l’emprise, rayon 4,2213), patte dorée
	zone(m, R, -2.625, 4.2213, LUEUR_VENTE, OR_FONCE, {
		{ 0, -0.1, 1.3 },
		{ -1.95, -1.4, 0.6 },
		{ -0.7, -2.6, 0.65 },
		{ 0.7, -2.6, 0.65 },
		{ 1.95, -1.4, 0.6 },
	})
end

-- Petite chaussure de présentoir, la pointe vers l'avant ; haute : montante
local function chaussure(m, R, u, y, z, couleur, haute)
	boite(m, R, "Semelle", u - 0.32, u + 0.32, y, y + 0.22, z - 0.75, z + 0.65, BLANC)
	boite(m, R, "Bout", u - 0.3, u + 0.3, y + 0.22, y + 0.55, z - 0.7, z, couleur)
	boite(m, R, "Tige", u - 0.3, u + 0.3, y + 0.22, y + (if haute then 1.3 else 0.85), z, z + 0.6, couleur)
end

local function basketGeante(m, R, y, z)
	local O = R * CFrame.new(0, y, z)
	local function b(nom, ...)
		return boite(m, O, "Basket" .. nom, ...)
	end
	b("Semelle", -3.8, 3.4, 0, 0.7, -1.5, 1.5, BLANC)
	b("Filet", -3.65, 3.25, 0.7, 1, -1.4, 1.4, VIOLET_CLAIR)
	b("Bout", -3.6, -1.7, 1, 1.9, -1.3, 1.3, BLANC)
	b("Milieu", -1.7, 1, 1, 2.8, -1.3, 1.3, ORANGE)
	b("Talon", 1, 3.2, 1, 4.1, -1.3, 1.3, ORANGE)
	b("Col", 0.9, 3.3, 4.1, 4.6, -1.4, 1.4, BLANC)
	b("Languette", 0.35, 0.95, 2.8, 4.9, -0.7, 0.7, rgb("ffd23f"))
	b("Tirant", 3.2, 3.5, 2.6, 4, -0.5, 0.5, VIOLET)
	for k = 0, 2 do
		b("Lacet", -1.45 + 0.75 * k, -1.05 + 0.75 * k, 2.8, 3.05, -1.35, 1.35, BLANC)
	end
	for _, s in { -1, 1 } do -- deux bandes en marches sur chaque flanc
		local z0, z1 = if s < 0 then -1.42 else 1.3, if s < 0 then -1.3 else 1.42
		b("Bande", -0.6, 0.5, 1.3, 1.75, z0, z1, BLANC)
		b("Bande", 0.5, 1.6, 1.75, 2.2, z0, z1, BLANC)
		b("Bande", 1.6, 2.7, 2.2, 2.65, z0, z1, BLANC)
	end
end

local function kiosque(m, R)
	boite(m, R, "Socle", -4.5, 4.5, 0, 0.4, 3, 9.7, VIOLET_FONCE)
	boite(m, R, "Fond", -4.2, 4.2, 0.4, 7.4, 9, 9.6, VIOLET)
	for _, s in { -1, 1 } do
		local u = 3.9 * s
		boite(m, R, "Joue", u - 0.3, u + 0.3, 0.4, 7.4, 6.4, 9, VIOLET_CLAIR)
		boite(m, R, "PiedColonne", u - 0.55, u + 0.55, 0.4, 0.9, 3.25, 4.35, OR)
		rond(m, R, "Colonne", u, 3.9, 3.8, 0.38, 6, "y", CREME)
		boite(m, R, "Chapiteau", u - 0.55, u + 0.55, 6.9, 7.4, 3.25, 4.35, OR)
	end
	-- gradin de chaussures
	boite(m, R, "Comptoir", -3.6, 3.6, 0.4, 1.5, 5.8, 7.4, CREME)
	boite(m, R, "Etagere", -3.6, 3.6, 0.4, 3, 7.4, 9, CREME)
	for i, c in { rgb("ff4d6d"), rgb("35c9e8"), rgb("8bdc3c") } do
		local u = (i - 2) * 2.3
		chaussure(m, R, u - 0.4, 3, 8.2, c, true)
		chaussure(m, R, u + 0.4, 3, 8.2, c, true)
	end
	for i, c in { ORANGE, VIOLET_CLAIR } do
		local u = (i - 1.5) * 2.6
		chaussure(m, R, u - 0.4, 1.5, 6.65, c, false)
		chaussure(m, R, u + 0.4, 1.5, 6.65, c, false)
	end
	-- toit plat, bandeau doré, ampoules
	boite(m, R, "Toit", -4.8, 4.8, 7.4, 8.2, 2.7, 9.9, VIOLET)
	boite(m, R, "Bandeau", -4.8, 4.8, 7.4, 8.2, 2.45, 2.7, OR)
	for k = -3, 3 do
		sansContact(boite(m, R, "Ampoule", 1.4 * k - 0.18, 1.4 * k + 0.18, 7.62, 7.98, 2.27, 2.45, rgb("fff3c4"), NEON))
	end
	basketGeante(m, R, 8.2, 6.2)
	-- même disque qu'avant (centre à 1 devant, rayon 3,8435), deux semelles
	zone(m, R, -1, 4.5 * 0.75 * 1.1388, LUEUR_CHAUSSURES, VIOLET, {
		{ -1.05, -0.9, 0.85 },
		{ -1.05, 1.2, 0.6 },
		{ 1.05, -0.9, 0.85 },
		{ 1.05, 1.2, 0.6 },
	})
end

-- profondeur : place le bord avant ; kiosque comme l’ancienne cabane, marché reculé de 1,25 pour dégager la patte
STYLES = {
	StandVente = { profondeur = 10, faire = marche, bloc = { 5.7, 0.2, 9.6 } },
	StandChaussures = { profondeur = 9.75, faire = kiosque, bloc = { 4.5, 3, 9.7 } },
}

local bilan = {}
for tag, s in STYLES do
	for _, stand in CollectionService:GetTagged(tag) do
		local emprise = stand:IsDescendantOf(workspace) and stand:FindFirstChild("Emprise")
		if emprise then
			for _, c in stand:GetChildren() do
				if c ~= emprise then
					c:Destroy()
				end
			end
			local R = emprise.CFrame
				* CFrame.new(0, -emprise.Size.Y / 2, emprise.Size.Z / 2 - RECUL_FOND - s.profondeur)
			local m = Instance.new("Model")
			m.Name = "Cabane"
			s.faire(m, R)
			-- le décor ne bloque pas ; un seul bloc lisse et haut arrête le joueur (sinon il grimpe sur le toit)
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.CanCollide = false
				end
			end
			local b = s.bloc
			local c = boite(m, R, "Collision", -b[1], b[1], 0, 16, b[2], b[3], BLANC)
			c.Transparency, c.CanQuery, c.CanTouch, c.CastShadow = 1, false, false, false
			m.Parent = stand
			local n = 0
			for _, p in m:GetDescendants() do
				n += if p:IsA("BasePart") then 1 else 0
			end
			table.insert(bilan, stand:GetFullName() .. " : " .. n .. " Parts")
			task.wait()
		end
	end
end
return table.concat(bilan, "\n")
