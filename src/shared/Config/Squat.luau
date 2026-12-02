-- Squat (T-104, valeurs de départ ; utilisé par T-302) : sueur, niveaux, puissance, cage à squat et pastilles.
-- Voir Conception/Entraînement.md et Conception/Progression.md. Valeurs tirées de outils/equilibrage/progression.py :
-- si on en change une, relancer le modèle et mettre la note à jour.
local Squat = {}

-- Répétitions automatiques : une toutes les INTERVALLE secondes, même sans rien toucher
Squat.INTERVALLE = 0.5

-- Puissance (1 point = 1 stud de saut) : PUISSANCE_DEPART au niveau 1, puis + PUISSANCE_PAR_NIVEAU à chaque niveau,
-- quel que soit le niveau
Squat.PUISSANCE_DEPART = 20
Squat.PUISSANCE_PAR_NIVEAU = 1

-- Sueur à remplir pour passer du niveau n au niveau n + 1 : SUEUR_NIVEAU_1 × CROISSANCE_NIVEAU ^ (n − 1)
-- (chaque niveau demande 1,5 % de sueur de plus que le précédent)
Squat.SUEUR_NIVEAU_1 = 10
Squat.CROISSANCE_NIVEAU = 1.015

-- Cage à squat : 30 niveaux (un par sous-zone). Chaque niveau double la sueur par répétition.
-- Prix du niveau c (c ≥ 2) : PRIX_CAGE_2 × CROISSANCE_PRIX_CAGE ^ (c − 2), arrondi à deux chiffres.
-- La charge posée sur la barre change à chaque niveau, la cage elle-même tous les cinq niveaux (matiere).
Squat.MULTIPLICATEUR_CAGE = 2
Squat.PRIX_CAGE_2 = 200
Squat.CROISSANCE_PRIX_CAGE = 3.3

Squat.CAGES = {
	{ id = "BarreAVide", nom = "Barre à vide", matiere = "Bois" },
	{ id = "Disques5", nom = "5 kg", matiere = "Bois" },
	{ id = "Disques10", nom = "10 kg", matiere = "Bois" },
	{ id = "Disques20", nom = "20 kg", matiere = "Bois" },
	{ id = "Disques50", nom = "50 kg", matiere = "Bois" },
	{ id = "Disques100", nom = "100 kg", matiere = "Fer" },
	{ id = "Disques200", nom = "200 kg", matiere = "Fer" },
	{ id = "PneuTracteur", nom = "Pneu de tracteur", matiere = "Fer" },
	{ id = "Enclume", nom = "Enclume", matiere = "Fer" },
	{ id = "CoffreFort", nom = "Coffre-fort", matiere = "Fer" },
	{ id = "Piano", nom = "Piano", matiere = "Or" },
	{ id = "Voiture", nom = "Voiture", matiere = "Or" },
	{ id = "Elephant", nom = "Éléphant", matiere = "Or" },
	{ id = "Camion", nom = "Camion", matiere = "Or" },
	{ id = "Bus", nom = "Bus", matiere = "Or" },
	{ id = "Baleine", nom = "Baleine", matiere = "Diamant" },
	{ id = "Locomotive", nom = "Locomotive", matiere = "Diamant" },
	{ id = "Avion", nom = "Avion", matiere = "Diamant" },
	{ id = "Fusee", nom = "Fusée", matiere = "Diamant" },
	{ id = "Paquebot", nom = "Paquebot", matiere = "Diamant" },
	{ id = "Pyramide", nom = "Pyramide", matiere = "Rubis" },
	{ id = "GratteCiel", nom = "Gratte-ciel", matiere = "Rubis" },
	{ id = "Iceberg", nom = "Iceberg", matiere = "Rubis" },
	{ id = "Montagne", nom = "Montagne", matiere = "Rubis" },
	{ id = "Meteorite", nom = "Météorite", matiere = "Rubis" },
	{ id = "Lune", nom = "Lune", matiere = "Cosmique" },
	{ id = "Planete", nom = "Planète", matiere = "Cosmique" },
	{ id = "Soleil", nom = "Soleil", matiere = "Cosmique" },
	{ id = "Nebuleuse", nom = "Nébuleuse", matiere = "Cosmique" },
	{ id = "TrouNoir", nom = "Trou noir", matiere = "Cosmique" },
}

-- Pastille (petit jeu de réflexe) : un cercle apparaît toutes les PASTILLE_MIN à PASTILLE_MAX secondes et reste
-- PASTILLE_DUREE secondes. Le toucher multiplie la vitesse des répétitions par BOOST_VITESSE pendant BOOST_DUREE
-- secondes (le boost repart de zéro, il ne s'additionne pas). Après SERIE_FEU pastilles de suite sans en rater,
-- la série passe « En feu ! » : BOOST_FEU au lieu de BOOST_VITESSE, jusqu'à la première pastille ratée.
Squat.PASTILLE_MIN = 4
Squat.PASTILLE_MAX = 6
Squat.PASTILLE_DUREE = 2
Squat.BOOST_VITESSE = 2
Squat.BOOST_FEU = 2.5
Squat.BOOST_DUREE = 2.5
Squat.SERIE_FEU = 10

local function arrondi(x: number): number
	if x < 100 then
		return math.round(x)
	end
	local e = 10 ^ (math.floor(math.log10(x)) - 1)
	return math.round(x / e) * e
end

-- Sueur pour passer du niveau n au niveau n + 1
function Squat.sueurNiveau(n: number): number
	return Squat.SUEUR_NIVEAU_1 * Squat.CROISSANCE_NIVEAU ^ (n - 1)
end

-- Puissance maximale au niveau n
function Squat.puissance(n: number): number
	return Squat.PUISSANCE_DEPART + Squat.PUISSANCE_PAR_NIVEAU * (n - 1)
end

-- Sueur par répétition avec la cage de niveau c
function Squat.sueurRepetition(c: number): number
	return Squat.MULTIPLICATEUR_CAGE ^ (c - 1)
end

-- Prix en pièces pour passer au niveau de cage c (0 pour le niveau 1, possédé au départ)
function Squat.prixCage(c: number): number
	if c <= 1 then
		return 0
	end
	return arrondi(Squat.PRIX_CAGE_2 * Squat.CROISSANCE_PRIX_CAGE ^ (c - 2))
end

return Squat
