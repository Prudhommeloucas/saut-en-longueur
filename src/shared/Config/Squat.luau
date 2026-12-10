-- Squat (T-104, refait pour 20 zones par T-106, rééquilibré le 2026-12-09 ; utilisé par T-302) : sueur, niveaux, puissance, cage à squat et
-- pastilles. Voir Conception/Entraînement.md et Conception/Progression.md. Valeurs tirées de
-- outils/equilibrage/progression.py : si on en change une, relancer le modèle et mettre la note à jour.
local Squat = {}

-- Répétitions automatiques : une toutes les INTERVALLE secondes, même sans rien toucher
Squat.INTERVALLE = 0.5

-- Puissance : PUISSANCE_DEPART au niveau 1, puis + PUISSANCE_PAR_NIVEAU à chaque niveau, quel que soit le niveau.
-- 1 point de puissance = STUDS_PAR_PUISSANCE stud de saut : une sous-zone (60 studs) demande 120 niveaux, la dernière
-- (20-3) le niveau 7 041.
Squat.PUISSANCE_DEPART = 40
Squat.PUISSANCE_PAR_NIVEAU = 1
Squat.STUDS_PAR_PUISSANCE = 0.5

-- Bouton de test « Force » (en Studio seulement, contrôleur Triche) : niveaux de squat donnés à chaque clic
Squat.TRICHE_NIVEAUX = 1000

-- Sueur à remplir pour passer du niveau n au niveau n + 1 : SUEUR_NIVEAU_1 × CROISSANCE_NIVEAU ^ (n − 1)
-- (chaque niveau demande 0,579 % de sueur de plus que le précédent : 2^(1/120), une sous-zone de 120 niveaux demande
-- deux fois plus de sueur que la précédente, autant que la cage suivante en donne ; équilibrage du 2026-12-09)
Squat.SUEUR_NIVEAU_1 = 6
Squat.CROISSANCE_NIVEAU = 1.00579

-- Cage à squat : 60 niveaux (un par sous-zone). Chaque niveau double la sueur par répétition.
-- Prix du niveau c (c ≥ 2) : PRIX_CAGE_2 × CROISSANCE_PRIX_CAGE ^ (c − 2) × remise(c), arrondi à deux chiffres
-- (T-610, 2026-12-10 : fin du couloir en 5 à 6 h, 25 premières minutes sans blocage).
-- La charge posée sur la barre change à chaque niveau, la cage elle-même tous les cinq niveaux (matiere).
Squat.MULTIPLICATEUR_CAGE = 2
Squat.PRIX_CAGE_2 = 50
Squat.CROISSANCE_PRIX_CAGE = 3
-- Remise du début (T-610) sur les prix de la cage et des chaussures (et de l'enclos, avec ses propres bornes) :
-- × REMISE_DEPART au niveau 2, × REMISE au niveau REPRISE (fin de la zone 6, vers 25 min de jeu), entre les deux en
-- progression géométrique ; puis la remise s'efface jusqu'au niveau FIN_REMISE (zone 12), où les prix sont pleins.
Squat.REMISE_DEPART = 0.12
Squat.REMISE = 0.1
Squat.REPRISE = 18
Squat.FIN_REMISE = 34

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
	{ id = "GolemPierre", nom = "Golem de pierre", matiere = "Émeraude" },
	{ id = "Dragon", nom = "Dragon", matiere = "Émeraude" },
	{ id = "ChateauFort", nom = "Château fort", matiere = "Émeraude" },
	{ id = "Kraken", nom = "Kraken", matiere = "Émeraude" },
	{ id = "Volcan", nom = "Volcan", matiere = "Émeraude" },
	{ id = "IleFlottante", nom = "Île flottante", matiere = "Saphir" },
	{ id = "GateauGeant", nom = "Gâteau géant", matiere = "Saphir" },
	{ id = "CristalGeant", nom = "Cristal géant", matiere = "Saphir" },
	{ id = "NuageOrage", nom = "Nuage d'orage", matiere = "Saphir" },
	{ id = "ArbreMonde", nom = "Arbre-monde", matiere = "Saphir" },
	{ id = "TitanFer", nom = "Titan de fer", matiere = "Obsidienne" },
	{ id = "ColosseLave", nom = "Colosse de lave", matiere = "Obsidienne" },
	{ id = "Ville", nom = "Ville", matiere = "Obsidienne" },
	{ id = "Glacier", nom = "Glacier", matiere = "Obsidienne" },
	{ id = "Continent", nom = "Continent", matiere = "Obsidienne" },
	{ id = "Satellite", nom = "Satellite", matiere = "Lave" },
	{ id = "StationSpatiale", nom = "Station spatiale", matiere = "Lave" },
	{ id = "Asteroide", nom = "Astéroïde", matiere = "Lave" },
	{ id = "Comete", nom = "Comète", matiere = "Lave" },
	{ id = "Lune", nom = "Lune", matiere = "Lave" },
	{ id = "PlaneteRouge", nom = "Planète rouge", matiere = "Arc-en-ciel" },
	{ id = "PlaneteAnneaux", nom = "Planète à anneaux", matiere = "Arc-en-ciel" },
	{ id = "GeanteGazeuse", nom = "Géante gazeuse", matiere = "Arc-en-ciel" },
	{ id = "NaineBlanche", nom = "Naine blanche", matiere = "Arc-en-ciel" },
	{ id = "Soleil", nom = "Soleil", matiere = "Arc-en-ciel" },
	{ id = "GeanteRouge", nom = "Géante rouge", matiere = "Cosmique" },
	{ id = "EtoileNeutrons", nom = "Étoile à neutrons", matiere = "Cosmique" },
	{ id = "Pulsar", nom = "Pulsar", matiere = "Cosmique" },
	{ id = "AmasEtoiles", nom = "Amas d'étoiles", matiere = "Cosmique" },
	{ id = "Nebuleuse", nom = "Nébuleuse", matiere = "Cosmique" },
	{ id = "GalaxieSpirale", nom = "Galaxie spirale", matiere = "Galaxie" },
	{ id = "Quasar", nom = "Quasar", matiere = "Galaxie" },
	{ id = "TrouNoir", nom = "Trou noir", matiere = "Galaxie" },
	{ id = "AmasGalaxies", nom = "Amas de galaxies", matiere = "Galaxie" },
	{ id = "Univers", nom = "Univers", matiere = "Galaxie" },
}

