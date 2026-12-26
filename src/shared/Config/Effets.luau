-- Effets visuels du saut (T-111). Les effets eux-mêmes (particules, traînée) sont construits dans Studio
-- et rangés dans ReplicatedStorage.Assets.Effets ; ici, seulement les réglages lus par le code.
local Effets = {}

-- Secondes avant de retirer un effet ponctuel (le temps que ses particules retombent)
Effets.DUREE = 6

-- Particules d'une mutation posées sur les pièces de l'animal (HabillageAnimal, H-023) : seulement sur ses plus
-- grandes pièces, débit multiplié pour garder le même total, total plafonné (en nombre de pièces d'avant)
Effets.MUTATION_PIECES_MAX = 8
Effets.MUTATION_DEBIT_MAX = 16

-- La gerbe de sable grossit avec la distance du saut (service Saut), bornée
Effets.SABLE_ECHELLE_MIN = 0.6
Effets.SABLE_ECHELLE_MAX = 2.5

-- Filets derrière les semelles pendant le vol : fins, courts et transparents, car la caméra suit le joueur de derrière
-- (H-045 ; plus larges ou plus longs, ils le cachent)
Effets.SEMELLE_LARGEUR = 0.2 -- studs
Effets.SEMELLE_LONGUEUR = 5 -- studs au plus
Effets.SEMELLE_TRANSPARENCE = 0.6

-- Vente d'un animal (contrôleur EffetsVente, T-305)
-- Tampon « VENDU » sur la carte : angle (degrés), taille de départ (× sa taille finale), durée de la pose,
-- temps posé, puis durée de la sortie de la carte vers la droite (secondes)
Effets.VENTE_TAMPON_ANGLE = -12
Effets.VENTE_TAMPON_DEPART = 1.8
Effets.VENTE_TAMPON_POSE = 0.12
Effets.VENTE_TAMPON_ATTENTE = 0.4
Effets.VENTE_TAMPON_SORTIE = 0.35
-- « Vendre tout » : écart entre les tampons de deux cartes (secondes)
Effets.VENTE_TAMPON_CASCADE = 0.07
-- Animal vendu depuis l'enclos, qui se défait bloc par bloc : temps entre le départ du bloc le plus haut et celui
-- du plus bas, durée de la chute d'un bloc (secondes), écart de côté à l'arrivée (studs)
Effets.VENTE_DISLOCATION_ETALE = 0.6
Effets.VENTE_BLOC_DUREE = 0.7
Effets.VENTE_BLOC_DERIVE = 1.5
-- … et ses pièces qui montent : nombre, écart entre deux (secondes), hauteur (studs), durée (secondes)
Effets.VENTE_PIECES = 5
Effets.VENTE_PIECE_ECART = 0.08
Effets.VENTE_PIECE_HAUTEUR = 6
Effets.VENTE_PIECE_DUREE = 1.1

return Effets
