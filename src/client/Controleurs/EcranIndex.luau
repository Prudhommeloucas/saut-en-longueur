-- EcranIndex : l'index des animaux, une ligne par zone (HUD.md, Animaux.md). L'écran est construit dans StarterGui
-- (assets/plans/ecran_index.luau) ; ce contrôleur clone une ligne par zone de Config/Index, montre le détail de la
-- case choisie et la récompense de sa zone, et passe d'un onglet à l'autre. S'ouvre et se ferme par le bouton Index
-- du HUD, se ferme par la croix et en mode saut. Vues des animaux et images des biomes vides pour l'instant.
-- shortcut: les animaux trouvés viennent d'EcranIndex.majTrouves et le bouton de récompense n'envoie rien ; à
-- brancher avec la capture (T-304) et la récompense de page (Animaux.md).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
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
local choix = { zone = 1, rang = 1 }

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

	local complete = nbTrouves(choix.zone) == CASES
	cadre.Recompense.Nom.Text = string.format(Textes.INDEX_RECOMPENSE, zone.nom)
	cadre.Recompense.Bonus.Text = string.format(Textes.INDEX_BONUS, math.round(IndexConfig.BONUS_ZONE * 100))
	cadre.Recuperer.BackgroundColor3 = if complete then VERT else GRIS_VERROU
	cadre.Recuperer.Texte.Text = if complete then Textes.INDEX_RECUPERER else Textes.INDEX_VERROUILLE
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
			l.Grille["Case" .. rang].Nom.Text = if trouve then zone.especes[rang] else Textes.INDEX_INCONNU
		end
	end
	cadre.Debloque.Texte.Text = string.format(Textes.INDEX_DEBLOQUE, total, #IndexConfig.ZONES * CASES)
	majDetail()
end

-- Animaux déjà attrapés : trouves[zone][rang] = true (appelé par la capture, T-304)
function EcranIndex.majTrouves(nouveaux: { [number]: { [number]: boolean } })
	trouves = nouveaux
	majLignes()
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
	construire()
	majLignes()

	local hud = Interface.ecran("HudPrincipal")
	local bouton = hud:WaitForChild("Gauche"):WaitForChild("Index") :: GuiButton
	bouton.Activated:Connect(function()
		if gui.Enabled then
			fermer()
		else
			montrerOnglet(true)
			Interface.ouvrir(gui, nil, bouton)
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
