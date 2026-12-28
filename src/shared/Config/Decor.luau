-- Décor animé (tag « DecorAnime ») : distance d'animation et valeurs par défaut de chaque type.
-- Les attributs posés sur l'objet dans Studio remplacent ces valeurs (voir la note Contrats).
local Decor = {}

-- Au-delà de cette distance de la caméra (studs), l'objet reste immobile
Decor.DISTANCE = 300

-- Vitesse : degrés par seconde pour Rotation, allers-retours par seconde pour les autres types.
-- Amplitude : studs pour Flottement, degrés pour Balancement, part de la taille pour Pulsation (0,05 = ±5 %).
-- AxeRotation : axe dans le repère du pivot de l'objet (pour Navette : direction du trajet).
-- Navette : l'objet va de -Amplitude à +Amplitude studs le long de AxeRotation, à vitesse constante, puis repart
-- du début (Vitesse = trajets par seconde). Cacher les deux bouts du trajet (tunnel, bâtiment) : le retour est instantané.
Decor.TYPES = {
	Rotation = { Vitesse = 30, AxeRotation = Vector3.new(0, 1, 0) },
	Flottement = { Vitesse = 0.4, Amplitude = 1 },
	Balancement = { Vitesse = 0.5, Amplitude = 8, AxeRotation = Vector3.new(0, 0, 1) },
	Pulsation = { Vitesse = 1, Amplitude = 0.05 },
	-- Mouvements du spawn et des surprises en vol (H-053, H-054). Periode : secondes entre deux départs ; Duree : secondes
	-- du mouvement. Phase (facultatif, 0 à 1) : même décalage pour les objets qui doivent bouger ensemble.
	-- Saut : bond de Hauteur studs, qui avance de Amplitude studs devant l'objet ; au repos, il reste à son départ.
	Saut = { Periode = 5, Duree = 1.4, Hauteur = 8, Amplitude = 0 },
	-- Decollage : monte de Hauteur studs de plus en plus vite, puis revient d'un coup à son départ.
	Decollage = { Periode = 9, Duree = 4, Hauteur = 300 },
	-- Clignement : une Part (œil) s'aplatit et se rouvre.
	Clignement = { Periode = 4, Duree = 0.3 },
	-- Papillon : Model Corps (PrimaryPart), AileG et AileD ; vole en rond (Amplitude : rayon ; Vitesse : tours par
	-- seconde) en battant des ailes.
	Papillon = { Vitesse = 0.12, Amplitude = 4 },
	Navette = { Vitesse = 0.05, Amplitude = 100, AxeRotation = Vector3.new(0, 0, 1) },
}

return Decor
