--!nocheck
-- Modèles des chaussures de la zone 5 (forêt), paires 13 à 15 (2026-12-10, P2, retouche de T-604) : elles
-- remplacent les paires « nuages » de chaussures_6_15.luau (Sabots nuage, Chaussons plume, Sandales ailées), qui
-- ne collaient pas au biome. Les identifiants restent ceux des anciennes paires (gardés dans les sauvegardes :
-- possede[id], porte) ; seuls le nom affiché et le modèle changent.
--   13 Sabots gland (id SabotsNuage)   14 Chaussons renard (id ChaussonsPlume)   15 Bottes de bûcheron (id SandalesAilees)
-- Même style et mêmes outils que chaussures_6_15.luau : cubes simples à studs, UNE chaussure symétrique clonée sur
-- chaque pied, PrimaryPart « Poignee » au centre du dessous du pied, pointe vers −Z, rien au-dessus de 1,25.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles.
-- AJOUTER = false : les modèles vont dans ServerStorage.ChaussuresApercu (aperçu, hors du jeu).
-- AJOUTER = true : ils vont dans ReplicatedStorage.Assets.Chaussures (à faire une fois validés, avec la config).
-- VITRINE = true construit Workspace.VitrineChaussures loin de la map ; la supprimer après usage.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local AJOUTER = true -- ajoutées au jeu le 2026-12-10
local VITRINE = false
local ORIGINE_VITRINE = Vector3.new(0, 300, 3000)

local V = Vector3.new

local function rgb(hex)
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16))
end

-- Part à studs sur toutes les faces (dessous en Inlet). pos : centre ; rot : degrés (x, y, z), facultative.
local function bloc(parent, nom, couleur, taille, pos, rot)
	local p = Instance.new("Part")
	p.Name = nom
	p.Color = couleur
	p.Size = taille
	p.Material = Enum.Material.Plastic
	local cf = CFrame.new(pos)
	if rot then
		cf *= CFrame.Angles(math.rad(rot.X), math.rad(rot.Y), math.rad(rot.Z))
	end
	p.CFrame = cf
	p.TopSurface = Enum.SurfaceType.Studs
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.Parent = parent
	return p
end

-- Bloc donné par ses bornes : x de x0 à x1, y de y0 à y1, z de z0 à z1
local function boite(m, nom, couleur, x0, x1, y0, y1, z0, z1, rot)
	return bloc(m, nom, couleur, V(x1 - x0, y1 - y0, z1 - z0), V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), rot)
end

-- Même boîte à droite (x0 à x1, x0 ≥ 0) et en miroir à gauche
local function deux(m, nom, couleur, x0, x1, y0, y1, z0, z1)
	return boite(m, nom, couleur, x0, x1, y0, y1, z0, z1), boite(m, nom, couleur, -x1, -x0, y0, y1, z0, z1)
end