-- Machine posée au poste de squat selon le niveau de cage : MACHINES[k] pour les cages 5k − 4 à 5k (une par matière),
-- la dernière au-delà. Noms des modèles de ServerStorage.MachinesSquat.
-- shortcut: cinq modèles pour douze matières ; à remplacer par un modèle par matière (attribut Style) avec T-409.
Squat.MACHINES = { "Simple", "Foret", "Recif", "Diamant", "Galaxie" }
Squat.DELAI_ACHAT_CAGE = 0.5 -- secondes entre deux achats de cage d'un même joueur

function Squat.machine(c: number): string
	return Squat.MACHINES[math.clamp(math.ceil(c / 5), 1, #Squat.MACHINES)]
end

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

-- Distance du saut (studs) pour une puissance donnée
function Squat.distance(puissance: number): number
	return puissance * Squat.STUDS_PAR_PUISSANCE
end

-- Sueur par répétition avec la cage de niveau c
function Squat.sueurRepetition(c: number): number
	return Squat.MULTIPLICATEUR_CAGE ^ (c - 1)
end

-- Remise du début sur le prix du niveau n (cage, paire, enclos) ; reprise et fin : bornes (par défaut celles de la cage)
function Squat.remise(n: number, reprise: number?, fin: number?): number
	local r = reprise or Squat.REPRISE
	local f = fin or Squat.FIN_REMISE
	if n <= r then
		local a = math.clamp((n - 2) / (r - 2), 0, 1)
		return Squat.REMISE_DEPART ^ (1 - a) * Squat.REMISE ^ a
	end
	return Squat.REMISE ^ math.clamp((f - n) / (f - r), 0, 1)
end

-- Prix en pièces pour passer au niveau de cage c (0 pour le niveau 1, possédé au départ)
function Squat.prixCage(c: number): number
	if c <= 1 then
		return 0
	end
	return arrondi(Squat.PRIX_CAGE_2 * Squat.CROISSANCE_PRIX_CAGE ^ (c - 2) * Squat.remise(c))
end

return Squat
