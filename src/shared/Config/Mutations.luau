-- Mutations (T-104, valeurs de départ ; noms fixés par D-18). Une au plus par animal, tirée de la plus rare à la
-- plus commune. Voir Conception/Animaux.md. revelation : ampleur de l'animation de capture
-- (« petite », « moyenne », « grande » ; une grande est annoncée à tout le serveur).
local Mutations = {}

Mutations.LISTE = {
	{ id = "Dore", nom = "Doré", chance = 0.10, valeur = 1.5, revelation = "petite" },
	{ id = "Cristal", nom = "Cristal", chance = 0.03, valeur = 3, revelation = "moyenne" },
	{ id = "Flamme", nom = "Flamme", chance = 0.01, valeur = 5, revelation = "moyenne" },
	{ id = "Foudre", nom = "Foudre", chance = 0.003, valeur = 10, revelation = "grande" },
	{ id = "Galaxie", nom = "Galaxie", chance = 0.0005, valeur = 25, revelation = "grande" },
}

-- Saut parfait (haut de la jauge, voir Config/Saut) : chances de mutation multipliées par…
-- Plus utilisé depuis D-27 (jauge à effet fictif) : garder ou retirer à T-304.
Mutations.BONUS_PARFAIT = 1.5

return Mutations
