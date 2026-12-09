-- EcranVente : vente des animaux du sac à dos au stand de vente (HUD.md, Enclos.md). L'écran est construit dans
-- StarterGui (assets/plans/ecran_vente.luau). S'ouvre en marchant sur l'anneau du stand (tag StandVente) et se ferme
-- en le quittant, à la croix ou en mode saut. Cartes clonées depuis ModeleCarte, triées par prix, avec la vue du
-- modèle. Liste : le sac à dos du contrôleur SacADos, mise à jour à chaque envoi du serveur (T-305).
-- « VENDRE » et le cadenas : comme l'écran Animaux (EcranAnimaux.brancherVente). « Vendre tout (n) » vend le sac
-- sauf les animaux gardés, après un deuxième clic « SÛR ? » ; la valeur affichée ne compte pas les animaux gardés.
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
	local couleur = a.couleur or modele.Nom.TextColor3
	c.Vignette.BackgroundColor3 = couleur
	c.Nom.Text = a.nom
	c.Nom.TextColor3 = couleur
	c.Mutation.Text = if a.mutation then string.upper(a.mutation) else ""
	c.Mutation.TextColor3 = a.couleurMutation or modele.Mutation.TextColor3
	c.Taille.Text = if a.taille then string.upper(a.taille) else ""
	c.Revenu.Text = string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(a.revenu))
	c.Prix.Text = "$" .. Nombres.abreger(prix(a))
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

-- Remplace la liste affichée par les animaux du sac à dos, du plus cher au moins cher
function EcranVente.remplir(sac: { EcranAnimaux.Animal })
	animaux = table.clone(sac)
	table.sort(animaux, function(x, y)
		return x.revenu > y.revenu
	end)
	for _, c in liste:GetChildren() do
		if c.Name == "Carte" then
			c:Destroy()
		end
	end
	local total = 0
	aVendre = 0
	for i, a in animaux do
		carte(a, i)
		if not a.garde then
			total += prix(a)
			aVendre += 1
		end
	end
	cadre.Valeur.Montant.Text = "$" .. Nombres.abreger(total)
	cadre.Valeur.VendreTout.Texte.Text = string.format(Textes.VENTE_TOUT, aVendre)
	liste.TitreSac.Text = string.format(Textes.ANIMAUX_SAC, #animaux)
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
	cadre = groupe:WaitForChild("Cadre") :: Frame
	cadre:WaitForChild("ModeleCarte")
	liste = cadre:WaitForChild("Liste") :: ScrollingFrame
	EcranVente.remplir(EcranAnimaux.cartes(true))
	SacADos.surChangement(function()
		EcranVente.remplir(EcranAnimaux.cartes(true))
	end)
	local tout = cadre.Valeur.VendreTout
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
