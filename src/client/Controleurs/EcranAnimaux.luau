-- EcranAnimaux : les animaux du joueur, dans son enclos puis dans son sac à dos (HUD.md). L'écran est construit
-- dans StarterGui (assets/plans/ecran_animaux.luau). S'ouvre et se ferme par le bouton Animaux du HUD, se ferme par
-- la croix et quand le HUD est caché (mode saut). Les cartes sont clonées depuis ModeleCarte, avec la vue du modèle.
-- La liste est celle du contrôleur SacADos (envoyée par le serveur) ; « POSER » / « RETIRER » pose l'animal au hasard
-- dans l'enclos ou le remet dans le sac à dos. « VENDRE » vend un animal du sac à dos (deuxième clic « SÛR ? » s'il est
-- secret ou muté) ; un animal de l'enclos ne se vend pas, sa carte n'a pas ce bouton (H-028). Le cadenas de la vignette
-- garde l'animal (il ne se vend plus). EcranVente reprend ces cartes (EcranAnimaux.cartes, EcranAnimaux.brancherVente).
-- « POSER LES MEILLEURS » garde dans l'enclos les animaux qui rapportent le plus (échange avec le sac à dos au besoin).
-- Style de la maquette « 6 · Animaux » de la planche Jackpot (T-502) : carte teintée de la couleur de la rareté,
-- vignette en dégradé avec halo, « POSER » et le gros bouton qui luisent, reflet qui balaie le gros bouton.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local EnclosConfig = require(Shared:WaitForChild("Config"):WaitForChild("Enclos"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Index = require(Shared:WaitForChild("Config"):WaitForChild("Index"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))
local SacADos = require(script.Parent:WaitForChild("SacADos"))
local EffetsVente = require(script.Parent:WaitForChild("EffetsVente"))

local player = Players.LocalPlayer

export type Animal = {
	nom: string,
	revenu: number, -- par seconde
	dansEnclos: boolean,
	mutation: string?,
	couleurMutation: Color3?,
	couleur: Color3?, -- fond de la vignette et nom (rareté)
	taille: string?, -- « Grand », « Géant »… (écran de vente)
	prix: number, -- prix de vente
	garde: boolean, -- sous cadenas : ne se vend pas
	rare: boolean, -- vente confirmée par un deuxième clic
	source: SacADos.Animal?, -- l'animal du serveur, pour les boutons
}

local EcranAnimaux = {}

local gui: ScreenGui
local liste: ScrollingFrame
local modele: Frame
local lblCompteur: TextLabel, lblEnclos: TextLabel, lblSac: TextLabel, lblVide: TextLabel
local animaux: { Animal } = {}

local OR = Style.OR
local RAFRAICHIR_ECART = 0.15 -- s : plusieurs listes du serveur rapprochées (« POSER LES MEILLEURS ») = une seule mise à jour

-- Cartes gardées d'une liste à l'autre : une carte reste à l'animal de même espèce, mutation et taille (son modèle 3D
-- compris) et n'est que remise à jour. Recréer chaque carte et son modèle à chaque liste du serveur figeait le jeu à
-- chaque pose et à chaque capture (2026-12-16).
local function cleCarte(a: any): string
	local s = a.source
	if not s then
		return "?" .. tostring(a.nom)
	end
	return tostring(s.espece) .. "|" .. tostring(s.mutation or "") .. "|" .. tostring(s.taille or "")
end

-- Pose dans la vignette de la carte c le modèle de l'animal source
function EcranAnimaux.vignette(c: Frame, source: any?)
	local vignette = c:FindFirstChild("Vignette")
	local vue = vignette and vignette:FindFirstChild("Vue")
	if not (source and vue and vue:IsA("ViewportFrame")) then
		return
	end
	local m = Habillage.creer(source.espece, source.mutation, source.taille)
	if m then
		Interface.vue(vue, m, 0.9)
	end
end

-- Met la liste l aux animaux tous : chaque carte déjà là pour le même animal est reprise, les autres sont créées
-- (creer, puis la vignette) ou détruites ; maj(carte, animal, i) remet ensuite chaque carte à jour
function EcranAnimaux.cartesDe(
	l: Instance,
	tous: { Animal },
	creer: (Animal) -> Frame,
	maj: (Frame, Animal, number) -> ()
)
	local libres: { [string]: { Frame } } = {}
	for _, c in l:GetChildren() do
		local cle = c:GetAttribute("Cle")
		if c.Name == "Carte" and c:IsA("Frame") and type(cle) == "string" then
			libres[cle] = libres[cle] or {}
			table.insert(libres[cle], c)
		elseif c.Name == "Carte" then
			c:Destroy()
		end
	end
	for i, a in tous do
		local cle = cleCarte(a)
		local pile = libres[cle]
		local c = pile and table.remove(pile, 1)
		if not c then
			c = creer(a)
			c.Name = "Carte"
			c.Visible = true
			c:SetAttribute("Cle", cle)
			EcranAnimaux.vignette(c, a.source)
			c.Parent = l
		end
		maj(c :: Frame, a, i)
	end
	for _, pile in libres do
		for _, c in pile do
			c:Destroy()
		end
	end
end

-- Appelle remplir à chaque nouvelle liste du serveur, mais seulement si l'écran est ouvert (une fois pour plusieurs
-- listes rapprochées) ; écran fermé, à sa prochaine ouverture
function EcranAnimaux.suivre(ecran: ScreenGui, remplir: () -> ())
	local sale, prevu = false, false
	SacADos.surChangement(function()
		sale = true
		if ecran.Enabled and not prevu then
			prevu = true
			task.delay(RAFRAICHIR_ECART, function()
				prevu = false
				if sale and ecran.Enabled then
					sale = false
					remplir()
				end
			end)
		end
	end)
	ecran:GetPropertyChangedSignal("Enabled"):Connect(function()
		if ecran.Enabled and sale then
			sale = false
			remplir()
		end
	end)
	remplir()
