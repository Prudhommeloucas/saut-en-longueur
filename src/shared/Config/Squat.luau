-- Squat (T-104, refait pour 20 zones par T-106, rééquilibré le 2026-12-09 ; utilisé par T-302) : sueur, niveaux, puissance, cage à squat et
-- pastilles. Voir Conception/Entraînement.md et Conception/Progression.md. Valeurs tirées de
-- outils/equilibrage/progression.py : si on en change une, relancer le modèle et mettre la note à jour.
local Squat = {}

-- Répétitions automatiques : une toutes les INTERVALLE secondes, même sans rien toucher
Squat.INTERVALLE = 0.5

-- Puissance : PUISSANCE_DEPART au niveau 1, puis + PUISSANCE_PAR_NIVEAU à chaque niveau, quel que soit le niveau.
-- 1 point de puissance = STUDS_PAR_PUISSANCE mètre de saut : une sous-zone (60 m) demande 120 niveaux, la dernière
-- (20-3) le niveau 7 041.
Squat.PUISSANCE_DEPART = 40
Squat.PUISSANCE_PAR_NIVEAU = 1
Squat.STUDS_PAR_PUISSANCE = 0.5
Squat.METRES_SOUS_ZONE = 60 -- 1 m = 1 stud en zone 1, plus ensuite : les sous-zones s'allongent (H-020)

-- Bouton de test « Force » (en Studio seulement, contrôleur Triche) : niveaux de squat donnés à chaque clic
Squat.TRICHE_NIVEAUX = 1000

-- Sueur à remplir pour passer du niveau n au niveau n + 1 : SUEUR_NIVEAU_1 × CROISSANCE_NIVEAU ^ (n − 1)
-- (chaque niveau demande 0,579 % de sueur de plus que le précédent : 2^(1/120), une sous-zone de 120 niveaux demande
-- deux fois plus de sueur que la précédente, autant que la cage suivante en donne ; équilibrage du 2026-12-09).
-- 4,5 au lieu de 6 depuis T-308 (2026-12-15, D-58) : en jeu réel, le squat allait moins vite que prévu.
Squat.SUEUR_NIVEAU_1 = 4.5
Squat.CROISSANCE_NIVEAU = 1.00579

