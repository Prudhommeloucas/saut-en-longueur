-- Caméra : champ de vision et vues du saut.
return {
	FOV_BASE = 70,

	-- Saut (T-303) : décalages depuis le joueur. Le couloir part vers +X : X = devant, Y = haut, Z = droite.
	SAUT_ARRIERE = Vector3.new(-10, 3.5, 3), -- vue fixe pendant la jauge (le joueur à gauche de la jauge)
	SAUT_AVANT = Vector3.new(7, -1.2, 0), -- fin de l'élan : devant, en bas, levée vers la tête
	SAUT_POURSUITE = Vector3.new(-18, 8, 5), -- pendant le vol
	SAUT_VERS_POURSUITE = 0.9, -- s pour passer de la vue avant à la poursuite après le décollage
	SAUT_FOV_VOL = 85,
}
