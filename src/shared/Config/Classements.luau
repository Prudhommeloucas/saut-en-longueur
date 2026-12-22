-- Classements (T-504, D-33 ; H-026) : record, revenu par seconde, temps de jeu et Robux dépensés, mondiaux, dix
-- premiers sur les panneaux du spawn (Workspace.Classements, modèles tagués « Classement », attribut Type).
-- Service serveur Classements.
local Classements = {}

-- OrderedDataStore de chaque classement (Type des panneaux). En Studio, SUFFIXE_STUDIO est ajouté au nom : les parties
-- de test n'écrivent pas dans les classements du jeu publié.
Classements.MAGASINS = {
	Record = "SautEnLongueur_ClassementRecord",
	Revenu = "SautEnLongueur_ClassementRevenu",
	Temps = "SautEnLongueur_ClassementTemps", -- secondes entières de jeu (H-026)
	Robux = "SautEnLongueur_ClassementRobux", -- Robux dépensés, entiers (H-026)
}
Classements.SUFFIXE_STUDIO = "_Studio"

-- Nombre de joueurs affichés par panneau
Classements.TAILLE = 10
-- Secondes entre deux lectures des dix premiers (GetSortedAsync, une par classement)
Classements.LECTURE = 60
-- Secondes entre deux écritures des scores des joueurs présents (seulement si le score a monté) ; aussi au départ
Classements.ECRITURE = 120
-- Secondes après le chargement du profil avant la première écriture du joueur (suivie d'une lecture)
Classements.PREMIERE_ECRITURE = 10
-- Revenu par seconde : stocké en logarithme (entiers seulement) : floor(log10(1 + revenu) × PRECISION_REVENU)
Classements.PRECISION_REVENU = 1e9

return Classements
