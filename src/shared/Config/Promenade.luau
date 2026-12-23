-- Promenade des animaux dans l'enclos (T-408, contrôleur PromenadeAnimaux). Voir Réalisation/Animations.md.
-- Chaque animal enchaîne des pauses, des petits trajets en bonds, des coups d'œil et, parfois, un saut de joie.
-- Les durées sont en secondes, les distances en studs, les angles en degrés. « Échelle » = Model:GetScale() de
-- l'animal (zone × taille) : un gros animal marche plus lentement, à bonds plus lourds.
local Promenade = {}

-- Au-delà de cette distance de la caméra, l'animal ne bouge plus (il reprend où il en était quand on revient)
Promenade.DISTANCE = 160
-- Au-delà de cette distance, il n'est mis à jour qu'une image sur deux
Promenade.DISTANCE_PROCHE = 70
-- Hors de l'écran (marge en studs autour de l'animal, pour ses ombres), il ne bouge plus non plus chez ce joueur
-- (H-025) ; il bouge toujours chez ceux qui le regardent. Plus près que CRI_DISTANCE, il bouge toujours (ses cris
-- s'entendent derrière soi).
Promenade.MARGE_ECRAN = 15
-- Enclos pleins (H-030) : temps passé au plus à chaque image à faire bouger les animaux (millisecondes). Au-delà, les
-- plus éloignés attendent les images suivantes. Le coût d'une Part est mesuré sur l'appareil du joueur, en partant de
-- COUT_DEPART (ms) ; PIECES_MIN Parts bougent toujours, même sur un appareil très lent.
Promenade.BUDGET_MS = 4
Promenade.COUT_DEPART = 0.002
Promenade.PIECES_MIN = 500
-- Part du budget gardée aux animaux qui marchent : quand elle est prise, un animal en fin de pause attend encore
-- PAUSE_PLUS_MIN à MAX secondes avant de réessayer
Promenade.PART_MARCHE = 0.6
Promenade.PAUSE_PLUS_MIN = 0.5
Promenade.PAUSE_PLUS_MAX = 2.5
-- Un membre dont le mouvement ne dépasse pas SEUIL_PIXELS pixels à l'écran n'est pas déplacé
Promenade.SEUIL_PIXELS = 0.75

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
-- Penché de la tête sur le côté (degrés), une fois sur deux quand l'animal regarde le joueur
Promenade.TETE_PENCHE = 16

-- Gestes (src/client/GestesAnimaux, H-017). Un animal plus haut que HAUTEUR_REFERENCE studs bouge plus lentement.
Promenade.HAUTEUR_REFERENCE = 6
-- queue : ondule de QUEUE degrés au bout (QUEUE_VITESSE fois par seconde au repos, plus vite en marche et dans la
-- joie), en QUEUE_TRONCONS tronçons au plus, chacun en retard de QUEUE_RETARD radians sur celui d'avant ;
-- QUEUE_REBOND degrés de haut en bas à chaque bond ; QUEUE_VIRAGE : traîne derrière quand l'animal tourne.
-- Une queue plus petite que QUEUE_COURTE × la hauteur de l'animal frétille par moments, de QUEUE_FRETILLE degrés.
Promenade.QUEUE = 42
Promenade.QUEUE_VITESSE = 0.55
Promenade.QUEUE_TRONCONS = 5
Promenade.QUEUE_RETARD = 0.65
Promenade.QUEUE_REBOND = 30
Promenade.QUEUE_VIRAGE = 0.12
Promenade.QUEUE_COURTE = 0.24
Promenade.QUEUE_FRETILLE = 14
-- ailes : battent de AILES degrés, AILES_VITESSE fois par seconde, pendant la joie, la chute et le geste « ailes ».
-- Une aile moins large que AILE_REPLIEE × sa longueur est repliée sur le flanc ; une aile déployée bat doucement au
-- repos (AILES_REPOS degrés, AILES_REPOS_VITESSE fois par seconde), sauf les insectes (AILES_CADENCE, par espèce,
-- AILES_CADENCE_ANGLE degrés)
Promenade.AILES = 40
Promenade.AILES_VITESSE = 3.2
Promenade.AILE_REPLIEE = 0.4
Promenade.AILES_REPOS = 9
Promenade.AILES_REPOS_VITESSE = 0.45
Promenade.AILES_CADENCE = { Libellule = 7, LucioleGeante = 6, PapillonCeleste = 1.3 }
Promenade.AILES_CADENCE_ANGLE = 20
Promenade.NAGEOIRES = 6
-- oreilles : basculent de OREILLES degrés à chaque bond ; tic de OREILLES_TIC degrés toutes les MIN à MAX s ;
-- celles des éléphants s'éventent de OREILLES_EVENTAIL degrés
Promenade.OREILLES = 14
Promenade.OREILLES_TIC = 20
Promenade.OREILLES_TIC_DUREE = 0.35
Promenade.OREILLES_TIC_MIN = 1.2
Promenade.OREILLES_TIC_MAX = 5
Promenade.OREILLES_EVENTAIL = 26
-- yeux : un clignement de CLIGNE_DUREE s toutes les CLIGNE_MIN à CLIGNE_MAX s
Promenade.CLIGNE_DUREE = 0.14
Promenade.CLIGNE_MIN = 2
Promenade.CLIGNE_MAX = 6
-- gueule ou bec : s'ouvre de GUEULE degrés pendant les CRI_DUREE s d'un cri
Promenade.GUEULE = 18
Promenade.CRI_DUREE = 0.7
-- trompe, tentacules, antennes, pièces souples de la tête (huppe, moustaches, barbe) : degrés
Promenade.TROMPE = 22
Promenade.TENTACULES = 34
Promenade.ANTENNES = 7
Promenade.MOUS = 8
-- Gestes de pause : chance d'en faire un par pause, durée de chacun (× lenteur de l'animal) ; s'ébrouer (EBROUE
-- degrés, EBROUE_VITESSE fois par seconde), s'étirer (ETIRE degrés vers l'avant), gratter le sol (GRATTE degrés)
Promenade.CHANCE_GESTE = 0.6
Promenade.GESTES_DUREE = { ebroue = 0.8, etire = 1.6, gratte = 1.5, ailes = 1.5, queue = 1.6 }
Promenade.EBROUE = 6
Promenade.EBROUE_VITESSE = 6
Promenade.ETIRE = 10
Promenade.GRATTE = 22

-- Cris : un animal proche de la caméra (moins de CRI_DISTANCE) crie parfois pendant une pause ;
-- au plus un cri toutes les CRI_INTERVALLE s par enclos (Util/Cri, Config/Cris)
Promenade.CHANCE_CRI = 0.12
Promenade.CRI_DISTANCE = 45
Promenade.CRI_INTERVALLE = 6

-- Un animal retiré puis reposé par le serveur (liste de l'enclos refaite) dans les MEMOIRE secondes reprend la
-- place où il se promenait, au lieu de sauter à sa place sauvegardée
Promenade.MEMOIRE = 15

return Promenade
