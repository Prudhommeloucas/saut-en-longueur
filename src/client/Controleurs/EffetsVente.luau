-- EffetsVente (T-305, vente) : les animations d'un animal vendu (choix de KHALDI, 2026-12-09).
--   - Tampon : EffetsVente.tampon(carte) copie la carte cliquée par-dessus la liste (la vraie carte disparaît dès que
--     le serveur renvoie la liste) ; un tampon rouge « VENDU » se pose de travers sur la copie, puis la copie glisse
--     vers la droite hors de la liste. Appelé par EcranAnimaux (« VENDRE ») et EcranVente (« Vendre tout »).
--   - Dans l'enclos : à l'événement « AnimalVendu » (envoyé à tous les joueurs), une copie locale de l'animal vendu
--     apparaît là où il se promenait (PromenadeAnimaux) et se défait bloc par bloc, du haut vers le bas : chaque bloc tombe en tournant et s'efface ;
--     quelques pièces montent. Rien n'est créé sur le serveur.
-- Réglages : Config/Effets (VENTE_*).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Effets"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local Promenade = require(script.Parent:WaitForChild("PromenadeAnimaux"))

local EffetsVente = {}

local POLICE = Enum.Font.FredokaOne
local ROUGE = Color3.fromHex("#E8262B")

local function tween(objet: Instance, duree: number, style: Enum.EasingStyle, sens: Enum.EasingDirection, props)
	local t = TweenService:Create(objet, TweenInfo.new(duree, style, sens), props)
	t:Play()
	return t
end

---------------------------------------------------------------- Tampon « VENDU »

local function nouveauTampon(parent: Instance): (Frame, UIScale, UIStroke, TextLabel)
	local tampon = Instance.new("Frame")
	tampon.Name = "Tampon"
	tampon.AnchorPoint = Vector2.new(0.5, 0.5)
	tampon.Position = UDim2.fromScale(0.5, 0.5)
	tampon.Size = UDim2.fromOffset(172, 56)
	tampon.BackgroundTransparency = 1
	tampon.Rotation = Config.VENTE_TAMPON_ANGLE
	tampon.ZIndex = 20
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 8)
	coin.Parent = tampon
	local trait = Instance.new("UIStroke")
	trait.Color = ROUGE
	trait.Thickness = 5
	trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trait.Transparency = 1
	trait.Parent = tampon
	local texte = Instance.new("TextLabel")
	texte.Name = "Texte"
	texte.BackgroundTransparency = 1
	texte.Size = UDim2.fromScale(1, 1)
	texte.Font = POLICE
	texte.TextSize = 42
	texte.TextColor3 = ROUGE
	texte.TextTransparency = 1
	texte.Text = Textes.VENTE_TAMPON
	texte.ZIndex = 21
	texte.Parent = tampon
	local echelle = Instance.new("UIScale")
	echelle.Scale = Config.VENTE_TAMPON_DEPART
	echelle.Parent = tampon
	tampon.Parent = parent
	return tampon, echelle, trait, texte
end

-- Copie la carte par-dessus sa liste, tout de suite ; l'animation part après `delai` secondes
function EffetsVente.tampon(carte: GuiObject, delai: number?)
	local liste = carte.Parent
	local gui = carte:FindFirstAncestorOfClass("ScreenGui")
	if not (gui and liste and liste:IsA("GuiObject")) then
		return
	end
	local echelleEcran = gui:FindFirstChild("Echelle", true)
	local s = if echelleEcran and echelleEcran:IsA("UIScale") then echelleEcran.Scale else 1

	-- Coupe : la partie visible de la liste (la copie en sort par la droite)
	local coupe = Instance.new("Frame")
	coupe.Name = "VenteTampon"
	coupe.BackgroundTransparency = 1
	coupe.ClipsDescendants = true
	coupe.Position = UDim2.fromOffset(liste.AbsolutePosition.X, liste.AbsolutePosition.Y)
	coupe.Size = UDim2.fromOffset(liste.AbsoluteSize.X, liste.AbsoluteSize.Y)
	coupe.ZIndex = 50

	-- Porteur à l'échelle de l'écran, à la place exacte de la carte
	local porteur = Instance.new("Frame")
	porteur.Name = "Porteur"
	porteur.BackgroundTransparency = 1
	porteur.AnchorPoint = Vector2.new(0.5, 0.5)
	local centre = carte.AbsolutePosition + carte.AbsoluteSize / 2 - liste.AbsolutePosition
	porteur.Position = UDim2.fromOffset(centre.X, centre.Y)
	porteur.Size = UDim2.fromOffset(carte.AbsoluteSize.X / s, carte.AbsoluteSize.Y / s)
	local u = Instance.new("UIScale")
	u.Scale = s
	u.Parent = porteur
	porteur.Parent = coupe

	local copie = carte:Clone()
	copie.Name = "Copie"
	copie.AnchorPoint = Vector2.zero
	copie.Position = UDim2.new()
	copie.Size = UDim2.fromScale(1, 1)
	for _, d in copie:GetDescendants() do
		if d:IsA("ViewportFrame") then
			d.CurrentCamera = d:FindFirstChildOfClass("Camera")
		elseif d:IsA("GuiButton") then
			d.Active = false
			d.AutoButtonColor = false
		end
	end
	copie.Parent = porteur
	coupe.Parent = gui

	task.delay(delai or 0, function()
		local tampon, echelle, trait, texte = nouveauTampon(porteur)
		local pose = Config.VENTE_TAMPON_POSE
		tween(echelle, pose, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Scale = 1 })
		tween(trait, pose, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, { Transparency = 0 })
		tween(texte, pose, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, { TextTransparency = 0 })
		task.wait(pose + Config.VENTE_TAMPON_ATTENTE)
		local sortie = Config.VENTE_TAMPON_SORTIE
		tween(porteur, sortie, Enum.EasingStyle.Quad, Enum.EasingDirection.In, {
			Position = porteur.Position + UDim2.fromOffset(coupe.AbsoluteSize.X, 0),
		})
		-- Le tampon est tourné : la coupe ne le cache pas, il s'efface
		tween(trait, sortie, Enum.EasingStyle.Linear, Enum.EasingDirection.In, { Transparency = 1 })
		tween(texte, sortie, Enum.EasingStyle.Linear, Enum.EasingDirection.In, { TextTransparency = 1 })
		task.wait(sortie)
		tampon:Destroy()
		coupe:Destroy()
	end)
