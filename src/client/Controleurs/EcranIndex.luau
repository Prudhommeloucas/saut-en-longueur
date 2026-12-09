-- EcranIndex : l'index des animaux, une ligne par zone (HUD.md, Animaux.md). L'écran est construit dans StarterGui
-- (assets/plans/ecran_index.luau) ; ce contrôleur clone une ligne par zone de Config/Index, montre le détail de la
-- case choisie et la récompense de sa zone, et passe d'un onglet à l'autre. S'ouvre et se ferme par le bouton Index
-- du HUD, se ferme par la croix et en mode saut. Images des biomes vides pour l'instant.
-- Animaux trouvés : « IndexEtat » du service Index (espèces des modèles d'Assets.Animaux, attributs Zone et Rang).
-- Vue de chaque case : le modèle, en silhouette noire tant qu'il n'est pas trouvé ; posées à l'affichage de la ligne.
-- « RÉCUPÉRER » (page complète) envoie « RecupererIndex » ; une page récupérée affiche « RÉCUPÉRÉ ».
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Remotes = require(Shared:WaitForChild("Remotes"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local IndexConfig = require(Config:WaitForChild("Index"))
local Textes = require(Config:WaitForChild("Textes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local ONGLET_ACTIF = Color3.fromHex("D63AD9")
local ONGLET = Color3.fromHex("3A3F4A")
local GRIS_VERROU = Color3.fromHex("6B7280")
local VERT = Color3.fromHex("3DCB6C")
local CASES = 8

local EcranIndex = {}

local gui: ScreenGui
local cadre: Frame
local lignes: { Frame } = {}
local trouves: { [number]: { [number]: boolean } } = {}
local recuperes: { [number]: boolean } = {} -- pages de zone dont la récompense est prise
local especes: { [number]: { [number]: string } } = {} -- [zone][rang] = identifiant du modèle
local choix = { zone = 1, rang = 1 }
local SILHOUETTE = Color3.new(0, 0, 0)

-- Vue du modèle de l'espèce, en silhouette si elle n'est pas trouvée
local function poserVue(vue: ViewportFrame, zone: number, rang: number)
	local id = especes[zone] and especes[zone][rang]
	local m = id and Habillage.creer(id)
	if m then
		Interface.vue(vue, m, 0.9)
	end
end

local function nbTrouves(zone: number): number
	local n = 0
	for rang = 1, CASES do
		if trouves[zone] and trouves[zone][rang] then
			n += 1
		end
	end
	return n
end

local function majDetail()
	local zone = IndexConfig.ZONES[choix.zone]
	local rarete = IndexConfig.rarete(choix.zone, choix.rang)
	local trouve = trouves[choix.zone] and trouves[choix.zone][choix.rang]
	local detail = cadre.Detail
	detail.Vignette.BackgroundColor3 = Color3.fromHex(rarete.couleur)
	detail.Nom.Text = if trouve then zone.especes[choix.rang] else Textes.INDEX_INCONNU
	detail.Rarete.Text = rarete.nom
	detail.Rarete.TextColor3 = Color3.fromHex(rarete.couleur)
	poserVue(detail.Vignette.Vue, choix.zone, choix.rang)
	detail.Vignette.Vue.ImageColor3 = if trouve then Color3.new(1, 1, 1) else SILHOUETTE

	local recupere = recuperes[choix.zone]
	local complete = nbTrouves(choix.zone) == CASES and not recupere
	cadre.Recompense.Nom.Text = string.format(Textes.INDEX_RECOMPENSE, zone.nom)
	cadre.Recompense.Bonus.Text = string.format(Textes.INDEX_BONUS, math.round(IndexConfig.BONUS_ZONE * 100))
	cadre.Recuperer.BackgroundColor3 = if complete then VERT else GRIS_VERROU
	cadre.Recuperer.Texte.Text = if recupere
		then Textes.INDEX_RECUPERE
		elseif complete then Textes.INDEX_RECUPERER
		else Textes.INDEX_VERROUILLE
	for z, l in lignes do
		for rang = 1, CASES do
			l.Grille["Case" .. rang].UIStroke.Color = if z == choix.zone and rang == choix.rang
				then Color3.new(1, 1, 1)
				else Color3.fromHex("111111")
		end
	end
end

local function majLignes()
	local total = 0
	for z, l in lignes do
		local zone = IndexConfig.ZONES[z]
		local n = nbTrouves(z)
		total += n
		l.Biome.Pourcent.Text = string.format(Textes.INDEX_POURCENT, math.floor(n / CASES * 100))
		l.Barre.Rempli.Size = UDim2.fromScale(n / CASES, 1)
		l.Barre.Texte.Text = string.format(Textes.INDEX_PROGRES, n, CASES)
		for rang = 1, CASES do
			local trouve = trouves[z] and trouves[z][rang]
			local case = l.Grille["Case" .. rang]
			case.Nom.Text = if trouve then zone.especes[rang] else Textes.INDEX_INCONNU
			case.Vue.ImageColor3 = if trouve then Color3.new(1, 1, 1) else SILHOUETTE
		end
	end
	cadre.Debloque.Texte.Text = string.format(Textes.INDEX_DEBLOQUE, total, #IndexConfig.ZONES * CASES)
	majDetail()
end

-- État de l'index venu du serveur : { trouves = { [espece] = {...} }, pages = { ["zone:N"] = true } }
local function majEtat(index)
	if type(index) ~= "table" then
		return
	end
	trouves, recuperes = {}, {}
	for z, rangs in especes do
		trouves[z] = {}
		for rang, id in rangs do
			trouves[z][rang] = index.trouves[id] ~= nil
		end
	end
	for z in IndexConfig.ZONES do
		recuperes[z] = index.pages["zone:" .. z] == true
	end
	majLignes()
end

-- Vues des lignes visibles dans la liste, posées une fois (seize vues par écran au lieu de cent soixante d'un coup)
local function vuesVisibles()
	local liste = cadre.PageZones.Liste
	local haut, bas = liste.AbsolutePosition.Y, liste.AbsolutePosition.Y + liste.AbsoluteSize.Y
	for z, l in lignes do
		local y = l.AbsolutePosition.Y
		if not l:GetAttribute("Vues") and y + l.AbsoluteSize.Y > haut and y < bas then
			l:SetAttribute("Vues", true)
			for rang = 1, CASES do
				poserVue(l.Grille["Case" .. rang].Vue, z, rang)
			end
		end
	end
end

local function construire()
	local liste = cadre.PageZones.Liste
	for z, zone in IndexConfig.ZONES do
		local l = cadre.ModeleZone:Clone()
		l.Name = "Zone" .. z
		l.LayoutOrder = z
		l.Visible = true
		l.Biome.BackgroundColor3 = Color3.fromHex(zone.couleur)
		l.Biome.Nom.Text = zone.nom
		for rang = 1, CASES do
			local case = l.Grille["Case" .. rang] :: ImageButton
			local rarete = IndexConfig.rarete(z, rang)
			case.BackgroundColor3 = Color3.fromHex(rarete.couleur)
			case.Rarete.Text = rarete.nom
			case.Activated:Connect(function()
				choix = { zone = z, rang = rang }
				majDetail()
			end)
		end
		l.Parent = liste
		lignes[z] = l
	end
end

local function montrerOnglet(zones: boolean)
	cadre.PageZones.Visible = zones
	cadre.PageLimites.Visible = not zones
	cadre.OngletZones.BackgroundColor3 = if zones then ONGLET_ACTIF else ONGLET
	cadre.OngletLimites.BackgroundColor3 = if zones then ONGLET else ONGLET_ACTIF
end

local function fermer()
	Interface.fermer(gui)
end

function EcranIndex.demarrer()
	gui = Interface.ecran("EcranIndex")
	local groupe = gui:WaitForChild("Groupe")
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	cadre = groupe:WaitForChild("Cadre") :: Frame
	cadre:WaitForChild("ModeleZone")
	for _, m in ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animaux"):GetChildren() do
		local zone, rang = m:GetAttribute("Zone"), m:GetAttribute("Rang")
		if type(zone) == "number" and type(rang) == "number" and rang >= 1 and rang <= CASES then
			especes[zone] = especes[zone] or {}
			especes[zone][rang] = m.Name
		end
	end
	construire()
	majLignes()
	Remotes.IndexEtat.OnClientEvent:Connect(majEtat)
	cadre.PageZones.Liste:GetPropertyChangedSignal("CanvasPosition"):Connect(vuesVisibles)
	cadre.Recuperer.Activated:Connect(function()
		if nbTrouves(choix.zone) == CASES and not recuperes[choix.zone] then
			Remotes.RecupererIndex:FireServer(choix.zone)
		end
	end)

	local hud = Interface.ecran("HudPrincipal")
	local bouton = hud:WaitForChild("Gauche"):WaitForChild("Index") :: GuiButton
	bouton.Activated:Connect(function()
		if gui.Enabled then
			fermer()
		else
			montrerOnglet(true)
			Interface.ouvrir(gui, nil, bouton)
			task.defer(vuesVisibles) -- après la mise en page de la fenêtre ouverte
		end
	end)
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then
			fermer()
		end
	end)
	cadre.Bandeau.Fermer.Activated:Connect(fermer)
	cadre.OngletZones.Activated:Connect(function()
		montrerOnglet(true)
	end)
	cadre.OngletLimites.Activated:Connect(function()
		montrerOnglet(false)
	end)
end

return EcranIndex