local PAIRES = {
	{
		id = "SabotsNuage",
		numero = 13,
		nom = "Sabots gland",
		-- Sabots gland : sabot de bois en forme de gland, chapeau de gland quadrillé sur le dessus avec sa queue,
		-- semelle de bois plus foncé, talon ouvert, feuille de chêne sur chaque flanc, veines du bois
		construire = function(m)
			local GLAND, GLAND_CLAIR, BOIS = rgb("#c98a3e"), rgb("#dba45a"), rgb("#8a5a2b")
			local CUPULE, CUPULE_CLAIR = rgb("#6e4a26"), rgb("#8c6236")
			local FEUILLE, FEUILLE_FONCE = rgb("#5aa83c"), rgb("#3a7a2a")
			boite(m, "Semelle", BOIS, -0.6, 0.6, -0.05, 0.2, -0.9, 0.62)
			boite(m, "Semelle bout", BOIS, -0.46, 0.46, -0.05, 0.2, -1.02, -0.9)
			boite(m, "Semelle talon", BOIS, -0.46, 0.46, -0.05, 0.2, 0.62, 0.7)
			-- Corps du sabot (le gland), fermé devant, ouvert derrière
			boite(m, "Corps", GLAND, -0.6, 0.6, 0.2, 0.52, -0.88, 0.1)
			boite(m, "Corps bout", GLAND, -0.46, 0.46, 0.2, 0.46, -1.0, -0.88)
			boite(m, "Corps pointe", GLAND_CLAIR, -0.2, 0.2, 0.22, 0.38, -1.06, -1.0)
			boite(m, "Bord talon", GLAND, -0.6, 0.6, 0.2, 0.3, 0.1, 0.62)
			deux(m, "Flanc talon", GLAND, 0.5, 0.6, 0.3, 0.42, 0.1, 0.5)
			-- Chapeau du gland : quadrillé, avec sa queue
			boite(m, "Chapeau", CUPULE, -0.52, 0.52, 0.52, 0.64, -0.84, -0.1)
			boite(m, "Chapeau haut", CUPULE, -0.36, 0.36, 0.64, 0.7, -0.72, -0.24)
			deux(m, "Chapeau bord", CUPULE, 0.52, 0.62, 0.44, 0.56, -0.84, -0.1)
			for i, x in { -0.36, -0.12, 0.12, 0.36 } do
				for j, z in { -0.74, -0.5, -0.26 } do
					if (i + j) % 2 == 0 then
						bloc(m, "Ecaille", CUPULE_CLAIR, V(0.14, 0.03, 0.14), V(x, 0.655, z))
					end
				end
			end
			boite(m, "Queue", CUPULE, -0.05, 0.05, 0.7, 0.9, -0.52, -0.42)
			bloc(m, "Queue bout", CUPULE, V(0.08, 0.06, 0.14), V(0, 0.9, -0.4), V(20, 0, 0))
			-- Veines du bois et feuille de chêne sur chaque flanc
			deux(m, "Veine", BOIS, 0.6, 0.61, 0.3, 0.32, -0.86, -0.36)
			deux(m, "Veine", BOIS, 0.6, 0.61, 0.38, 0.4, -0.7, -0.2)
			deux(m, "Feuille", FEUILLE, 0.6, 0.63, 0.26, 0.44, -0.24, 0.06)
			deux(m, "Feuille lobe", FEUILLE, 0.6, 0.63, 0.22, 0.48, -0.14, -0.04)
			deux(m, "Feuille bout", FEUILLE, 0.6, 0.63, 0.3, 0.4, 0.06, 0.14)
			deux(m, "Nervure", FEUILLE_FONCE, 0.63, 0.64, 0.34, 0.36, -0.26, 0.14)
		end,
	},
	{
		id = "ChaussonsPlume",
		numero = 14,
		nom = "Chaussons renard",
		-- Chaussons renard : chaussons roux, museau blanc au bout avec la truffe noire, joues blanches, deux yeux,
		-- oreilles pointues à bout noir sur le dessus, queue touffue à bout blanc au talon
		construire = function(m)
			local ROUX, ROUX_FONCE, BLANC = rgb("#f07a2a"), rgb("#c95a16"), rgb("#fff6ea")
			local NOIR, ROSE, CREME = rgb("#2a1e18"), rgb("#ffb3a8"), rgb("#e9d7bd")
			boite(m, "Semelle", CREME, -0.62, 0.62, -0.05, 0.12, -0.9, 0.6)
			boite(m, "Semelle bout", CREME, -0.48, 0.48, -0.05, 0.12, -1.0, -0.9)
			boite(m, "Semelle talon", CREME, -0.48, 0.48, -0.05, 0.12, 0.6, 0.68)
			boite(m, "Corps", ROUX, -0.6, 0.6, 0.12, 0.5, -0.88, 0.58)
			boite(m, "Corps talon", ROUX, -0.46, 0.46, 0.12, 0.46, 0.58, 0.66)
			boite(m, "Dessus", ROUX, -0.48, 0.48, 0.5, 0.6, -0.8, -0.2)
			boite(m, "Col", ROUX_FONCE, -0.64, 0.64, 0.5, 0.62, -0.2, 0.64)
			-- Museau, truffe, joues, yeux
			boite(m, "Museau", BLANC, -0.42, 0.42, 0.12, 0.42, -1.04, -0.84)
			boite(m, "Museau haut", BLANC, -0.3, 0.3, 0.42, 0.5, -0.98, -0.8)
			boite(m, "Truffe", NOIR, -0.09, 0.09, 0.3, 0.42, -1.1, -1.04)
			deux(m, "Joue", BLANC, 0.6, 0.62, 0.14, 0.32, -0.86, -0.5)
			deux(m, "Oeil", NOIR, 0.14, 0.26, 0.6, 0.63, -0.66, -0.56)
			deux(m, "Reflet", BLANC, 0.2, 0.24, 0.63, 0.64, -0.64, -0.6)
			-- Oreilles pointues, bout noir, intérieur rose devant
			deux(m, "Oreille", ROUX, 0.18, 0.44, 0.6, 0.76, -0.42, -0.3)
			deux(m, "Oreille milieu", ROUX, 0.22, 0.4, 0.76, 0.88, -0.41, -0.31)
			deux(m, "Oreille bout", NOIR, 0.26, 0.36, 0.88, 0.98, -0.4, -0.32)
			deux(m, "Oreille dedans", ROSE, 0.24, 0.38, 0.62, 0.84, -0.43, -0.42)
			-- Queue touffue au talon, relevée, bout blanc
			bloc(m, "Queue", ROUX_FONCE, V(0.32, 0.3, 0.46), V(0, 0.46, 0.86), V(-30, 0, 0))
			bloc(m, "Queue milieu", ROUX, V(0.36, 0.34, 0.3), V(0, 0.6, 1.08), V(-40, 0, 0))
			bloc(m, "Queue bout", BLANC, V(0.26, 0.26, 0.2), V(0, 0.72, 1.24), V(-45, 0, 0))
		end,
	},
	{
		id = "SandalesAilees",
		numero = 15,
		nom = "Bottes de bûcheron",
		-- Bottes de bûcheron : cuir brun à bout renforcé plus foncé, grosse semelle crantée noire, lacets jaunes
		-- sur crochets d'argent, revers en flanelle à carreaux rouges et noirs, sapin brodé sur chaque flanc
		construire = function(m)
			local CUIR, CUIR_FONCE, SEMELLE = rgb("#8a5530"), rgb("#5e3a20"), rgb("#2b2b2b")
			local ROUGE, NOIR, LACET, METAL = rgb("#c8282e"), rgb("#1e1e1e"), rgb("#f0c23a"), rgb("#cfd3d8")
			local SAPIN = rgb("#2f7a3a")
			boite(m, "Semelle", SEMELLE, -0.62, 0.62, -0.05, 0.14, -0.92, 0.64)
			boite(m, "Semelle bout", SEMELLE, -0.48, 0.48, -0.05, 0.14, -1.04, -0.92)
			for i, z in { -0.8, -0.5, -0.2, 0.1, 0.4 } do
				deux(m, "Cran" .. i, SEMELLE, 0.62, 0.66, -0.05, 0.06, z - 0.08, z + 0.08)
			end
			-- Pied, bout renforcé, tige
			boite(m, "Pied", CUIR, -0.6, 0.6, 0.14, 0.5, -0.9, 0.62)
			boite(m, "Pied bout", CUIR_FONCE, -0.46, 0.46, 0.14, 0.44, -1.02, -0.9)
			boite(m, "Renfort", CUIR_FONCE, -0.61, 0.61, 0.14, 0.4, -0.9, -0.66)
			boite(m, "Dessus", CUIR, -0.48, 0.48, 0.5, 0.56, -0.8, -0.3)
			boite(m, "Tige", CUIR, -0.56, 0.56, 0.5, 1.0, -0.3, 0.62)
			boite(m, "Contrefort", CUIR_FONCE, -0.57, 0.57, 0.14, 0.44, 0.46, 0.63)
			boite(m, "Languette", CUIR_FONCE, -0.22, 0.22, 0.5, 0.98, -0.36, -0.3)
			-- Lacets et crochets
			for i, y in { 0.6, 0.72, 0.84 } do
				boite(m, "Lacet" .. i, LACET, -0.3, 0.3, y - 0.025, y + 0.025, -0.39, -0.35)
				deux(m, "Crochet" .. i, METAL, 0.26, 0.34, y - 0.035, y + 0.035, -0.4, -0.32)
			end
			-- Revers en flanelle : rouge, bande noire horizontale et bandes verticales
			boite(m, "Revers", ROUGE, -0.6, 0.6, 1.0, 1.22, -0.34, 0.66)
			boite(m, "Carreau ligne", NOIR, -0.61, 0.61, 1.09, 1.13, -0.35, 0.67)
			for i, z in { -0.2, 0.16, 0.52 } do
				deux(m, "Carreau" .. i, NOIR, 0.6, 0.61, 1.0, 1.22, z - 0.04, z + 0.04)
			end
			for i, x in { -0.36, 0, 0.36 } do
				boite(m, "Carreau devant" .. i, NOIR, x - 0.04, x + 0.04, 1.0, 1.22, -0.35, -0.34)
			end
			-- Sapin brodé sur chaque flanc de la tige
			deux(m, "Ecusson", CUIR_FONCE, 0.56, 0.58, 0.58, 0.9, 0.02, 0.36)
			deux(m, "Sapin bas", SAPIN, 0.58, 0.6, 0.64, 0.72, 0.06, 0.32)
			deux(m, "Sapin milieu", SAPIN, 0.58, 0.6, 0.72, 0.8, 0.1, 0.28)
			deux(m, "Sapin haut", SAPIN, 0.58, 0.6, 0.8, 0.87, 0.15, 0.23)
			deux(m, "Tronc", CUIR, 0.58, 0.6, 0.6, 0.64, 0.17, 0.21)
		end,
	},
}

