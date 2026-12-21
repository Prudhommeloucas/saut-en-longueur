-- Enclos (T-305, partie niveaux) : attribution des cinq enclos, niveaux, places, taille et clôture, panneaux.
-- Voir Conception/Enclos.md et Config/Enclos.
--   - Chaque joueur reçoit l'enclos libre de plus petit numéro à son arrivée, et le rend en partant.
--   - Le niveau est sauvegardé dans le profil (enclos.niveau). Il fixe les places, la profondeur de l'enclos et le
--     style de sa clôture. L'entrée (côté +X du « Sol ») ne bouge pas : c'est le fond qui recule en grandissant.
--   - Le panneau en bois « PanneauAgrandir » devant l'enclos est affiché côté joueur (contrôleur Enclos) : son bouton
--     vert envoie l'événement « AmeliorerEnclos », qui achète le niveau suivant.
--   - Le panneau flottant « Panneau », haut dans le ciel, montre l'avatar, le pseudo et le revenu par seconde.
--   - Sac à dos et pose (T-305) : un animal attrapé va dans le sac à dos (profil : animaux = { { espece, mutation,
--     taille, dansEnclos, x?, z? } }). Le joueur le pose dans son enclos depuis la barre du sac à dos (à l'endroit
--     cliqué) ou l'écran Animaux (au hasard), et l'en retire depuis l'écran Animaux : événement « RangerAnimal ».
--     Les animaux de l'enclos sont posés habillés (Util/HabillageAnimal) dans un dossier « Animaux » du Model de
--     l'enclos, à leur place (x, z dans le repère du sol à sa taille maximale), avec leur revenu au-dessus.
--     Chaque changement renvoie la liste au joueur (« AnimauxEtat »). L'animal pris dans la barre est tenu dans la
--     main du personnage, visible de tous (« TenirAnimal », Model « AnimalEnMain »).
--   - Vente (T-305) : « VendreAnimal » vend un animal (sac à dos ou enclos), « VendreTout » tous les animaux, sac à dos et
--     enclos, sauf les animaux gardés ; prix = Animaux.VENTE × revenu par seconde, arrondi. « GarderAnimal » pose ou ôte le
--     cadenas (profil : garde = true) : un animal gardé ne se vend pas. Chaque vente répond « VenteFaite » ; un animal
--     vendu depuis l'enclos est annoncé à tous (« AnimalVendu », sa place) pour l'effet de dislocation.
-- Revenus versés chaque seconde et gains hors ligne : service Revenus (lit l'attribut RevenuParSeconde posé ici).
-- RevenuParSeconde est le revenu réellement versé : revenus des animaux × (1 + BonusIndex) × Passes.PIECES avec le
-- passe « Argent × 2 » (T-701) ; recalculé quand l'un des deux change.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Enclos"))
local AnimauxConfig = require(Shared:WaitForChild("Config"):WaitForChild("Animaux"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Passes = require(Shared:WaitForChild("Config"):WaitForChild("Passes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Effets = require(Shared:WaitForChild("Util"):WaitForChild("Effets"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local Capture = require(script.Parent.Capture)
local Donnees = require(script.Parent.Donnees)
local Clotures = require(script.Parent.Parent:WaitForChild("Clotures"))

local Enclos = {}

local NIVEAU_MAX = #Config.NIVEAUX
local POLICE = Enum.Font.FredokaOne
local NOIR = Color3.new(0, 0, 0)

type Flottant = { gui: BillboardGui, avatar: ImageLabel, nom: TextLabel, revenu: TextLabel }

type Fiche = {
	numero: number,
	modele: Model,
	sol: BasePart,
	solCF: CFrame, -- position du sol à sa taille maximale
	solTaille: Vector3,
	panneau: BasePart?,
	panneauCF: CFrame?,
	flottant: Flottant?,
	proprietaire: Player?,
	style: string?,
	longueur: number?,
	modeles: { [any]: Model }?, -- modèle posé de chaque animal (table de data.animaux) de modelesDe
	modelesDe: Player?,
}

local fiches: { Fiche } = {} -- par numéro croissant
local parJoueur: { [Player]: Fiche } = {}
local dernierAchat: { [Player]: number } = {}
local dernierRangement: { [Player]: number } = {}
local DELAI_RANGEMENT = 0.2 -- s entre deux poses ou retraits d'un même joueur
local derniereVente: { [Player]: number } = {}
local DELAI_VENTE = 0.15 -- s entre deux ventes (ou deux cadenas) d'un même joueur
local derniereDemande: { [Player]: number } = {}

local function niveauDe(player: Player?): number
	local data = player and Donnees.donnees(player)
	local n = data and data.enclos and data.enclos.niveau
	return if type(n) == "number" then math.clamp(math.floor(n), 1, NIVEAU_MAX) else 1
end

-- Places de l'enclos à ce niveau, avec le passe « Grand enclos » (T-701)
local function placesDe(player: Player, niveau: number): number
	return Config.NIVEAUX[niveau].places + (if Passes.possede(player, "GrandEnclos") then Passes.PLACES_EN_PLUS else 0)
end

---------------------------------------------------------------- Construction

local function ligne(parent: Instance, nom: string, y: number, h: number, couleur: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = nom
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.fromScale(0.5, y)
	t.Size = UDim2.fromScale(1, h)
	t.Font = POLICE
	t.TextScaled = true
	t.TextColor3 = couleur
	t.TextStrokeColor3 = NOIR
	t.TextStrokeTransparency = 0
	t.Text = ""
	t.Parent = parent
	return t
end

-- Panneau flottant au-dessus de l'enclos : avatar rond cerné de noir, pseudo, revenu par seconde
local function preparerFlottant(f: Fiche)
	local panneau = f.modele:FindFirstChild("Panneau")
	if not (panneau and panneau:IsA("BasePart")) then
		return
	end
	f.panneau = panneau
	f.panneauCF = panneau.CFrame
	local gui = Instance.new("BillboardGui")
	gui.Name = "Proprietaire"
	gui.Size = UDim2.fromScale(Config.PANNEAU_LARGEUR, Config.PANNEAU_LARGEUR * 1.15)
	gui.StudsOffsetWorldSpace = Vector3.new(0, Config.PANNEAU_HAUTEUR, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = 400
	gui.Adornee = panneau
	gui.Enabled = false
	gui.Parent = panneau

	local avatar = Instance.new("ImageLabel")
	avatar.Name = "Avatar"
	avatar.AnchorPoint = Vector2.new(0.5, 0)
	avatar.Position = UDim2.fromScale(0.5, 0.04)
	avatar.Size = UDim2.fromScale(0.62, 0.54)
	avatar.BackgroundColor3 = Color3.fromHex("#FFE38A")
	avatar.Parent = gui
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.Parent = avatar
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.5, 0)
	coin.Parent = avatar
	local contour = Instance.new("UIStroke")
	contour.Color = NOIR
	contour.Thickness = 4
	contour.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	contour.Parent = avatar

	f.flottant = {
		gui = gui,
		avatar = avatar,
		nom = ligne(gui, "Nom", 0.62, 0.19, Color3.new(1, 1, 1)),
		revenu = ligne(gui, "Revenu", 0.81, 0.17, Color3.fromHex("#FFE14D")),
	}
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
	}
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

local function afficherFlottant(f: Fiche)
	local fl = f.flottant
	if not fl then
		return
	end
	local player = f.proprietaire
	fl.gui.Enabled = player ~= nil
	if player then
		fl.avatar.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", player.UserId)
		fl.nom.Text = player.DisplayName
		fl.revenu.Text =
			string.format(Textes.ENCLOS_REVENU, Nombres.abreger(player:GetAttribute("RevenuParSeconde") or 0))
	end
end

-- Revenu par seconde flottant au-dessus d'un animal posé
local function etiquette(m: Model, revenu: number)
	local corps = m:FindFirstChild("Corps") or m.PrimaryPart
	if not (corps and corps:IsA("BasePart")) then
		return
	end
	local cf, taille = m:GetBoundingBox()
	local gui = Instance.new("BillboardGui")
	gui.Name = "Revenu"
	gui.Adornee = corps
	gui.Size = UDim2.fromScale(4, 1.1) -- en studs : plus petit de loin, pour ne pas recouvrir l'enclos
	gui.StudsOffsetWorldSpace = Vector3.new(0, cf.Position.Y + taille.Y / 2 - corps.Position.Y + 1, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = 90
	local t = ligne(gui, "Texte", 0, 1, Color3.fromHex("#FFE14D"))
	t.Text = string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(revenu))
	gui.Parent = m
end

-- Point du sol de l'enclos (repère du sol à sa taille maximale), ramené à MARGE_ANIMAUX du bord du sol actuel
local function surLeSol(f: Fiche, x: number, z: number): (number, number)
	local l = f.sol.CFrame:PointToObjectSpace((f.solCF * CFrame.new(x, 0, z)).Position)
	local mx = math.max(0, f.sol.Size.X / 2 - Config.MARGE_ANIMAUX)
	local mz = math.max(0, f.sol.Size.Z / 2 - Config.MARGE_ANIMAUX)
	local w =
		f.solCF:PointToObjectSpace(f.sol.CFrame * Vector3.new(math.clamp(l.X, -mx, mx), 0, math.clamp(l.Z, -mz, mz)))
	return w.X, w.Z
end

-- Animaux de l'enclos du propriétaire, chacun à sa place (tirée au hasard la première fois) ; compte et revenu
-- arrivee : numéro (dans data.animaux) de l'animal qu'on vient de poser : il reçoit l'attribut Arrivee (heure du serveur),
-- et chaque joueur le fait tomber du ciel (PromenadeAnimaux, T-408)
-- Les animaux déjà posés gardent leur modèle (on ne fait qu'ajouter et retirer ceux qui changent) : refaire tout
-- l'enclos à chaque pose faisait recréer et renvoyer à chaque joueur des milliers de pièces, et « POSER LES MEILLEURS »
-- le refaisait une fois par animal (à-coups, 2026-12-16). refaire : tout reconstruire (attribution, amélioration).
local function poserAnimaux(f: Fiche, arrivee: number?, refaire: boolean?)
	local player = f.proprietaire
	local data = player and Donnees.donnees(player)
	local dossier = f.modele:FindFirstChild("Animaux")
	if refaire or not (player and data) or f.modelesDe ~= player or not f.modeles then
		if dossier then
			dossier:Destroy()
		end
		dossier = nil
		f.modeles = {}
		f.modelesDe = player
	end
	if not (player and data) then
		return
	end
	local modeles = f.modeles :: { [any]: Model }
	local neuf = dossier == nil
	if not dossier then
		dossier = Instance.new("Folder")
		dossier.Name = "Animaux"
	end
	local poses: { [any]: boolean } = {}
	local nombre, revenu = 0, 0
	local dessus = f.solCF * CFrame.new(0, f.sol.Size.Y / 2, 0)
	for i, a in data.animaux do
		local deja = modeles[a]
		if a.dansEnclos and deja and deja.Parent == dossier then
			-- déjà dans l'enclos : il garde son modèle, seule sa place dans data.animaux peut avoir changé
			nombre += 1
			revenu += Capture.revenu(a)
			deja:SetAttribute("Numero", i)
			poses[a] = true
		elseif a.dansEnclos then
			nombre += 1
			local r = Capture.revenu(a)
			revenu += r
			if type(a.x) ~= "number" or type(a.z) ~= "number" then
				local hasard = f.sol.CFrame
					* Vector3.new(
						(math.random() * 2 - 1) * f.sol.Size.X / 2,
						0,
						(math.random() * 2 - 1) * f.sol.Size.Z / 2
					)
				local l = f.solCF:PointToObjectSpace(hasard)
				a.x, a.z = l.X, l.Z
			end
			a.x, a.z = surLeSol(f, a.x, a.z)
			local m = Habillage.creer(a.espece, a.mutation, a.taille)
			if m then
				m:PivotTo(dessus * CFrame.new(a.x, 0, a.z) * CFrame.Angles(0, math.random() * 2 * math.pi, 0))
				m:SetAttribute("Numero", i) -- position dans data.animaux (retrouver le modèle d'un animal vendu)
				if i == arrivee then
					m:SetAttribute("Arrivee", workspace:GetServerTimeNow())
				end
				etiquette(m, r)
				m.Parent = dossier
				modeles[a] = m
				poses[a] = true
			end
		end
	end
	for a, m in modeles do
		if not poses[a] then
			m:Destroy()
			modeles[a] = nil
		end
	end
	if neuf then
		(dossier :: Folder).Parent = f.modele
	end
	player:SetAttribute("AnimauxEnclos", nombre)
	local bonus = player:GetAttribute("BonusIndex")
	player:SetAttribute(
		"RevenuParSeconde",
		revenu
			* (1 + (if type(bonus) == "number" then bonus else 0))
			* (if Passes.possede(player, "Pieces") then Passes.PIECES else 1)
	)
end

local function appliquer(f: Fiche)
	local player = f.proprietaire
	local niveau = niveauDe(player)
	construire(f, niveau)
	poserAnimaux(f, nil, true)
	afficherFlottant(f)
	f.modele:SetAttribute("Proprietaire", if player then player.UserId else nil)
	f.modele:SetAttribute("Niveau", niveau)
	if player then
		player:SetAttribute("Enclos", f.numero)
		player:SetAttribute("NiveauEnclos", niveau)
		player:SetAttribute("PlacesEnclos", placesDe(player, niveau))
	end
end

---------------------------------------------------------------- Attribution

-- Prix de vente d'un animal, en pièces entières (au moins 1)
local function prixDe(a: any): number
	return math.max(1, math.floor(Capture.revenu(a) * AnimauxConfig.VENTE))
end

-- Envoie au joueur la liste de tous ses animaux (barre du sac à dos, écran Animaux)
local function envoyerEtat(player: Player)
	local data = Donnees.donnees(player)
	if not data then
		return
	end
	local liste = {}
	for i, a in data.animaux do
		liste[i] = {
			espece = a.espece,
			mutation = a.mutation,
			taille = a.taille,
			revenu = Capture.revenu(a),
			prix = prixDe(a),
			dansEnclos = a.dansEnclos == true,
			garde = a.garde == true,
		}
	end
	Remotes.AnimauxEtat:FireClient(player, liste)
end

local function attribuer(player: Player)
	if parJoueur[player] or player.Parent ~= Players then
		return
	end
	for _, f in fiches do
		if not f.proprietaire then
			f.proprietaire = player
			parJoueur[player] = f
			appliquer(f)
			player:GetAttributeChangedSignal("RevenuParSeconde"):Connect(function()
				if parJoueur[player] == f then
					afficherFlottant(f)
				end
			end)
			player:GetAttributeChangedSignal(Passes.attribut("GrandEnclos")):Connect(function()
				if parJoueur[player] == f then
					player:SetAttribute("PlacesEnclos", Enclos.places(player))
				end
			end)
			for _, nom in { "BonusIndex", Passes.attribut("Pieces") } do
				player:GetAttributeChangedSignal(nom):Connect(function()
					if parJoueur[player] == f then
						poserAnimaux(f) -- recalcule RevenuParSeconde
					end
				end)
			end
			envoyerEtat(player)
			return
		end
	end
	Remotes.Notif:FireClient(player, Textes.ENCLOS_AUCUN, "erreur")
end

local function liberer(player: Player)
	local f = parJoueur[player]
	parJoueur[player] = nil
	dernierAchat[player] = nil
	dernierRangement[player] = nil
	derniereVente[player] = nil
	derniereDemande[player] = nil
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
		Remotes.Notif:FireClient(player, Textes.ENCLOS_PAS_A_TOI, "erreur")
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
		Remotes.Notif:FireClient(player, Textes.ENCLOS_DEJA_MAX, "erreur")
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	local pieces = ls and ls:FindFirstChild("Argent") :: NumberValue?
	if not pieces then
		return
	end
	if pieces.Value < suivant.prix then
		local manque = Nombres.abreger(suivant.prix - pieces.Value)
		Remotes.Notif:FireClient(player, string.format(Textes.OBJET_MANQUE, manque, suivant.nom), "erreur")
		return
	end
	pieces.Value -= suivant.prix
	data.enclos.niveau = niveau + 1
	appliquer(f)
	Remotes.Notif:FireClient(player, string.format(Textes.ENCLOS_AMELIORE, suivant.nom, suivant.places))
	Effets.jouer("Confettis", f.sol.Position + Vector3.new(0, 6, 0))
end

---------------------------------------------------------------- Sac à dos et pose

-- L'animal a est-il celui que le client désigne ? Sa liste peut avoir une vente de retard : la place n seule ne suffit pas
local function estLeMeme(a: any, espece: unknown, mutation: unknown, taille: unknown): boolean
	return a.espece == espece and a.mutation == mutation and a.taille == taille
end

-- Pose l'animal n dans l'enclos (à `position` si elle est donnée) ou le remet dans le sac à dos
local function ranger(
	player: Player,
	n: unknown,
	espece: unknown,
	mutation: unknown,
	taille: unknown,
	dansEnclos: unknown,
	position: unknown
)
	local data = Donnees.donnees(player)
	local f = parJoueur[player]
	local a = data and type(n) == "number" and data.animaux[n]
	local maintenant = os.clock()
	if a and not estLeMeme(a, espece, mutation, taille) then
		envoyerEtat(player)
		return
	end
	if not (f and a and type(dansEnclos) == "boolean" and a.dansEnclos ~= dansEnclos) then
		return
	end
	if maintenant - (dernierRangement[player] or 0) < DELAI_RANGEMENT then
		return
	end
	dernierRangement[player] = maintenant
	if dansEnclos then
		if (player:GetAttribute("AnimauxEnclos") or 0) >= Enclos.places(player) then
			Remotes.Notif:FireClient(player, Textes.ENCLOS_PLEIN, "erreur")
			return
		end
		a.x, a.z = nil, nil
		if typeof(position) == "Vector3" then
			local l = f.solCF:PointToObjectSpace(position)
			a.x, a.z = surLeSol(f, l.X, l.Z)
		end
	end
	a.dansEnclos = dansEnclos
	poserAnimaux(f, if dansEnclos then n :: number else nil)
	envoyerEtat(player)
end

-- Met l'animal n du sac à dos dans la main droite du personnage (Model « AnimalEnMain »), réduit à
-- Config.TENIR_TAILLE, tourné comme le joueur ; sans n valide : vide la main
local function tenir(player: Player, n: unknown, espece: unknown, mutation: unknown, taille: unknown)
	local perso = player.Character
	local ancien = perso and perso:FindFirstChild("AnimalEnMain")
	if ancien then
		ancien:Destroy()
	end
	local data = Donnees.donnees(player)
	local a = data and type(n) == "number" and data.animaux[n]
	local main = perso and (perso:FindFirstChild("RightHand") or perso:FindFirstChild("Right Arm"))
	local racine = perso and perso:FindFirstChild("HumanoidRootPart")
	if not (a and not a.dansEnclos and estLeMeme(a, espece, mutation, taille) and main and racine) then
		return
	end
	local m = Habillage.creer(a.espece, a.mutation, a.taille)
	local corps = m and m:FindFirstChild("Corps")
	if not (m and corps and corps:IsA("BasePart") and main:IsA("BasePart") and racine:IsA("BasePart")) then
		return
	end
	local e = m:GetExtentsSize()
	m:ScaleTo(m:GetScale() * Config.TENIR_TAILLE / math.max(e.X, e.Y, e.Z))
	-- Centre de l'animal devant la main, l'arrière contre elle (l'animal regarde vers -Z, comme le joueur)
	local centre, taille3 = m:GetBoundingBox()
	m:PivotTo(
		CFrame.new(main.Position)
			* racine.CFrame.Rotation
			* CFrame.new(0, 0, -taille3.Z / 2)
			* centre:ToObjectSpace(m:GetPivot())
	)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = false
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Part0 = p
			w.Part1 = if p == corps then main else corps
			w.Parent = p
		end
	end
	m.Name = "AnimalEnMain"
	m.Parent = perso
end

---------------------------------------------------------------- Vente et cadenas

-- Animal n du joueur, s'il est bien celui attendu (espèce, mutation, taille : la liste du client peut avoir une vente
-- de retard) ; sinon renvoie la liste à jour. Limité à une action toutes les DELAI_VENTE secondes.
local function animalVise(player: Player, n: unknown, espece: unknown, mutation: unknown, taille: unknown): any
	local data = Donnees.donnees(player)
	if not (data and parJoueur[player]) then
		return nil
	end
	local maintenant = os.clock()
	if maintenant - (derniereVente[player] or 0) < DELAI_VENTE then
		return nil
	end
	derniereVente[player] = maintenant
	local a = type(n) == "number" and data.animaux[n]
	if not (a and estLeMeme(a, espece, mutation, taille)) then
		envoyerEtat(player)
		return nil
	end
	return a
end

local function crediter(player: Player, montant: number): boolean
	local ls = player:FindFirstChild("leaderstats")
	local pieces = ls and ls:FindFirstChild("Argent") :: NumberValue?
	if not pieces then
		return false
	end
	pieces.Value += montant
	return true
end

-- Vend l'animal n (dans le sac à dos ou dans l'enclos), s'il n'est pas gardé
local function vendre(player: Player, n: unknown, espece: unknown, mutation: unknown, taille: unknown)
	local a = animalVise(player, n, espece, mutation, taille)
	if not a or a.garde then
		return
	end
	local data = Donnees.donnees(player)
	local prix = prixDe(a)
	if not crediter(player, prix) then
		return
	end
	local f = parJoueur[player]
	local pivot: CFrame? = nil
	local dossier = a.dansEnclos and f.modele:FindFirstChild("Animaux")
	if dossier then
		for _, m in dossier:GetChildren() do
			if m:IsA("Model") and m:GetAttribute("Numero") == n then
				pivot = m:GetPivot()
			end
		end
	end
	table.remove(data.animaux, n :: number)
	if a.dansEnclos then
		poserAnimaux(f)
	else
		-- Les modèles posés gardent leur place dans data.animaux, qui vient de reculer d'un cran
		local poses = f.modele:FindFirstChild("Animaux")
		for _, m in if poses then poses:GetChildren() else {} do
			local numero = m:GetAttribute("Numero")
			if type(numero) == "number" and numero > (n :: number) then
				m:SetAttribute("Numero", numero - 1)
			end
		end
	end
	if pivot then
		Remotes.AnimalVendu:FireAllClients(a.espece, a.mutation, a.taille, pivot)
	end
	envoyerEtat(player)
	Remotes.VenteFaite:FireClient(player, prix, 1)
end

-- Vend tous les animaux, sac à dos et enclos, sauf les animaux gardés
local function vendreTout(player: Player)
	local data = Donnees.donnees(player)
	local f = parJoueur[player]
	if not (data and f) then
		return
	end
	local maintenant = os.clock()
	if maintenant - (derniereVente[player] or 0) < DELAI_VENTE then
		return
	end
	derniereVente[player] = maintenant
	local gardes, total, nombre = {}, 0, 0
	local vendusEnclos: { [number]: any } = {} -- [n dans data.animaux] = animal vendu depuis l'enclos
	for n, a in data.animaux do
		if a.garde then
			table.insert(gardes, a)
		else
			total += prixDe(a)
			nombre += 1
			if a.dansEnclos then
				vendusEnclos[n] = a
			end
		end
	end
	if nombre == 0 or not crediter(player, total) then
		return
	end
	-- places des modèles vendus depuis l'enclos, avant de les retirer (effet de dislocation)
	local pivots = {}
	local dossier = f.modele:FindFirstChild("Animaux")
	if dossier then
		for _, m in dossier:GetChildren() do
			local a = m:IsA("Model") and vendusEnclos[m:GetAttribute("Numero") :: number]
			if a then
				table.insert(pivots, { a, m:GetPivot() })
			end
		end
	end
	data.animaux = gardes
	if next(vendusEnclos) then
		poserAnimaux(f)
	end
	for _, v in pivots do
		Remotes.AnimalVendu:FireAllClients(v[1].espece, v[1].mutation, v[1].taille, v[2])
	end
	envoyerEtat(player)
	Remotes.VenteFaite:FireClient(player, total, nombre)
end

-- Pose (garde = true) ou ôte le cadenas de l'animal n
local function garder(player: Player, n: unknown, espece: unknown, mutation: unknown, taille: unknown, garde: unknown)
	if type(garde) ~= "boolean" then
		return
	end
	local a = animalVise(player, n, espece, mutation, taille)
	if a then
		a.garde = if garde then true else nil
		envoyerEtat(player)
	end
end

---------------------------------------------------------------- Pour les autres services

-- Animal attrapé (service Capture) : dans le sac à dos, d'où le joueur le pose dans son enclos
function Enclos.ajouter(player: Player, a: Capture.Animal)
	local data = Donnees.donnees(player)
	if not data then
		return
	end
	table.insert(data.animaux, { espece = a.espece, mutation = a.mutation, taille = a.taille, dansEnclos = false })
	envoyerEtat(player)
end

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
	return placesDe(player, niveauDe(player))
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
	-- Bouton vert du panneau en bois (sans argument ; limité par DELAI_ACHAT)
	Remotes.AmeliorerEnclos.OnServerEvent:Connect(function(player)
		Enclos.ameliorer(player)
	end)
	Remotes.RangerAnimal.OnServerEvent:Connect(ranger)
	Remotes.TenirAnimal.OnServerEvent:Connect(tenir)
	Remotes.VendreAnimal.OnServerEvent:Connect(vendre)
	Remotes.VendreTout.OnServerEvent:Connect(vendreTout)
	Remotes.GarderAnimal.OnServerEvent:Connect(garder)
	-- Liste renvoyée au sac à dos qui la demande (une fois par seconde au plus)
	Remotes.DemanderAnimaux.OnServerEvent:Connect(function(player)
		local maintenant = os.clock()
		if maintenant - (derniereDemande[player] or 0) >= 1 then
			derniereDemande[player] = maintenant
			envoyerEtat(player)
		end
	end)
end

return Enclos