end
local GRIS = Color3.fromHex("#8590A6")
local GRIS_RARETE = Color3.fromHex("#9AA4B2")
local GRIS_BOUTON = Color3.fromHex("#5A606B")
-- Zones de clic au doigt (Interface.auDoigt) : gauche, haut, droite, bas, sans toucher le bouton voisin
local MARGES_CADENAS = { 2, 2, 22, 22 }
local MARGES_VENDRE = { 2, 14, 8, 14 }
local MARGES_RANGER = { 10, 14, 2, 14 }
local CONFIRMATION = 2.5 -- s pendant lesquelles « SÛR ? » attend le deuxième clic

-- Bouton à deux temps : le premier clic affiche « SÛR ? » (si confirmer), le second appelle action.
-- Un bouton bonbon (fond blanc et dégradé) passe à l'orange pendant « SÛR ? », comme sur la planche Jackpot.
-- marges : zone de clic autour d'un petit bouton (Interface.auDoigt).
-- confirmer peut être une fonction (lue à chaque clic) ; bloque(), s'il est donné et vrai, rend le bouton inerte.
function EcranAnimaux.boutonSur(
	bouton: GuiButton,
	texte: TextLabel,
	confirmer: boolean | () -> boolean,
	action: () -> (),
	bloque: (() -> boolean)?,
	marges: { number }?
)
	local libelle = texte.Text
	local arme = false
	local jeton = 0
	local degrade = bouton:FindFirstChildOfClass("UIGradient")
	local couleurs = degrade and degrade.Color
	local function orange(oui: boolean)
		if degrade and couleurs and bouton.BackgroundColor3 == Style.BLANC then
			degrade.Color = if oui then Style.sequence(Style.COULEURS.orange) else couleurs
		end
	end
	Interface.auDoigt(bouton, marges or { 0, 0, 0, 0 }, function()
		if bloque and bloque() then
			return
		end
		jeton += 1
		local demander = if type(confirmer) == "function" then confirmer() else confirmer
		if demander and not arme then
			arme = true
			libelle = texte.Text
			texte.Text = Textes.VENTE_SUR
			orange(true)
			local moi = jeton
			task.delay(CONFIRMATION, function()
				if jeton == moi then
					arme = false
					if texte.Text == Textes.VENTE_SUR then
						texte.Text = libelle
					end
					orange(false)
				end
			end)
			return
		end
		if texte.Text == Textes.VENTE_SUR then
			texte.Text = libelle
		end
		orange(false)
		arme = false
		action()
	end)
end

