-- Démarre les contrôleurs du joueur, dans l'ordre.
local Controleurs = script:WaitForChild("Controleurs")
require(script:WaitForChild("Interface")).demarrer()

local ORDRE = {
	"Audio", -- sons d'interface
	"Hud", -- affichage : stats, distance, messages
	"JaugeSaut", -- jauge du mode saut (effet fictif)
	"PanneauPuissance", -- réglage de la puissance du saut (provisoire)
	"Saut", -- mode saut : jauge, élan, vol, retour au spawn
	"Effets", -- effets du saut annoncés par le serveur : sable, confettis, appel parfait
	"Rythme", -- entraînement actif : cercle et appuis
	"Compagnons", -- compagnons qui suivent les joueurs
	"EcranCompagnons", -- inventaire, équipe, index
	"EcranOeuf", -- chances et achat d'un œuf
	"EcranEclosion", -- animation d'éclosion
	"DecorAnime", -- décor qui tourne, flotte, se balance ou pulse
	"Enclos", -- panneau d'amélioration : invite du seul propriétaire, son de l'amélioration
	"Chaussures", -- stand de chaussures : visible du seul propriétaire, écran d'achat sur l'anneau
}

for _, nom in ORDRE do
	require(Controleurs:WaitForChild(nom)).demarrer()
end
