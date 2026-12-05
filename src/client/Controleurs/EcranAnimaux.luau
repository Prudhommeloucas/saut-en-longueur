-- EcranAnimaux : les animaux du joueur, dans son enclos puis dans son sac à dos (HUD.md). L'écran est construit
-- dans StarterGui (assets/plans/ecran_animaux.luau). S'ouvre et se ferme par le bouton Animaux du HUD, se ferme par
-- la croix et quand le HUD est caché (mode saut). Les cartes sont clonées depuis ModeleCarte, avec la vue du modèle.
-- La liste est celle du contrôleur SacADos (envoyée par le serveur) ; « POSER » / « RETIRER » pose l'animal au hasard
-- dans l'enclos ou le remet dans le sac à dos.
-- shortcut: « VENDRE » et « POSER LES MEILLEURS » n'envoient rien encore ; à brancher avec la vente (T-305).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Index = require(Shared:WaitForChild("Config"):WaitForChild("Index"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local SacADos = require(script.Parent:WaitForChild("SacADos"))

local player = Players.LocalPlayer

export type Animal = {
	nom: string,
	revenu: number, -- par seconde
	dansEnclos: boolean,
	mutation: string?,
	couleurMutation: Color3?,
	couleur: Color3?, -- fond de la vignette et nom (rareté)
	taille: string?, -- « Grand », « Géant »… (écran de vente)
	source: SacADos.Animal?, -- l'animal du serveur, pour les boutons
}

local EcranAnimaux = {}

local gui: ScreenGui
local liste: ScrollingFrame
local modele: Frame
local lblCompteur: TextLabel, lblEnclos: TextLabel, lblSac: TextLabel, lblVide: TextLabel
local animaux: { Animal } = {}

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

local function carte(a: Animal, ordre: number)
	local c = modele:Clone()
	c.Name = "Carte"
	c.LayoutOrder = ordre
	c.Visible = true
	local couleur = a.couleur or modele.Nom.TextColor3
	c.Vignette.BackgroundColor3 = couleur
	c.Nom.Text = a.nom
	c.Nom.TextColor3 = couleur
	c.Mutation.Text = if a.mutation then string.upper(a.mutation) else ""
	c.Mutation.TextColor3 = a.couleurMutation or modele.Mutation.TextColor3
	c.Revenu.Text = string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(a.revenu))
	c.Ranger.Texte.Text = if a.dansEnclos then Textes.ANIMAUX_RETIRER else Textes.ANIMAUX_POSER
	c.Vendre.Texte.Text = Textes.ANIMAUX_VENDRE
	local source = a.source
	if source then
		local m = Habillage.creer(source.espece, source.mutation, source.taille)
		local vue = c.Vignette:FindFirstChild("Vue")
		if m and vue and vue:IsA("ViewportFrame") then
			Interface.vue(vue, m, 0.9)
		end
		c.Ranger.Activated:Connect(function()
			SacADos.ranger(source, not a.dansEnclos)
		end)
	end
	c.Parent = liste
end

-- Remplace la liste affichée ; enclos d'abord, puis sac à dos, chacun du meilleur revenu au plus petit
function EcranAnimaux.remplir(nouveaux: { Animal })
	animaux = table.clone(nouveaux)
	table.sort(animaux, function(x, y)
		return x.revenu > y.revenu
	end)
	for _, c in liste:GetChildren() do
		if c.Name == "Carte" then
			c:Destroy()
		end
	end
	for i, a in animaux do
		carte(a, if a.dansEnclos then 1 + i else 1000 + i)
	end
	majCompteurs()
end

-- Liste du serveur → cartes : nom de l'index, couleur de la rareté, mutation
local function depuisServeur()
	local dossier = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animaux")
	local cartes: { Animal } = {}
	for _, a in SacADos.liste do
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
			couleurMutation = mut and Habillage.couleurMutation(a.mutation),
			couleur = couleur,
			taille = Habillage.taille(a.taille).nom,
			source = a,
		})
	end
	EcranAnimaux.remplir(cartes)
end

local function fermer()
	Interface.fermer(gui)
end

function EcranAnimaux.demarrer()
	gui = Interface.ecran("EcranAnimaux")
	local groupe = gui:WaitForChild("Groupe")
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	local cadre = groupe:WaitForChild("Cadre")
	local bandeau = cadre:WaitForChild("Bandeau")
	liste = cadre:WaitForChild("Liste") :: ScrollingFrame
	modele = cadre:WaitForChild("ModeleCarte") :: Frame
	lblCompteur = bandeau:WaitForChild("Compteur"):WaitForChild("Valeur") :: TextLabel
	lblEnclos = liste:WaitForChild("TitreEnclos") :: TextLabel
	lblSac = liste:WaitForChild("TitreSac") :: TextLabel
	lblVide = liste:WaitForChild("Vide") :: TextLabel

	local hud = Interface.ecran("HudPrincipal")
	local bouton = hud:WaitForChild("Droite"):WaitForChild("Animaux") :: GuiButton
	bouton.Activated:Connect(function()
		if gui.Enabled then
			fermer()
		else
			majCompteurs()
			liste.CanvasPosition = Vector2.zero
			Interface.ouvrir(gui, nil, bouton)
		end
	end)
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then
			fermer()
		end
	end);
	(bandeau:WaitForChild("Fermer") :: GuiButton).Activated:Connect(fermer)

	player:GetAttributeChangedSignal("PlacesEnclos"):Connect(majCompteurs)
	player:GetAttributeChangedSignal("AnimauxEnclos"):Connect(majCompteurs)
	SacADos.surChangement(depuisServeur)
	depuisServeur()
end

return EcranAnimaux
