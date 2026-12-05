-- Révélation de la capture (T-404) : durées, couleurs et placement de la mise en scène jouée entre l'atterrissage et
-- le fondu du retour. Voir Conception/Animaux.md (« La révélation ») et la planche Claude Design de T-404.
local Revelation = {}

-- Raretés (attribut Rarete des modèles), dans l'ordre de Config/Index.RARETES : attente = durée du faisceau (s)
Revelation.RARETES = {
	Commun = { indice = 1, attente = 0.6 },
	PeuCommun = { indice = 2, attente = 0.8 },
	Rare = { indice = 3, attente = 1.0 },
	Epique = { indice = 4, attente = 1.3 },
	Legendaire = { indice = 5, attente = 1.6 },
	Mythique = { indice = 6, attente = 2.0 },
	Secret = { indice = 7, attente = 2.5 },
}

-- Le faisceau du secret passe par ces couleurs (celles de son effet de rareté)
Revelation.COULEURS_SECRET = { "3FE0FF", "9B5CFF", "FF4F8B" }

Revelation.APPARITION = 0.5 -- s : l'animal sort du faisceau en rebondissant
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

Revelation.FIN = 0.6 -- s : l'animal rapetisse et file vers le joueur (vers le sac à dos)
Revelation.PASSER_FIN = 0.35 -- s : fin plus courte quand le joueur passe la révélation

-- Le bouton « Passer » ne s'affiche que si l'animal est déjà dans l'index du joueur, après ce délai (s)
Revelation.PASSER_DELAI = 0.3

-- Placement : l'animal se pose à côté du joueur, sur le côté du couloir (studs, mesurés pour un animal de taille 1 ;
-- multipliés par l'échelle de l'animal), et la caméra les regarde de face
Revelation.ECART = 7
Revelation.CAMERA_RECUL = 15
Revelation.CAMERA_HAUTEUR = 5
Revelation.CAMERA_PRES = 0.6 -- part du recul gardée quand la caméra se rapproche (moyenne et grande)
Revelation.FOV = 60

-- Durée la plus longue possible (secret avec une grande mutation) : le serveur attend au moins autant avant de
-- ramener le joueur au spawn
function Revelation.dureeMax(): number
	return Revelation.RARETES.Secret.attente
		+ Revelation.APPARITION
		+ Revelation.APRES_APPARITION
		+ Revelation.DEUXIEME_TEMPS.grande
		+ Revelation.FIN
end

return Revelation
