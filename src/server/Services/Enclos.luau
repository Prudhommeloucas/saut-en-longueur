-- Enclos (T-305, partie niveaux) : attribution des cinq enclos, niveaux, places, taille et clôture, panneaux.
-- Voir Conception/Enclos.md et Config/Enclos.
--   - Chaque joueur reçoit l'enclos libre de plus petit numéro à son arrivée, et le rend en partant.
--   - Le niveau est sauvegardé dans le profil (enclos.niveau). Il fixe les places, la profondeur de l'enclos et le
--     style de sa clôture. L'entrée (côté +X du « Sol ») ne bouge pas : c'est le fond qui recule en grandissant.
--   - Le panneau en bois « PanneauAgrandir » devant l'enclos montre l'amélioration suivante et son prix ; son
--     invite « Améliorer » achète le niveau suivant (seul le propriétaire la voit, contrôleur Enclos).
--   - Le panneau flottant « Panneau » montre l'avatar, le nom, le revenu par seconde et les places.
-- Reste pour T-305 après la capture (T-304) : pose des animaux, revenus, hors ligne, vente.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Enclos"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Effets = require(Shared:WaitForChild("Util"):WaitForChild("Effets"))
local Donnees = require(script.Parent.Donnees)
local Clotures = require(script.Parent.Parent:WaitForChild("Clotures"))

local Enclos = {}

local NIVEAU_MAX = #Config.NIVEAUX
local POLICE = Enum.Font.FredokaOne
local BRUN = Color3.fromHex("#5A3A1A")

type Fiche = {
	numero: number,
	modele: Model,
	sol: BasePart,
	solCF: CFrame, -- position du sol à sa taille maximale
	solTaille: Vector3,
	panneau: BasePart?,
	panneauCF: CFrame?,
	planche: BasePart?,
	invite: ProximityPrompt?,
	textes: { [string]: TextLabel },
	flottant: { [string]: GuiObject },
	proprietaire: Player?,
	style: string?,
	longueur: number?,
}

local fiches: { Fiche } = {} -- par numéro croissant
local parJoueur: { [Player]: Fiche } = {}
local dernierAchat: { [Player]: number } = {}

---------------------------------------------------------------- Outils

