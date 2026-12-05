-- Saut (T-303, voir Conception/Saut.md).
local Saut = {}

-- distance (studs) = Squat.distance(puissance choisie), la puissance étant bornée entre Squat.PUISSANCE_DEPART et
-- la puissance maximale.
-- La jauge a un effet fictif (D-27) : elle affiche « +bonus » (0 en bas à JAUGE_BONUS_MAX en haut) et « Parfait ! »
-- au-dessus de JAUGE_PARFAIT (part de la hauteur), sans rien changer au saut.
Saut.JAUGE_BONUS_MAX = 20
Saut.JAUGE_PARFAIT = 0.92
Saut.JAUGE_PERIODE = 1.5 -- s pour un aller-retour du curseur

Saut.DUREE_ELAN = 2.2 -- s de charge à vitesse normale (pose de puissance, caméra qui passe devant)
-- Ralenti juste avant le décollage : à partir de RALENTI_DEBUT de la charge, la fin se joue au ralenti et dure
-- DUREE_RALENTI secondes de plus. La charge dure donc dureeCharge() en tout ; le serveur s'y cale.
Saut.DUREE_RALENTI = 1.6
Saut.RALENTI_DEBUT = 0.82
Saut.VOL_DUREE_BASE = 2 -- s ; durée du vol = base + distance / VOL_VITESSE, au plus VOL_DUREE_MAX
Saut.VOL_VITESSE = 300 -- studs/s
Saut.VOL_DUREE_MAX = 5.5
Saut.VOL_HAUTEUR = 0.3 -- hauteur de l'arc au-dessus de la ligne droite = part de la distance, bornée :
Saut.VOL_HAUTEUR_MIN = 12
Saut.VOL_HAUTEUR_MAX = 120
Saut.DUREE_RECEPTION = 1.2 -- s pour se relever de la réception amortie (pose PoseCharge), pendant l'attente au sol
Saut.ATTENTE_ATTERRISSAGE = 1.4 -- s au sol (réception et caméra qui tourne) avant la révélation de l'animal (T-404)

-- Cinématique (contrôleurs Saut et CinemaSaut). Le vol garde sa durée (le serveur s'y cale) mais son temps est
-- déformé : rapide au décollage et à l'arrivée, ralenti au sommet. VOL_RALENTI de 0 (aucun) à 0,9 (presque figé).
Saut.VOL_RALENTI = 0.6
Saut.SALTO_DEBUT = 0.3 -- part du vol où le salto avant commence et finit (un tour)
Saut.SALTO_FIN = 0.7
Saut.ARRET_IMPACT = 0.08 -- s où l'image se fige à l'impact (décollage et atterrissage)
Saut.CUBES_CHARGE = 16 -- cubes qui lévitent autour du joueur pendant la charge, projetés au décollage
Saut.CUBES_IMPACT = 22 -- cubes du sol projetés à l'atterrissage (au plus, selon la distance)
Saut.FONDU = 0.4 -- s du fondu au noir, puis autant pour revenir
Saut.MARGE_SERVEUR = 3 -- s après la fin prévue : si le joueur n'est pas revenu, le serveur le ramène
Saut.MARGE_AIRE = 6 -- studs autour de l'aire de saut où le serveur accepte un lancer

-- Animations du joueur (Registre des animations) ; appel et atterrissage ont été publiées en boucle
-- La charge n'est pas une animation : pose de puissance posée par le code (contrôleur PoseCharge). L'animation
-- « jauge » générée (130972536325693) faisait rentrer les jambes dans le buste.
Saut.ANIM_APPEL = "rbxassetid://119848317194561"
Saut.ANIM_VOL = "rbxassetid://88329723889520"
-- Pas d'animation à l'atterrissage : l'ancienne « atterrissage » (109700021669266) faisait un petit saut

-- Puissance du saut : la choisie (nil = toujours le maximum), bornée
function Saut.puissanceUtilisee(choisie: unknown, max: number, min: number): number
	return if type(choisie) == "number" then math.clamp(choisie, min, math.max(min, max)) else math.max(min, max)
end

function Saut.dureeCharge(): number
	return Saut.DUREE_ELAN + Saut.DUREE_RALENTI
end

-- Avancement de la charge (0 à 1) après t secondes réelles, et vitesse du temps à ce moment (1, ou moins au ralenti)
function Saut.progresCharge(t: number): (number, number)
	local debutRalenti = Saut.DUREE_ELAN * Saut.RALENTI_DEBUT
	if t < debutRalenti then
		return t / Saut.DUREE_ELAN, 1
	end
	local reste = Saut.DUREE_ELAN - debutRalenti -- secondes de charge restantes, jouées en reste + DUREE_RALENTI
	local vitesse = reste / (reste + Saut.DUREE_RALENTI)
	return math.min(Saut.RALENTI_DEBUT + (t - debutRalenti) * vitesse / Saut.DUREE_ELAN, 1), vitesse
end

function Saut.dureeVol(distance: number): number
	return math.min(Saut.VOL_DUREE_BASE + distance / Saut.VOL_VITESSE, Saut.VOL_DUREE_MAX)
end

-- Temps déformé du vol : u (part du temps écoulé, 0 à 1) → part du trajet ; vitesse 1 - VOL_RALENTI au sommet
function Saut.trajetVol(u: number): number
	u = math.clamp(u, 0, 1)
	return u + Saut.VOL_RALENTI * math.sin(2 * math.pi * u) / (2 * math.pi)
end

function Saut.hauteurVol(distance: number): number
	return math.clamp(distance * Saut.VOL_HAUTEUR, Saut.VOL_HAUTEUR_MIN, Saut.VOL_HAUTEUR_MAX)
end

return Saut
