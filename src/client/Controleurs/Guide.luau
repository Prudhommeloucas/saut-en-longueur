-- Guide (T-801) : premières minutes guidées, côté joueur. Voir Conception/Premières minutes.md et Config/Guide.
--   - Lit EtapeGuide et GuidePret, posés par le service Guide. Rien n'est montré aux autres joueurs.
--   - Bulle de consigne en haut au centre (écran « Guide », construit ici) ; « ✓ » vert et son à chaque étape finie,
--     « Bravo » à la fin.
--   - Chevrons jaunes animés des pieds du joueur jusqu'à la cible (Beam), et grosse flèche qui rebondit au-dessus
--     d'elle (BillboardGui). Rien pendant un saut.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Guide"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Audio = require(script.Parent:WaitForChild("Audio"))

local player = Players.LocalPlayer

local Guide = {}

local POLICE = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)

local bulle: Frame
local texte: TextLabel
local repere: Part -- point invisible au sol de la cible : bout des chevrons et pied de la grosse flèche
local fleche: BillboardGui
local depart: Attachment? -- aux pieds du personnage
local chevrons: Beam

local derniereEtape: number? = nil
local valideeJusqua = 0 -- os.clock() jusqu'où le « ✓ » reste affiché
local bravoJusqua = 0

---------------------------------------------------------------- Cibles

local function monEnclos(): Model?
	local numero = player:GetAttribute("Enclos")
	if numero == nil then
		return nil
	end
	for _, m in CollectionService:GetTagged("Enclos") do
		if m:IsA("Model") and m:GetAttribute("Numero") == numero then
			return m
		end
	end
	return nil
end

local function monPoste(): Instance?
	local numero = player:GetAttribute("Enclos")
	for _, p in CollectionService:GetTagged("PosteSquat") do
		if numero ~= nil and p:GetAttribute("Enclos") == numero then
			return p
		end
	end
	return nil
end

local function dessus(objet: Instance?): Vector3?
	if objet and objet:IsA("BasePart") then
		return objet.Position + Vector3.new(0, objet.Size.Y / 2, 0)
	elseif objet and objet:IsA("Model") then
		local cf, taille = objet:GetBoundingBox()
		return cf.Position - Vector3.new(0, taille.Y / 2, 0)
	end
	return nil
end

-- Point au sol de la cible et hauteur de la grosse flèche au-dessus de ce point
local function cible(nom: string): (Vector3?, number)
	if nom == "Aire" then
		return dessus(CollectionService:GetTagged("AireSaut")[1]), Config.FLECHE_HAUTEUR
	elseif nom == "Enclos" then
		local m = monEnclos()
		return dessus(m and m:FindFirstChild("Sol")), Config.FLECHE_HAUTEUR
	elseif nom == "Machine" or nom == "Cage" then
		local poste = monPoste()
		local emprise = poste and poste:FindFirstChild("Emprise")
		local machine = poste and poste:FindFirstChild("Machine")
		local sol = dessus(emprise)
		local haut = Config.FLECHE_HAUTEUR
		if sol and machine and machine:IsA("Model") then
			local cf, taille = machine:GetBoundingBox()
			haut = cf.Position.Y + taille.Y / 2 - sol.Y + (if nom == "Cage" then 9 else 3)
		end
		return sol, haut
	elseif nom == "Chaussures" then
		local m = monEnclos()
		for _, stand in CollectionService:GetTagged("StandChaussures") do
			if m and stand:IsDescendantOf(m) then
				return dessus(stand:FindFirstChild("Emprise") or stand), Config.FLECHE_HAUTEUR + 4
			end
		end
	elseif nom == "Agrandir" then
		local m = monEnclos()
		local panneau = m and m:FindFirstChild("PanneauAgrandir")
		if panneau and panneau:IsA("Model") then
			local cf, taille = panneau:GetBoundingBox()
			return cf.Position - Vector3.new(0, taille.Y / 2, 0), taille.Y + 3
		end
		return dessus(panneau), Config.FLECHE_HAUTEUR
	end
	return nil, 0