-- Modèles ---------------------------------------------------------------------------------------------------

local dossier
if AJOUTER then
	dossier = ReplicatedStorage:WaitForChild("Assets"):FindFirstChild("Chaussures")
else
	dossier = ServerStorage:FindFirstChild("ChaussuresApercu")
end
if not dossier then
	dossier = Instance.new("Folder")
	dossier.Name = if AJOUTER then "Chaussures" else "ChaussuresApercu"
	dossier.Parent = if AJOUTER then ReplicatedStorage.Assets else ServerStorage
end

local modeles = {}
for _, def in PAIRES do
	local ancien = dossier:FindFirstChild(def.id)
	if ancien then
		ancien:Destroy()
	end
	local m = Instance.new("Model")
	m.Name = def.id
	local poignee = Instance.new("Part")
	poignee.Name = "Poignee"
	poignee.Size = V(0.2, 0.2, 0.2)
	poignee.CFrame = CFrame.new()
	poignee.Transparency = 1
	poignee.Anchored = true
	poignee.CanCollide = false
	poignee.CanTouch = false
	poignee.CanQuery = false
	poignee.Massless = true
	poignee.Parent = m
	m.PrimaryPart = poignee
	def.construire(m)
	m:SetAttribute("Numero", def.numero)
	m:SetAttribute("Nom", def.nom)
	m.Parent = dossier
	modeles[def.numero] = m
