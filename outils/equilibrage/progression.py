# Modèle de progression (T-104, repris pour 20 zones par T-106) : formules d'équilibrage du jeu et joueur automatique.
# Voir Conception/Progression.md. Bibliothèque standard seulement :
#   python outils/equilibrage/progression.py            -> jalons du joueur type (actif)
#   python outils/equilibrage/progression.py tables     -> tables de valeurs (prix, revenus, niveaux)
#   python outils/equilibrage/progression.py afk        -> joueur qui laisse son personnage s'entraîner
#   python outils/equilibrage/progression.py occasionnel -> joueur moins appliqué
#   python outils/equilibrage/progression.py achats     -> achats de la première heure
# Les valeurs ici sont la source des tables de Conception/Progression.md et de src/shared/Config/ (Squat, Animaux, Chaussures, Enclos) :
# si on en change une, on relance le modèle et on met les deux à jour.
import math
import random
import sys

# --- Map --------------------------------------------------------------------------------------
ZONES = 20
SOUS_ZONES = 3 * ZONES
LARGEUR_SZ = 60  # studs par sous-zone (D-22)


def debut_sz(s):  # distance (studs) du début de la sous-zone s (1..60) depuis le début du couloir
    return LARGEUR_SZ * (s - 1)


# --- Puissance et niveaux ---------------------------------------------------------------------
FORCE_DEPART = 40  # puissance du niveau 1
FORCE_PAR_NIVEAU = 1  # gain fixe par niveau
STUDS_PAR_PUISSANCE = 0.5  # 1 point de puissance = 0,5 stud : 120 niveaux par sous-zone
JAUGE_MOYENNE = 0  # la jauge n'ajoute rien à la distance (D-27) : distance = puissance × STUDS_PAR_PUISSANCE
SUEUR_NIVEAU_1 = 6  # sueur pour passer du niveau 1 au 2
CROISSANCE_NIVEAU = 1.0065  # chaque niveau demande 0,65 % de sueur de plus que le précédent


def sueur_niveau(n):  # sueur pour passer du niveau n au niveau n + 1
    return SUEUR_NIVEAU_1 * CROISSANCE_NIVEAU ** (n - 1)


def sueur_cumulee(n):  # sueur totale pour atteindre le niveau n depuis le niveau 1
    r = CROISSANCE_NIVEAU
    return SUEUR_NIVEAU_1 * (r ** (n - 1) - 1) / (r - 1)


# --- Cage à squat -----------------------------------------------------------------------------
REPS_PAR_S = 2  # une répétition toutes les 0,5 s
CAGES = 60  # une machine par sous-zone
MULT_CAGE = 2.0  # chaque niveau de cage double la sueur par répétition
PRIX_CAGE_2 = 650
CROISSANCE_PRIX_CAGE = 2.9


def sueur_rep(c):
    return MULT_CAGE ** (c - 1)


def prix_cage(c):  # prix pour passer au niveau de cage c (c >= 2)
    return 0 if c == 1 else round_joli(PRIX_CAGE_2 * CROISSANCE_PRIX_CAGE ** (c - 2))


# Pastille (QTE) : toutes les 5 s en moyenne ; la toucher donne × 2 de vitesse pendant 2,5 s (série : jusqu'à × 3)
QTE_ACTIF = 1.5  # moyenne d'un joueur qui touche presque toutes les pastilles
QTE_AFK = 1.0

# --- Animaux ----------------------------------------------------------------------------------
REVENU_1 = 1.0  # pièces / s du plus commun de la sous-zone 1-1
CROISSANCE_SZ = 2.45  # chaque sous-zone : × 2,45 sur la valeur de ses animaux
# Valeur relative de chaque animal dans sa sous-zone, et chance de base
RANGS = {
    1: [(1.0, 0.75), (2.0, 0.20), (5.0, 0.05)],
    2: [(1.0, 0.80), (3.0, 0.20)],
    3: [(1.0, 0.75), (2.0, 0.20), (5.0, 0.05)],
}
SECRET = (100.0, 0.001)  # sous-zone 3 seulement
MUTATIONS = [(1.5, 0.10), (3, 0.03), (5, 0.01), (10, 0.003), (25, 0.0005)]
TAILLES = [(1.5, 0.15), (2.5, 0.03), (4, 0.008), (8, 0.0015), (20, 0.0002)]
VENTE = 20  # prix de vente = 20 × revenu par seconde

# Chaussures en retard sur la sous-zone : chance de capture, et seulement le plus commun
CAPTURE_RETARD = {0: 1.0, 1: 0.5, 2: 0.2}
CAPTURE_RETARD_MAX = 0.0  # trois paires de retard ou plus : rien
BONUS_CHANCE_PAR_PAIRE = 0.25  # chaque paire au-delà : chances des animaux rares × 1,25 (3 paires au plus)


def revenu_espece(s, rang_dans_sz):
    k = (s - 1) % 3 + 1
    return REVENU_1 * CROISSANCE_SZ ** (s - 1) * RANGS[k][rang_dans_sz - 1][0]


