--!nocheck
-- Modèles des chaussures (2026-12-02, P1, demande de KHALDI) : les cinq premières paires de la note Chaussures,
-- en cubes simples à studs (Direction artistique).
--   1 Chaussons (gratuits)   2 Baskets   3 Crampons   4 Sandales   5 Bottes de cowboy
--
-- Un Model par paire dans ReplicatedStorage.Assets.Chaussures, nommé par son identifiant. Il contient UNE
-- chaussure : le code la clone sur chaque pied (LeftFoot et RightFoot en R15, Left Leg et Right Leg en R6).
-- Les décorations sont symétriques, la même chaussure va donc aux deux pieds.
-- Convention de pose (celle du code hérité, Personnage.luau) :
--   - PrimaryPart « Poignee » : petite Part invisible, au centre du dessous du pied ; le code fait
--     modele:PivotTo(pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0)) puis la soude au pied ;
--   - la pointe est vers −Z (l'avant du personnage), le dessus vers +Y ;
--   - rien ne monte au-dessus de 1,2 : le genou du R15 est vers 1 au-dessus du dessous du pied, et la chaussure,
--     soudée au pied, ne suit pas la jambe quand elle plie ;
--   - le pied (1 × 1 au sol en R6, plus petit en R15, 0,6 × 0,86 sur l'avatar testé) est enfermé dans des blocs pleins un peu plus larges :
--     la chaussure l'habille sans laisser voir le membre au travers.
-- Dans le stockage, les Parts sont ancrées et sans soudure : au clonage, le code les désancre, les rend
-- sans collision ni masse et les soude à la Poignee.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles.
-- VITRINE = true construit aussi Workspace.VitrineChaussures loin de la map : chaque paire en grand sur un
-- socle, portée par un mannequin R15 et un mannequin R6. La supprimer après usage.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VITRINE = true
local ORIGINE_VITRINE = Vector3.new(0, 300, 3000)

local function rgb(hex)
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16))
end

-- Part à studs sur toutes les faces (dessous en Inlet), comme les briques classiques.
-- pos : centre dans le repère de la chaussure ; rot : rotation en degrés (x, y, z), facultative.
local function bloc(parent, nom, couleur, taille, pos, rot, matiere)
	local p = Instance.new("Part")
	p.Name = nom
	p.Color = couleur
	p.Size = taille
	p.Material = matiere or Enum.Material.Plastic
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
	p.CastShadow = true
	p.Parent = parent
	return p
end

local V = Vector3.new

-- Même bloc à gauche et à droite (x et −x)
local function paire(parent, nom, couleur, taille, pos, rot)
	bloc(parent, nom, couleur, taille, V(pos.X, pos.Y, pos.Z), rot)
	bloc(parent, nom, couleur, taille, V(-pos.X, pos.Y, pos.Z), rot and V(rot.X, -rot.Y, -rot.Z))
end

-- Repère commun : le pied occupe x ∈ [−0,5 ; 0,5], z ∈ [−0,5 ; 0,5], à partir de y = 0.
-- Les chaussures font 1,3 de large et vont de z = −1 (pointe) à z = 0,62 (talon) : un peu grosses, pour
-- se lire de loin sur le personnage.