end

-- Vitrine (même mise en scène que chaussures.luau) ------------------------------------------------------------

local function mannequin(type, cfRacine, parent)
	local d = Instance.new("HumanoidDescription")
	local gris = rgb("#8c929c")
	d.HeadColor, d.TorsoColor = gris, gris
	d.LeftArmColor, d.RightArmColor, d.LeftLegColor, d.RightLegColor = gris, gris, gris, gris
	local v = Players:CreateHumanoidModelFromDescription(d, type)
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
	-- Hors simulation, on pose les membres d'après leurs Motor6D (R6) ou leurs « …RigAttachment » (R15)
	local root = v:FindFirstChild("HumanoidRootPart")
	root.CFrame = cfRacine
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
	v.PrimaryPart = root
	local bas = math.huge
	for _, nom in { "LeftFoot", "RightFoot", "Left Leg", "Right Leg" } do
		local pied = v:FindFirstChild(nom)
		if pied then
			bas = math.min(bas, (pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0)).Position.Y)
		end
	end
	v:PivotTo(v:GetPivot() + V(0, cfRacine.Position.Y - bas, 0))
	v.Parent = parent
	return v
end

local function chausser(v, modele)
	for _, nom in { "LeftFoot", "RightFoot", "Left Leg", "Right Leg" } do
		local pied = v:FindFirstChild(nom)
		if pied then
			local c = modele:Clone()
			c:PivotTo(pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0))
			c.Parent = v
		end
	end
