-- Révélation de la capture (T-404) : durées, couleurs et placement de la mise en scène jouée entre l'atterrissage et
-- le fondu du retour. Voir Conception/Animaux.md (« La révélation ») et la planche Claude Design de T-404.
local Revelation = {}

-- Raretés (attribut Rarete des modèles), dans l'ordre de Config/Index.RARETES : approche = durée de la marche de
-- l'animal vers le joueur, vue par ses yeux (s)
Revelation.RARETES = {
	Commun = { indice = 1, approche = 4.2 },
	PeuCommun = { indice = 2, approche = 4.6 },
	Rare = { indice = 3, approche = 5.0 },
	Epique = { indice = 4, approche = 5.6 },
	Legendaire = { indice = 5, approche = 6.2 },
	Mythique = { indice = 6, approche = 7.0 },
	Secret = { indice = 7, approche = 8.0 },
}

-- La vignette du secret passe par ces couleurs (celles de son effet de rareté)
Revelation.COULEURS_SECRET = { "3FE0FF", "9B5CFF", "FF4F8B" }

-- Approche vue par les yeux de l'animal (caméra à la hauteur de ses Parts « Oeil »)
Revelation.APPROCHE_DEPART = 22 -- studs entre le joueur et l'animal au début (plus pour les très grands animaux)
Revelation.APPROCHE_ARRET = 2.5 -- studs entre l'avant de l'animal et le joueur à l'arrivée
Revelation.PAS = 1.0 -- pas par seconde d'un animal d'échelle 1 (÷ racine de l'échelle : les grands marchent lentement)
-- Démarche de bête : la tête, basse, plonge à chaque pas et se balance ; l'animal avance par à-coups
Revelation.BALANCEMENT = 0.14 -- plongée et balancement de la caméra à chaque pas, en part de la hauteur des yeux
Revelation.TETE_BASSE = 0.12 -- part de la hauteur des yeux dont la tête est baissée (bête qui guette)
Revelation.ROULIS = 5 -- degrés : la caméra penche d'un côté puis de l'autre au rythme des pas
Revelation.LACET = 4 -- degrés : la tête se tourne d'un côté puis de l'autre
Revelation.PLONGEE = 5 -- degrés : la tête pique vers le sol quand une patte frappe
Revelation.ELAN = 0.6 -- à-coups : la vitesse varie de 1 − ELAN à 1 + ELAN dans chaque pas
Revelation.SECHERESSE = 0.12 -- gauche-droite sec : 1 = balancier doux, près de 0 = bascule d'un coup à chaque pas
Revelation.PAS_LOURD = 2 -- échelle à partir de laquelle chaque pas soulève de la poussière
Revelation.SECOUSSE_PAS = 0.12 -- force de la secousse d'un pas, par unité d'échelle (au plus 1)
Revelation.FOV_POV = 72
Revelation.VIGNETTE = 0.55 -- opacité des bords de l'écran teintés de la couleur de la rareté (moins après la coupe)
Revelation.VIGNETTE_BAT = 0.3 -- mutation rare : opacité de la vignette entre deux battements (0,9 à chaque pas)

-- Compteur « 1 in N » des mutations rares (ampleur moyenne ou grande) pendant l'approche. N = mutation × rareté ×
-- taille. Ce n'est PAS une vraie probabilité : des nombres énormes pour le spectacle (demande de KHALDI).
Revelation.CHANCE_MUTATION = {
	Cristal = 25000,
	Emeraude = 150000,
	Flamme = 1000000,
	Foudre = 50000000,
	Diamant = 1000000000,
	Galaxie = 75000000000,
}
Revelation.CHANCE_RARETE =
	{ Commun = 1, PeuCommun = 3, Rare = 10, Epique = 50, Legendaire = 300, Mythique = 2500, Secret = 100000 }
Revelation.CHANCE_TAILLE = { Grand = 2, Enorme = 8, Geant = 40, Colossal = 500, Titan = 10000 }
-- shortcut: texte gardé ici car Config/Textes est réservé (« Sac à dos et cage ») ; le déplacer dans Textes ensuite
Revelation.TEXTE_CHANCE = "1 in %s"

-- Le joueur a peur pendant l'approche : pose (Posture, degrés), tremblement (degrés), visage. VISAGE_PEUR : valeurs
-- des FaceControls des têtes dynamiques ; les têtes classiques reçoivent un visage dessiné (contrôleur Revelation).
Revelation.POSE_PEUR = {
	bassin = 6,
	buste = 12,
	tete = 6,
	hanche = 14,
	ecartJambe = 6,
	genou = -24,
	talon = 0,
	epaule = 100,
	ecartBras = 14,
	coude = 75,
	poignet = -15,
}
Revelation.TREMBLEMENT = 1.5
Revelation.VISAGE_PEUR = {
	JawDrop = 0.6,
	LeftEyeUpperLidRaiser = 1,
	RightEyeUpperLidRaiser = 1,
	LeftInnerBrowRaiser = 1,
	RightInnerBrowRaiser = 1,
	LeftOuterBrowRaiser = 0.4,
	RightOuterBrowRaiser = 0.4,
	LeftLipStretcher = 0.8,
	RightLipStretcher = 0.8,
	LeftLowerLipDepressor = 1,
	RightLowerLipDepressor = 1,
	LeftLipCornerPuller = 0, -- retire le sourire de l'animation d'humeur
	RightLipCornerPuller = 0,
}

Revelation.APPARITION = 0.7 -- s : après la coupe, l'animal bondit devant le joueur
Revelation.APRES_APPARITION = 1.2 -- s : on regarde l'animal et la carte avant le deuxième temps (ou la fin)

-- Deuxième temps, selon l'ampleur la plus forte de la mutation et de la taille (champ revelation de leurs configs ;
-- un secret est toujours « grande »)
Revelation.DEUXIEME_TEMPS = {
	petite = 0.5,
	moyenne = 1.6, -- dont un tour complet de l'animal (TOUR)
	grande = 2.8,
}
Revelation.TOUR = 1.2 -- s : tour de l'animal sur lui-même (moyenne et grande)
Revelation.RALENTI = 0.35 -- vitesse des effets pendant le ralenti de la grande ampleur
Revelation.ASSOMBRI = 0.55 -- opacité des bords de l'écran pendant la grande ampleur
Revelation.MUSIQUE_BAISSEE = 0.25 -- part du volume du groupe Musique pendant la grande ampleur