local function texte(parent: Instance, nom: string, pos: UDim2, taille: UDim2, couleur: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = nom
	t.BackgroundTransparency = 1
	t.Position = pos
	t.Size = taille
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Font = POLICE
	t.TextScaled = true
	t.TextColor3 = couleur
	t.TextStrokeColor3 = BRUN
	t.TextStrokeTransparency = 0
	t.Text = ""
	t.Parent = parent
	return t
end

-- Face de la Part la plus tournée vers cette direction
local function faceVers(part: BasePart, direction: Vector3): Enum.NormalId
	local meilleure, score = Enum.NormalId.Front, -math.huge
	for _, face in Enum.NormalId:GetEnumItems() do
		local s = part.CFrame:VectorToWorldSpace(Vector3.FromNormalId(face)):Dot(direction)
		if s > score then
			meilleure, score = face, s
		end
	end
	return meilleure
end

local function niveauDe(player: Player?): number
	local data = player and Donnees.donnees(player)
	local n = data and data.enclos and data.enclos.niveau
	return if type(n) == "number" then math.clamp(math.floor(n), 1, NIVEAU_MAX) else 1
end

---------------------------------------------------------------- Construction

-- Panneau d'amélioration : texte sur la face avant de la planche, invite pour le propriétaire
local function preparerPlanche(f: Fiche)
	local pa = f.modele:FindFirstChild("PanneauAgrandir")
	local planche = if pa and pa:IsA("Model")
		then pa:FindFirstChild("Planche")
		elseif pa and pa:IsA("BasePart") then pa
		else nil
	if not (planche and planche:IsA("BasePart")) then
		warn("[Enclos] pas de planche dans le PanneauAgrandir de l'enclos " .. f.numero)
		return
	end
	f.planche = planche
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Amelioration"
	gui.Face = faceVers(planche, f.solCF.RightVector)
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0
	gui.MaxDistance = 120
	gui.Parent = planche
	f.textes.titre = texte(gui, "Titre", UDim2.fromScale(0.5, 0.06), UDim2.fromScale(0.9, 0.2), Color3.new(1, 1, 1))
	f.textes.niveau = texte(gui, "Niveau", UDim2.fromScale(0.5, 0.27), UDim2.fromScale(0.9, 0.27), Color3.new(1, 1, 1))
	f.textes.places = texte(gui, "Places", UDim2.fromScale(0.5, 0.55), UDim2.fromScale(0.9, 0.18), Color3.new(1, 1, 1))
	f.textes.prix = texte(gui, "Prix", UDim2.fromScale(0.5, 0.75), UDim2.fromScale(0.9, 0.2), Color3.fromHex("#FFE14D"))

	local invite = Instance.new("ProximityPrompt")
	invite.Name = "Ameliorer"
	invite.ActionText = Textes.ENCLOS_INVITE
	invite.ObjectText = ""
	invite.HoldDuration = 0
	invite.MaxActivationDistance = Config.DISTANCE_PANNEAU
	invite.RequiresLineOfSight = false
	invite.Enabled = false
	invite.Parent = planche
	f.invite = invite
	invite.Triggered:Connect(function(player)
		Enclos.ameliorer(player)
	end)
end

-- Panneau flottant au-dessus de l'enclos : avatar, nom, revenu, places
local function preparerFlottant(f: Fiche)
	local panneau = f.modele:FindFirstChild("Panneau")
	if not (panneau and panneau:IsA("BasePart")) then
		return
	end
	f.panneau = panneau
	f.panneauCF = panneau.CFrame
	local gui = Instance.new("BillboardGui")
	gui.Name = "Proprietaire"
	gui.Size = UDim2.fromScale(16, 6)
	gui.LightInfluence = 0
	gui.MaxDistance = 160
	gui.Adornee = panneau
	gui.Parent = panneau
	local avatar = Instance.new("ImageLabel")
	avatar.Name = "Avatar"
	avatar.BackgroundColor3 = Color3.new(1, 1, 1)
	avatar.BackgroundTransparency = 0.2
	avatar.Size = UDim2.fromScale(0.3, 0.8)
	avatar.Position = UDim2.fromScale(0, 0.1)
	avatar.Parent = gui
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.Parent = avatar
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.5, 0)
	coin.Parent = avatar
	local function ligne(nom, y, h, couleur)
		local t = texte(gui, nom, UDim2.fromScale(0.64, y), UDim2.fromScale(0.68, h), couleur)
		t.TextXAlignment = Enum.TextXAlignment.Left
		return t
	end
	f.flottant.avatar = avatar
	f.flottant.nom = ligne("Nom", 0.05, 0.34, Color3.new(1, 1, 1))
	f.flottant.revenu = ligne("Revenu", 0.4, 0.3, Color3.fromHex("#FFE14D"))
	f.flottant.places = ligne("Places", 0.7, 0.25, Color3.new(1, 1, 1))
end

local function initialiser(modele: Model): Fiche?
	local numero = modele:GetAttribute("Numero")
	local sol = modele:FindFirstChild("Sol")
	if type(numero) ~= "number" or not (sol and sol:IsA("BasePart")) then
		warn("[Enclos] enclos sans Numero ou sans Sol : " .. modele:GetFullName())
		return nil
	end
	-- Les blocs « Cloture » de la map ne sont qu'un repère : la vraie clôture dépend du niveau
	for _, d in modele:GetChildren() do
		if d.Name == "Cloture" then
			d:Destroy()
		end
	end
	local f: Fiche = {
		numero = numero,
		modele = modele,
		sol = sol,
		solCF = sol.CFrame,
		solTaille = sol.Size,
		textes = {},
		flottant = {},
	}
	preparerPlanche(f)
	preparerFlottant(f)
	return f
end

