-- Révélation de la capture (T-404) : durées, couleurs et placement de la mise en scène jouée entre l'atterrissage et
-- le fondu du retour. Voir Conception/Animaux.md (« La révélation »).
-- Version courte (2026-12-06, demande de KHALDI) : la silhouette noire de l'animal grandit pendant qu'un compteur
-- « 1 in N » monte ; plus N est grand, plus l'animal grossit et plus la mise en scène est forte ; puis il apparaît.
local Revelation = {}

-- Raretés (attribut Rarete des modèles), dans l'ordre de Config/Index.RARETES. n = N de base du compteur.
Revelation.RARETES = {
	Commun = { indice = 1, n = 3 },
	PeuCommun = { indice = 2, n = 15 },
	Rare = { indice = 3, n = 80 },
	Epique = { indice = 4, n = 500 },
	Legendaire = { indice = 5, n = 4000 },
	Mythique = { indice = 6, n = 50000 },
	Secret = { indice = 7, n = 2000000 },
}

-- La vignette du secret passe par ces couleurs (celles de son effet de rareté)
Revelation.COULEURS_SECRET = { "3FE0FF", "9B5CFF", "FF4F8B" }

-- Compteur « 1 in N » : N = rareté × mutation × taille. Ce n'est PAS une vraie probabilité : des nombres énormes pour
-- le spectacle (demande de KHALDI).
Revelation.CHANCE_MUTATION = {
	Dore = 10,
	Cristal = 250,
	Emeraude = 1500,
	Flamme = 10000,
	Foudre = 500000,
	Diamant = 10000000,
	Galaxie = 750000000,
}
Revelation.CHANCE_TAILLE = { Grand = 2, Enorme = 8, Geant = 40, Colossal = 500, Titan = 10000 }
-- shortcut: texte gardé ici (Config/Textes est réservé par une autre tâche) ; le déplacer dans Textes ensuite
Revelation.TEXTE_CHANCE = "1 in %s"

-- Durée du compteur (s) : COMPTE_MIN + COMPTE_DECADE par puissance de 10 de N, au plus COMPTE_MAX. Il s'emballe puis
-- ralentit en approchant de N (FREIN : plus c'est grand, plus la fin rampe)
Revelation.COMPTE_MIN = 1.6
Revelation.COMPTE_DECADE = 0.22
Revelation.COMPTE_MAX = 4.4
Revelation.FREIN = 2.6

-- Suspense, compteur figé sur N avant l'apparition (s) : SUSPENSE + SUSPENSE_DECADE par puissance de 10, au plus
-- SUSPENSE_MAX. Battements de cœur aux moments donnés (part du suspense ; trois pour les plus grands N), puis un
-- silence avant l'apparition ; la silhouette frémit de plus en plus
Revelation.SUSPENSE = 0.9
Revelation.SUSPENSE_DECADE = 0.05
Revelation.SUSPENSE_MAX = 1.8
Revelation.BATTEMENTS = { 0.05, 0.45 }
Revelation.BATTEMENTS_GRAND = { 0.04, 0.32, 0.58 }
Revelation.FREMISSEMENT = 4 -- degrés de frémissement de la silhouette à la fin du suspense

-- Silhouette : elle part de SILHOUETTE_DEPART × sa taille finale et grandit avec le compteur. Sa taille finale est la
-- taille de l'animal × (1 + GROSSISSEMENT × log10(N) / DECADES_MAX) : un N énorme donne un animal énorme.
Revelation.SILHOUETTE_DEPART = 0.3
Revelation.GROSSISSEMENT = 1.2
Revelation.DECADES_MAX = 18
Revelation.SILHOUETTE = "000000" -- couleur de la silhouette ; son contour est de la couleur de la rareté
Revelation.POULS = 0.12 -- la silhouette gonfle de cette part à chaque puissance de 10 franchie, puis retombe

-- Paliers de spectacle selon log10(N) final
Revelation.PALIER_RAYONS = 4 -- rayons derrière la silhouette
Revelation.PALIER_SOL = 6 -- le sol tremble et fume à chaque palier
Revelation.PALIER_GRAND = 9 -- musique baissée, image assombrie, fanfare, bannière d'annonce

-- Caméra pendant le compteur : contre-plongée qui tourne autour de la silhouette et recule à mesure qu'elle grandit.
-- Cadrage : la silhouette occupe CADRE_DEPART puis CADRE_FIN de la hauteur de l'écran (plus CADRE_SUSPENSE pendant
-- le suspense), centrée à CADRE_CENTRE de la hauteur (0 : haut ; le « 1 in N » est à 0,3) : elle reste sous le texte.
Revelation.CADRE_DEPART = 0.16
Revelation.CADRE_FIN = 0.34
Revelation.CADRE_SUSPENSE = 0.03
Revelation.CADRE_CENTRE = 0.66
-- Après l'apparition, la caméra dézoome (vitesse DEZOOM) et l'animal descend sous le nom (titre à 0,3, nom à 0,41) ;
-- au dernier plan encore plus, pour laisser au-dessus de lui son revenu et « Clique pour continuer »
Revelation.CADRE_APPARITION = 0.24
Revelation.CADRE_CENTRE_APPARITION = 0.7
Revelation.CADRE_DERNIER = 0.2
Revelation.CADRE_CENTRE_DERNIER = 0.76
Revelation.DEZOOM = 5
Revelation.ORBITE = 35 -- degrés parcourus autour de l'animal pendant le compteur (finit de face ; moins près d'un mur)
Revelation.CONTRE_PLONGEE = 0.15 -- hauteur de la caméra en part de la hauteur de l'animal (bas : il domine)
Revelation.FOV_DEPART = 70
Revelation.FOV_TENSION = 56 -- le champ se resserre pendant le compteur
Revelation.FOV_SUSPENSE = 5 -- puis encore de ces degrés pendant le suspense
Revelation.FOV_COUP = 80 -- coup de champ à l'apparition, qui retombe à FOV
Revelation.FOV = 62
Revelation.VIGNETTE = 0.55 -- opacité des bords de l'écran teintés de la couleur de la rareté

Revelation.APPARITION = 0.6 -- s : la silhouette se colore, l'animal bondit
Revelation.APRES_APPARITION = 0.9 -- s : on regarde l'animal avant le dernier plan

-- Dernier plan : l'animal, son revenu au-dessus de la tête, jusqu'à un clic ou ATTENTE_FIN secondes
Revelation.ATTENTE_FIN = 4
Revelation.CLIC_DELAI = 0.3 -- s avant qu'un clic compte (pas de départ par un clic de trop)
Revelation.BALANCE_FIN = 12 -- degrés : l'animal se dandine
Revelation.MUSIQUE_BAISSEE = 0.25 -- part du volume du groupe Musique pendant les grands N

-- Le bouton « Passer » ne s'affiche que si le joueur a déjà eu exactement cet animal (même mutation, même taille),
-- après ce délai (s) ; il saute toute la révélation
Revelation.PASSER_DELAI = 0.3

-- Durée la plus longue possible : le serveur attend au moins autant avant de ramener le joueur au spawn
function Revelation.dureeMax(): number
	return Revelation.COMPTE_MAX
		+ Revelation.SUSPENSE_MAX
		+ Revelation.APPARITION
		+ Revelation.APRES_APPARITION
		+ 1
		+ Revelation.ATTENTE_FIN
end

return Revelation