-- Dernier plan : l'animal seul, son revenu au-dessus de la tête, jusqu'à un clic ou ATTENTE_FIN secondes
Revelation.ATTENTE_FIN = 7
Revelation.CLIC_DELAI = 0.4 -- s avant qu'un clic compte (pas de départ par un clic de trop)
Revelation.CAMERA_FIN = 1.9 -- recul de la caméra, en hauteurs de l'animal avec ses étiquettes (14 studs au moins)
Revelation.BALANCE_FIN = 12 -- degrés : l'animal se dandine

-- Le bouton « Passer » ne s'affiche que si le joueur a déjà eu exactement cet animal (même mutation, même taille),
-- après ce délai (s) ; il saute toute la révélation
Revelation.PASSER_DELAI = 0.3

-- Après la coupe, la caméra filme l'animal de face (CAMERA_FIN) ; elle se rapproche pendant le deuxième temps
Revelation.CAMERA_PRES = 0.6 -- part du recul gardée quand la caméra se rapproche (moyenne et grande)
Revelation.FOV = 60

-- Durée la plus longue possible (secret avec une grande mutation) : le serveur attend au moins autant avant de
-- ramener le joueur au spawn
function Revelation.dureeMax(): number
	return Revelation.RARETES.Secret.approche
		+ Revelation.APPARITION
		+ Revelation.APRES_APPARITION
		+ Revelation.DEUXIEME_TEMPS.grande
		+ 1 -- passage au dernier plan
		+ Revelation.ATTENTE_FIN
end

return Revelation
