-- Enclos (T-305) : niveaux, places et taille. Voir Conception/Enclos.md.
-- Le joueur commence au niveau 1 et améliore son enclos par le bouton vert du panneau en bois posé devant
-- (« PanneauAgrandir »).
-- Chaque amélioration ajoute 2 places. La clôture prend le style du niveau (ServerStorage.Clotures.<style>).
-- longueur : profondeur de l'enclos (studs), comptée depuis l'entrée ; l'enclos de la map fait 60 au plus.
-- prix : pièces pour passer à ce niveau depuis le précédent. Valeurs de départ, à régler (T-104, T-308).
local Enclos = {}

Enclos.NIVEAUX = {
	{ nom = "Bois I", style = "Bois", places = 10, longueur = 36, prix = 0 },
	{ nom = "Bois II", style = "Bois", places = 12, longueur = 40, prix = 250 },
	{ nom = "Bois III", style = "Bois", places = 14, longueur = 44, prix = 1500 },
	{ nom = "Fer", style = "Fer", places = 16, longueur = 50, prix = 8000 },
	{ nom = "Or", style = "Or", places = 18, longueur = 60, prix = 40000 },
	{ nom = "Diamant", style = "Diamant", places = 20, longueur = 60, prix = 250000 },
	{ nom = "Rubis", style = "Rubis", places = 22, longueur = 60, prix = 1500000 },
}

Enclos.PORTE = 12 -- largeur de l'entrée, au milieu du côté avant
Enclos.PAS = 8 -- longueur maximale d'une travée de clôture (celle des modèles de ServerStorage.Clotures)
Enclos.PANNEAU_HAUTEUR = 18 -- hauteur du panneau flottant (avatar, pseudo, revenu) au-dessus de la Part « Panneau »
Enclos.PANNEAU_LARGEUR = 12 -- largeur de ce panneau, en studs
Enclos.DELAI_ACHAT = 0.5 -- secondes entre deux améliorations d'un même joueur

return Enclos