-- Taille, clôture et panneau flottant selon le niveau ; l'entrée (+X du sol) reste en place
local function construire(f: Fiche, niveau: number)
	local n = Config.NIVEAUX[niveau]
	local lmax, largeur, epaisseur = f.solTaille.X, f.solTaille.Z, f.solTaille.Y
	local longueur = math.min(n.longueur, lmax)
	if f.style == n.style and f.longueur == longueur then
		return
	end
	f.style, f.longueur = n.style, longueur
	local recul = (lmax - longueur) / 2
	f.sol.Size = Vector3.new(longueur, epaisseur, largeur)
	f.sol.CFrame = f.solCF * CFrame.new(recul, 0, 0)
	if f.panneau and f.panneauCF then
		f.panneau.CFrame = f.panneauCF + f.solCF.RightVector * recul
	end

	local ancienne = f.modele:FindFirstChild("Cloture")
	if ancienne then
		ancienne:Destroy()
	end
	-- Poteaux posés à un demi-stud du bord, sur le dessus du sol
	local avant, fond = lmax / 2 - 0.5, lmax / 2 - longueur + 0.5
	local cote, porte = largeur / 2 - 0.5, Config.PORTE / 2
	local function p(x, z)
		return (f.solCF * CFrame.new(x, epaisseur / 2, z)).Position
	end
	local points = { p(avant, porte), p(avant, cote), p(fond, cote), p(fond, -cote), p(avant, -cote), p(avant, -porte) }
	Clotures.construire(n.style, points, f.modele)
end

-- Textes du panneau d'amélioration et invite
local function afficherPlanche(f: Fiche, niveau: number)
	local t = f.textes
	if not t.titre then
		return
	end
	local actuel = Config.NIVEAUX[niveau]
	local suivant = Config.NIVEAUX[niveau + 1]
	if not f.proprietaire then
		t.titre.Text = Textes.ENCLOS_LIBRE
		t.niveau.Text = ""
		t.places.Text = ""
		t.prix.Text = ""
	elseif suivant then
		t.titre.Text = Textes.ENCLOS_AMELIORER
		t.niveau.Text = suivant.nom
		t.niveau.TextColor3 = Config.COULEURS[suivant.style] or Color3.new(1, 1, 1)
		t.places.Text = string.format(Textes.ENCLOS_PLACES, actuel.places, suivant.places)
		t.prix.Text = string.format(Textes.ENCLOS_PRIX, Nombres.abreger(suivant.prix))
	else
		t.titre.Text = Textes.ENCLOS_MAX
		t.niveau.Text = actuel.nom
		t.niveau.TextColor3 = Config.COULEURS[actuel.style] or Color3.new(1, 1, 1)
		t.places.Text = string.format(Textes.ENCLOS_PLACES_MAX, actuel.places)
		t.prix.Text = ""
	end
	if f.invite then
		f.invite.Enabled = f.proprietaire ~= nil and suivant ~= nil
		f.invite.ObjectText = if suivant
			then string.format(Textes.ENCLOS_INVITE_OBJET, suivant.nom, Nombres.abreger(suivant.prix))
			else ""
	end
end

local function afficherFlottant(f: Fiche, niveau: number)
	local fl = f.flottant
	if not fl.nom then
		return
	end
	local player = f.proprietaire
	local n = Config.NIVEAUX[niveau]
	local avatar = fl.avatar :: ImageLabel
	local nom, revenu, places = fl.nom :: TextLabel, fl.revenu :: TextLabel, fl.places :: TextLabel
	if player then
		avatar.Visible = true
		avatar.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", player.UserId)
		nom.Text = player.DisplayName
		revenu.Text = string.format(Textes.ENCLOS_REVENU, Nombres.abreger(player:GetAttribute("RevenuParSeconde") or 0))
		places.Text =
			string.format(Textes.ENCLOS_OCCUPATION, n.nom, player:GetAttribute("AnimauxEnclos") or 0, n.places)
		places.TextColor3 = Config.COULEURS[n.style] or Color3.new(1, 1, 1)
	else
		avatar.Visible = false
		nom.Text = Textes.ENCLOS_LIBRE
		revenu.Text = ""
		places.Text = ""
	end
end

