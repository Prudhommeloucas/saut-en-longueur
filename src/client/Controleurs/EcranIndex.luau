-- EcranIndex : l'index des animaux, une ligne par zone (HUD.md, Animaux.md). L'écran est construit dans StarterGui
-- (assets/plans/ecran_index.luau) ; ce contrôleur clone une ligne par zone de Config/Index, montre le détail de la
-- case choisie et la récompense de sa zone, et passe d'un onglet à l'autre. S'ouvre et se ferme par le bouton Index
-- du HUD, se ferme par la croix et en mode saut. Case du monde : son illustration (VIGNETTES).
-- Animaux trouvés : « IndexEtat » du service Index (espèces des modèles d'Assets.Animaux, attributs Zone et Rang).
-- Vue de chaque case : le modèle, en silhouette noire tant qu'il n'est pas trouvé ; posées à l'affichage de la ligne.
-- « RÉCUPÉRER » (page complète) envoie « RecupererIndex » ; une page récupérée affiche « RÉCUPÉRÉ ».
-- Style de la maquette « 9 · Index » de la planche Jackpot (T-502) : case trouvée en dégradé de sa rareté avec la vue
-- du modèle, case inconnue bleu nuit « ??? », case choisie cerclée de blanc, sol du biome à la couleur de la zone,
-- onglet actif en bleu cerclé d'or, « RÉCUPÉRER » vert qui luit et que balaie un reflet quand la page est complète.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Remotes = require(Shared:WaitForChild("Remotes"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local IndexConfig = require(Config:WaitForChild("Index"))
local Textes = require(Config:WaitForChild("Textes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local TAILLE_ECRAN = 0.85 -- part de la taille de conception : la fenêtre (800 × 370) remplissait presque l'écran

-- Illustrations des mondes, dans l'ordre des zones de Config/Index (assets/images/interface/index_zones/,
-- Registre des images) ; sans illustration, la case garde le ciel et le damier de la couleur de la zone
local VIGNETTES = {
	"rbxassetid://96542086527962",
	"rbxassetid://116361941008929",
	"rbxassetid://119016813311516",
	"rbxassetid://91596746028867",
	"rbxassetid://106818457892915",
	"rbxassetid://74761980678149",
	"rbxassetid://95165865187078",
	"rbxassetid://79881201392482",
	"rbxassetid://81399029160262",
	"rbxassetid://101424928875520",
	"rbxassetid://107834133934124",
	"rbxassetid://122386033600924",
	"rbxassetid://87050488300642",
	"rbxassetid://115284259228179",
	"rbxassetid://73046148045504",
	"rbxassetid://140027439351211",
	"rbxassetid://128046351587492",
	"rbxassetid://109188236310158",
	"rbxassetid://126112318453363",
	"rbxassetid://75301660512722",
}

local CASES = 8
local CASE_VIDE = Color3.fromHex("0B1638")
local BORD_VIDE = Color3.fromHex("2A3A6A")
local BLANC = Style.BLANC

local EcranIndex = {}

local gui: ScreenGui
local cadre: Frame
local lignes: { Frame } = {}
local trouves: { [number]: { [number]: boolean } } = {}
local recuperes: { [number]: boolean } = {} -- pages de zone dont la récompense est prise
local especes: { [number]: { [number]: string } } = {} -- [zone][rang] = identifiant du modèle
local choix = { zone = 1, rang = 1 }
local luisance: Frame -- lueur du bouton « RÉCUPÉRER »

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

-- Dégradé blanc → couleur de la rareté (vignettes et cases trouvées)
local function degradeRarete(c: Color3): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, BLANC),
		ColorSequenceKeypoint.new(0.12, c:Lerp(BLANC, 0.55)),
		ColorSequenceKeypoint.new(1, c),
	})
end