end

---------------------------------------------------------------- Dans l'enclos

local function piece(position: Vector3, dossier: Instance)
	local p = Instance.new("Part")
	p.Name = "Piece"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(0.25, 1.1, 1.1)
	p.Color = Color3.fromHex("#FFC83D")
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	local angle = math.random() * 2 * math.pi
	p.CFrame = CFrame.new(position) * CFrame.Angles(0, angle, 0)
	p.Parent = dossier
	local duree = Config.VENTE_PIECE_DUREE
	local monte = Config.VENTE_PIECE_HAUTEUR * (0.8 + math.random() * 0.4)
	tween(p, duree, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
		CFrame = CFrame.new(position + Vector3.new(0, monte, 0)) * CFrame.Angles(0, angle + math.pi * 3, 0),
	})
	tween(p, duree, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Transparency = 1 })
end

-- Copie locale de l'animal vendu, à sa place, qui se défait bloc par bloc
local function disloquer(espece: string, mutation: string?, taille: string?, pivot: CFrame)
	local m = Habillage.creer(espece, mutation, taille)
	if not m then
		return
	end
	m.Name = "AnimalVendu"
	m:PivotTo(pivot)
	local blocs = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			if d.Transparency < 1 then
				table.insert(blocs, d)
			end
		elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
			d.Enabled = false
		elseif d:IsA("Light") then
			d.Enabled = false
		elseif d:IsA("BillboardGui") then
			d:Destroy()
		end
	end
	if #blocs == 0 then
		m:Destroy()
		return
	end
	m.Parent = workspace

	-- Du haut vers le bas : un bloc part d'autant plus tard qu'il est bas
	local cf, dims = m:GetBoundingBox()
	local haut, bas = cf.Position.Y + dims.Y / 2, cf.Position.Y - dims.Y / 2
	local sol = bas
	local etale = Config.VENTE_DISLOCATION_ETALE
	local chute = Config.VENTE_BLOC_DUREE
	for _, b in blocs do
		local part = (haut - b.Position.Y) / math.max(dims.Y, 0.01)
		local depart = part * etale + math.random() * etale * 0.25
		task.delay(depart, function()
			if not b.Parent then
				return
			end
			local derive = Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1) * Config.VENTE_BLOC_DERIVE
			local arrivee = Vector3.new(b.Position.X, sol + b.Size.Y / 4, b.Position.Z) + derive
			local tour = CFrame.Angles(
				(math.random() * 2 - 1) * math.pi * 0.6,
				(math.random() * 2 - 1) * math.pi * 0.6,
				(math.random() * 2 - 1) * math.pi * 0.6
			)
			tween(b, chute, Enum.EasingStyle.Quad, Enum.EasingDirection.In, {
				CFrame = CFrame.new(arrivee) * b.CFrame.Rotation * tour,
				Size = b.Size * 0.6,
			})
			tween(b, chute, Enum.EasingStyle.Linear, Enum.EasingDirection.In, { Transparency = 1 })
		end)
	end
	for i = 1, Config.VENTE_PIECES do
		task.delay((i - 1) * Config.VENTE_PIECE_ECART, function()
			local ecart = Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1) * dims.X * 0.3
			piece(cf.Position + Vector3.new(0, dims.Y * 0.2, 0) + ecart, m)
		end)
	end
	task.delay(etale * 1.25 + chute + Config.VENTE_PIECE_DUREE, function()
		m:Destroy()
	end)
end

function EffetsVente.demarrer()
	Remotes.AnimalVendu.OnClientEvent:Connect(function(espece, mutation, taille, pivot)
		if type(espece) == "string" and typeof(pivot) == "CFrame" then
			-- L'animal se promenait : il se défait là où le joueur le voyait, pas à sa place sauvegardée
			disloquer(espece, mutation, taille, Promenade.position(pivot) or pivot)
		end
	end)
end

return EffetsVente