-- Carte teintée de la rareté à gauche, vignette en dégradé blanc → rareté, halo de la rareté (Animaux et Vente)
function EcranAnimaux.teinter(c: Frame, couleur: Color3?)
	local teinte = c:FindFirstChild("Teinte")
	local col = couleur or GRIS_RARETE
	if teinte and teinte:IsA("UIGradient") then
		teinte.Color = ColorSequence.new(col, Style.BLANC)
	end
	local vignette = c:FindFirstChild("Vignette") :: Frame
	local degrade = vignette:FindFirstChild("Degrade")
	if degrade and degrade:IsA("UIGradient") then
		degrade.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Style.BLANC),
			ColorSequenceKeypoint.new(0.15, col:Lerp(Style.BLANC, 0.55)),
			ColorSequenceKeypoint.new(1, col),
		})
	else
		vignette.BackgroundColor3 = col
	end
	local halo = c:FindFirstChild("Halo")
	local trait = halo and halo:FindFirstChildOfClass("UIStroke")
	if trait then
		trait.Color = col
	end
end

-- Cadenas fermé (rond or) ou ouvert (rond gris, anse levée) ; dessin sombre
local function dessinerCadenas(cadenas: GuiObject, garde: boolean)
	local anse = cadenas:FindFirstChild("Anse") :: Frame?
	if anse then
		anse.Position = if garde then UDim2.fromScale(0.5, 0.56) else UDim2.fromScale(0.62, 0.46)
	end
	cadenas.BackgroundColor3 = if garde then OR else GRIS
	cadenas.BackgroundTransparency = 0
end

-- Bouton « VENDRE » et cadenas d'une carte (écran Animaux et écran de vente). Branchés une fois par carte : une carte
-- reprise pour la liste suivante n'est que redessinée, et ses boutons visent l'animal qu'elle montre (venteDe).
local venteDe: { [Frame]: Animal } = setmetatable({}, { __mode = "k" }) :: any
local apparence: { [Frame]: { fond: Color3, degrade: ColorSequence?, actif: boolean? } } = setmetatable(
	{},
	{ __mode = "k" }
) :: any

local function dessinerVente(c: Frame, a: Animal)
	local vendre = c:FindFirstChild("Vendre") :: GuiButton?
	local texte = vendre and vendre:FindFirstChild("Texte") :: TextLabel?
	local cadenas = c.Vignette:FindFirstChild("Cadenas") :: GuiButton?
	if cadenas then
		dessinerCadenas(cadenas, a.garde)
		cadenas.Visible = a.source ~= nil
	end
	local vu = apparence[c]
	if not (a.source and vendre and texte and vu) then
		return
	end
	local degrade = vendre:FindFirstChildOfClass("UIGradient")
	if texte.Text == Textes.VENTE_SUR and not a.garde then
		return -- « SÛR ? » en attente du deuxième clic : on ne le coupe pas
	end
	vendre.BackgroundColor3 = vu.fond
	if degrade then
		degrade.Color = vu.degrade or degrade.Color
		degrade.Enabled = vu.actif ~= false
	end
	if a.garde then
		texte.Text = Textes.ANIMAUX_GARDE
		vendre.AutoButtonColor = false
		if degrade and vendre.BackgroundColor3 == Style.BLANC then
			degrade.Color = Style.sequence(Style.COULEURS.gris) -- bouton bonbon gris (style Jackpot)
		else
			vendre.BackgroundColor3 = GRIS_BOUTON
			if degrade then
				degrade.Enabled = false
			end
		end
	else
		texte.Text = Textes.ANIMAUX_VENDRE
		vendre.AutoButtonColor = true
	end
end

function EcranAnimaux.brancherVente(c: Frame, a: Animal, marges: { number }?)
	local premiere = venteDe[c] == nil
	venteDe[c] = a
	local vendre = c:FindFirstChild("Vendre") :: GuiButton?
	local texte = vendre and vendre:FindFirstChild("Texte") :: TextLabel?
	if premiere and vendre and texte then
		local degrade = vendre:FindFirstChildOfClass("UIGradient")
		apparence[c] = {
			fond = vendre.BackgroundColor3,
			degrade = degrade and degrade.Color,
			actif = degrade and degrade.Enabled,
		}
		local cadenas = c.Vignette:FindFirstChild("Cadenas") :: GuiButton?
		if cadenas then
			Interface.auDoigt(cadenas, MARGES_CADENAS, function()
				local x = venteDe[c]
				if not (x and x.source) then
					return
				end
				x.garde = not x.garde
				dessinerVente(c, x)
				SacADos.garder(x.source, x.garde)
			end)
		end
		EcranAnimaux.boutonSur(vendre, texte, function()
			local x = venteDe[c]
			return x ~= nil and x.rare == true
		end, function()
			local x = venteDe[c]
			if not (x and x.source) or x.garde then
				return
			end
			EffetsVente.tampon(c)
			SacADos.vendre(x.source)
		end, function()
			local x = venteDe[c]
			return x == nil or x.garde == true or x.source == nil
		end, marges or MARGES_VENDRE)
	end
	dessinerVente(c, a)
