-- Révélation de la capture (T-404) : durées, couleurs et placement de la mise en scène jouée entre l'atterrissage et
-- le fondu du retour. Voir Conception/Animaux.md (« La révélation ») et la planche Claude Design de T-404.
local Revelation = {}

-- Raretés (attribut Rarete des modèles), dans l'ordre de Config/Index.RARETES : approche = durée de la marche de
-- l'animal vers le joueur, vue par ses yeux (s)
Revelation.RARETES = {
	Commun = { indice = 1, approche = 1.6 },
	PeuCommun = { indice = 2, approche = 1.8 },
	Rare = { indice = 3, approche = 2.0 },
	Epique = { indice = 4, approche = 2.3 },
	Legendaire = { indice = 5, approche = 2.6 },
	Mythique = { indice = 6, approche = 3.0 },
	Secret = { indice = 7, approche = 3.5 },
}

-- La vignette du secret passe par ces couleurs (celles de son effet de rareté)
Revelation.COULEURS_SECRET = { "3FE0FF", "9B5CFF", "FF4F8B" }

-- Approche vue par les yeux de l'animal (caméra à la hauteur de ses Parts « Oeil »)
Revelation.APPROCHE_DEPART = 22 -- studs entre le joueur et l'animal au début (plus pour les très grands animaux)
Revelation.APPROCHE_ARRET = 2.5 -- studs entre l'avant de l'animal et le joueur à l'arrivée
Revelation.PAS = 2.2 -- pas par seconde d'un animal d'échelle 1 (÷ racine de l'échelle : les grands marchent lentement)
Revelation.BALANCEMENT = 0.08 -- balancement de la caméra à chaque pas, en part de la hauteur des yeux
Revelation.ROULIS = 3 -- degrés : la caméra penche d'un côté puis de l'autre au rythme des pas
Revelation.PAS_LOURD = 2 -- échelle à partir de laquelle chaque pas secoue l'image et soulève de la poussière
Revelation.SECOUSSE_PAS = 0.12 -- force de la secousse d'un pas lourd, par unité d'échelle (au plus 1)
Revelation.FOV_POV = 72
Revelation.VIGNETTE = 0.55 -- opacité des bords de l'écran teintés de la couleur de la rareté (moins après la coupe)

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

Revelation.APPARITION = 0.5 -- s : après la coupe, l'animal bondit devant le joueur
Revelation.APRES_APPARITION = 0.6 -- s : on regarde l'animal et la carte avant le deuxième temps (ou la fin)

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

Revelation.FIN = 0.6 -- s : le joueur récupère l'animal, qui rapetisse et file vers lui
Revelation.PASSER_FIN = 0.35 -- s : fin plus courte quand le joueur passe la révélation

-- Le bouton « Passer » ne s'affiche que si l'animal est déjà dans l'index du joueur, après ce délai (s)
Revelation.PASSER_DELAI = 0.3

-- Plan après la coupe : la caméra filme le joueur et l'animal de côté (studs, pour un animal de taille 1, agrandis
-- avec lui), un peu du côté de l'animal (CAMERA_BIAIS) pour voir sa face
Revelation.CAMERA_RECUL = 15
Revelation.CAMERA_HAUTEUR = 5
Revelation.CAMERA_PRES = 0.6 -- part du recul gardée quand la caméra se rapproche (moyenne et grande)
Revelation.CAMERA_BIAIS = 0.4
Revelation.FOV = 60

-- Durée la plus longue possible (secret avec une grande mutation) : le serveur attend au moins autant avant de
-- ramener le joueur au spawn
function Revelation.dureeMax(): number
	return Revelation.RARETES.Secret.approche
		+ Revelation.APPARITION
		+ Revelation.APRES_APPARITION
		+ Revelation.DEUXIEME_TEMPS.grande
		+ Revelation.FIN
end

return Revelation