end

local function etiquette(socle, texte)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Back
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 50
	g.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 0.8)
	t.Position = UDim2.fromScale(0, 0.1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Text = texte
	local s = Instance.new("UIStroke")
	s.Thickness = 4
	s.Color = rgb("#5a3a16")
	s.Parent = t
	t.Parent = g
	g.Parent = socle
end

local ancienne = workspace:FindFirstChild("VitrineChaussures")
if ancienne then
	ancienne:Destroy()
end
if VITRINE then
	local vitrine = Instance.new("Model")
	vitrine.Name = "VitrineChaussures"
	vitrine.Parent = workspace
	local PAS = 24
	local sol = bloc(
		vitrine,
		"Sol",
		rgb("#86ff3c"),
		V(PAS * #PAIRES + 8, 1, 26),
		ORIGINE_VITRINE + V(PAS * (#PAIRES - 1) / 2, -0.5, 0)
	)
	sol.CanCollide = true
	for i, def in PAIRES do
		local base = ORIGINE_VITRINE + V((i - 1) * PAS, 0, 0)
		local socle = bloc(vitrine, "Socle", rgb("#e3bd64"), V(6, 2, 6), base + V(0, 1, -5))
		etiquette(socle, def.numero .. ". " .. def.nom)
		-- Chaussure en grand (× 4), de trois quarts, centrée sur le socle
		local grand = modeles[def.numero]:Clone()
		grand:ScaleTo(4)
		grand:PivotTo(CFrame.new(base + V(0, 2, -5)) * CFrame.Angles(0, math.rad(145), 0))
		local cfBoite, tailleBoite = grand:GetBoundingBox()
		grand:PivotTo(
			grand:GetPivot()
				+ V(
					base.X - cfBoite.Position.X,
					base.Y + 2 - (cfBoite.Position.Y - tailleBoite.Y / 2),
					base.Z - 5 - cfBoite.Position.Z
				)
		)
		grand.Parent = vitrine
		local face = CFrame.Angles(0, math.pi, 0)
		chausser(
			mannequin(Enum.HumanoidRigType.R15, CFrame.new(base + V(-7, 0, -4)) * face, vitrine),
			modeles[def.numero]
		)
		chausser(
			mannequin(Enum.HumanoidRigType.R6, CFrame.new(base + V(7, 0, -4)) * face, vitrine),
			modeles[def.numero]
		)
		task.wait()
	end
end

-- Bilan : Parts et hauteur maximale de chaque chaussure
local n = {}
for _, def in PAIRES do
	local parts, haut = 0, -math.huge
	for _, d in modeles[def.numero]:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Poignee" then
			parts += 1
			local taille = d.Size
			-- Demi-hauteur d'une Part tournée : somme des projections de ses trois demi-axes
			local ext = math.abs(d.CFrame.RightVector.Y) * taille.X / 2
				+ math.abs(d.CFrame.UpVector.Y) * taille.Y / 2
				+ math.abs(d.CFrame.LookVector.Y) * taille.Z / 2
			haut = math.max(haut, d.Position.Y + ext)
		end
	end
	table.insert(n, string.format("%s %d (%.2f)", def.id, parts + 1, haut))
end
return "Parts par chaussure (hauteur max) : " .. table.concat(n, ", ")