# --- Chaussures -------------------------------------------------------------------------------
PRIX_PAIRE_2 = 160
CROISSANCE_PRIX_PAIRE = 2.92


def prix_paire(p):
    return 0 if p == 1 else round_joli(PRIX_PAIRE_2 * CROISSANCE_PRIX_PAIRE ** (p - 2))


# --- Enclos -----------------------------------------------------------------------------------
NIVEAUX_ENCLOS = [  # (nom, places) : les sept premiers sont ceux de D-24, + 2 places par niveau
    ("Bois I", 10),
    ("Bois II", 12),
    ("Bois III", 14),
    ("Fer", 16),
    ("Or", 18),
    ("Diamant", 20),
    ("Rubis", 22),
    ("Émeraude", 24),
    ("Saphir", 26),
    ("Améthyste", 28),
    ("Obsidienne", 30),
    ("Platine", 32),
    ("Lave", 34),
    ("Arc-en-ciel", 36),
    ("Cosmique", 38),
    ("Galaxie", 40),
    ("Glace", 42),
    ("Corail", 44),
    ("Ambre", 46),
    ("Topaze", 48),
    ("Perle", 50),
    ("Onyx", 52),
    ("Néon", 54),
    ("Aurore", 56),
    ("Stellaire", 58),
    ("Infini", 60),
]
PRIX_ENCLOS_2 = 150
CROISSANCE_PRIX_ENCLOS = 11.2


def prix_enclos(e):  # prix pour passer au niveau e (1 = départ)
    return 0 if e == 1 else round_joli(PRIX_ENCLOS_2 * CROISSANCE_PRIX_ENCLOS ** (e - 2))


def round_joli(x):  # arrondi à 2 chiffres significatifs (prix lisibles : 1 500, 25 000, 3,4 M)
    if x < 100:
        return int(round(x))
    e = 10 ** (int(math.floor(math.log10(x))) - 1)
    return int(round(x / e) * e)


# --- Joueur automatique -----------------------------------------------------------------------
DUREE_SAUT = 9  # s : jauge, élan, vol, révélation, fondu
PART_SAUT = 0.35  # part du temps passée à sauter quand sauter peut améliorer l'enclos
GESTION = 0.92  # 8 % du temps à marcher, poser, vendre, acheter