-- Cage à squat : 60 niveaux (un par sous-zone). Chaque niveau double la sueur par répétition.
-- Prix du niveau c (c ≥ 2) : PRIX_CAGE_2 × CROISSANCE_PRIX_CAGE ^ (c − 2) × remise(c), arrondi à deux chiffres
-- (T-610, 2026-12-10 : fin du couloir en 5 à 6 h, 25 premières minutes sans blocage ; × 2,95 au lieu de × 3 depuis
-- T-308, 2026-12-15, D-58, mesuré avec un joueur automatique).
-- La charge posée sur la barre change à chaque niveau (Squat.charge), la machine tous les trois niveaux (matiere).
Squat.MULTIPLICATEUR_CAGE = 2
Squat.PRIX_CAGE_2 = 50
Squat.CROISSANCE_PRIX_CAGE = 2.95
-- Remise du début (T-610) sur les prix de la cage et des chaussures (et de l'enclos, avec ses propres bornes) :
-- × REMISE_DEPART au niveau 2, × REMISE au niveau REPRISE (fin de la zone 6, vers 25 min de jeu), entre les deux en
-- progression géométrique ; puis la remise s'efface jusqu'au niveau FIN_REMISE (zone 12), où les prix sont pleins.
Squat.REMISE_DEPART = 0.12
Squat.REMISE = 0.1
Squat.REPRISE = 18
Squat.FIN_REMISE = 34

Squat.CAGES = {
	{ id = "Simple1", nom = "Bois, 2 disques", matiere = "Bois" },
	{ id = "Simple2", nom = "Bois, 4 disques", matiere = "Bois" },
	{ id = "Simple3", nom = "Bois, 6 disques", matiere = "Bois" },
	{ id = "Fer1", nom = "Fer, 2 disques", matiere = "Fer" },
	{ id = "Fer2", nom = "Fer, 4 disques", matiere = "Fer" },
	{ id = "Fer3", nom = "Fer, 6 disques", matiere = "Fer" },
	{ id = "Or1", nom = "Or, 2 disques", matiere = "Or" },
	{ id = "Or2", nom = "Or, 4 disques", matiere = "Or" },
	{ id = "Or3", nom = "Or, 6 disques", matiere = "Or" },
	{ id = "Foret1", nom = "Forêt, 2 disques", matiere = "Forêt" },
	{ id = "Foret2", nom = "Forêt, 4 disques", matiere = "Forêt" },
	{ id = "Foret3", nom = "Forêt, 6 disques", matiere = "Forêt" },
	{ id = "Recif1", nom = "Récif, 2 disques", matiere = "Récif" },
	{ id = "Recif2", nom = "Récif, 4 disques", matiere = "Récif" },
	{ id = "Recif3", nom = "Récif, 6 disques", matiere = "Récif" },
	{ id = "Glace1", nom = "Glace, 2 disques", matiere = "Glace" },
	{ id = "Glace2", nom = "Glace, 4 disques", matiere = "Glace" },
	{ id = "Glace3", nom = "Glace, 6 disques", matiere = "Glace" },
	{ id = "Diamant1", nom = "Diamant, 2 disques", matiere = "Diamant" },
	{ id = "Diamant2", nom = "Diamant, 4 disques", matiere = "Diamant" },
	{ id = "Diamant3", nom = "Diamant, 6 disques", matiere = "Diamant" },
	{ id = "Mecanique1", nom = "Mécanique, 2 disques", matiere = "Mécanique" },
	{ id = "Mecanique2", nom = "Mécanique, 4 disques", matiere = "Mécanique" },
	{ id = "Mecanique3", nom = "Mécanique, 6 disques", matiere = "Mécanique" },
	{ id = "Rubis1", nom = "Rubis, 2 disques", matiere = "Rubis" },
	{ id = "Rubis2", nom = "Rubis, 4 disques", matiere = "Rubis" },
	{ id = "Rubis3", nom = "Rubis, 6 disques", matiere = "Rubis" },
	{ id = "Sakura1", nom = "Sakura, 2 disques", matiere = "Sakura" },
	{ id = "Sakura2", nom = "Sakura, 4 disques", matiere = "Sakura" },
	{ id = "Sakura3", nom = "Sakura, 6 disques", matiere = "Sakura" },
	{ id = "Emeraude1", nom = "Émeraude, 2 disques", matiere = "Émeraude" },
	{ id = "Emeraude2", nom = "Émeraude, 4 disques", matiere = "Émeraude" },
	{ id = "Emeraude3", nom = "Émeraude, 6 disques", matiere = "Émeraude" },
	{ id = "Bonbon1", nom = "Bonbon, 2 disques", matiere = "Bonbon" },
	{ id = "Bonbon2", nom = "Bonbon, 4 disques", matiere = "Bonbon" },
	{ id = "Bonbon3", nom = "Bonbon, 6 disques", matiere = "Bonbon" },
	{ id = "Saphir1", nom = "Saphir, 2 disques", matiere = "Saphir" },
	{ id = "Saphir2", nom = "Saphir, 4 disques", matiere = "Saphir" },
	{ id = "Saphir3", nom = "Saphir, 6 disques", matiere = "Saphir" },
	{ id = "Obsidienne1", nom = "Obsidienne, 2 disques", matiere = "Obsidienne" },
	{ id = "Obsidienne2", nom = "Obsidienne, 4 disques", matiere = "Obsidienne" },
	{ id = "Obsidienne3", nom = "Obsidienne, 6 disques", matiere = "Obsidienne" },
	{ id = "Lave1", nom = "Lave, 2 disques", matiere = "Lave" },
	{ id = "Lave2", nom = "Lave, 4 disques", matiere = "Lave" },
	{ id = "Lave3", nom = "Lave, 6 disques", matiere = "Lave" },
	{ id = "Foudre1", nom = "Foudre, 2 disques", matiere = "Foudre" },
	{ id = "Foudre2", nom = "Foudre, 4 disques", matiere = "Foudre" },
	{ id = "Foudre3", nom = "Foudre, 6 disques", matiere = "Foudre" },
	{ id = "Neon1", nom = "Néon, 2 disques", matiere = "Néon" },
	{ id = "Neon2", nom = "Néon, 4 disques", matiere = "Néon" },
	{ id = "Neon3", nom = "Néon, 6 disques", matiere = "Néon" },
	{ id = "ArcEnCiel1", nom = "Arc-en-ciel, 2 disques", matiere = "Arc-en-ciel" },
	{ id = "ArcEnCiel2", nom = "Arc-en-ciel, 4 disques", matiere = "Arc-en-ciel" },
	{ id = "ArcEnCiel3", nom = "Arc-en-ciel, 6 disques", matiere = "Arc-en-ciel" },
	{ id = "Cosmique1", nom = "Cosmique, 2 disques", matiere = "Cosmique" },
	{ id = "Cosmique2", nom = "Cosmique, 4 disques", matiere = "Cosmique" },
	{ id = "Cosmique3", nom = "Cosmique, 6 disques", matiere = "Cosmique" },
	{ id = "Galaxie1", nom = "Galaxie, 2 disques", matiere = "Galaxie" },
	{ id = "Galaxie2", nom = "Galaxie, 4 disques", matiere = "Galaxie" },
	{ id = "Galaxie3", nom = "Galaxie, 6 disques", matiere = "Galaxie" },
}

-- Machine posée au poste de squat : celle de la matière de la cage (CAGES[c].matiere), une matière tous les trois
-- niveaux (vingt machines). Noms des modèles de ServerStorage.MachinesSquat.
Squat.MACHINES = {
	Bois = "Simple",
	Fer = "Fer",
	Or = "Or",
	["Forêt"] = "Foret",
	["Récif"] = "Recif",
	Glace = "Glace",
	Diamant = "Diamant",
	["Mécanique"] = "Mecanique",
	Rubis = "Rubis",
	Sakura = "Sakura",
	["Émeraude"] = "Emeraude",
	Bonbon = "Bonbon",
	Saphir = "Saphir",
	Obsidienne = "Obsidienne",
	Lave = "Lave",
	Foudre = "Foudre",
	["Néon"] = "Neon",
	["Arc-en-ciel"] = "ArcEnCiel",
	Cosmique = "Cosmique",
	Galaxie = "Galaxie",
}
Squat.DELAI_ACHAT_CAGE = 0.5 -- secondes entre deux achats de cage d'un même joueur

function Squat.machine(c: number): string
	return Squat.MACHINES[Squat.CAGES[math.clamp(c, 1, #Squat.CAGES)].matiere]
end

-- Charge posée sur la barre (ReplicatedStorage.Assets.Charges) : Charge1, Charge2, Charge3 selon le niveau dans la
-- machine (2, 4 puis 6 disques de chaque côté, D-48)
function Squat.charge(c: number): string
	return "Charge" .. ((math.clamp(c, 1, #Squat.CAGES) - 1) % 3 + 1)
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

-- Distance du saut (mètres) pour une puissance donnée. Une sous-zone vaut toujours METRES_SOUS_ZONE mètres, même si
-- elle est plus longue en studs sur la map (Util/Map.atterrissage) : agrandir une zone ne change pas la progression.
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
