-- Animaux (T-104, valeurs de départ ; utilisé par T-304 et T-305) : revenus, tirage de l'espèce, capture, vente.
-- Voir Conception/Animaux.md et Conception/Progression.md. Valeurs tirées de outils/equilibrage/progression.py.
-- La liste des espèces (identifiants, noms, raretés) s'ajoutera ici avec la capture (T-304).
local Animaux = {}

-- Revenu par seconde de l'animal le plus commun de la sous-zone s (1 à 30, s = 3 × (zone − 1) + sous-zone) :
-- REVENU_DEPART × CROISSANCE_SOUS_ZONE ^ (s − 1)
Animaux.REVENU_DEPART = 1
Animaux.CROISSANCE_SOUS_ZONE = 2.45

-- Dans chaque sous-zone, du plus commun au plus rare : valeur (× le revenu du plus commun) et chance de base.
-- Sous-zones 1 et 3 : trois animaux ; sous-zone 2 : deux animaux.
Animaux.RANGS = {
	[1] = { { valeur = 1, chance = 0.75 }, { valeur = 2, chance = 0.20 }, { valeur = 5, chance = 0.05 } },
	[2] = { { valeur = 1, chance = 0.80 }, { valeur = 3, chance = 0.20 } },
	[3] = { { valeur = 1, chance = 0.75 }, { valeur = 2, chance = 0.20 }, { valeur = 5, chance = 0.05 } },
}

-- Secret de la sous-zone 3 de chaque zone : tiré avant les autres, avec cette chance
Animaux.SECRET = { valeur = 100, chance = 0.001 }

-- Les chaussures ne changent plus l'espèce attrapée (D-41) : seulement les chances de mutation et de taille
-- (Config/Chaussures.BONUS_PAIRE).

-- Taille des modèles selon la zone (choix de KHALDI, 2026-12-04) : plus la zone est loin, plus ses animaux sont
-- grands, sans compter les tailles tirées (Config/Tailles). Échelle posée par Model:ScaleTo(echelle(zone) × taille).
Animaux.ECHELLE_ZONE = 0.1

function Animaux.echelle(zone: number): number
	return 1 + Animaux.ECHELLE_ZONE * (zone - 1)
end

-- Vente : VENTE × revenu par seconde de l'animal
Animaux.VENTE = 20

-- Revenus hors ligne : au retour, revenus de l'enclos pendant l'absence, dans la limite de HORS_LIGNE_MAX secondes
-- (HORS_LIGNE_PASSE avec le passe « Repos prolongé »)
Animaux.HORS_LIGNE_MAX = 2 * 3600
Animaux.HORS_LIGNE_PASSE = 12 * 3600

-- Index : une page de zone complète donne pour toujours ce bonus de pièces et de sueur (+ 2 % chacun, cumulés
-- sur les zones), et un coffre de pièces égal à COFFRE_INDEX secondes de revenus de l'enclos
Animaux.BONUS_INDEX = 0.02
Animaux.COFFRE_INDEX = 30 * 60

-- Revenu par seconde de l'espèce de rang `rang` dans la sous-zone s (secret : rang = "Secret")
function Animaux.revenu(s: number, rang: number | string): number
	local base = Animaux.REVENU_DEPART * Animaux.CROISSANCE_SOUS_ZONE ^ (s - 1)
	if rang == "Secret" then
		return base * Animaux.SECRET.valeur
	end
	local k = (s - 1) % 3 + 1
	return base * Animaux.RANGS[k][rang :: number].valeur
end

return Animaux