local PAIRES = {
	{
		id = "Chaussons",
		numero = 1,
		nom = "Chaussons",
		construire = function(m)
			local ROSE, ROSE_CLAIR = rgb("#ff8fc4"), rgb("#ffb8dc")
			local CREME, BLANC = rgb("#ffe9c7"), rgb("#ffffff")
			bloc(m, "Semelle", CREME, V(1.3, 0.2, 1.62), V(0, 0.05, -0.19))
			bloc(m, "Corps", ROSE, V(1.26, 0.42, 1.58), V(0, 0.36, -0.19))
			bloc(m, "Bout", ROSE_CLAIR, V(1.06, 0.2, 0.62), V(0, 0.66, -0.62))
			bloc(m, "Fourrure", BLANC, V(1.4, 0.22, 1.02), V(0, 0.64, 0.13))
			bloc(m, "Pompon", BLANC, V(0.4, 0.36, 0.4), V(0, 0.9, -0.74))
		end,
	},
	{
		id = "Baskets",
		numero = 2,
		nom = "Baskets",
		construire = function(m)
			local BLANC, GRIS = rgb("#f7f7f7"), rgb("#c8ccd2")
			local ROUGE, NOIR = rgb("#f0233a"), rgb("#2b2b30")
			bloc(m, "Semelle", BLANC, V(1.32, 0.22, 1.66), V(0, 0.06, -0.19))
			bloc(m, "Liseré", ROUGE, V(1.34, 0.08, 1.68), V(0, 0.15, -0.19))
			bloc(m, "Empeigne", BLANC, V(1.24, 0.44, 1.58), V(0, 0.41, -0.19))
			bloc(m, "Bout", GRIS, V(1.2, 0.3, 0.36), V(0, 0.36, -0.84))
			bloc(m, "Col", BLANC, V(1.28, 0.36, 0.82), V(0, 0.79, 0.21))
			bloc(m, "Talon", ROUGE, V(0.5, 0.5, 0.08), V(0, 0.62, 0.63))
			bloc(m, "Languette", ROUGE, V(0.62, 0.42, 0.24), V(0, 0.86, -0.27))
			for i, z in { -0.4, -0.58, -0.76 } do
				bloc(m, "Lacet" .. i, NOIR, V(0.66, 0.06, 0.08), V(0, 0.65, z))
			end
			-- Éclair rouge sur chaque flanc
			paire(m, "Flanc", ROUGE, V(0.06, 0.12, 0.95), V(0.63, 0.42, -0.25), V(18, 0, 0))
		end,
	},
	{
		id = "Crampons",
		numero = 3,
		nom = "Crampons",
		construire = function(m)
			local VERT, NOIR = rgb("#7cff2e"), rgb("#1e1e24")
			local BLANC, GRIS = rgb("#ffffff"), rgb("#d9dde2")
			bloc(m, "Semelle", NOIR, V(1.3, 0.16, 1.64), V(0, 0.07, -0.19))
			for i, z in { -0.72, -0.28, 0.36 } do
				paire(m, "Crampon" .. i, GRIS, V(0.24, 0.2, 0.24), V(0.36, -0.1, z))
			end
			bloc(m, "Empeigne", VERT, V(1.26, 0.46, 1.6), V(0, 0.38, -0.19))
			bloc(m, "Col", NOIR, V(1.28, 0.3, 0.78), V(0, 0.76, 0.22))
			for i, z in { -0.2, -0.45, -0.7 } do
				paire(m, "Bande" .. i, NOIR, V(0.06, 0.38, 0.1), V(0.63, 0.38, z), V(-25, 0, 0))
			end
			for i, z in { -0.32, -0.52, -0.72 } do
				bloc(m, "Lacet" .. i, BLANC, V(0.62, 0.06, 0.08), V(0, 0.62, z))
			end
		end,
	},
	{
		id = "Sandales",
		numero = 4,
		nom = "Sandales",
		construire = function(m)
			local SEMELLE, CUIR = rgb("#c8955a"), rgb("#7a4a25")
			local JAUNE, OR = rgb("#ffd23f"), rgb("#ffc83a")
			-- Pied apparent : la sandale suit sa longueur (pas de bout qui dépasse)
			bloc(m, "Semelle", SEMELLE, V(1.3, 0.24, 1.32), V(0, 0.06, -0.04))
			bloc(m, "Liseré", CUIR, V(1.32, 0.06, 1.34), V(0, 0.2, -0.04))
			bloc(m, "Bride avant", CUIR, V(1.14, 0.22, 0.24), V(0, 0.32, -0.36))
			bloc(m, "Bride milieu", CUIR, V(1.14, 0.22, 0.24), V(0, 0.36, 0.02))
			bloc(m, "Bride cheville", CUIR, V(1.14, 0.18, 1.12), V(0, 0.66, 0.06))
			bloc(m, "Contrefort", CUIR, V(1.14, 0.5, 0.14), V(0, 0.42, 0.6))
			bloc(m, "Fleur", JAUNE, V(0.3, 0.1, 0.3), V(0, 0.47, -0.36), V(0, 45, 0))
			bloc(m, "Coeur de fleur", rgb("#ff7a2e"), V(0.12, 0.06, 0.12), V(0, 0.54, -0.36))
			paire(m, "Boucle", OR, V(0.06, 0.16, 0.16), V(0.58, 0.66, 0.06))
		end,
	},
	{
		id = "BottesCowboy",
		numero = 5,
		nom = "Bottes de cowboy",
		construire = function(m)
			local CUIR, FONCE = rgb("#8b4e24"), rgb("#4a2812")
			local CLAIR, OR = rgb("#c98a4b"), rgb("#ffc83a")
			-- Semelle et bout pointu en trois marches
			bloc(m, "Semelle", FONCE, V(1.3, 0.16, 1.3), V(0, 0.06, -0.05))
			bloc(m, "Semelle bout", FONCE, V(0.92, 0.16, 0.36), V(0, 0.06, -0.86))
			bloc(m, "Semelle pointe", FONCE, V(0.52, 0.16, 0.22), V(0, 0.06, -1.13))
			bloc(m, "Pied", CUIR, V(1.24, 0.46, 1.26), V(0, 0.37, -0.05))
			bloc(m, "Bout", CUIR, V(0.88, 0.36, 0.38), V(0, 0.32, -0.86))
			bloc(m, "Pointe", CUIR, V(0.48, 0.26, 0.24), V(0, 0.27, -1.13))
			bloc(m, "Talon", FONCE, V(1.0, 0.32, 0.42), V(0, 0.02, 0.48))
			-- Tige autour de la jambe, revers clair en haut : elle s'arrête sous le genou du R15 (≈ 1 au-dessus
			-- du dessous du pied), sinon la cuisse la traverse quand le personnage marche
			bloc(m, "Tige", CUIR, V(1.3, 0.56, 1.26), V(0, 0.82, 0.05))
			bloc(m, "Revers", CLAIR, V(1.38, 0.18, 1.34), V(0, 1.12, 0.05))
			bloc(m, "Couture", CLAIR, V(0.8, 0.08, 0.06), V(0, 0.56, -0.66))
			-- Étoile dorée (losange) devant la tige, éperon au talon
			bloc(m, "Etoile", OR, V(0.28, 0.28, 0.06), V(0, 0.84, -0.6), V(0, 0, 45))
			bloc(m, "Tige d'eperon", OR, V(0.08, 0.08, 0.3), V(0, 0.36, 0.83))
			bloc(m, "Molette", OR, V(0.08, 0.26, 0.26), V(0, 0.36, 1.0), V(45, 0, 0))
		end,
	},
}