class Joueur:
    def __init__(self, qte, part_saut, seed=1):
        self.rng = random.Random(seed)
        self.qte = qte
        self.part_saut = part_saut
        self.t = 0.0
        self.pieces = 0.0
        self.niveau = 1
        self.sueur = 0.0
        self.cage = 1
        self.paire = 1
        self.enclos = 1
        self.animaux = []  # revenus par seconde des animaux posés, du plus fort au plus faible
        self.jalons = {}
        self.achats = []
        self.dernier_achat = 0.0
        self.attente_max = 0.0  # plus longue attente entre deux achats pendant la première heure

    def force(self):
        return FORCE_DEPART + FORCE_PAR_NIVEAU * (self.niveau - 1)

    def sz_max(self):  # dernière sous-zone atteinte avec la force maximale et une jauge moyenne
        d = self.force() * STUDS_PAR_PUISSANCE + JAUGE_MOYENNE
        return max(1, min(SOUS_ZONES, int(d // LARGEUR_SZ) + 1))

    def cible(self):  # sous-zone visée : celle des chaussures, ou la plus lointaine atteinte
        return min(self.sz_max(), self.paire)

    def places(self):
        return NIVEAUX_ENCLOS[self.enclos - 1][1]

    def revenu(self):
        return sum(self.animaux)

    def tirage(self, s):
        k = (s - 1) % 3 + 1
        retard = s - self.paire
        if retard > 0:
            if self.rng.random() > CAPTURE_RETARD.get(retard, CAPTURE_RETARD_MAX):
                return None
            v = revenu_espece(s, 1)
        else:
            avance = min(3, -retard)
            bonus = (1 + BONUS_CHANCE_PAR_PAIRE) ** avance
            rangs = RANGS[k]
            poids = [rangs[0][1]] + [c * bonus for _, c in rangs[1:]]
            tot = sum(poids)
            x = self.rng.random() * tot
            i = 0
            while x > poids[i]:
                x -= poids[i]
                i += 1
            v = revenu_espece(s, i + 1)
            if k == 3 and self.rng.random() < SECRET[1] * bonus:
                v = REVENU_1 * CROISSANCE_SZ ** (s - 1) * SECRET[0]
        for m, c in MUTATIONS[::-1]:
            if self.rng.random() < c:
                v *= m
                break
        for m, c in TAILLES[::-1]:
            if self.rng.random() < c:
                v *= m
                break
        return v

    def attraper(self, v):
        if len(self.animaux) < self.places():
            self.animaux.append(v)
            self.animaux.sort(reverse=True)
        elif v > self.animaux[-1]:
            self.pieces += VENTE * self.animaux[-1]
            self.animaux[-1] = v
            self.animaux.sort(reverse=True)
        else:
            self.pieces += VENTE * v

    def acheter(self):
        while True:
            options = []
            if self.paire < SOUS_ZONES:
                options.append((prix_paire(self.paire + 1), "paire"))
            if self.cage < CAGES:
                options.append((prix_cage(self.cage + 1), "cage"))
            if self.enclos < len(NIVEAUX_ENCLOS):
                options.append((prix_enclos(self.enclos + 1), "enclos"))
            if not options:
                return
            prix, quoi = min(options)
            if prix > self.pieces:
                return
            self.pieces -= prix
            setattr(self, quoi, getattr(self, quoi) + 1)
            if self.t < 3600:
                self.attente_max = max(self.attente_max, self.t - self.dernier_achat)
            self.dernier_achat = self.t
            self.achats.append((self.t, quoi, getattr(self, quoi), prix))

    def squat(self, dt):
        self.sueur += dt * GESTION * REPS_PAR_S * sueur_rep(self.cage) * self.qte
        while self.sueur >= sueur_niveau(self.niveau):
            self.sueur -= sueur_niveau(self.niveau)
            self.niveau += 1

    def jalon(self):
        s = self.cible()
        if s not in self.jalons:
            self.jalons[s] = (self.t, self.niveau, self.cage, self.paire, self.enclos, self.revenu())

    def jouer(self, duree, pas=10.0):
        while self.t < duree and len(self.jalons) < SOUS_ZONES:
            # sauter vaut la peine si l'enclos n'est pas plein ou si la sous-zone visée peut l'améliorer
            s = self.cible()
            utile = len(self.animaux) < self.places() or revenu_espece(s, 1) * 3 > self.animaux[-1]
            part = self.part_saut if utile else 0.0
            if len(self.animaux) == 0:
                part = 1.0
            sauts = pas * GESTION * part / DUREE_SAUT
            n = int(sauts) + (1 if self.rng.random() < sauts - int(sauts) else 0)
            for _ in range(n):
                v = self.tirage(s)
                if v:
                    self.attraper(v)
            self.squat(pas * (1 - part))
            self.pieces += self.revenu() * pas
            self.t += pas
            self.acheter()
            self.jalon()
        return self


def hms(t):
    h, m = int(t // 3600), int(t % 3600 // 60)
    return f"{h} h {m:02d}" if h else f"{m} min {int(t % 60):02d}"


SUFFIXES = (  # abréviations anglaises dans toutes les langues (D-30)
    (1e30, " No"), (1e27, " Oc"), (1e24, " Sp"), (1e21, " Sx"), (1e18, " Qi"), (1e15, " Qa"), (1e12, " T"), (1e9, " B"),
    (1e6, " M"), (1e3, " K"),
)


def court(x):
    for seuil, suffixe in SUFFIXES:
        if x >= seuil:
            return f"{x / seuil:.3g}{suffixe}"
    return f"{x:.3g}"


def rapport(j):
    print("sous-zone | temps actif | niveau | force | cage | paire | enclos | revenu/s")
    for s in sorted(j.jalons):
        t, n, c, p, e, r = j.jalons[s]
        z, k = (s - 1) // 3 + 1, (s - 1) % 3 + 1
        print(f"{z}-{k:<7} | {hms(t):>11} | {n:>6} | {FORCE_DEPART + n - 1:>5} | {c:>4} | {p:>5} | {e:>6} | {court(r)}")
    print(f"plus longue attente entre deux achats (1re heure) : {hms(j.attente_max)}")


def tables():
    print("Sous-zone | début | niveau requis | sueur cumulée | revenu commun | prix paire | prix cage")
    for s in range(1, SOUS_ZONES + 1):
        d = debut_sz(s)
        niv = max(1, math.ceil((d - JAUGE_MOYENNE) / STUDS_PAR_PUISSANCE) - FORCE_DEPART + 1)
        print(
            f"{(s - 1) // 3 + 1}-{(s - 1) % 3 + 1} | {d} | {niv} | {court(sueur_cumulee(niv))} | "
            f"{court(revenu_espece(s, 1))} | {court(prix_paire(s))} | {court(prix_cage(s))}"
        )
    print("Enclos :")
    for e, (nom, places) in enumerate(NIVEAUX_ENCLOS, 1):
        print(f"  {nom}: {places} places, {court(prix_enclos(e))}")


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "actif"
    if mode == "tables":
        tables()
    elif mode == "afk":  # laisse son personnage s'entraîner, saute peu, ne touche pas les pastilles
        rapport(Joueur(QTE_AFK, 0.10).jouer(1000 * 3600))
    elif mode == "occasionnel":  # touche une pastille sur deux, saute moins souvent
        rapport(Joueur(1.25, 0.20).jouer(1000 * 3600))
    elif mode == "achats":  # achats de la première heure du joueur type
        j = Joueur(QTE_ACTIF, PART_SAUT).jouer(3600)
        for t, quoi, n, prix in j.achats:
            print(f"{hms(t):>11}  {quoi} {n}  ({court(prix)})")
    else:
        rapport(Joueur(QTE_ACTIF, PART_SAUT).jouer(1000 * 3600))
