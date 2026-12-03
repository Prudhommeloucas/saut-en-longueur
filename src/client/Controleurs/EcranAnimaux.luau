-- EcranAnimaux : les animaux du joueur, dans son enclos puis dans son sac à dos (HUD.md). L'écran est construit
-- dans StarterGui (assets/plans/ecran_animaux.luau). S'ouvre et se ferme par le bouton Animaux du HUD, se ferme par
-- la croix et quand le HUD est caché (mode saut). Les cartes sont clonées depuis ModeleCarte ; leur vue reste vide
-- tant que les modèles des animaux ne sont pas finis.
-- shortcut: la liste vient d'EcranAnimaux.remplir et les boutons n'envoient rien ; à brancher avec T-305 (pose,
-- retrait, vente) une fois la capture (T-304) en place.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local player = Players.LocalPlayer

export type Animal = {
	nom: string,
	revenu: number, -- par seconde
	dansEnclos: boolean,
	mutation: string?,
	couleurMutation: Color3?,
	couleur: Color3?, -- fond de la vignette et nom (rareté)
	taille: string?, -- « Grand », « Géant »… (écran de vente)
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
	EcranAnimaux.remplir({})
end

return EcranAnimaux
