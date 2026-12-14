-- Enclos (T-305) : niveaux, places et taille. Voir Conception/Enclos.md.
-- Le joueur commence au niveau 1 et améliore son enclos par le bouton vert du panneau en bois posé devant
-- (« PanneauAgrandir »).
-- Chaque amélioration ajoute 2 places. La clôture prend le style du niveau (ServerStorage.Clotures.<style>).
-- longueur : profondeur de l'enclos (studs), comptée depuis l'entrée ; l'enclos de la map fait 60 au plus.
-- prix : pièces pour passer à ce niveau depuis le précédent : 80 × 13,2 ^ (niveau − 2) × Squat.remise(niveau, 8, 15)
-- (T-610, 2026-12-10, Conception/Progression.md ; 13,2 = 3 ^ 2,35, un niveau toutes les deux à trois sous-zones).
-- Dix-neuf niveaux de plus sont prévus (Émeraude à Infini, 24 à 60 places, T-106) : ils s'ajouteront ici avec
-- leur clôture (T-409).
local Enclos = {}

Enclos.NIVEAUX = {
	{ nom = "Bois I", style = "Bois", places = 10, longueur = 36, prix = 0 },
	{ nom = "Bois II", style = "Bois", places = 12, longueur = 40, prix = 10 },
	{ nom = "Bois III", style = "Bois", places = 14, longueur = 44, prix = 120 },
	{ nom = "Fer", style = "Fer", places = 16, longueur = 50, prix = 1600 },
	{ nom = "Or", style = "Or", places = 18, longueur = 60, prix = 20000 },
	{ nom = "Diamant", style = "Diamant", places = 20, longueur = 60, prix = 260000 },
	{ nom = "Rubis", style = "Rubis", places = 22, longueur = 60, prix = 3.3e6 },
}

Enclos.PORTE = 12 -- largeur de l'entrée, au milieu du côté avant
Enclos.PAS = 8 -- longueur maximale d'une travée de clôture (celle des modèles de ServerStorage.Clotures)
Enclos.PANNEAU_HAUTEUR = 18 -- hauteur du panneau flottant (avatar, pseudo, revenu) au-dessus de la Part « Panneau »
Enclos.PANNEAU_LARGEUR = 12 -- largeur de ce panneau, en studs
Enclos.DELAI_ACHAT = 0.5 -- secondes entre deux améliorations d'un même joueur
Enclos.TENIR_TAILLE = 3 -- plus grande dimension (studs) de l'animal tenu dans la main, avant de le poser
Enclos.MARGE_ANIMAUX = 6 -- studs gardés libres entre les animaux posés et le bord du sol (clôture)

-- Revenus (service Revenus) : le revenu par seconde de l'enclos est versé toutes les REVENUS_INTERVALLE secondes.
-- Hors ligne : rien n'est versé ni montré pour une absence plus courte que HORS_LIGNE_MIN secondes ; l'écran
-- « Bon retour » s'ouvre HORS_LIGNE_DELAI secondes après l'arrivée. Plafond d'absence : Config/Animaux.
Enclos.REVENUS_INTERVALLE = 1
-- « POSER LES MEILLEURS » (écran Animaux) : écart entre deux demandes de pose ou de retrait (s), au-dessus du délai
-- du serveur entre deux rangements (0,2 s)
Enclos.POSE_ECART = 0.25
Enclos.HORS_LIGNE_MIN = 60
Enclos.HORS_LIGNE_DELAI = 2

return Enclos