end

---------------------------------------------------------------- Construction

local function construireBulle()
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "Guide"
	ecran.ResetOnSpawn = false
	ecran.DisplayOrder = 15
	ecran.IgnoreGuiInset = false
	ecran.Parent = player:WaitForChild("PlayerGui")

	bulle = Instance.new("Frame")
	bulle.Name = "Bulle"
	bulle.AnchorPoint = Vector2.new(0.5, 0)
	bulle.Position = UDim2.new(0.5, 0, 0, Config.BULLE_HAUT)
	bulle.AutomaticSize = Enum.AutomaticSize.XY
	bulle.BackgroundColor3 = Config.BULLE_FOND
	bulle.Visible = false
	bulle.Parent = ecran
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 14)
	coin.Parent = bulle
	local bord = Instance.new("UIStroke")
	bord.Thickness = 3
	bord.Color = Config.CONTOUR
	bord.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bord.Parent = bulle
	local marge = Instance.new("UIPadding")
	marge.PaddingTop = UDim.new(0, 8)
	marge.PaddingBottom = UDim.new(0, 8)
	marge.PaddingLeft = UDim.new(0, 18)
	marge.PaddingRight = UDim.new(0, 18)
	marge.Parent = bulle
	local echelle = Instance.new("UIScale")
	echelle.Parent = bulle
	Interface.suivreEchelle(echelle)

	texte = Instance.new("TextLabel")
	texte.BackgroundTransparency = 1
	texte.AutomaticSize = Enum.AutomaticSize.XY
	texte.FontFace = POLICE
	texte.TextSize = 24
	texte.TextColor3 = Color3.new(1, 1, 1)
	texte.TextStrokeTransparency = 0
	texte.TextStrokeColor3 = Config.CONTOUR
	texte.Parent = bulle
end

local function construireFleches()
	repere = Instance.new("Part")
	repere.Name = "GuideCible"
	repere.Anchored = true
	repere.CanCollide = false
	repere.CanQuery = false
	repere.CanTouch = false
	repere.Transparency = 1
	repere.Size = Vector3.one
	repere.Parent = workspace
	local bout = Instance.new("Attachment")
	bout.Name = "Bout"
	bout.Position = Vector3.new(0, 0.3, 0)
	bout.Parent = repere

	chevrons = Instance.new("Beam")
	chevrons.Name = "Chevrons"
	chevrons.Attachment1 = bout
	chevrons.Texture = Config.CHEVRONS
	chevrons.TextureMode = Enum.TextureMode.Static
	chevrons.TextureLength = Config.CHEVRONS_LONGUEUR
	chevrons.TextureSpeed = Config.CHEVRONS_VITESSE
	chevrons.Width0 = Config.CHEVRONS_LARGEUR
	chevrons.Width1 = Config.CHEVRONS_LARGEUR
	chevrons.Color = ColorSequence.new(Config.COULEUR)
	chevrons.LightEmission = 0.4
	chevrons.LightInfluence = 0
	chevrons.FaceCamera = true
	chevrons.Segments = 1
	chevrons.Enabled = false
	chevrons.Parent = repere

	fleche = Instance.new("BillboardGui")
	fleche.Name = "Fleche"
	fleche.Adornee = repere
	fleche.Size = UDim2.fromScale(Config.FLECHE_TAILLE, Config.FLECHE_TAILLE)
	fleche.LightInfluence = 0
	fleche.MaxDistance = 400
	fleche.Enabled = false
	fleche.Parent = player:WaitForChild("PlayerGui")
	local signe = Instance.new("TextLabel")
	signe.BackgroundTransparency = 1
	signe.Size = UDim2.fromScale(1, 1)
	signe.FontFace = POLICE
	signe.TextScaled = true
	signe.Text = "▼"
	signe.TextColor3 = Config.COULEUR
	signe.TextStrokeTransparency = 0
	signe.TextStrokeColor3 = Config.CONTOUR
	signe.Parent = fleche
