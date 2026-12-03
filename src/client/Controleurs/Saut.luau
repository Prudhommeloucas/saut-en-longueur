-- Saut (joueur, T-303). En passant la limite du spawn (Part AireSaut), le joueur entre en mode saut : vue arrière
-- fixe et jauge (JaugeSaut, effet fictif). Au clic : élan genoux pliés pendant que la caméra tourne autour de lui
-- jusqu'à une vue avant en contre-plongée, décollage avec un souffle d'air, vol en arc suivi par la caméra jusqu'au
-- point d'atterrissage donné par le serveur, puis fondu au noir et retour devant la ligne de départ (RetourSpawn).
-- Le vol est une trajectoire calculée : le personnage (possédé par le joueur, donc vu de tous) est placé à chaque image.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local SautConfig = require(Config:WaitForChild("Saut"))
local CameraConfig = require(Config:WaitForChild("Camera"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Jauge = require(script.Parent.JaugeSaut)
local PanneauPuissance = require(script.Parent.PanneauPuissance)

local player = Players.LocalPlayer

local HAUT = Vector3.yAxis
local AVANT = Vector3.xAxis -- le couloir part vers +X

-- Élan genoux pliés, en attendant l'animation « jauge » (T-407) : articulations R15 tournées par leur C0, autour de X
-- (degrés ; positif = vers l'avant pour une jambe). Un C0 changé chez le joueur ne se voit que chez lui.
local POSE_ELAN = {
	{ "LeftUpperLeg", "LeftHip", 55 },
	{ "RightUpperLeg", "RightHip", 55 },
	{ "LeftLowerLeg", "LeftKnee", -100 },
	{ "RightLowerLeg", "RightKnee", -100 },
	{ "LeftFoot", "LeftAnkle", 45 },
	{ "RightFoot", "RightAnkle", 45 },
	{ "UpperTorso", "Waist", -20 },
	{ "LeftUpperArm", "LeftShoulder", -50 },
	{ "RightUpperArm", "RightShoulder", -50 },
}
local DESCENTE_ELAN = 0.9 -- studs : le bassin descend d'autant, pieds au sol
local PART_ELAN_FLEXION = 0.6 -- part de l'élan passée à plier les jambes ; ensuite, léger tremblement

local Saut = {}

local etat: string? = nil -- nil, "jauge", "elan", "vol", "retour"
local reponse: { arrivee: Vector3?, distance: number? }? = nil
local originesC0 = {} -- [Motor6D] = C0 d'origine pendant l'élan
local pistes = {} -- [nom] = AnimationTrack du personnage actuel
local fondu: Frame

local function lisse(a: number): number
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end

-- Décalage de caméra qui tourne autour du joueur de o0 à o1 (angle, rayon et hauteur interpolés)
local function orbite(o0: Vector3, o1: Vector3, a: number): Vector3
	local function lerp(x, y)
		return x + (y - x) * a
	end
	local angle = lerp(math.atan2(o0.Z, o0.X), math.atan2(o1.Z, o1.X))
	local rayon = lerp(Vector3.new(o0.X, 0, o0.Z).Magnitude, Vector3.new(o1.X, 0, o1.Z).Magnitude)
	return Vector3.new(math.cos(angle) * rayon, lerp(o0.Y, o1.Y), math.sin(angle) * rayon)
end

local function personnage(): (Model?, Humanoid?, BasePart?)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hum and hrp and hum.Health > 0 then
		return char, hum, hrp
	end
	return nil, nil, nil
end

local function piste(hum: Humanoid, nom: string, id: string, boucle: boolean): AnimationTrack?
	if pistes[nom] then
		return pistes[nom]
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end
	local anim = Instance.new("Animation")
	anim.AnimationId = id
	local p = animator:LoadAnimation(anim)
	p.Looped = boucle
	p.Priority = Enum.AnimationPriority.Action
	pistes[nom] = p
	return p
end

-- Animations par défaut (script Animate) coupées pendant le saut, pour que nos poses et pistes ne se mélangent pas
local function animationsParDefaut(char: Model, actives: boolean)
	local animate = char:FindFirstChild("Animate")
	if animate and animate:IsA("LocalScript") then
		animate.Enabled = actives
	end
	if not actives then
		local hum = char:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, p in animator:GetPlayingAnimationTracks() do
				p:Stop(0.15)
			end
		end
	end
end

local function poserElan(char: Model, a: number, tremblement: number)
	for _, j in POSE_ELAN do
		local partie = char:FindFirstChild(j[1])
		local moteur = partie and partie:FindFirstChild(j[2])
		if moteur and moteur:IsA("Motor6D") then
			originesC0[moteur] = originesC0[moteur] or moteur.C0
			moteur.C0 = originesC0[moteur] * CFrame.Angles(math.rad(j[3] * a + tremblement), 0, 0)
		end
	end
	local bassin = char:FindFirstChild("LowerTorso")
	local racine = bassin and bassin:FindFirstChild("Root")
	if racine and racine:IsA("Motor6D") then
		originesC0[racine] = originesC0[racine] or racine.C0
		racine.C0 = originesC0[racine] * CFrame.new(0, -DESCENTE_ELAN * a, 0)
	end
end

local function remettreC0()
	for moteur, c0 in originesC0 do
		if moteur.Parent then
			moteur.C0 = c0
		end
	end
	table.clear(originesC0)
end

-- Souffle d'air au décollage : deux ondes blanches qui s'élargissent au sol et une bouffée de poussière
local function souffle(pieds: Vector3)
	for i, retard in { 0, 0.1 } do
		task.delay(retard, function()
			local onde = Instance.new("Part")
			onde.Shape = Enum.PartType.Cylinder
			onde.Anchored = true
			onde.CanCollide = false
			onde.CanQuery = false
			onde.CanTouch = false
			onde.CastShadow = false
			onde.Material = Enum.Material.Neon
			onde.Color = Color3.new(1, 1, 1)
			onde.Transparency = 0.35
			onde.Size = Vector3.new(0.2, 2, 2)
			onde.CFrame = CFrame.new(pieds + HAUT * (0.15 * i)) * CFrame.Angles(0, 0, math.pi / 2)
			onde.Parent = workspace
			local d = 14 + 10 * i
			TweenService:Create(onde, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = Vector3.new(0.1, d, d),
				Transparency = 1,
			}):Play()
			Debris:AddItem(onde, 0.6)
		end)
	end
	local support = Instance.new("Part")
	support.Anchored = true
	support.CanCollide = false
	support.CanQuery = false
	support.CanTouch = false
	support.Transparency = 1
	support.Size = Vector3.one
	support.CFrame = CFrame.new(pieds)
	support.Parent = workspace
	local poussiere = Instance.new("ParticleEmitter")
	poussiere.Texture = "rbxasset://textures/particles/smoke_main.dds"
	poussiere.Color = ColorSequence.new(Color3.new(1, 1, 1))
	poussiere.Transparency = NumberSequence.new(0.2, 1)
	poussiere.Size = NumberSequence.new(1.5, 5)
	poussiere.Lifetime = NumberRange.new(0.4, 0.7)
	poussiere.Speed = NumberRange.new(20, 35)
	poussiere.SpreadAngle = Vector2.new(85, 85)
	poussiere.Drag = 5
	poussiere.Rate = 0
	poussiere.Parent = support
	poussiere:Emit(40)
	Debris:AddItem(support, 1.5)
end

-- Remet tout comme avant le mode saut (aussi à la mort ou au changement de personnage)
local function reinitialiser()
	RunService:UnbindFromRenderStep("Saut")
	remettreC0()
	for _, p in pistes do
		p:Stop(0.2)
	end
	table.clear(pistes)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if char then
		animationsParDefaut(char, true)
		local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp then
			hrp.Anchored = false
		end
	end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	cam.CameraSubject = hum
	cam.FieldOfView = CameraConfig.FOV_BASE
	Jauge.cacher()
	PanneauPuissance.montrer(true)
	reponse = nil
	etat = nil
end

local function terminer()
	etat = "retour"
	TweenService:Create(fondu, TweenInfo.new(SautConfig.FONDU), { BackgroundTransparency = 0 }):Play()
	task.wait(SautConfig.FONDU)
	local char, hum, hrp = personnage()
	local retour = Map.pointRetour()
	if char and hum and hrp and retour then
		local p = retour + HAUT * (hum.HipHeight + hrp.Size.Y / 2)
		hrp.AssemblyLinearVelocity = Vector3.zero
		char:PivotTo(CFrame.lookAt(p, p + AVANT))
	end
	reinitialiser()
	TweenService:Create(fondu, TweenInfo.new(SautConfig.FONDU), { BackgroundTransparency = 1 }):Play()
end

local function voler(char: Model, hum: Humanoid, hrp: BasePart, arrivee: Vector3, distance: number)
	remettreC0()
	local appel = piste(hum, "appel", SautConfig.ANIM_APPEL, false)
	local vol = piste(hum, "vol", SautConfig.ANIM_VOL, true)
	if appel then
		appel:Play(0.05)
	end
	task.delay(0.35, function()
		if etat == "vol" and vol then
			vol:Play(0.25)
		end
	end)
	souffle(hrp.Position - HAUT * (hum.HipHeight + hrp.Size.Y / 2))
	hrp.Anchored = false -- état Physics : les touches ne déplacent plus le joueur
	hum:ChangeState(Enum.HumanoidStateType.Physics)

	local depart = hrp.Position
	local fin = arrivee + HAUT * (hum.HipHeight + hrp.Size.Y / 2)
	local duree = SautConfig.dureeVol(distance)
	local h = SautConfig.hauteurVol(distance)
	local function point(s: number): Vector3
		return depart:Lerp(fin, s) + HAUT * (4 * h * s * (1 - s))
	end
	local debut = os.clock()
	local cam = workspace.CurrentCamera
	TweenService:Create(cam, TweenInfo.new(0.4), { FieldOfView = CameraConfig.SAUT_FOV_VOL }):Play()

	RunService:BindToRenderStep("Saut", Enum.RenderPriority.Camera.Value + 1, function()
		local t = os.clock() - debut
		local s = math.min(t / duree, 1)
		local p = point(s)
		if s < 1 then
			hrp.CFrame = CFrame.lookAt(p, p + AVANT)
			hrp.AssemblyLinearVelocity = (point(math.min(s + 0.01, 1)) - p) / (0.01 * duree)
		end
		local a = lisse(t / CameraConfig.SAUT_VERS_POURSUITE)
		local regard = p + HAUT * 1.5 + AVANT * (6 * a)
		cam.CFrame = CFrame.lookAt(p + orbite(CameraConfig.SAUT_AVANT, CameraConfig.SAUT_POURSUITE, a), regard)
	end)

	task.wait(duree)
	if etat ~= "vol" or player.Character ~= char then
		return
	end
	-- Atterrissage : posé au point du serveur ; la caméra reste en poursuite (render step toujours lié)
	hrp.CFrame = CFrame.lookAt(fin, fin + AVANT)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hum:ChangeState(Enum.HumanoidStateType.Landed)
	if vol then
		vol:Stop(0.1)
	end
	local reception = piste(hum, "atterrissage", SautConfig.ANIM_ATTERRISSAGE, false)
	if reception then
		reception:Play(0.05)
	end
	TweenService:Create(cam, TweenInfo.new(0.6), { FieldOfView = CameraConfig.FOV_BASE }):Play()
	task.wait(SautConfig.ATTENTE_ATTERRISSAGE)
	if etat == "vol" and player.Character == char then
		terminer()
	end
end

local function lancer()
	local char, hum, hrp = personnage()
	if not (char and hum and hrp) then
		return
	end
	etat = "elan"
	reponse = nil
	Jauge.arreter()
	task.delay(0.8, function()
		if etat ~= "jauge" then
			Jauge.cacher()
		end
	end)
	Remotes.LancerSaut:FireServer()

	animationsParDefaut(char, false)
	local pivot = hrp.Position
	local cam = workspace.CurrentCamera
	local debut = os.clock()
	RunService:BindToRenderStep("Saut", Enum.RenderPriority.Camera.Value + 1, function()
		local a = (os.clock() - debut) / SautConfig.DUREE_ELAN
		local flexion = lisse(a / PART_ELAN_FLEXION)
		local tremblement = if a > PART_ELAN_FLEXION then math.sin(os.clock() * 60) * 1.5 else 0
		poserElan(char, flexion, tremblement)
		local o = orbite(CameraConfig.SAUT_ARRIERE, CameraConfig.SAUT_AVANT, lisse(a))
		local regard = (pivot + AVANT * 30):Lerp(pivot + HAUT * 1.8, lisse(a))
		cam.CFrame = CFrame.lookAt(pivot + o, regard)
	end)

	task.wait(SautConfig.DUREE_ELAN)
	-- La réponse du serveur arrive d'ordinaire pendant l'élan ; on l'attend encore un peu au besoin
	local limite = os.clock() + 2
	while not reponse and os.clock() < limite and etat == "elan" do
		task.wait()
	end
	if etat ~= "elan" or player.Character ~= char then
		return
	end
	RunService:UnbindFromRenderStep("Saut")
	local r = reponse
	if r and r.arrivee and r.distance then
		etat = "vol"
		voler(char, hum, hrp, r.arrivee, r.distance)
	else
		terminer() -- lancer refusé : retour au spawn
	end
end

local function entrer(char: Model, hrp: BasePart, aire: BasePart)
	etat = "jauge"
	PanneauPuissance.montrer(false)
	local p = Vector3.new(aire.Position.X, hrp.Position.Y, aire.Position.Z)
	hrp.AssemblyLinearVelocity = Vector3.zero
	char:PivotTo(CFrame.lookAt(p, p + AVANT))
	-- Ancré chez le joueur pendant la jauge et l'élan : ses touches ne le déplacent plus (plus de PlayerModule à couper)
	hrp.Anchored = true
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.lookAt(p + CameraConfig.SAUT_ARRIERE, p + AVANT * 30)
	Jauge.afficher()
end

-- Entrée en mode saut : le joueur se trouve au-dessus de l'aire de saut
local function surveiller()
	if etat then
		return
	end
	local char, _, hrp = personnage()
	local aire = Map.premier("AireSaut") :: BasePart?
	if not (char and hrp and aire) then
		return
	end
	local l = aire.CFrame:PointToObjectSpace(hrp.Position)
	if math.abs(l.X) <= aire.Size.X / 2 and math.abs(l.Z) <= aire.Size.Z / 2 and l.Y > -2 and l.Y < 12 then
		entrer(char, hrp, aire)
	end
end

local function estClic(input: InputObject): boolean
	local t = input.UserInputType
	return t == Enum.UserInputType.MouseButton1
		or t == Enum.UserInputType.Touch
		or input.KeyCode == Enum.KeyCode.Space
		or input.KeyCode == Enum.KeyCode.ButtonA
		or input.KeyCode == Enum.KeyCode.ButtonR2
end

function Saut.demarrer()
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "FonduSaut"
	ecran.IgnoreGuiInset = true
	ecran.DisplayOrder = 100
	ecran.ResetOnSpawn = false
	ecran.Parent = player:WaitForChild("PlayerGui")
	fondu = Instance.new("Frame")
	fondu.Size = UDim2.fromScale(1, 1)
	fondu.BackgroundColor3 = Color3.new(0, 0, 0)
	fondu.BackgroundTransparency = 1
	fondu.Active = false
	fondu.Parent = ecran

	Remotes.SautDepart.OnClientEvent:Connect(function(arrivee: unknown, distance: unknown)
		reponse = {
			arrivee = if typeof(arrivee) == "Vector3" then arrivee else nil,
			distance = if type(distance) == "number" then distance else nil,
		}
	end)
	UserInputService.InputBegan:Connect(function(input, traite)
		if etat == "jauge" and not traite and estClic(input) then
			task.spawn(lancer)
		end
	end)
	player.CharacterAdded:Connect(function()
		if etat then
			reinitialiser()
			fondu.BackgroundTransparency = 1
		end
	end)
	RunService.Heartbeat:Connect(surveiller)
end

return Saut
