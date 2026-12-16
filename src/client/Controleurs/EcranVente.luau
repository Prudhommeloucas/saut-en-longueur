-- EcranVente : le menu du marchand, au stand de vente (HUD.md, Enclos.md). L'écran est construit dans StarterGui
-- (assets/plans/ecran_vente.luau). S'ouvre en marchant sur l'anneau du stand (tag StandVente) et se ferme en le
-- quittant, à la croix ou en mode saut. Cartes clonées depuis ModeleCarte, avec la vue du modèle.
-- Style de la maquette « 7 · Vente » de la planche Jackpot (T-502) : cartes teintées de la rareté comme l'écran
-- Animaux, prix vert et bouton rose, « VENDRE TOUT » vert qui luit et que balaie un reflet ; « SÛR ? » en orange.
-- Liste : tous les animaux du joueur (contrôleur SacADos, mise à jour à chaque envoi du serveur), ceux de l'enclos
-- d'abord (titre TitreEnclos, caché s'il n'y en a pas), puis le sac à dos (TitreSac), chacun du plus cher au moins cher.
-- « VENDRE » et le cadenas : comme l'écran Animaux (EcranAnimaux.brancherVente ; « SÛR ? » pour un animal de
-- l'enclos). « Vendre tout (n) » vend tous les animaux, enclos compris, sauf les animaux gardés, après un deuxième
-- clic « SÛR ? » ; la valeur affichée est celle de ce que « Vendre tout » vendrait.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local AnimauxConfig = require(Config:WaitForChild("Animaux"))
local Textes = require(Config:WaitForChild("Textes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))
local EcranAnimaux = require(script.Parent.EcranAnimaux)
local SacADos = require(script.Parent.SacADos)
local EffetsVente = require(script.Parent.EffetsVente)
local EffetsConfig = require(Config:WaitForChild("Effets"))

local joueur = Players.LocalPlayer

local EcranVente = {}

local gui: ScreenGui
local cadre: Frame
local liste: ScrollingFrame
local animaux: { EcranAnimaux.Animal } = {}
local aVendre = 0 -- animaux que « Vendre tout » vendrait

local function prix(a: EcranAnimaux.Animal): number
	return a.prix or a.revenu * AnimauxConfig.VENTE
end

local function carte(a: EcranAnimaux.Animal, ordre: number)
	local modele = cadre.ModeleCarte
	local c = modele:Clone()
	c.Name = "Carte"
	c.LayoutOrder = ordre
	c.Visible = true
	EcranAnimaux.teinter(c, a.couleur)
	c.Nom.Text = a.nom
	c.Mutation.Text = if a.mutation then string.upper(a.mutation) else ""
	c.Mutation.TextColor3 = a.couleurMutation or modele.Mutation.TextColor3
	c.Taille.Text = if a.taille then string.upper(a.taille) else ""
	c.Revenu.Text = string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(a.revenu))
	c.Prix.Text = "$" .. Nombres.abreger(prix(a))
	c:SetAttribute("DansEnclos", a.dansEnclos)
	EcranAnimaux.brancherVente(c, a)
	local source = a.source
	if source then
		local m = Habillage.creer(source.espece, source.mutation, source.taille)
		local vue = c.Vignette:FindFirstChild("Vue")
		if m and vue and vue:IsA("ViewportFrame") then
			Interface.vue(vue, m, 0.9)
		end
	end
	c.Parent = liste
end

-- Titre de la partie « enclos » : créé sur le modèle de TitreSac s'il manque à l'écran de Studio
local function titreEnclos(): TextLabel
	local t = liste:FindFirstChild("TitreEnclos") :: TextLabel?
	if not t then
		t = liste.TitreSac:Clone()
		t.Name = "TitreEnclos"
		t.Parent = liste
	end
	t.LayoutOrder = 0
	liste.TitreSac.LayoutOrder = 1000
	return t :: TextLabel
end

local function nombre(attr: string): number
	local v = joueur:GetAttribute(attr)
	return if type(v) == "number" then v else 0
end

-- Remplace la liste affichée par ces animaux : enclos puis sac à dos, chacun du plus cher au moins cher
function EcranVente.remplir(tous: { EcranAnimaux.Animal })
	animaux = table.clone(tous)
	table.sort(animaux, function(x, y)
		return x.revenu > y.revenu
	end)
	for _, c in liste:GetChildren() do
		if c.Name == "Carte" then
			c:Destroy()
		end
	end
	local total = 0
	local enclos, sac = 0, 0
	aVendre = 0
	for i, a in animaux do
		if a.dansEnclos then
			enclos += 1
			carte(a, i)
		else
			sac += 1
			carte(a, 1000 + i)
		end
		if not a.garde then
			total += prix(a)
			aVendre += 1
		end
	end
	cadre.Valeur.Montant.Text = "$" .. Nombres.abreger(total)
	cadre.Valeur.VendreTout.Texte.Text = Style.majuscules(string.format(Textes.VENTE_TOUT, aVendre))
	local titre = titreEnclos()
	titre.Text = string.format(Textes.ANIMAUX_ENCLOS, enclos, nombre("PlacesEnclos"))
	titre.Visible = enclos > 0
	liste.TitreSac.Text = string.format(Textes.ANIMAUX_SAC, sac)
	liste.Vide.Text = Textes.VENTE_VIDE
	liste.Vide.Visible = #animaux == 0
end

-- Joueur sur l'anneau du stand de vente
local function surAnneau(): boolean
	local stand = CollectionService:GetTagged("StandVente")[1]
	local zone = stand and stand:FindFirstChild("ZoneInteraction", true) :: BasePart?
	local char = joueur.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (zone and hrp) then
		return false
	end
	local rayon = math.max(zone.Size.X, zone.Size.Y, zone.Size.Z) / 2
	local ecart = hrp.Position - zone.Position
	return Vector3.new(ecart.X, 0, ecart.Z).Magnitude <= rayon + 0.5 and math.abs(ecart.Y) < 6
end

function EcranVente.demarrer()
	gui = Interface.ecran("EcranVente")
	local groupe = gui:WaitForChild("Groupe")
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	cadre = groupe:WaitForChild("FenetreJackpot") :: Frame
	cadre:WaitForChild("ModeleCarte")
	liste = cadre:WaitForChild("Liste") :: ScrollingFrame
	EcranVente.remplir(EcranAnimaux.cartes())
	SacADos.surChangement(function()
		EcranVente.remplir(EcranAnimaux.cartes())
	end)
	cadre.Valeur.Titre.Text = Textes.VENTE_VALEUR
	local tout = cadre.Valeur.VendreTout
	Style.luire(tout)
	Style.balayer(tout)
	EcranAnimaux.boutonSur(tout, tout.Texte, true, function()
		if aVendre == 0 then
			return
		end
		-- Tampon « VENDU » en cascade sur les cartes visibles qui partent, de haut en bas
		local haut, bas = liste.AbsolutePosition.Y, liste.AbsolutePosition.Y + liste.AbsoluteSize.Y
		local visibles = {}
		for _, c in liste:GetChildren() do
			if c.Name == "Carte" and c:IsA("GuiObject") and c.Vendre.Texte.Text ~= Textes.ANIMAUX_GARDE then
				local y = c.AbsolutePosition.Y
				if y + c.AbsoluteSize.Y > haut and y < bas then
					table.insert(visibles, c)
				end
			end
		end
		table.sort(visibles, function(x, y)
			return x.AbsolutePosition.Y < y.AbsolutePosition.Y
		end)
		for i, c in visibles do
			EffetsVente.tampon(c, (i - 1) * EffetsConfig.VENTE_TAMPON_CASCADE)
		end
		SacADos.vendreTout()
	end)

	local ouvertParAnneau = false
	local fermeSurAnneau = false -- fermé par la croix sans quitter l'anneau : ne pas le rouvrir
	local function fermer()
		fermeSurAnneau = ouvertParAnneau
		ouvertParAnneau = false
		Interface.fermer(gui)
	end
	cadre.Bandeau.Fermer.Activated:Connect(fermer)
	local hud = Interface.ecran("HudPrincipal")
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then
			fermer()
		end
	end)

	-- Anneau du stand : entrer ouvre, sortir ferme
	task.spawn(function()
		while true do
			task.wait(0.15)
			local dedans = surAnneau()
			if dedans and not gui.Enabled and not fermeSurAnneau then
				ouvertParAnneau = true
				liste.CanvasPosition = Vector2.zero
				Interface.ouvrir(gui)
			elseif not dedans then
				fermeSurAnneau = false
				if ouvertParAnneau then
					ouvertParAnneau = false
					Interface.fermer(gui)
				end
			end
		end
	end)
end

return EcranVente