end

local function accrocherPersonnage(char: Model)
	local hrp = char:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp then
		return
	end
	local a = Instance.new("Attachment")
	a.Name = "GuideDepart"
	a.Position = Vector3.new(0, -(hrp.Size.Y / 2 + (if hum then hum.HipHeight else 2)) + 0.3, 0)
	a.Parent = hrp
	depart = a
	chevrons.Attachment0 = a
end

---------------------------------------------------------------- Affichage

local function montrerTexte(t: string, fond: Color3)
	local nouveau = not bulle.Visible or texte.Text ~= t
	texte.Text = t
	bulle.BackgroundColor3 = fond
	bulle.Visible = true
	if nouveau then
		Interface.rebond(bulle, 1.1)
	end
end

local function consigne(etape: number): string
	local e = Config.ETAPES[etape]
	if not e then
		return ""
	end
	if e.cle == "POSER" and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return Textes.GUIDE_POSER_TACTILE
	end
	return Textes["GUIDE_" .. e.cle] or ""
end

local function cacherFleches()
	chevrons.Enabled = false
	fleche.Enabled = false
end

local function changementEtape()
	local etape = player:GetAttribute("EtapeGuide")
	if type(etape) ~= "number" then
		derniereEtape = nil
		return
	end
	if derniereEtape and etape > derniereEtape then
		if etape >= Config.FIN then
			bravoJusqua = os.clock() + Config.BRAVO_DUREE
			Audio.jouer("Niveau")
		else
			valideeJusqua = os.clock() + Config.VALIDEE_DUREE
			Audio.jouer("JaugeParfait")
		end
	end
	derniereEtape = etape
end

local function image()
	local maintenant = os.clock()
	if maintenant < bravoJusqua then
		cacherFleches()
		montrerTexte(Textes.GUIDE_BRAVO, Config.BULLE_VALIDEE)
		return
	end
	if maintenant < valideeJusqua then
		cacherFleches()
		montrerTexte("✓", Config.BULLE_VALIDEE)
		return
	end
	local etape = player:GetAttribute("EtapeGuide")
	local e = type(etape) == "number" and Config.ETAPES[etape]
	local visible = e and player:GetAttribute("GuidePret") == true and player:GetAttribute("EnSaut") ~= true
	local t = if e then consigne(etape :: number) else ""
	if not (visible and e) then
		bulle.Visible = false
		cacherFleches()
		return
	end
	if t ~= "" and not Interface.menuOuvert() then
		montrerTexte(t, Config.BULLE_FOND)
	else
		bulle.Visible = false
	end
	local point: Vector3?, haut = nil, 0
	if e.cible then
		point, haut = cible(e.cible)
	end
	if not point then
		cacherFleches()
		return
	end
	repere.Position = point
	local rebond = math.abs(math.sin(maintenant * math.pi / Config.FLECHE_PERIODE)) * Config.FLECHE_REBOND
	fleche.StudsOffsetWorldSpace = Vector3.new(0, haut + rebond, 0)
	fleche.Enabled = true
	local hrp = depart and depart.Parent :: BasePart?
	local loin = hrp ~= nil
		and (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(point.X, 0, point.Z)).Magnitude
			> Config.CHEVRONS_PRES
	chevrons.Enabled = loin
end

function Guide.demarrer()
	construireBulle()
	construireFleches()
	if player.Character then
		task.spawn(accrocherPersonnage, player.Character)
	end
	player.CharacterAdded:Connect(accrocherPersonnage)
	player:GetAttributeChangedSignal("EtapeGuide"):Connect(changementEtape)
	changementEtape()
	RunService.RenderStepped:Connect(image)
end

return Guide