local function majDetail()
	local zone = IndexConfig.ZONES[choix.zone]
	local rarete = IndexConfig.rarete(choix.zone, choix.rang)
	local trouve = trouves[choix.zone] and trouves[choix.zone][choix.rang]
	local detail = cadre.Detail
	local couleur = Color3.fromHex(rarete.couleur)
	detail.Vignette.Degrade.Color = degradeRarete(couleur)
	detail.Halo.UIStroke.Color = couleur
	detail.Nom.Text = if trouve then zone.especes[choix.rang] else Textes.INDEX_INCONNU
	detail.Rarete.Text = Style.majuscules(rarete.nom)
	detail.Rarete.BackgroundColor3 = couleur
	detail.Rarete.TextColor3 = if rarete.couleur == "1B1B2F" then BLANC else Style.ENCRE
	poserVue(detail.Vignette.Vue, choix.zone, choix.rang)
	detail.Vignette.Vue.ImageColor3 = if trouve then BLANC else Color3.new() -- silhouette tant qu'il n'est pas trouvé

	local recupere = recuperes[choix.zone]
	local complete = nbTrouves(choix.zone) == CASES and not recupere
	cadre.Recompense.Nom.Text = string.format(Textes.INDEX_RECOMPENSE, zone.nom)
	cadre.Recompense.Bonus.Text = string.format(Textes.INDEX_BONUS, math.round(IndexConfig.BONUS_ZONE * 100))
	cadre.Recuperer.UIGradient.Color = Style.sequence(if complete then Style.COULEURS.vert else Style.COULEURS.gris)
	luisance.Visible = complete
	cadre.Recuperer.Texte.Text = if recupere
		then Textes.INDEX_RECUPERE
		elseif complete then Textes.INDEX_RECUPERER
		else Textes.INDEX_VERROUILLE
	for z, l in lignes do
		for rang = 1, CASES do
			local trait = l.Grille["Case" .. rang].UIStroke
			local choisie = z == choix.zone and rang == choix.rang
			local trouvee = trouves[z] and trouves[z][rang]
			trait.Color = if choisie then BLANC elseif trouvee then Style.ENCRE else BORD_VIDE
			trait.Thickness = if choisie then 3 else 2
		end
	end
end

