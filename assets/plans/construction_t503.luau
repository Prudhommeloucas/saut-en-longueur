-- T-503 : podium et panneaux de classement en blocs (plan validé le 2026-11-29, toile Claude Design
-- « Plan du podium et des classements »). Construit Workspace.Mondes.Monde1.Decor.Podium et .PanneauxClassement,
-- tournés vers le centre de la place (-90, 0). Relançable. Les anciens blocs de T-114 (Podium, PanneauClassement)
-- sont rangés dans ServerStorage.Modeles.BlocsT503.
-- Repère local de chaque groupe : l'avant regarde -X (vers la place) avant la rotation autour de Y.
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")

local decor = workspace.Mondes.Monde1.Decor
local OR = Color3.fromHex("F2C230")
local ARGENT = Color3.fromHex("C9CFD8")
local BRONZE = Color3.fromHex("D99058")
local BLEU = Color3.fromHex("1E90FF")
local NUIT = Color3.fromHex("16213E")
local ROUGE = Color3.fromHex("E63946")

local function bloc(parent, nom, taille, cf, couleur, opts)
	opts = opts or {}
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = taille
	p.CFrame = cf
	p.Color = couleur
	p.Material = opts.matiere or Enum.Material.SmoothPlastic
	p.Shape = opts.forme or Enum.PartType.Block
	p.Anchored = true
	p.CanCollide = opts.collision == true
	p.CanTouch = false
	p.CanQuery = opts.collision == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function texte(part, face, contenu, couleur)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 12
	sg.LightInfluence = 0
	sg.Parent = part
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = couleur
	t.Text = contenu
	t.Parent = sg
end

-- Rangement des anciens blocs
local modeles = SS:FindFirstChild("Modeles")
local range = modeles:FindFirstChild("BlocsT503") or Instance.new("Folder")
range.Name = "BlocsT503"
range.Parent = modeles
for _, nom in { "Podium", "PanneauClassement" } do
	local ancien = decor:FindFirstChild(nom)
	if ancien and ancien:IsA("Model") and ancien:FindFirstChild("Arche") then
		ancien:Destroy() -- version de ce script, relancé
	elseif ancien then
		ancien.Parent = range
	end
end
local anciens = decor:FindFirstChild("PanneauxClassement")
if anciens then
	anciens:Destroy()
end

-- Podium : centre (-9,5, 42), tourné de 27° vers la place (l'avant -X passe vers (-0,89, -0,46)) -------------------
local P = CFrame.new(-9.5, 0, 42) * CFrame.Angles(0, math.rad(-27), 0)
local podium = Instance.new("Model")
podium.Name = "Podium"
for _, m in { { "Place2", -6.67, 3, ARGENT, "2" }, { "Place1", 0, 4.5, OR, "1" }, { "Place3", 6.67, 2, BRONZE, "3" } } do
	local marche = bloc(podium, m[1], Vector3.new(7, m[3], 6.67), P * CFrame.new(0, m[3] / 2, m[2]), m[4], {
		collision = true,
	})
	texte(marche, Enum.NormalId.Left, m[5], NUIT)
end
local arche = Instance.new("Model")
arche.Name = "Arche"
for _, s in { -1, 1 } do
	bloc(arche, "Pilier", Vector3.new(2.5, 16, 2.5), P * CFrame.new(5, 8, s * 11.75), BLEU, { collision = true })
end
bloc(arche, "Poutre", Vector3.new(3, 3, 26), P * CFrame.new(5, 15, 0), OR)
local ROT = CFrame.Angles(0, 0, math.rad(90))
bloc(arche, "MedailleOr", Vector3.new(0.6, 5, 5), P * CFrame.new(4.6, 11, 0) * ROT, OR, {
	forme = Enum.PartType.Cylinder,
})
bloc(arche, "MedailleArgent", Vector3.new(0.6, 4, 4), P * CFrame.new(4.6, 9.5, -6.5) * ROT, ARGENT, {
	forme = Enum.PartType.Cylinder,
})
bloc(arche, "MedailleBronze", Vector3.new(0.6, 4, 4), P * CFrame.new(4.6, 9.5, 6.5) * ROT, BRONZE, {
	forme = Enum.PartType.Cylinder,
})
arche.Parent = podium
bloc(podium, "Tapis", Vector3.new(12.5, 0.1, 4), P * CFrame.new(-9.75, 0.05, 0), ROUGE)
podium.WorldPivot = P
CS:AddTag(podium, "Podium")
podium.Parent = decor

-- Panneaux : centre (-8, -36), tournés de 24° vers la place ---------------------------------------------------------
local Q = CFrame.new(-8, 0, -36) * CFrame.Angles(0, math.rad(24), 0)
local panneaux = Instance.new("Model")
panneaux.Name = "PanneauxClassement"
for _, c in
	{
		{ "P1", -7.5, "RecordMonde", "Record" },
		{ "P2", 0, "DistanceSemaine", "Semaine" },
		{ "P3", 7.5, "ConcoursSemaine", "Concours" },
	}
do
	local m = Instance.new("Model")
	m.Name = c[1]
	for _, s in { -1, 1 } do
		bloc(m, "Pied", Vector3.new(0.6, 3, 0.6), Q * CFrame.new(0, 1.5, c[2] + s * 2.4), OR, { collision = true })
	end
	local ecran = bloc(m, "Ecran", Vector3.new(0.6, 8, 7), Q * CFrame.new(0, 7, c[2]), NUIT, { collision = true })
	CS:AddTag(ecran, "PanneauClassement")
	ecran:SetAttribute("Classement", c[3])
	ecran:SetAttribute("Monde", 1)
	local bandeau = bloc(m, "Bandeau", Vector3.new(0.8, 1.6, 7), Q * CFrame.new(0, 11.8, c[2]), OR)
	texte(bandeau, Enum.NormalId.Left, c[4], NUIT)
	m.Parent = panneaux
end
panneaux.WorldPivot = Q
panneaux.Parent = decor

return "podium et 3 panneaux en blocs ; " .. #range:GetChildren() .. " objet(s) dans BlocsT503"
