-- Démarre les services du serveur, dans l'ordre.
local Services = script:WaitForChild("Services")

local ORDRE = {
	"Donnees", -- chargement et sauvegarde des joueurs
	"Personnage", -- objets portés sur le personnage
	"Index", -- album des espèces trouvées
	"Compagnons", -- inventaire, équipe, bonus, niveaux, fusion
	"Oeufs", -- achat et éclosion des œufs
	"Entrainement", -- gains dans les zones d'entraînement
	"Capture", -- tirage de l'animal attrapé à l'atterrissage (espèce, mutation, taille, avec les chaussures)
	"Saut", -- saut : distance, atterrissage, traînées, retour au spawn ; puissance max et choisie
	"Boutique", -- stands d'achat
	"Enclos", -- attribution des enclos, niveaux, clôtures, panneau d'amélioration
	"Revenus", -- revenus de l'enclos versés chaque seconde, gains hors ligne au retour
	"Squats", -- répétitions sur la machine de son enclos : sueur, niveau de squat
	"PostesSquat", -- machine à squat au poste de squat de chaque enclos, selon la cage du propriétaire
	"Chaussures", -- achat et port des paires au stand de chaussures de son enclos
	"Classements", -- record et revenu mondiaux, dix premiers sur les panneaux du spawn
}

for _, nom in ORDRE do
	require(Services:WaitForChild(nom)).demarrer()
end
