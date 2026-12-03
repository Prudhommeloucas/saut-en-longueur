-- Saut (T-303, voir Conception/Saut.md).
local Saut = {}

-- distance (studs) = Squat.distance(puissance choisie), la puissance étant bornée entre Squat.PUISSANCE_DEPART et
-- la puissance maximale.
-- La jauge a un effet fictif (D-27) : elle affiche « +bonus » (0 en bas à JAUGE_BONUS_MAX en haut) et « Parfait ! »
-- au-dessus de JAUGE_PARFAIT (part de la hauteur), sans rien changer au saut.
Saut.JAUGE_BONUS_MAX = 20
Saut.JAUGE_PARFAIT = 0.92
Saut.JAUGE_PERIODE = 1.5 -- s pour un aller-retour du curseur

Saut.DUREE_ELAN = 2.2 -- s entre le clic et le décollage : genoux pliés, caméra qui passe devant
Saut.VOL_DUREE_BASE = 1.2 -- s ; durée du vol = base + distance / VOL_VITESSE, au plus VOL_DUREE_MAX
Saut.VOL_VITESSE = 300 -- studs/s
Saut.VOL_DUREE_MAX = 4
Saut.VOL_HAUTEUR = 0.3 -- hauteur de l'arc au-dessus de la ligne droite = part de la distance, bornée :
Saut.VOL_HAUTEUR_MIN = 12
Saut.VOL_HAUTEUR_MAX = 120
Saut.ATTENTE_ATTERRISSAGE = 1.5 -- s au sol avant le fondu (la révélation de l'animal ira ici, T-304)
Saut.FONDU = 0.4 -- s du fondu au noir, puis autant pour revenir
Saut.MARGE_SERVEUR = 3 -- s après la fin prévue : si le joueur n'est pas revenu, le serveur le ramène
Saut.MARGE_AIRE = 6 -- studs autour de l'aire de saut où le serveur accepte un lancer

-- Animations du joueur (Registre des animations) ; appel et atterrissage ont été publiées en boucle
Saut.ANIM_APPEL = "rbxassetid://119848317194561"
Saut.ANIM_VOL = "rbxassetid://88329723889520"
Saut.ANIM_ATTERRISSAGE = "rbxassetid://109700021669266"

-- Puissance du saut : la choisie (nil = toujours le maximum), bornée
function Saut.puissanceUtilisee(choisie: unknown, max: number, min: number): number
	return if type(choisie) == "number" then math.clamp(choisie, min, math.max(min, max)) else math.max(min, max)
end

function Saut.dureeVol(distance: number): number
	return math.min(Saut.VOL_DUREE_BASE + distance / Saut.VOL_VITESSE, Saut.VOL_DUREE_MAX)
end

function Saut.hauteurVol(distance: number): number
	return math.clamp(distance * Saut.VOL_HAUTEUR, Saut.VOL_HAUTEUR_MIN, Saut.VOL_HAUTEUR_MAX)
end

return Saut
