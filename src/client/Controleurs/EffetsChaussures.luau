-- EffetsChaussures : effet à la course sous les chaussures de chaque joueur (Effets visuels.md). Poussière, carrés,
-- étoiles et traînée selon la rareté de la paire (Config/Chaussures.EFFET_COURSE), aux couleurs de la paire. Les
-- émetteurs sont posés chez chaque client sur les copies que le service Personnage soude aux pieds (ObjetsSaut),
-- et allumés tant que le joueur court au sol.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Chaussures = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Chaussures"))

local EffetsChaussures = {}

local POUSSIERE = "rbxasset://textures/particles/smoke_main.dds"
local CARRE = "rbxasset://textures/particles/SquareParticle.png"
local ETOILE = "rbxasset://textures/particles/sparkles_main.dds"
local INTERVALLE = 0.1

type Effet = { emetteurs: { ParticleEmitter | Trail }, allume: boolean }

local effets: { [BasePart]: Effet } = setmetatable({}, { __mode = "k" }) :: any
local couleursParId: { [string]: { Color3 } } = {}

-- Les deux couleurs les plus présentes des pièces visibles de la paire, les couleurs vives comptant plus que les
-- blancs et les gris (semelles), pour que l'effet se voie au soleil
local function couleurs(m: Model): { Color3 }
	local cache = couleursParId[m.Name]
	if cache then
		return cache
	end
	local volumes: { [string]: number } = {}
	local parCle: { [string]: Color3 } = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d ~= m.PrimaryPart and d.Transparency < 1 then
			local cle = d.Color:ToHex()
			local _, saturation = d.Color:ToHSV()
			volumes[cle] = (volumes[cle] or 0) + d.Size.X * d.Size.Y * d.Size.Z * (saturation + 0.1)
			parCle[cle] = d.Color
		end
	end
	local cles = {}
	for cle in volumes do
		table.insert(cles, cle)
	end
	table.sort(cles, function(a, b)
		return volumes[a] > volumes[b]
	end)
	local liste = {}
	for i = 1, math.min(2, #cles) do
		table.insert(liste, parCle[cles[i]])
	end
	if #liste == 0 then
		liste = { Color3.new(1, 1, 1) }
	end
	if #liste == 1 then
		table.insert(liste, liste[1])
	end
	couleursParId[m.Name] = liste
	return liste
end

local function emetteur(parent: Attachment, texture: string, taux: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = texture
	e.Rate = taux
	e.Enabled = false
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = parent
	return e
end

-- Pose l'effet sous une chaussure (sa Poignee est au centre du dessus de la semelle, pointe vers -Z)
local function construire(m: Model, poignee: BasePart, reglage: Chaussures.EffetCourse): Effet
	local c = couleurs(m)
	local liste = {}

	local talon = Instance.new("Attachment")
	talon.Name = "EffetCourse"
	talon.Position = Vector3.new(0, -0.25, 0.35)
	talon.Parent = poignee

	if reglage.poussiere > 0 then
		local e = emetteur(talon, POUSSIERE, reglage.poussiere)
		e.Color = ColorSequence.new(Chaussures.EFFET_POUSSIERE:Lerp(c[1], 0.3))
		e.Size = NumberSequence.new(0.7, 2.4)
		e.Transparency = NumberSequence.new(0.3, 1)
		e.Lifetime = NumberRange.new(0.35, 0.6)
		e.Speed = NumberRange.new(1, 2.5)
		e.SpreadAngle = Vector2.new(60, 60)
		e.Drag = 3
		e.Rotation = NumberRange.new(0, 360)
		table.insert(liste, e)
	end
	if reglage.carres > 0 then
		local e = emetteur(talon, CARRE, reglage.carres)
		e.Color = ColorSequence.new(c[1], c[2])
		e.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 0),
		})
		e.Lifetime = NumberRange.new(0.4, 0.7)
		e.Speed = NumberRange.new(3, 6)
		e.SpreadAngle = Vector2.new(45, 45)
		e.Acceleration = Vector3.new(0, -18, 0)
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-200, 200)
		table.insert(liste, e)
	end
	if reglage.etoiles > 0 then
		local e = emetteur(talon, ETOILE, reglage.etoiles)
		e.Color = ColorSequence.new(c[1]:Lerp(Color3.new(1, 1, 1), 0.4))
		e.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.3, 1.1),
			NumberSequenceKeypoint.new(1, 0),
		})
		e.Lifetime = NumberRange.new(0.3, 0.5)
		e.Speed = NumberRange.new(0.5, 1.5)
		e.SpreadAngle = Vector2.new(90, 90)
		e.LightEmission = 0.2 -- plus fort, l'effet devient blanc au soleil
		e.Rotation = NumberRange.new(0, 360)
		table.insert(liste, e)
	end
	if reglage.trainee > 0 then
		local a0 = Instance.new("Attachment")
		a0.Name = "EffetCourseG"
		a0.Position = Vector3.new(-0.45, -0.2, 0.3)
		a0.Parent = poignee
		local a1 = Instance.new("Attachment")
		a1.Name = "EffetCourseD"
		a1.Position = Vector3.new(0.45, -0.2, 0.3)
		a1.Parent = poignee
		local t = Instance.new("Trail")
		t.Name = "EffetCourse"
		t.Attachment0 = a0
		t.Attachment1 = a1
		t.Lifetime = reglage.trainee
		t.Color = ColorSequence.new(c[1], c[2])
		t.Transparency = NumberSequence.new(0.15, 1)
		t.FaceCamera = false
		t.Enabled = false
		t.Parent = poignee
		table.insert(liste, t)
	end
	return { emetteurs = liste, allume = false }
end

local function allumer(effet: Effet, oui: boolean)
	if effet.allume == oui then
		return
	end
	effet.allume = oui
	for _, e in effet.emetteurs do
		e.Enabled = oui
	end
end

local function court(char: Model): boolean
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not (hum and hrp and hrp:IsA("BasePart")) or hum.Health <= 0 then
		return false
	end
	if hum.FloorMaterial == Enum.Material.Air then
		return false
	end
	local v = hrp.AssemblyLinearVelocity
	return Vector3.new(v.X, 0, v.Z).Magnitude > Chaussures.EFFET_VITESSE
end

local function majJoueur(p: Player)
	local char = p.Character
	local id = p:GetAttribute("Chaussures")
	local paire = if typeof(id) == "string" then Chaussures.PARID[id] else nil
	local obj = char and char:FindFirstChild("ObjetsSaut")
	if not (char and obj and paire) then
		return
	end
	local reglage = Chaussures.EFFET_COURSE[paire.rarete]
	if not reglage then
		return
	end
	local actif = court(char)
	for _, m in obj:GetChildren() do
		if m:IsA("Model") and m.Name == id and m.PrimaryPart then
			local poignee = m.PrimaryPart :: BasePart
			local effet = effets[poignee]
			if not effet then
				effet = construire(m, poignee, reglage)
				effets[poignee] = effet
			end
			allumer(effet, actif)
		end
	end
end

function EffetsChaussures.demarrer()
	task.spawn(function()
		while true do
			for _, p in Players:GetPlayers() do
				local ok, err = pcall(majJoueur, p)
				if not ok then
					warn("EffetsChaussures :", err)
				end
			end
			task.wait(INTERVALLE)
		end
	end)
end

return EffetsChaussures