-- Met l'enclos dans l'état de son propriétaire (ou de départ s'il est libre)
local function appliquer(f: Fiche)
	local player = f.proprietaire
	local niveau = niveauDe(player)
	construire(f, niveau)
	afficherPlanche(f, niveau)
	afficherFlottant(f, niveau)
	f.modele:SetAttribute("Proprietaire", if player then player.UserId else nil)
	f.modele:SetAttribute("Niveau", niveau)
	if player then
		player:SetAttribute("Enclos", f.numero)
		player:SetAttribute("NiveauEnclos", niveau)
		player:SetAttribute("PlacesEnclos", Config.NIVEAUX[niveau].places)
		if player:GetAttribute("AnimauxEnclos") == nil then
			player:SetAttribute("AnimauxEnclos", 0)
		end
	end
end

---------------------------------------------------------------- Attribution

local function attribuer(player: Player)
	if parJoueur[player] or player.Parent ~= Players then
		return
	end
	for _, f in fiches do
		if not f.proprietaire then
			f.proprietaire = player
			parJoueur[player] = f
			appliquer(f)
			player.AttributeChanged:Connect(function(nom)
				if parJoueur[player] == f and (nom == "RevenuParSeconde" or nom == "AnimauxEnclos") then
					afficherFlottant(f, niveauDe(player))
				end
			end)
			return
		end
	end
	Remotes.Notif:FireClient(player, Textes.ENCLOS_AUCUN)
end

local function liberer(player: Player)
	local f = parJoueur[player]
	parJoueur[player] = nil
	dernierAchat[player] = nil
	if f then
		f.proprietaire = nil
		appliquer(f)
	end
end

---------------------------------------------------------------- Amélioration

function Enclos.ameliorer(player: Player)
	local f = parJoueur[player]
	local data = Donnees.donnees(player)
	if not (f and data) then
		Remotes.Notif:FireClient(player, Textes.ENCLOS_PAS_A_TOI)
		return
	end
	local maintenant = os.clock()
	if maintenant - (dernierAchat[player] or 0) < Config.DELAI_ACHAT then
		return
	end
	dernierAchat[player] = maintenant
	local niveau = niveauDe(player)
	local suivant = Config.NIVEAUX[niveau + 1]
	if not suivant then
		Remotes.Notif:FireClient(player, Textes.ENCLOS_DEJA_MAX)
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	local pieces = ls and ls:FindFirstChild("Pièces") :: IntValue?
	if not pieces then
		return
	end
	if pieces.Value < suivant.prix then
		local manque = Nombres.abreger(suivant.prix - pieces.Value)
		Remotes.Notif:FireClient(player, string.format(Textes.OBJET_MANQUE, manque, suivant.nom))
		return
	end
	pieces.Value -= suivant.prix
	data.enclos.niveau = niveau + 1
	appliquer(f)
	Remotes.Notif:FireClient(player, string.format(Textes.ENCLOS_AMELIORE, suivant.nom, suivant.places))
	Effets.jouer("Confettis", f.sol.Position + Vector3.new(0, 6, 0))
end

---------------------------------------------------------------- Pour les autres services

-- Numéro de l'enclos du joueur (nil s'il n'en a pas)
function Enclos.numero(player: Player): number?
	local f = parJoueur[player]
	return f and f.numero
end

-- Niveau de l'enclos du joueur (1 à 7)
function Enclos.niveau(player: Player): number
	return niveauDe(player)
end

-- Nombre maximal d'animaux dans l'enclos du joueur
function Enclos.places(player: Player): number
	return Config.NIVEAUX[niveauDe(player)].places
end

-- Sol de l'enclos du joueur, à sa taille actuelle : là où ses animaux se promènent
function Enclos.sol(player: Player): BasePart?
	local f = parJoueur[player]
	return f and f.sol
end

function Enclos.demarrer()
	for _, modele in Map.tous("Enclos") do
		local f = modele:IsA("Model") and initialiser(modele)
		if f then
			table.insert(fiches, f)
		end
	end
	table.sort(fiches, function(a, b)
		return a.numero < b.numero
	end)
	for _, f in fiches do
		appliquer(f)
	end
	Donnees.auChargement(attribuer)
	Players.PlayerRemoving:Connect(liberer)
end

return Enclos
