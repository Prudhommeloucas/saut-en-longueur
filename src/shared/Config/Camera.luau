-- Caméra : champ de vision et vues du saut.
return {
	FOV_BASE = 70,

	-- Saut (T-303) : décalages depuis le joueur. Le couloir part vers +X : X = devant, Y = haut, Z = droite.
	SAUT_ARRIERE = Vector3.new(-10, 3.5, 3), -- vue fixe pendant la jauge (le joueur à gauche de la jauge)
	SAUT_AVANT = Vector3.new(7, -1.2, 0), -- fin de l'élan : devant, en bas, levée vers la tête
	-- Vol (anneaux, D-40) : derrière l'arc, pour voir les anneaux arriver et viser ; suit un peu l'écart du joueur
	SAUT_CHASSE = Vector3.new(-20, 6, 0), -- depuis le point de l'arc (sans l'écart du joueur)
	SAUT_CHASSE_VISEE = 30, -- studs devant le point de l'arc où elle regarde
	SAUT_CHASSE_SUIVI = 0.25, -- part de l'écart du joueur que la caméra suit (le regard en suit le double)
	SAUT_CHASSE_RECUL = 0.6, -- recul de plus au passage d'un anneau (part de la distance de poursuite), qui retombe
	SAUT_FOV_BOOST = 24, -- coup de champ au passage d'un anneau
	SAUT_RECEPTION = Vector3.new(30, 3, 13), -- fin du vol : devant le joueur (au plus jusqu'au point d'arrivée), en bas
	SAUT_ORBITE_FIN = Vector3.new(-5, 3.5, 11), -- au sol, la caméra tourne jusque-là autour du joueur
	SAUT_FOV_CHARGE = 66, -- la caméra serre un peu pendant la charge
	SAUT_FOV_RALENTI = 60, -- et un peu plus pendant le ralenti d'avant le décollage
	SAUT_RAPPROCHE_RALENTI = 0.1, -- part de la distance que la caméra gagne vers le joueur pendant le ralenti
	SAUT_FOV_IMPULSION = 105, -- coup de champ au décollage
	SAUT_FOV_VOL = 88,
	SAUT_FOV_SOMMET = 76, -- au ralenti
	SAUT_FOV_ATTERRISSAGE = 62,

	-- Squats (T-302) : caméra fixe, dans le repère de la machine (X = droite du joueur, Y = haut, −Z = devant lui)
	SQUAT_POSITION = Vector3.new(7, 6, -14), -- devant la machine, de trois quarts, un peu au-dessus
	SQUAT_CIBLE = Vector3.new(0, 3.5, 0), -- vers le haut du corps du joueur
	SQUAT_TRANSITION = 0.6, -- s pour aller se fixer
}
