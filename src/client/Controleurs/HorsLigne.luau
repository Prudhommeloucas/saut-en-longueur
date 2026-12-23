-- HorsLigne : écran « Bon retour ! » (EcranHorsLigne, construit par assets/plans/ecran_hors_ligne.luau) quand le
-- serveur a versé les revenus de l'enclos pendant l'absence (« RevenusHorsLigne », service Revenus, T-305).
-- Les pièces sont déjà versées : le bouton « SUPER ! » ou la croix ne font que fermer, avec le son des pièces.
-- Style de la maquette « 11 · Hors ligne » de la planche Jackpot (T-502) : pluie de pièces d'or, rayons dorés qui
-- tournent derrière la fenêtre, montant qui bat, « SUPER ! » qui luit et que balaie un reflet. Les animations ne
-- tournent que tant que l'écran est ouvert.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Textes = require(Config:WaitForChild("Textes"))
local EnclosConfig = require(Config:WaitForChild("Enclos"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local TOUR_RAYONS = 12 -- s pour un tour des rayons
local BATTEMENT = 0.6 -- s pour grossir (autant pour revenir)
local CHUTE_MIN, CHUTE_MAX = 1.8, 3.2 -- s pour qu'une pièce traverse l'écran

local HorsLigne = {}

-- « 45 min », « 2 h 05 », « 3 h », « 1 j 4 h »
function HorsLigne.duree(secondes: number): string
	local minutes = math.floor(secondes / 60)
	local heures = math.floor(minutes / 60)
	if heures >= 24 then
		return string.format(Textes.DUREE_J, heures // 24, heures % 24)
	elseif heures >= 1 then
		local reste = minutes % 60
		return if reste == 0
			then string.format(Textes.DUREE_H_PILE, heures)
			else string.format(Textes.DUREE_H, heures, reste)
	end
	return string.format(Textes.DUREE_MIN, math.max(1, minutes))
end

function HorsLigne.demarrer()
	local gui = Interface.ecran("EcranHorsLigne")
	local groupe = gui:WaitForChild("Groupe")
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	local cadre = groupe:WaitForChild("FenetreJackpot")
	local montant = cadre.Gain.Ligne.Bat.Montant :: TextLabel
	local absence = cadre.Absence :: TextLabel
	local plafond = cadre.Gain.Plafond :: TextLabel
	local recuperer = cadre.Recuperer :: GuiButton

	local function fermer()
		if gui.Enabled then
			Interface.fermer(gui)
			Audio.jouer("Pieces")
		end
	end
	recuperer.Activated:Connect(fermer)
	Style.luire(recuperer)
	Style.balayer(recuperer)

	-- Animations tant que l'écran est ouvert : rayons, battement du montant, pluie de pièces
	local rayons = groupe:FindFirstChild("Rayons") :: GuiObject?
	local battement = cadre.Gain.Ligne.Bat:FindFirstChild("Battement") :: UIScale?
	local pieces = gui:FindFirstChild("Pluie")
	local enCours: { Tween } = {}
	local function arreter()
		for _, t in enCours do
			t:Cancel()
		end
		table.clear(enCours)
	end
	local function jouer(t: Tween)
		table.insert(enCours, t)
		t:Play()
	end
	local function lancer()
		arreter()
		if rayons then
			rayons.Rotation = 0
			jouer(
				TweenService:Create(
					rayons,
					TweenInfo.new(TOUR_RAYONS, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
					{ Rotation = 360 }
				)
			)
		end
		if battement then
			battement.Scale = 1
			jouer(
				TweenService:Create(
					battement,
					TweenInfo.new(BATTEMENT, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Scale = 1.15 }
				)
			)
		end
		if pieces then
			for _, p in pieces:GetChildren() do
				if p:IsA("GuiObject") then
					local duree = CHUTE_MIN + math.random() * (CHUTE_MAX - CHUTE_MIN)
					local x = p.Position.X.Scale
					p.Position = UDim2.new(x, 0, 0, -10)
					p.Rotation = 0
					jouer(
						TweenService:Create(
							p,
							TweenInfo.new(
								duree,
								Enum.EasingStyle.Linear,
								Enum.EasingDirection.In,
								-1,
								false,
								math.random() * duree
							),
							{
								Position = UDim2.new(x, 0, 1, 40),
								Rotation = 360,
							}
						)
					)
				end
			end
		end
	end
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if gui.Enabled then
			lancer()
		else
			arreter()
		end
	end)
	cadre.Bandeau.Fermer.Activated:Connect(fermer)
	Interface.surRetour(gui, fermer)

	Remotes.RevenusHorsLigne.OnClientEvent:Connect(function(gagne: number, secondes: number, max: number)
		absence.Text =
			string.format(Textes.HORS_LIGNE_ABSENCE, '<font color="#FFFFFF">' .. HorsLigne.duree(secondes) .. "</font>")
		montant.Text = string.format(Textes.HORS_LIGNE_MONTANT, Nombres.abreger(gagne))
		plafond.Text = string.format(Textes.HORS_LIGNE_PLAFOND, HorsLigne.duree(max))
		plafond.Visible = secondes > max
		task.delay(EnclosConfig.HORS_LIGNE_DELAI, function()
			Interface.ouvrir(gui, recuperer)
			Interface.rebond(montant, 1.25)
		end)
	end)
end

return HorsLigne
