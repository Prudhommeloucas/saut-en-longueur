-- Caméra : champ de vision et vues du saut.
return {
	FOV_BASE = 70,

	-- Saut (T-303) : décalages depuis le joueur. Le couloir part vers +X : X = devant, Y = haut, Z = droite.
	SAUT_ARRIERE = Vector3.new(-10, 3.5, 3), -- vue fixe pendant la jauge (le joueur à gauche de la jauge)
	-- Charge et décollage (H-044), en un seul plan : elle part de derrière le joueur, descend au ras du sol en tournant,
	-- s'approche en ouvrant le champ pendant la tension, monte avec lui, le regarde du dessus au ralenti avec le cratère
	-- derrière, puis bascule dans son dos. Repère des pieds du joueur : X à droite, Y en haut, Z négatif devant.
	-- { s depuis le clic, position X, Y, Z, point regardé X, Y, Z, part du déplacement du joueur suivie par la position,
	--   par le regard, champ, roulis en degrés } ; après 1,9 s, temps d'un lancement de 0,8 s (EffetsSaut.rail)
	SAUT_RAIL = {
		{ 0, 3.5, 5.5, 10.5, 0, 4.5, -16, 0, 0, 70, 0 },
		{ 0.5, 6.4, 1.5, 7.4, 0, 3, -3, 0, 0, 70, -3 },
		{ 1.02, 9.4, 1.1, -0.6, 0, 3.9, -0.2, 0, 0, 68, -7 },
		{ 1.24, 6.4, 1.7, -6, 0, 1.9, 0, 0, 0, 58, -9 },
		{ 1.6, 4.2, 2.6, -8, 0, 0.9, 0, 0, 0, 50, -4 },
		{ 1.9, 2.6, 2.3, -5.8, 0, 1, 0, 0, 0, 78, 3 },
		{ 1.98, 3.4, 2.6, -8.4, 0, 2.6, 0, 0.1, 1, 100, 8 },
		{ 2.24, 4, 8.4, -7.6, 0, -5.5, 3, 1, 1, 86, 16 },
		{ 2.7, -1.6, 10.6, -7, 0, -4.6, 2, 1, 1, 78, -3 },
		{ 3.15, -10, 6.5, 8, 0, 0, -8, 1, 1, 84, -9 },
		{ 4, 0, 6, 19, 0, 1, -22, 1, 1, 80, 0 },
	},
	-- Vol (anneaux, D-40) : derrière l'arc, pour voir les anneaux arriver et viser ; suit un peu l'écart du joueur
	SAUT_CHASSE = Vector3.new(-14, 3.2, 0), -- depuis le point de l'arc (sans l'écart du joueur) ; assez près pour voir les figures
	SAUT_CHASSE_VISEE = Vector3.new(30, -2, 0), -- où elle regarde, depuis le point de l'arc (bas : le joueur reste au-dessus de la bannière)
	SAUT_CHASSE_SUIVI = 0.45, -- part de l'écart du joueur que la caméra suit (le regard en suit le double)
	SAUT_CHASSE_RECUL = 0.15, -- recul de plus au passage d'un anneau (part de la distance de poursuite), qui retombe
	SAUT_FOV_BOOST = 10, -- coup de champ au passage d'un anneau
	SAUT_RECEPTION = Vector3.new(30, 3, 13), -- fin du vol : devant le joueur (au plus jusqu'au point d'arrivée), en bas
	SAUT_ORBITE_FIN = Vector3.new(9, 1.6, 6), -- au sol, la caméra s'approche jusque-là, face au joueur (poing levé)
	SAUT_FOV_IMPULSION = 105, -- coup de champ à la sortie du lancement
	SAUT_FOV_VOL = 88,
	SAUT_FOV_SOMMET = 76, -- au ralenti
	SAUT_FOV_ATTERRISSAGE = 62,

	-- Squats (T-302) : caméra fixe, dans le repère de la machine (X = droite du joueur, Y = haut, −Z = devant lui)
	SQUAT_POSITION = Vector3.new(7, 6, -14), -- devant la machine, de trois quarts, un peu au-dessus
	SQUAT_CIBLE = Vector3.new(0, 3.5, 0), -- vers le haut du corps du joueur
	SQUAT_TRANSITION = 0.6, -- s pour aller se fixer
}
