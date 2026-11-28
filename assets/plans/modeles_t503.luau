-- T-503 : remplace les blocs du podium et des panneaux (construction_t503.luau) par les vrais modèles, et range le
-- drapeau du record dans ReplicatedStorage.Assets.Decor (le code de T-502 le plante dans le bac).
-- 1. Prépare les trois modèles importés par Fichier → Importer (Workspace.<nom>) : aplatis, meshes renommés par leur
--    couleur et colorés, sans collision, pivot au sol, rangés dans Assets.Decor.
-- 2. Pose le podium et les trois panneaux aux places des blocs (mêmes rotations), avec des Parts invisibles pour le
--    code : Place1 à Place3 (dessus des marches, collision), Ecran et Titre des panneaux, Bouche des canons.
-- Relançable. Blender (x, y, z) → Roblox (-x, z, y) ; l'avant -Y de Blender est -Z. Les blocs vont dans BlocsT503.
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local decor = workspace.Mondes.Monde1.Decor
local range = SS.Modeles.BlocsT503
local NUIT = Color3.fromHex("16213E")
local BLANC = Color3.new(1, 1, 1)

local COUL = {
	Or = "F2C230",
	MedailleOr = "F2C230",
	Argent = "C9CFD8",
	Bronze = "D99058",
	Blanc = "FFFFFF",
	Bleu = "1E90FF",
	Nuit = "16213E",
	Lumiere = "FFE58A",
	Sable = "EED48A",
}

local function preparer(nom)
	local deja = RS.Assets.Decor:FindFirstChild(nom)
	if deja then
		return deja
	end
	local importe = workspace:FindFirstChild(nom)
	assert(importe, nom .. " : importer d'abord le .fbx")
	for _, p in importe:GetDescendants() do
		if p:IsA("MeshPart") then
			p.Parent = importe
		end
	end
	for _, c in importe:GetChildren() do
		if not c:IsA("MeshPart") then
			c:Destroy()
		end
	end
	for _, p in importe:GetChildren() do
		p.Name = string.gsub(p.Name, "^" .. nom .. "_", "")
		local couleur = string.match(p.Name, "(%a+)$")
		if COUL[couleur] then
			p.Color = Color3.fromHex(COUL[couleur])
		end
		p.Material = if couleur == "Lumiere" then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
	end
	local cf, taille = importe:GetBoundingBox()
	importe.WorldPivot = CFrame.new(cf.X, cf.Y - taille.Y / 2, cf.Z)
	importe:PivotTo(CFrame.new())
	local groupe
	for _, p in importe:GetChildren() do
		if p:IsA("MeshPart") and string.sub(p.Name, 1, 8) == "Drapeau_" then
			if not groupe then
				groupe = Instance.new("Model")
				groupe.Name = "Drapeau"
				groupe.Parent = importe
			end
			p.Parent = groupe
		end
	end
	importe.Parent = RS.Assets.Decor
	return importe
end

local function part(parent, nom, taille, cf, opts)
	opts = opts or {}
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = taille
	p.CFrame = cf
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = opts.collision == true
	p.CanTouch = false
	p.CanQuery = opts.collision == true
	p.Parent = parent
	return p
end