-- Modèles ---------------------------------------------------------------------------------------------------

local assets = ReplicatedStorage:WaitForChild("Assets")
local dossier = assets:FindFirstChild("Chaussures")
if not dossier then
	dossier = Instance.new("Folder")
	dossier.Name = "Chaussures"
	dossier.Parent = assets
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

-- Vitrine ---------------------------------------------------------------------------------------------------

local function mannequin(type, cfRacine, parent)
	local d = Instance.new("HumanoidDescription")
	local gris = rgb("#8c929c") -- gris moyen : le blanc des chaussures ressort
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
	-- Hors simulation, les Motor6D ne placent pas les membres : on les pose un à un d'après leur joint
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
		-- Le R15 sort sans Motor6D : ses membres se posent d'après leurs attachments « …RigAttachment »,
		-- dont le nom est le même des deux côtés de l'articulation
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
	-- Pieds au sol : on cale le bas des pieds sur la hauteur voulue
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

-- Même pose que le code du jeu : la Poignee sous chaque pied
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

-- Nom de la paire sur le devant du socle (face +Z, côté caméra)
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
	local PAS = 16
	local sol = bloc(
		vitrine,
		"Sol",
		rgb("#86ff3c"),
		V(PAS * #PAIRES + 8, 1, 26),
		ORIGINE_VITRINE + V(PAS * (#PAIRES - 1) / 2, -0.5, 0)
	)
	sol.CanCollide = true
	for i, def in PAIRES do
		local x = ORIGINE_VITRINE.X + (i - 1) * PAS
		local base = V(x, ORIGINE_VITRINE.Y, ORIGINE_VITRINE.Z)
		-- Socle et chaussure en grand (× 4), de profil, nom sur le devant du socle
		local socle = bloc(vitrine, "Socle", rgb("#e3bd64"), V(6, 2, 6), base + V(0, 1, -5))
		etiquette(socle, def.numero .. ". " .. def.nom)
		local grand = modeles[def.numero]:Clone()
		grand:ScaleTo(4)
		grand:PivotTo(CFrame.new(base + V(0, 2, -5)) * CFrame.Angles(0, math.rad(110), 0)) -- de profil, pointe vers la gauche
		local cfBoite, tailleBoite = grand:GetBoundingBox()
		grand:PivotTo(grand:GetPivot() + V(0, base.Y + 2 - (cfBoite.Position.Y - tailleBoite.Y / 2), 0)) -- posée sur le socle
		grand.Parent = vitrine
		-- Mannequins qui les portent, de part et d'autre du socle, tournés vers +Z (le côté de la caméra)
		local face = CFrame.Angles(0, math.pi, 0)
		chausser(
			mannequin(Enum.HumanoidRigType.R15, CFrame.new(base + V(-5.2, 0, -4)) * face, vitrine),
			modeles[def.numero]
		)
		chausser(
			mannequin(Enum.HumanoidRigType.R6, CFrame.new(base + V(5.2, 0, -4)) * face, vitrine),
			modeles[def.numero]
		)
	end
	vitrine.Parent = workspace
end

local n = {}
for _, def in PAIRES do
	local parts = 0
	for _, d in modeles[def.numero]:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
	table.insert(n, def.id .. " " .. parts)
end
return "Parts par chaussure : " .. table.concat(n, ", ")
