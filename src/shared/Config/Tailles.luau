-- Tailles (T-104, valeurs de départ ; noms fixés par D-18). Tirées après la mutation, de la plus rare à la plus
-- commune ; « Normale » sinon. echelle : taille du modèle. Voir Conception/Animaux.md et Config/Mutations.
local Tailles = {}

Tailles.LISTE = {
	{ id = "Grand", nom = "Grand", chance = 0.15, valeur = 1.5, echelle = 1.3, revelation = "petite" },
	{ id = "Enorme", nom = "Énorme", chance = 0.03, valeur = 2.5, echelle = 1.7, revelation = "moyenne" },
	{ id = "Geant", nom = "Géant", chance = 0.008, valeur = 4, echelle = 2.2, revelation = "moyenne" },
	{ id = "Colossal", nom = "Colossal", chance = 0.0015, valeur = 8, echelle = 3, revelation = "grande" },
	{ id = "Titan", nom = "Titan", chance = 0.0002, valeur = 20, echelle = 4, revelation = "grande" },
}

Tailles.NORMALE = { id = "Normale", nom = "Normale", valeur = 1, echelle = 1 }

return Tailles