local function texte(p, face, contenu, couleur, echelle)
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Affichage"
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 12
	sg.LightInfluence = 0
	sg.Parent = p
	local t = Instance.new("TextLabel")
	t.Name = "Texte"
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromScale(0.5, 0.5)
	t.Size = UDim2.fromScale(echelle or 1, echelle or 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = couleur
	t.Text = contenu
	t.Parent = sg
	return sg
end

local M = {
	podium = preparer("podium_marches"),
	panneau = preparer("classement_panneau"),
	drapeau = preparer("drapeau_record"),
}

-- Drapeau du record : tag, Part invisible « Nom » avec le nom et la distance au-dessus du drapeau --------------
local drapeau = M.drapeau
CS:AddTag(drapeau, "DrapeauRecord")
-- pivot au pied du mât (le mesh « Blanc » est le mât seul) : le code plante le drapeau en posant ce pivot sur le sable
local mat = drapeau:FindFirstChild("Blanc")
drapeau.WorldPivot = CFrame.new(mat.Position.X, drapeau:GetPivot().Y, mat.Position.Z)
drapeau:PivotTo(CFrame.new())
if not drapeau:FindFirstChild("Nom") then
	local nom = part(drapeau, "Nom", Vector3.new(1, 1, 1), CFrame.new(0, 14.2, 0))
	local bb = Instance.new("BillboardGui")
	bb.Name = "Etiquette"
	bb.Size = UDim2.fromScale(8, 2.4)
	bb.LightInfluence = 0
	bb.AlwaysOnTop = false
	bb.MaxDistance = 400
	bb.Parent = nom
	for i, champ in { { "Joueur", "Record du serveur" }, { "Distance", "0 m" } } do
		local t = Instance.new("TextLabel")
		t.Name = champ[1]
		t.Size = UDim2.fromScale(1, 0.5)
		t.Position = UDim2.fromScale(0, (i - 1) * 0.5)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.TextColor3 = if i == 1 then BLANC else Color3.fromHex("FFE58A")
		t.TextStrokeTransparency = 0.3
		t.Text = champ[2]
		t.Parent = bb
	end
end
local toile = drapeau:FindFirstChild("Drapeau")
if toile and not CS:HasTag(toile, "DecorAnime") then
	toile.WorldPivot = CFrame.new()
	CS:AddTag(toile, "DecorAnime")
	toile:SetAttribute("Type", "Balancement")
	toile:SetAttribute("Amplitude", 8)
	toile:SetAttribute("Vitesse", 0.5)
	toile:SetAttribute("AxeRotation", Vector3.yAxis)
end

-- Podium : même repère que les blocs (P, avant -X vers la place) ; le modèle (avant -Z) est tourné de 90° -------
local ancien = decor:FindFirstChild("Podium")
if ancien and ancien:FindFirstChild("Arche") then
	ancien.Name = "PodiumBlocs"
	ancien.Parent = range
	CS:RemoveTag(ancien, "Podium")
elseif ancien then
	ancien:Destroy()
end
local P = CFrame.new(-9.5, 0, 42) * CFrame.Angles(0, math.rad(-27), 0)
local podium = M.podium:Clone()
podium.Name = "Podium"
podium:PivotTo(P * CFrame.Angles(0, math.rad(90), 0))
-- marches (repère P) : argent à -Z, or au milieu, bronze à +Z ; dessus à 3,5 / 4,5 / 2,8 ; un peu en arrière (+X)
for _, m in { { "Place2", -6.67, 3.5, "2" }, { "Place1", 0, 4.5, "1" }, { "Place3", 6.67, 2.8, "3" } } do
	local p = part(podium, m[1], Vector3.new(7.8, m[3], 6.6), P * CFrame.new(-0.1, m[3] / 2, m[2]), {
		collision = true,
	})
	texte(p, Enum.NormalId.Left, m[4], NUIT, 0.45)
end
for _, s in { -1, 1 } do
	part(podium, "Collision", Vector3.new(3, 15, 3), P * CFrame.new(1.3, 7.5, s * 12), { collision = true })
	-- canon à confettis : bouche orientée vers le haut et l'extérieur
	local bouche = P * CFrame.new(-3.61, 2.8, s * 15.03)
	local p = part(
		podium,
		"Bouche",
		Vector3.new(0.6, 0.6, 0.6),
		CFrame.lookAt(bouche.Position, bouche.Position + (P:VectorToWorldSpace(Vector3.new(-0.35, 0.76, s * 0.55))))
	)
	CS:AddTag(p, "CanonConfettis")
end
CS:AddTag(podium, "Podium")
podium.Parent = decor

-- Panneaux : même repère que les blocs (Q) ; un modèle par tableau, Ecran (liste) et Titre devant l'écran ---------
local anciens = decor:FindFirstChild("PanneauxClassement")
local Q = CFrame.new(-8, 0, -36) * CFrame.Angles(0, math.rad(24), 0)
local panneaux = Instance.new("Model")
panneaux.Name = "PanneauxClassement"
for _, c in
	{
		{ "P1", -7.5, "RecordMonde", "Record" },
		{ "P2", 0, "DistanceSemaine", "Distance" },
		{ "P3", 7.5, "ConcoursSemaine", "Concours" },
	}
do
	local base = Q * CFrame.new(0, 0, c[2])
	local m = M.panneau:Clone()
	m.Name = c[1]
	m:PivotTo(base * CFrame.Angles(0, math.rad(90), 0))
	local ecran = part(m, "Ecran", Vector3.new(0.1, 5.2, 6.4), base * CFrame.new(-0.66, 7.2, 0))
	CS:AddTag(ecran, "PanneauClassement")
	ecran:SetAttribute("Classement", c[3])
	ecran:SetAttribute("Monde", 1)
	local titre = part(m, "Titre", Vector3.new(0.1, 1.1, 6.4), base * CFrame.new(-0.66, 10.35, 0))
	texte(titre, Enum.NormalId.Left, c[4], Color3.fromHex("FFE58A"), 0.92)
	part(m, "Collision", Vector3.new(1, 13, 7.6), base * CFrame.new(0, 6.5, 0), { collision = true })
	m.Parent = panneaux
end
panneaux.WorldPivot = Q
if anciens then
	if anciens:FindFirstChild("P1") and anciens.P1:FindFirstChild("Bandeau") then
		anciens.Name = "PanneauxClassementBlocs"
		anciens.Parent = range
		for _, d in anciens:GetDescendants() do
			CS:RemoveTag(d, "PanneauClassement")
		end
	else
		anciens:Destroy()
	end
end
panneaux.Parent = decor

return "podium, 3 panneaux et drapeau du record prêts ; " .. #range:GetChildren() .. " objet(s) dans BlocsT503"
