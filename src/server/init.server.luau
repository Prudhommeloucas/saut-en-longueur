-- Démarre les services du serveur, dans l'ordre.
local Services = script:WaitForChild("Services")

local ORDRE = {
	"Donnees", -- chargement et sauvegarde des joueurs
	"Personnage", -- objets portés sur le personnage
	"Index", -- album des espèces trouvées
	"Compagnons", -- inventaire, équipe, bonus, niveaux, fusion
	"Oeufs", -- achat et éclosion des œufs
	"Stats", -- vitesse et saut selon la zone
	"Entrainement", -- gains dans les zones d'entraînement
	"Saut", -- mesure du saut, sauts rares, effets, jetpack
	"Boutique", -- stands d'achat
	"Enclos", -- attribution des enclos, niveaux, clôtures, panneau d'amélioration
	"Chaussures", -- achat et port des paires au stand de chaussures de son enclos
}

for _, nom in ORDRE do
	require(Services:WaitForChild(nom)).demarrer()
end