end

local function nombre(attr: string): number
	local v = player:GetAttribute(attr)
	return if type(v) == "number" then v else 0
end

local function majCompteurs()
	local enclos, sac = 0, 0
	for _, a in animaux do
		if a.dansEnclos then
			enclos += 1
		else
			sac += 1
		end
	end
	-- Avant la pose (T-305), l'attribut AnimauxEnclos du serveur fait foi s'il est plus grand
	enclos = math.max(enclos, nombre("AnimauxEnclos"))
	local places = nombre("PlacesEnclos")
	lblCompteur.Text = string.format(Textes.ANIMAUX_COMPTEUR, enclos, places)
	lblEnclos.Text = string.format(Textes.ANIMAUX_ENCLOS, enclos, places)
	lblSac.Text = string.format(Textes.ANIMAUX_SAC, sac)
	lblVide.Visible = #animaux == 0
end

local rangerDe: { [Frame]: Animal } = setmetatable({}, { __mode = "k" }) :: any

local function creerCarte(_a: Animal): Frame
	local c = modele:Clone()
	Interface.auDoigt(c.Ranger, MARGES_RANGER, function()
		local x = rangerDe[c]
		if x and x.source then
			SacADos.ranger(x.source, not x.dansEnclos)
		end
	end)
	Style.luire(c.Ranger) -- « POSER » luit, comme sur la planche (luisance cachée pour « RETIRER »)
	return c
end

local function majCarte(c: Frame, a: Animal, i: number)
	rangerDe[c] = a
	c.LayoutOrder = if a.dansEnclos then 1 + i else 1000 + i
	EcranAnimaux.teinter(c, a.couleur)
	c.Nom.Text = a.nom
	c.Mutation.Text = if a.mutation then Style.majuscules(a.mutation) else ""
	c.Mutation.TextColor3 = a.couleurMutation or modele.Mutation.TextColor3
	c.Revenu.Text = string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(a.revenu))
	c.Ranger.Texte.Text = if a.dansEnclos then Textes.ANIMAUX_RETIRER else Textes.ANIMAUX_POSER
	local luisance = c:FindFirstChild("Luisance") :: GuiObject?
	if luisance then
		luisance.Visible = c.Ranger.Visible and not a.dansEnclos
	end
	c.Vendre.Visible = not a.dansEnclos
	EcranAnimaux.brancherVente(c, a)
end

-- Remplace la liste affichée ; enclos d'abord, puis sac à dos, chacun du meilleur revenu au plus petit
function EcranAnimaux.remplir(nouveaux: { Animal })
	animaux = table.clone(nouveaux)
	table.sort(animaux, function(x, y)
		return x.revenu > y.revenu
	end)
	EcranAnimaux.cartesDe(liste, animaux, creerCarte, majCarte)
	majCompteurs()
end

