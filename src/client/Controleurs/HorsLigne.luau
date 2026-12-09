-- HorsLigne : écran « Bon retour ! » (EcranHorsLigne, construit par assets/plans/ecran_hors_ligne.luau) quand le
-- serveur a versé les revenus de l'enclos pendant l'absence (« RevenusHorsLigne », service Revenus, T-305).
-- Les pièces sont déjà versées : le bouton « SUPER ! » ou la croix ne font que fermer, avec le son des pièces.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Textes = require(Config:WaitForChild("Textes"))
local EnclosConfig = require(Config:WaitForChild("Enclos"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Audio = require(script.Parent:WaitForChild("Audio"))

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
	local cadre = groupe:WaitForChild("Cadre")
	local montant = cadre.Gain.Ligne.Montant :: TextLabel
	local absence = cadre.Absence :: TextLabel
	local plafond = cadre.Plafond :: TextLabel
	local recuperer = cadre.Recuperer :: GuiButton

	local function fermer()
		if gui.Enabled then
			Interface.fermer(gui)
			Audio.jouer("Pieces")
		end
	end
	recuperer.Activated:Connect(fermer)
	cadre.Bandeau.Fermer.Activated:Connect(fermer)

	Remotes.RevenusHorsLigne.OnClientEvent:Connect(function(gagne: number, secondes: number, max: number)
		absence.Text = string.format(Textes.HORS_LIGNE_ABSENCE, HorsLigne.duree(secondes))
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
