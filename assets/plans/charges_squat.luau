--!nocheck
-- Charges de squat (T-409, réservation « Machines à squat ») : une charge par niveau de cage (Squat.CAGES), posée
-- sur la barre de la machine. Essai du 2026-12-11 : trois charges par machine, en piles
-- de disques gris foncé tous pareils (demandes de KHALDI), la barre plie un peu sous le poids.
-- Disques de musculation : disque gris foncé, bord plus foncé, moyeu d'acier, collier de serrage au bout ; chaque
-- pièce a une épaisseur différente (aucune face superposée). Repère : PrimaryPart « Centre » (invisible) sur l'axe
-- de la barre, axe le long de X ; les disques partent du collier de la barre (x = 4,05), sur une rallonge du manchon.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace tout. Construit :
--   - ReplicatedStorage.Assets.Charges.Charge1 à Charge3, que le service PostesSquat pose sur la barre (Squat.charge) ;
--   - Workspace.VitrineCharges : une machine Simple (copie de ServerStorage.MachinesSquat.Simple, disques d'origine
--     retirés) par charge, sa charge sur la barre, une étiquette au-dessus. La supprimer après usage.

local ServerStorage = game:GetService("ServerStorage")

local ORIGINE = Vector3.new(-50, 300, 4330)
local ECART = 20
local X_DEPART = 4.05 -- premier disque, contre le collier de la barre

local function rgb(h)
	return Color3.fromHex(h)
end

local function cyl(parent, nom, couleur, long, diam, cf)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.CanCollide = false
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(long, diam, diam)
	p.CFrame = cf
	p.Color = couleur
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Disque : { couleur, diamètre, épaisseur }. Tous les disques sont les mêmes, gris foncé (demande de KHALDI).
local D = { "#3A3D42", 3, 0.32 }

-- Trois charges par machine (une par niveau de cage de la machine, Squat.MACHINES) : 2, 4 puis 6 disques de
-- chaque côté. Pile d'un côté : { disque, nombre }, du collier vers le bout. pli : la barre plie sous le poids (degrés).
local CHARGES = {
	{ id = "Charge1", pile = { { D, 2 } }, pli = 0 },
	{ id = "Charge2", pile = { { D, 4 } }, pli = 1 },
	{ id = "Charge3", pile = { { D, 6 } }, pli = 2.5 },
}

local ACIER = rgb("#C9CED6")

local function charge(def)
	local m = Instance.new("Model")
	m.Name = def.id
	local centre = cyl(m, "Centre", Color3.new(), 0.2, 0.2, CFrame.new())
	centre.Transparency = 1
	m.PrimaryPart = centre
	if #def.pile == 0 then
		return m
	end
	for _, s in { -1, 1 } do
		-- tout le côté pivote au collier de la barre : le bout plonge sous le poids
		local base = CFrame.new(s * 3.95, 0, 0) * CFrame.Angles(0, 0, -s * math.rad(def.pli))
		local x = X_DEPART - 3.95
		for _, e in def.pile do
			local d, n = e[1], e[2]
			local couleur, diam, t = rgb(d[1]), d[2], d[3]
			for _ = 1, n do
				local cf = base * CFrame.new(s * (x + t / 2 + 0.05), 0, 0)
				cyl(m, "Bord", couleur:Lerp(Color3.new(), 0.35), t, diam, cf)
				cyl(m, "Disque", couleur, t + 0.04, diam - 0.3, cf)
				cyl(m, "Moyeu", ACIER, t + 0.1, 0.62, cf)
				x += t + 0.11
			end
		end
		-- rallonge du manchon jusqu'au bout de la pile, collier de serrage et embout
		cyl(m, "Rallonge", ACIER, x + 0.6, 0.46, base * CFrame.new(s * (x + 0.6) / 2, 0, 0))
		cyl(m, "Serrage", rgb("#FFC83D"), 0.22, 0.7, base * CFrame.new(s * (x + 0.12), 0, 0))
	end
	return m
end

local function etiquette(parent, texte)
	local b = Instance.new("BillboardGui")
	b.Name = "Etiquette"
	b.Size = UDim2.fromScale(8, 1.6)
	b.StudsOffset = Vector3.new(0, 4.5, 0)
	b.AlwaysOnTop = true
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0
	t.Text = texte
	t.Parent = b
	b.Parent = parent
end

local assets = game:GetService("ReplicatedStorage"):WaitForChild("Assets")
local dossier = assets:FindFirstChild("Charges")
if dossier then
	dossier:Destroy()
end
dossier = Instance.new("Folder")
dossier.Name = "Charges"
for _, def in CHARGES do
	charge(def).Parent = dossier
end
dossier.Parent = assets

local ancienne = workspace:FindFirstChild("VitrineCharges")
if ancienne then
	ancienne:Destroy()
end
local vitrine = Instance.new("Model")
vitrine.Name = "VitrineCharges"

local sol = Instance.new("Part")
sol.Name = "Sol"
sol.Anchored = true
sol.Size = Vector3.new(ECART * #CHARGES + 6, 1, 16)
sol.Position = ORIGINE + Vector3.new(ECART * (#CHARGES - 1) / 2, -0.5, 0)
sol.Color = rgb("#7BC96F")
sol.TopSurface = Enum.SurfaceType.Studs
sol.Parent = vitrine

local NOMS = { "Charge 1 : 2 disques", "Charge 2 : 4 disques", "Charge 3 : 6 disques" }
for i, def in CHARGES do
	local machine = ServerStorage.MachinesSquat.Simple:Clone()
	for _, p in machine.Barre:GetChildren() do
		if p.Name == "Disque" then
			p:Destroy()
		end
	end
	local pos = ORIGINE + Vector3.new(ECART * (i - 1), 0, 0)
	machine:PivotTo(CFrame.new(pos))
	local cf, taille = machine:GetBoundingBox()
	machine:PivotTo(machine:GetPivot() + Vector3.new(0, pos.Y - (cf.Y - taille.Y / 2), 0))
	local c = charge(def)
	c:PivotTo(machine.Barre.Axe.CFrame)
	c.Parent = machine -- sous le Highlight « Contour » de la machine
	etiquette(machine.Barre.Axe, NOMS[i])
	machine.Parent = vitrine
end
vitrine.Parent = workspace
return "VitrineCharges : " .. #CHARGES .. " machines"