-- Liste du serveur → cartes : nom de l'index, couleur de la rareté, mutation (seulement le sac à dos si sacSeul)
function EcranAnimaux.cartes(sacSeul: boolean?): { Animal }
	local dossier = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animaux")
	local cartes: { Animal } = {}
	for _, a in SacADos.liste do
		if sacSeul and a.dansEnclos then
			continue
		end
		local m = dossier:FindFirstChild(a.espece)
		local zone, rang = m and m:GetAttribute("Zone"), m and m:GetAttribute("Rang")
		local rarete = if rang == 0
			then Index.RARETES[#Index.RARETES] -- secret
			elseif type(zone) == "number" and type(rang) == "number" then Index.rarete(zone, rang)
			else nil
		local couleur = rarete and Color3.fromHex(rarete.couleur)
		local mut = Habillage.mutation(a.mutation)
		table.insert(cartes, {
			nom = if m and m:IsA("Model") then Habillage.nom(m) else a.espece,
			revenu = a.revenu,
			dansEnclos = a.dansEnclos,
			mutation = mut and mut.nom,
			couleurMutation = mut and Style.lisible(Habillage.couleurMutation(a.mutation)),
			couleur = couleur,
			taille = Habillage.taille(a.taille).nom,
			prix = a.prix,
			garde = a.garde,
			rare = rang == 0 or a.mutation ~= nil,
			source = a,
		})
	end
	return cartes
end

-- « POSER LES MEILLEURS » : l'enclos garde les animaux qui rapportent le plus. On retire d'abord ceux de l'enclos qui
-- n'en font pas partie, puis on pose les meilleurs du sac à dos, une demande toutes les POSE_ECART secondes (le
-- serveur en refuse deux trop rapprochées). Une nouvelle pression pendant ce temps est ignorée.
local enPose = false
local function poserMeilleurs()
	if enPose then
		return
	end
	local tous = table.clone(SacADos.liste)
	table.sort(tous, function(x, y)
		return x.revenu > y.revenu
	end)
	local places = nombre("PlacesEnclos")
	local retirer, poser = {}, {}
	for i, a in tous do
		local garder = i <= places
		if a.dansEnclos and not garder then
			table.insert(retirer, a)
		elseif garder and not a.dansEnclos then
			table.insert(poser, a)
		end
	end
	if #retirer + #poser == 0 then
		return
	end
	enPose = true
	task.spawn(function()
		for _, a in retirer do
			SacADos.ranger(a, false)
			task.wait(EnclosConfig.POSE_ECART)
		end
		for _, a in poser do
			SacADos.ranger(a, true)
			task.wait(EnclosConfig.POSE_ECART)
		end
		enPose = false
	end)
end

local function depuisServeur()
	EcranAnimaux.remplir(EcranAnimaux.cartes())
end

local function fermer()
	Interface.fermer(gui)
end

function EcranAnimaux.demarrer()
	gui = Interface.ecran("EcranAnimaux")
	local groupe = gui:WaitForChild("Groupe")
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	local cadre = groupe:WaitForChild("FenetreJackpot")
	local bandeau = cadre:WaitForChild("Bandeau")
	liste = cadre:WaitForChild("Liste") :: ScrollingFrame
	modele = cadre:WaitForChild("ModeleCarte") :: Frame
	lblCompteur = bandeau:WaitForChild("Compteur"):WaitForChild("Valeur") :: TextLabel
	lblEnclos = liste:WaitForChild("TitreEnclos") :: TextLabel
	lblSac = liste:WaitForChild("TitreSac") :: TextLabel
	lblVide = liste:WaitForChild("Vide") :: TextLabel

	local hud = Interface.ecran("HudPrincipal")
	local bouton = hud:WaitForChild("Droite"):WaitForChild("Animaux") :: GuiButton
	local function basculer()
		if gui.Enabled then
			fermer()
		else
			majCompteurs()
			liste.CanvasPosition = Vector2.zero
			Interface.ouvrir(gui, nil, bouton)
		end
	end
	bouton.Activated:Connect(basculer)
	-- Seul raccourci de la manette (H-051) : triangle (Y) ouvre et ferme cet écran, hors du mode saut
	Interface.imageTouche(bouton, Enum.KeyCode.ButtonY, UDim2.fromScale(1, 0), UDim2.fromOffset(28, 28))
	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonY and hud.Enabled and (gui.Enabled or not Interface.menuOuvert()) then
			basculer()
		end
	end)
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then
			fermer()
		end
	end)
	Interface.auDoigt(bandeau:WaitForChild("Fermer") :: GuiButton, { 10, 8, 10, 8 }, fermer)
	local boutonMeilleurs = cadre:WaitForChild("PoserMeilleurs") :: GuiButton
	boutonMeilleurs.Activated:Connect(poserMeilleurs)
	Style.luire(boutonMeilleurs)
	Style.balayer(boutonMeilleurs)

	player:GetAttributeChangedSignal("PlacesEnclos"):Connect(majCompteurs)
	player:GetAttributeChangedSignal("AnimauxEnclos"):Connect(majCompteurs)
	EcranAnimaux.suivre(gui, depuisServeur)
end

return EcranAnimaux
