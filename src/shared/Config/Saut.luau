-- Saut (T-303, voir Conception/Saut.md).
local Saut = {}

-- distance (studs) = Squat.distance(puissance choisie), la puissance étant bornée entre Squat.PUISSANCE_DEPART et
-- la puissance maximale.
-- La jauge a un effet fictif (D-27) : elle affiche « +bonus » (0 en bas à JAUGE_BONUS_MAX en haut) et « Parfait ! »
-- au-dessus de JAUGE_PARFAIT (part de la hauteur), sans rien changer au saut.
Saut.JAUGE_BONUS_MAX = 20
Saut.JAUGE_PARFAIT = 0.92
Saut.JAUGE_PERIODE = 1.5 -- s pour un aller-retour du curseur

-- Charge (H-044) : petit rebond, bond, écrasement qui brise le sol, tension, puis décollage. Le serveur s'y cale.
Saut.DUREE_CHARGE = 1.9 -- s, du clic au décollage
Saut.BOND = 0.86 -- s après le clic : le joueur quitte le sol, juste avant de s'écraser
Saut.ECRASEMENT = 1.24 -- s après le clic : il retombe en flexion et le sol casse
-- Lancement : début du vol, où le sol catapulte le joueur, vu du dessus au ralenti. Pris sur la durée du vol (le
-- serveur n'en sait rien) : le reste du trajet se rattrape ensuite.
Saut.LANCEMENT_DUREE = 0.8 -- s au plus
Saut.LANCEMENT_PART = 0.25 -- et au plus cette part de la durée du vol (petits sauts)
Saut.LANCEMENT_AVANCE = 10 -- studs parcourus vers l'avant pendant le lancement, au plus (et 15 % de la distance)
Saut.LANCEMENT_REPRISE = 0.3 -- s pour reprendre la vitesse du vol
Saut.VOL_DUREE_BASE = 2 -- s ; durée du vol = base + distance / VOL_VITESSE, au plus VOL_DUREE_MAX
Saut.VOL_VITESSE = 300 -- studs/s
Saut.VOL_DUREE_MAX = 5.5
Saut.VOL_HAUTEUR = 0.3 -- hauteur de l'arc au-dessus de la ligne droite = part de la distance, bornée :
Saut.VOL_HAUTEUR_MIN = 12
Saut.VOL_HAUTEUR_MAX = 40
-- Les sursauts des anneaux ne visent pas plus haut que VOL_PLAFOND studs au-dessus du sol (H-019). Le joueur peut le
-- dépasser un peu ; les murs de la zone 1 font 90 studs.
Saut.VOL_PLAFOND = 60
Saut.ATTENTE_ATTERRISSAGE = 1.4 -- s au sol (réception PoseVol et caméra qui tourne) avant la révélation de l'animal (T-404)

-- Cinématique (contrôleurs Saut et CinemaSaut). Le vol garde sa durée (le serveur s'y cale) mais son temps est
-- déformé : rapide au décollage et à l'arrivée, ralenti au sommet. VOL_RALENTI de 0 (aucun) à 0,9 (presque figé).
Saut.VOL_RALENTI = 0.6

-- Anneaux du vol (D-40) : le serveur tire au lancer des anneaux le long de l'arc ; le joueur suit le pointeur (souris,
-- doigt, manette) pour passer dedans. Chaque anneau traversé ajoute ANNEAU_BONUS de la distance de base (petit
-- exprès : le boost est surtout visuel) et allonge le vol de ANNEAU_TEMPS secondes ; le joueur remonte d'un sursaut.
Saut.ANNEAU_BONUS = 0.02
Saut.ANNEAU_TEMPS = 0.6
Saut.ANNEAUX_MIN = 3 -- autant d'anneaux que de secondes de vol de base, entre ces bornes
Saut.ANNEAUX_MAX = 5
Saut.ANNEAU_PLACE_DEBUT = 0.28 -- part de la distance de base où se trouvent le premier et le dernier anneau
Saut.ANNEAU_PLACE_FIN = 0.85
Saut.ANNEAU_ECART = 0.75 -- part de l'écart maximal du joueur (ecartCote, ecartHaut) où se placent les anneaux
Saut.ANNEAU_TOLERANCE = 1 -- studs ajoutés au rayon de l'anneau pour compter un passage (le corps a une largeur)
Saut.ANNEAU_SURSAUT = 0.06 -- part de la distance dont le joueur remonte après un anneau, bornée :
Saut.ANNEAU_SURSAUT_MIN = 4
Saut.ANNEAU_SURSAUT_MAX = 12 -- moins près du plafond (VOL_PLAFOND)
-- Teinte de chaque anneau (tourbillon de vent), dans l'ordre : viseur, flash et « BOOST ! » la prennent
Saut.ANNEAU_COULEURS = { "#eaf6ff", "#e4f5e0", "#f6efdd", "#e6eefc", "#eef8f0" }
-- Mouvements du corps en vol (PoseVol, H-045)
Saut.PLONGEON_AVANCE = 0.3 -- s avant un anneau où il tend les bras pour y plonger
Saut.FIGURE_DUREE = 0.55 -- s de vrille ou de salto après un anneau (moins qu'ANNEAU_TEMPS : finie avant le sol)
Saut.FIGURE_ETOILE = 0.12 -- s où il reste grand ouvert après la figure
Saut.DESEQUILIBRE_DUREE = 0.5 -- s où il bat des bras après un anneau raté
Saut.RAMENE_DUREE = 0.5 -- s avant le sol où il lance les jambes devant lui
Saut.DIRECTION_SOUPLESSE = 7 -- vitesse (1/s) à laquelle le joueur rejoint le pointeur
-- Textes du vol (ici tant que Config/Textes est réservé par une autre tâche)
Saut.TEXTE_VISER = "Vise les anneaux !"
Saut.TEXTE_VISER_TACTILE = "Glisse le doigt vers les anneaux !"
Saut.TEXTE_BOOST = "BOOST !"
Saut.TEXTE_COMBO = "BOOST x%d !"
Saut.TEXTE_TOUS = "SANS FAUTE !"

Saut.ARRET_IMPACT = 0.08 -- s où l'image se fige à l'impact (décollage et atterrissage)
Saut.CUBES_IMPACT = 22 -- cubes du sol projetés à l'atterrissage (au plus, selon la distance)
Saut.FONDU = 0.4 -- s du fondu au noir, puis autant pour revenir
Saut.ATTENTE_CAPTURE = 2 -- s au plus où le joueur attend en plus le tirage de l'animal, fait par le serveur à l'atterrissage
Saut.MARGE_SERVEUR = 3 -- s après la fin prévue : si le joueur n'est pas revenu, le serveur le ramène
-- Chargement du couloir devant le joueur pendant le vol (streaming) : sans lui, le vol va plus vite que le chargement
-- et le jeu se fige le temps que les sous-zones arrivent. Le serveur demande la zone située AVANCE secondes de vol
-- devant le joueur (et au moins AVANCE_MIN studs), toutes les PAS secondes, puis celle de l'atterrissage.
Saut.CHARGEMENT_AVANCE = 1.2
Saut.CHARGEMENT_AVANCE_MIN = 400
Saut.CHARGEMENT_PAS = 0.2
-- Préchargement du couloir (streaming) : tant que le joueur n'est pas en vol, le serveur lui envoie le couloir pas à
-- pas (PRECHARGE_PAS studs, une demande toutes les PRECHARGE_PAUSE s) jusqu'à son atterrissage le plus loin possible
-- (tous les anneaux) plus PRECHARGE_MARGE. Avec Workspace.StreamOutBehavior = LowMemory, le joueur le garde : le vol
-- ne reçoit plus d'un coup des milliers de pièces (ce qui figeait l'image).
Saut.PRECHARGE_PAS = 100
Saut.PRECHARGE_PAUSE = 0.15
Saut.PRECHARGE_MARGE = 600
Saut.SURVEILLANCE_COULOIR = 1 -- s entre deux contrôles : un joueur dans le couloir hors d'un saut est ramené au spawn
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
	return Saut.DUREE_CHARGE
end

-- Durée du lancement (décollage au ralenti) d'un vol de cette durée
function Saut.dureeLancement(dureeVol: number): number
	return math.min(Saut.LANCEMENT_DUREE, dureeVol * Saut.LANCEMENT_PART)
end

-- Temps ralenti du lancement : s après le décollage → s vécues par le joueur et les débris. Vitesse normale le premier
-- cinquième, puis 0,3, puis normale après le lancement. Renvoie aussi la vitesse du temps.
function Saut.tempsLancement(t: number, duree: number): (number, number)
	local x = t * Saut.LANCEMENT_DUREE / duree
	local net = Saut.LANCEMENT_DUREE * 0.2
	if x <= net then
		return x, 1
	elseif t < duree then
		return net + (x - net) * 0.3, 0.3
	end
	return net + (Saut.LANCEMENT_DUREE - net) * 0.3 + (t - duree), 1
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

-- Anneaux (D-40) --------------------------------------------------------------------------------------------------

export type Anneau = { f: number, cote: number, haut: number }

function Saut.nombreAnneaux(distance: number): number
	return math.clamp(math.floor(Saut.dureeVol(distance)), Saut.ANNEAUX_MIN, Saut.ANNEAUX_MAX)
end

-- Distance et durée du vol avec n anneaux traversés
function Saut.distanceAvecAnneaux(distance: number, n: number): number
	return distance * (1 + Saut.ANNEAU_BONUS * n)
end

function Saut.dureeVolAvecAnneaux(distance: number, n: number): number
	return Saut.dureeVol(distance) + n * Saut.ANNEAU_TEMPS
end

-- Écart maximal du joueur autour de l'arc (studs), de côté et en hauteur, et rayon des anneaux : petits pour un petit
-- saut, plus grands pour un long (le couloir fait 80 studs de large)
function Saut.ecartCote(distance: number): number
	return math.clamp(6 + distance * 0.08, 8, 24)
end

function Saut.ecartHaut(distance: number): number
	return math.clamp(4 + distance * 0.04, 5, 14)
end

function Saut.rayonAnneau(distance: number): number
	return math.clamp(3 + distance * 0.015, 4, 9)
end

-- Disposition tirée par le serveur au lancer : f = part de la distance de base, cote et haut de -1 à 1 (part de
-- l'écart des anneaux). D'un anneau au suivant, le côté change franchement.
function Saut.disposerAnneaux(distance: number, rng: Random): { Anneau }
	local n = Saut.nombreAnneaux(distance)
	local liste = {}
	local cote = rng:NextNumber(-0.5, 0.5)
	for i = 1, n do
		local f = Saut.ANNEAU_PLACE_DEBUT + (Saut.ANNEAU_PLACE_FIN - Saut.ANNEAU_PLACE_DEBUT) * (i - 1) / (n - 1)
		table.insert(liste, { f = f, cote = cote, haut = rng:NextNumber(-0.7, 0.8) })
		local suivant = rng:NextNumber(-1, 1)
		if math.abs(suivant - cote) < 0.6 then
			suivant = (if cote > 0 then -1 else 1) * rng:NextNumber(0.4, 1)
		end
		cote = suivant
	end
	return liste
end

return Saut