local function majLignes()
	local total = 0
	for z, l in lignes do
		local zone = IndexConfig.ZONES[z]
		local n = nbTrouves(z)
		total += n
		l.Biome.Pourcent.Text = string.format("%d %%", math.floor(n / CASES * 100))
		l.Barre.Rempli.Size = UDim2.fromScale(n / CASES, 1)
		l.Barre.Texte.Text = string.format(Textes.INDEX_PROGRES, n, CASES)
		for rang = 1, CASES do
			local trouve = trouves[z] and trouves[z][rang]
			local case = l.Grille["Case" .. rang]
			case.Nom.Text = if trouve then "" else Textes.INDEX_INCONNU
			case.Vue.Visible = trouve == true
			case.Degrade.Enabled = trouve == true
			case.BackgroundColor3 = if trouve then BLANC else CASE_VIDE
			case:SetAttribute("Espece", zone.especes[rang])
		end
	end
	-- « Trouvés : 19/80 », chiffres en or
	local modele = string.gsub(Textes.INDEX_DEBLOQUE, "%%d/%%d", '<font color="#FFC21A">%%d/%%d</font>')
	cadre.Debloque.Texte.Text = string.format(modele, total, #IndexConfig.ZONES * CASES)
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
		-- sol en damier de la couleur de la zone
		local sol = Color3.fromHex(zone.couleur)
		l.Biome.Sol.BackgroundColor3 = sol:Lerp(Color3.new(), 0.12)
		for _, carreau in l.Biome.Sol:GetChildren() do
			if carreau:IsA("Frame") then
				carreau.BackgroundColor3 = sol:Lerp(BLANC, 0.25)
			end
		end
		local image = l.Biome:FindFirstChild("Image") :: ImageLabel?
		if image and VIGNETTES[z] then
			image.Image = VIGNETTES[z]
			l.Biome.Sol.Visible = false
		end
		l.Biome.Nom.Text = Style.majuscules(zone.nom)
		for rang = 1, CASES do
			local case = l.Grille["Case" .. rang] :: ImageButton
			local rarete = IndexConfig.rarete(z, rang)
			case.Degrade.Color = degradeRarete(Color3.fromHex(rarete.couleur))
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

-- Éléments du panneau de droite, propres à l'onglet Zones
local PANNEAU_ZONES = { "Panneau", "Detail", "Pointilles", "Recompense", "Recuperer" }

-- Onglet actif : bleu cerclé d'or, texte blanc ; l'autre bleu nuit, texte gris clair
local function montrerOnglet(zones: boolean)
	cadre.PageZones.Visible = zones
	cadre.PageLimites.Visible = not zones
	-- le panneau de droite parle de l'animal choisi dans Zones : caché dans Limités, dont la page prend sa place
	for _, nom in PANNEAU_ZONES do
		cadre[nom].Visible = zones
	end
	for _, o in { { cadre.OngletZones, zones }, { cadre.OngletLimites, not zones } } do
		local onglet, actif = o[1], o[2]
		onglet.UIGradient.Color = if actif
			then Style.sequence(Style.COULEURS.bleu)
			else ColorSequence.new(Style.NUIT_CLAIR, Style.NUIT_CLAIR)
		onglet.Lisere.Visible = actif
		onglet.Contenu.Texte.TextColor3 = if actif then BLANC else Style.GRIS_TEXTE
	end
end

local function fermer()
	Interface.fermer(gui)
end

function EcranIndex.demarrer()
	gui = Interface.ecran("EcranIndex")
	local groupe = gui:WaitForChild("Groupe")
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale, TAILLE_ECRAN)
	cadre = groupe:WaitForChild("FenetreJackpot") :: Frame
	cadre:WaitForChild("ModeleZone")
	local limites = cadre:WaitForChild("PageLimites") :: Frame
	limites.Size = UDim2.new(1, -2 * limites.Position.X.Offset, limites.Size.Y.Scale, limites.Size.Y.Offset)
	for _, m in ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animaux"):GetChildren() do
		local zone, rang = m:GetAttribute("Zone"), m:GetAttribute("Rang")
		if type(zone) == "number" and type(rang) == "number" and rang >= 1 and rang <= CASES then
			especes[zone] = especes[zone] or {}
			especes[zone][rang] = m.Name
		end
	end
	luisance = Style.luire(cadre.Recuperer)
	Style.balayer(cadre.Recuperer)
	construire()
	majLignes()
	Remotes.IndexEtat.OnClientEvent:Connect(majEtat)
	cadre.PageZones.Liste:GetPropertyChangedSignal("CanvasPosition"):Connect(vuesVisibles)
	Interface.auDoigt(cadre.Recuperer, { 6, 8, 6, 8 }, function()
		if nbTrouves(choix.zone) == CASES and not recuperes[choix.zone] then
			Remotes.RecupererIndex:FireServer(choix.zone)
		end
	end)

	local hud = Interface.ecran("HudPrincipal")
	local bouton = hud:WaitForChild("Gauche"):WaitForChild("Index") :: GuiButton
	local function basculer()
		if gui.Enabled then
			fermer()
		else
			montrerOnglet(true)
			Interface.ouvrir(gui, nil, bouton)
			task.defer(vuesVisibles) -- après la mise en page de la fenêtre ouverte
		end
	end
	bouton.Activated:Connect(basculer)
	Interface.raccourci(bouton, Enum.KeyCode.DPadLeft, basculer, UDim2.fromScale(1, 0), UDim2.fromOffset(28, 28))
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then
			fermer()
		end
	end)
	Interface.auDoigt(cadre.Bandeau.Fermer, { 10, 10, 10, 8 }, fermer)
	Interface.auDoigt(cadre.OngletZones, { 4, 14, 2, 8 }, function()
		montrerOnglet(true)
	end)
	Interface.auDoigt(cadre.OngletLimites, { 2, 14, 4, 8 }, function()
		montrerOnglet(false)
	end)
end

return EcranIndex
