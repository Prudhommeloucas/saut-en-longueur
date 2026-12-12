-- Promenade des animaux dans l'enclos (T-408, contrôleur PromenadeAnimaux). Voir Réalisation/Animations.md.
-- Chaque animal enchaîne des pauses, des petits trajets en bonds, des coups d'œil et, parfois, un saut de joie.
-- Les durées sont en secondes, les distances en studs, les angles en degrés. « Échelle » = Model:GetScale() de
-- l'animal (zone × taille) : un gros animal marche plus lentement, à bonds plus lourds.
local Promenade = {}

-- Au-delà de cette distance de la caméra, l'animal ne bouge plus (il reprend où il en était quand on revient)
Promenade.DISTANCE = 160
-- Au-delà de cette distance, il n'est mis à jour qu'une image sur deux
Promenade.DISTANCE_PROCHE = 70

-- Pauses entre deux trajets (tirées entre MIN et MAX)
Promenade.PAUSE_MIN = 1.5
Promenade.PAUSE_MAX = 5
-- Pendant une pause : chance de jeter un coup d'œil de côté (rotation de COUP_OEIL degrés au plus)
Promenade.CHANCE_COUP_OEIL = 0.45
Promenade.COUP_OEIL = 50
-- Respiration pendant la pause : le corps se balance de RESPIRATION degrés, une fois toutes les RESPIRATION_DUREE s
Promenade.RESPIRATION = 2
Promenade.RESPIRATION_DUREE = 2.2

-- Trajets : longueur tirée entre MIN et MAX (× racine de l'échelle), cible gardée dans le sol de l'enclos
Promenade.TRAJET_MIN = 4
Promenade.TRAJET_MAX = 14
-- Studs gardés libres entre l'animal et le bord du sol (en plus de son rayon)
Promenade.MARGE_BORD = 2
-- Vitesse de marche (studs/s) à l'échelle 1 ; grandit comme la racine de l'échelle
Promenade.VITESSE = 4.5
-- Vitesse de rotation (degrés/s) quand l'animal se tourne vers sa cible
Promenade.ROTATION = 300

-- Bonds pendant la marche : hauteur en part de la hauteur de l'animal, nombre de bonds par seconde à l'échelle 1
-- (divisé par la racine de l'échelle : un gros animal bondit plus lentement)
Promenade.BOND_HAUTEUR = 0.1
Promenade.BOND_HAUTEUR_MAX = 2.5
Promenade.BONDS_PAR_SECONDE = 2.6
-- Penché en avant pendant la marche, petit dandinement d'un côté à l'autre à chaque bond
Promenade.PENCHE = 7
Promenade.DANDINE = 6

-- Joie : parfois, au lieu d'un trajet, deux grands bonds sur place et un tour complet au second
Promenade.CHANCE_JOIE = 0.08
Promenade.JOIE_HAUTEUR = 0.35
Promenade.JOIE_HAUTEUR_MAX = 6
Promenade.JOIE_BOND_DUREE = 0.42

-- Arrivée dans l'enclos (T-408) : l'animal qu'on vient de poser (attribut Arrivee posé par le serveur) tombe du ciel
-- chez les joueurs qui le voient dans les ARRIVEE_FENETRE s, de CHUTE_HAUTEUR studs (× racine de l'échelle), à
-- CHUTE_GRAVITE studs/s², en tournant de CHUTE_TOUR degrés, nez baissé de CHUTE_PENCHE degrés au départ ; son ombre
-- au sol grandit et fonce (OMBRE_TRANSPARENCE à l'impact). À l'impact : poussière (Assets.Effets.Sable), cri, puis
-- le saut de joie ci-dessus.
Promenade.ARRIVEE_FENETRE = 3
Promenade.CHUTE_HAUTEUR = 35
Promenade.CHUTE_GRAVITE = 110
Promenade.CHUTE_TOUR = 180
Promenade.CHUTE_PENCHE = 15
Promenade.OMBRE_TRANSPARENCE = 0.45

-- Les animaux peuvent se traverser. Un animal plus grand que l'enclos se promène dans le milieu du sol :
-- jusqu'à MILIEU × la largeur du sol de part et d'autre du centre
Promenade.MILIEU = 0.15

-- Gestuelle (membres reconnus par leur nom et leur place autour de la Tete, PromenadeAnimaux) :
-- pattes : balancement en marche (degrés), et pattes tendues pendant la joie et la chute
Promenade.PATTES = 28
Promenade.PATTES_ETIRE = 25
-- tête : pendant la pause, un coup de tête toutes les TETE_INTERVALLE_MIN à MAX s (regard de côté jusqu'à
-- TETE_TOURNE degrés, ou nez au sol de TETE_RENIFLE degrés avec la chance CHANCE_RENIFLE) ; un joueur à moins de
-- REGARD_DISTANCE studs (× racine de l'échelle) est regardé avec la chance CHANCE_REGARD. TETE_VITESSE : vivacité
-- du mouvement. En marche, la tête hoche de TETE_HOCHE degrés à chaque bond.
Promenade.TETE_INTERVALLE_MIN = 0.8
Promenade.TETE_INTERVALLE_MAX = 2.5
Promenade.TETE_TOURNE = 35
Promenade.TETE_RENIFLE = 28
Promenade.CHANCE_RENIFLE = 0.3
Promenade.REGARD_DISTANCE = 30
Promenade.CHANCE_REGARD = 0.5
Promenade.TETE_VITESSE = 5
Promenade.TETE_HOCHE = 6
-- queue : remue de QUEUE degrés, QUEUE_VITESSE fois par seconde au repos (plus vite en marche, deux fois plus
-- ample et rapide dans la joie)
Promenade.QUEUE = 15
Promenade.QUEUE_VITESSE = 0.7
-- ailes et nageoires : battent de AILES degrés, AILES_VITESSE fois par seconde, pendant la joie et la chute
Promenade.AILES = 40
Promenade.AILES_VITESSE = 4

-- Cris : un animal proche de la caméra (moins de CRI_DISTANCE) crie parfois pendant une pause ;
-- au plus un cri toutes les CRI_INTERVALLE s par enclos (Util/Cri, Config/Cris)
Promenade.CHANCE_CRI = 0.12
Promenade.CRI_DISTANCE = 45
Promenade.CRI_INTERVALLE = 6

-- Un animal retiré puis reposé par le serveur (liste de l'enclos refaite) dans les MEMOIRE secondes reprend la
-- place où il se promenait, au lieu de sauter à sa place sauvegardée
Promenade.MEMOIRE = 15

return Promenade
