# Modèle de progression (refait le 2026-12-09, P1) : formules d'équilibrage du jeu et joueurs automatiques.
# Suit les vraies règles du jeu : capture tirée dans la sous-zone d'atterrissage (D-40, D-41), chaussures qui ne
# changent que les chances de mutation et de taille, anneaux du vol, durée réelle d'un saut, premières captures
# scénarisées (Config/Animaux.DEBUT). Voir Conception/Progression.md. Bibliothèque standard seulement :
#   python outils/equilibrage/progression.py            -> rythme médian (4 parties) des trois joueurs types
#   python outils/equilibrage/progression.py actif      -> une partie du joueur appliqué, sous-zone par sous-zone
#   python outils/equilibrage/progression.py occasionnel -> joueur moins appliqué
#   python outils/equilibrage/progression.py afk        -> joueur qui laisse son personnage s'entraîner
#   python outils/equilibrage/progression.py debut      -> les 15 premières minutes, événement par événement
#   python outils/equilibrage/progression.py tables     -> tables de valeurs (prix, revenus, niveaux)
# Les valeurs ici sont la source des tables de Conception/Progression.md et de src/shared/Config/ (Squat, Animaux,
# Chaussures, Enclos) : si on en change une, on relance le modèle et on met les deux à jour.
# Depuis T-610 (2026-12-10), le modèle qui fait foi est progression.luau (prix × 3, remise du début, fin en 5 à 6 h).
import math
import random
import statistics
import sys

# --- Map --------------------------------------------------------------------------------------
ZONES = 20
SOUS_ZONES = 3 * ZONES
LARGEUR_SZ = 60  # studs par sous-zone (D-22)


def debut_sz(s):  # distance (studs) du début de la sous-zone s (1..60)
    return LARGEUR_SZ * (s - 1)


# --- Puissance et niveaux (Config/Squat) -------------------------------------------------------
PUISSANCE_DEPART = 40
STUDS_PAR_PUISSANCE = 0.5  # 120 niveaux par sous-zone
SUEUR_NIVEAU_1 = 6
CROISSANCE_NIVEAU = 1.00579  # 2^(1/120) : une sous-zone (120 niveaux) demande × 2 de sueur, autant que la cage suivante


def sueur_niveau(n):  # sueur pour passer du niveau n au niveau n + 1
    return SUEUR_NIVEAU_1 * CROISSANCE_NIVEAU ** (n - 1)


def sueur_cumulee(n):  # sueur totale pour atteindre le niveau n depuis le niveau 1
    r = CROISSANCE_NIVEAU
    return SUEUR_NIVEAU_1 * (r ** (n - 1) - 1) / (r - 1)


def niveau_pour(s):  # niveau de squat qui fait atteindre le début de la sous-zone s (sans anneau)
    return max(1, math.ceil(debut_sz(s) / STUDS_PAR_PUISSANCE) - PUISSANCE_DEPART + 1)


# --- Cage à squat (Config/Squat) ---------------------------------------------------------------
REPS_PAR_S = 2
CAGES = 60
MULT_CAGE = 2.0
PRIX_CAGE_2 = 50
CROISSANCE_PRIX_CAGE = 3.95


def sueur_rep(c):
    return MULT_CAGE ** (c - 1)


def prix_cage(c):
    return 0 if c <= 1 else round_joli(PRIX_CAGE_2 * CROISSANCE_PRIX_CAGE ** (c - 2))


# Pastille : × 2 pendant 2,5 s, une toutes les 5 s ; « En feu » × 2,5. Moyenne sur le temps de squat :
QTE = {"actif": 1.55, "occasionnel": 1.25, "afk": 1.0}

# --- Animaux (Config/Animaux, Mutations, Tailles) ----------------------------------------------
REVENU_1 = 1.0
CROISSANCE_SZ = 2.45
RANGS = {  # (valeur × le plus commun, chance)
    1: [(1.0, 0.75), (2.0, 0.20), (5.0, 0.05)],
    2: [(1.0, 0.80), (3.0, 0.20)],
    3: [(1.0, 0.75), (2.0, 0.20), (5.0, 0.05)],
}
SECRET = (100.0, 0.001)  # sous-zone 3 seulement, tiré avant les autres
MUTATIONS = [  # (id, valeur, chance)
    ("Dore", 1.5, 0.10), ("Cristal", 3, 0.03), ("Emeraude", 4, 0.02), ("Flamme", 5, 0.01),
    ("Foudre", 10, 0.003), ("Diamant", 15, 0.001), ("Galaxie", 25, 0.0005),
]
TAILLES = [
    ("Grand", 1.5, 0.15), ("Enorme", 2.5, 0.03), ("Geant", 4, 0.008), ("Colossal", 8, 0.0015), ("Titan", 20, 0.0002),
]
VENTE = 20

# Premières captures scénarisées (n° de capture du joueur -> ce qui est garanti). rang : dans la sous-zone (borné).
DEBUT = {
    1: {"rang": 1},
    2: {"rang": 2},
    3: {"mutation": "Dore"},
    5: {"taille": "Grand"},
    7: {"rang": 3},
    10: {"mutation": "Cristal"},
    14: {"rang": 3, "taille": "Enorme"},
    20: {"mutation": "Flamme"},
}


def revenu_espece(s, rang):  # rang 1.. dans la sous-zone, 0 = secret
    base = REVENU_1 * CROISSANCE_SZ ** (s - 1)
    if rang == 0:
        return base * SECRET[0]
    return base * RANGS[(s - 1) % 3 + 1][rang - 1][0]


# --- Chaussures (Config/Chaussures) ------------------------------------------------------------
PRIX_PAIRE_2 = 120
CROISSANCE_PRIX_PAIRE = 3.95
CHANCE_PAIRE = 0.75  # paire n : chances de mutation et de taille × (1 + 0,75 × ln n) : × 1,52 pour la 2e, × 4,07 pour la 60e


def bonus_paire(n):
    return 1 + CHANCE_PAIRE * math.log(max(n, 1))


def prix_paire(p):
    return 0 if p <= 1 else round_joli(PRIX_PAIRE_2 * CROISSANCE_PRIX_PAIRE ** (p - 2))


# --- Enclos (Config/Enclos) ---------------------------------------------------------------------
NIVEAUX_ENCLOS = [
    ("Bois I", 10), ("Bois II", 12), ("Bois III", 14), ("Fer", 16), ("Or", 18), ("Diamant", 20), ("Rubis", 22),
    ("Émeraude", 24), ("Saphir", 26), ("Améthyste", 28), ("Obsidienne", 30), ("Platine", 32), ("Lave", 34),
    ("Arc-en-ciel", 36), ("Cosmique", 38), ("Galaxie", 40), ("Glace", 42), ("Corail", 44), ("Ambre", 46),
    ("Topaze", 48), ("Perle", 50), ("Onyx", 52), ("Néon", 54), ("Aurore", 56), ("Stellaire", 58), ("Infini", 60),
]
PRIX_ENCLOS_2 = 80
CROISSANCE_PRIX_ENCLOS = 25.2  # ≈ 3,95^2,35 : un niveau toutes les deux à trois sous-zones


def prix_enclos(e):
    return 0 if e <= 1 else round_joli(PRIX_ENCLOS_2 * CROISSANCE_PRIX_ENCLOS ** (e - 2))


def round_joli(x):  # deux chiffres significatifs (prix lisibles)
    if x < 100:
        return int(round(x))
    e = 10 ** (int(math.floor(math.log10(x))) - 1)
    return int(round(x / e) * e)


# --- Saut (Config/Saut) ---------------------------------------------------------------------------
ANNEAU_BONUS = 0.02
ANNEAUX = {"actif": 3, "occasionnel": 2, "afk": 1}  # anneaux traversés en moyenne par saut
PART_SAUT = {"actif": 0.40, "occasionnel": 0.30, "afk": 0.12}  # part du temps à sauter quand c'est utile
GESTION = 0.90  # 10 % du temps à marcher, poser, vendre, acheter


def duree_saut(d, anneaux):  # aire, jauge, charge, vol, anneaux, révélation, fondu, retour à l'aire
    return 10.5 + min(3.5, d / 300) + 0.6 * anneaux


# --- Joueur automatique ---------------------------------------------------------------------------
class Joueur:
    def __init__(self, profil="actif", seed=1, journal=False):
        self.rng = random.Random(seed)
        self.qte, self.anneaux, self.part_saut = QTE[profil], ANNEAUX[profil], PART_SAUT[profil]
        self.t = 0.0
        self.pieces = 0.0
        self.niveau, self.sueur, self.cage, self.paire, self.enclos = 1, 0.0, 1, 1, 1
        self.animaux = []
        self.captures = 0
        self.especes = set()
        self.jalons = {}
        self.achats = []
        self.dernier_achat = 0.0
        self.attentes = {}  # plus longue attente entre deux achats avant 15 min, 1 h
        self.journal = [] if journal else None

    def note(self, texte):
        if self.journal is not None:
            self.journal.append((self.t, texte))

    def distance(self):
        d = (PUISSANCE_DEPART + self.niveau - 1) * STUDS_PAR_PUISSANCE
        return d * (1 + ANNEAU_BONUS * self.anneaux)

    def sz(self):
        return max(1, min(SOUS_ZONES, int(self.distance() // LARGEUR_SZ) + 1))

    def places(self):
        return NIVEAUX_ENCLOS[self.enclos - 1][1]

    def parmi(self, liste, bonus, impose):
        if impose:
            return next(v for i, v, _ in liste if i == impose)
        x = self.rng.random()
        for i, v, c in reversed(liste):
            x -= c * bonus
            if x < 0:
                return v
        return 1

    def tirage(self, s):
        self.captures += 1
        k = (s - 1) % 3 + 1
        regle = DEBUT.get(self.captures, {})
        if "rang" in regle:
            rang = min(regle["rang"], len(RANGS[k]))
        elif k == 3 and self.rng.random() < SECRET[1]:
            rang = 0
        else:
            x, rang = self.rng.random(), 1
            for i, (_, c) in enumerate(RANGS[k]):
                x -= c
                if x < 0:
                    rang = i + 1
                    break
        b = bonus_paire(self.paire)
        mut = self.parmi(MUTATIONS, b, regle.get("mutation"))
        tai = self.parmi(TAILLES, b, regle.get("taille"))
        if (s, rang) not in self.especes:
            self.especes.add((s, rang))
            self.note(f"nouvelle espèce ({zs(s)}, rang {rang or 'secret'})")
        if mut > 1 or tai > 1:
            self.note(f"capture × {mut:g} mutation, × {tai:g} taille")
        return revenu_espece(s, rang) * mut * tai

    def attraper(self, v):
        if len(self.animaux) < self.places():
            self.animaux.append(v)
        elif v > self.animaux[-1]:
            self.pieces += VENTE * self.animaux[-1]
            self.animaux[-1] = v
        else:
            self.pieces += VENTE * v
        self.animaux.sort(reverse=True)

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
            for limite in (900, 3600):
                if self.t <= limite:
                    self.attentes[limite] = max(self.attentes.get(limite, 0), self.t - self.dernier_achat)
            self.dernier_achat = self.t
            self.achats.append((self.t, quoi, getattr(self, quoi), prix))
            self.note(f"achat {quoi} {getattr(self, quoi)} ({court(prix)})")

    def squat(self, dt):
        avant = self.niveau
        self.sueur += dt * GESTION * REPS_PAR_S * sueur_rep(self.cage) * self.qte
        while self.sueur >= sueur_niveau(self.niveau):
            self.sueur -= sueur_niveau(self.niveau)
            self.niveau += 1
        return self.niveau - avant

    def jouer(self, duree, pas=5.0):
        while self.t < duree and len(self.jalons) < SOUS_ZONES:
            s = self.sz()
            if s not in self.jalons:
                self.jalons[s] = (self.t, self.niveau, self.cage, self.paire, self.enclos, sum(self.animaux))
                self.note(f"arrivée en {zs(s)}")
            utile = len(self.animaux) < self.places() or revenu_espece(s, 1) * 2 > self.animaux[-1]
            part = 1.0 if not self.animaux else (self.part_saut if utile else 0.0)
            temps_saut = pas * GESTION * part
            if temps_saut:
                self.reste_saut = getattr(self, "reste_saut", 0.0) + temps_saut
                while self.reste_saut >= (ds := duree_saut(self.distance(), self.anneaux)):
                    self.reste_saut -= ds
                    self.attraper(self.tirage(s))
            self.squat(pas * (1 - part))
            self.pieces += sum(self.animaux) * pas
            self.t += pas
            self.acheter()
        return self


def zs(s):
    return f"{(s - 1) // 3 + 1}-{(s - 1) % 3 + 1}"


def hms(t):
    h, m = int(t // 3600), int(t % 3600 // 60)
    return f"{h} h {m:02d}" if h else f"{m} min {int(t % 60):02d}"


SUFFIXES = ((1e36, " Ud"), (1e33, " Dc"), (1e30, " No"), (1e27, " Oc"), (1e24, " Sp"), (1e21, " Sx"), (1e18, " Qi"), (1e15, " Qa"), (1e12, " T"),
            (1e9, " B"), (1e6, " M"), (1e3, " K"))


def court(x):
    for seuil, suffixe in SUFFIXES:
        if x >= seuil:
            return f"{x / seuil:.3g}{suffixe}"
    return f"{x:.3g}"


def rapport(j):
    print("sous-zone | temps | niveau | cage | paire | enclos | revenu/s")
    for s in sorted(j.jalons):
        t, n, c, p, e, r = j.jalons[s]
        print(f"{zs(s):<9} | {hms(t):>11} | {n:>6} | {c:>4} | {p:>5} | {e:>6} | {court(r)}")
    print(f"plus longue attente entre deux achats : {hms(j.attentes.get(900, 0))} (15 min), "
          f"{hms(j.attentes.get(3600, 0))} (1 h)")


def tables():
    print("sous-zone | début | niveau | sueur cumulée | revenu commun | paire | cage")
    for s in range(1, SOUS_ZONES + 1):
        n = niveau_pour(s)
        print(f"{zs(s)} | {debut_sz(s)} | {n} | {court(sueur_cumulee(n))} | {court(revenu_espece(s, 1))} | "
              f"{court(prix_paire(s))} | {court(prix_cage(s))}")
    print("Enclos :")
    for e, (nom, places) in enumerate(NIVEAUX_ENCLOS, 1):
        print(f"  {nom}: {places} places, {court(prix_enclos(e))}")


def rythme(graines=4):  # médiane de plusieurs parties : arrivée au début de chaque zone, pour les trois joueurs
    profils = ("actif", "occasionnel", "afk")
    parties = {p: [Joueur(p, g).jouer(1000 * 3600).jalons for g in range(graines)] for p in profils}
    print("arrivée en | " + " | ".join(profils))
    for s in [2, 3] + list(range(4, SOUS_ZONES + 1, 3)) + [SOUS_ZONES]:
        ts = [statistics.median(j[s][0] if s in j else math.inf for j in parties[p]) for p in profils]
        print(f"{zs(s):<10} | " + " | ".join(hms(t) if t < math.inf else "-" for t in ts))


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "rythme"
    if mode == "rythme":
        rythme()
    elif mode == "tables":
        tables()
    elif mode == "debut":
        j = Joueur("actif", 1, journal=True).jouer(900)
        for t, texte in j.journal:
            print(f"{hms(t):>11}  {texte}")
        print(f"niveau {j.niveau}, {len(j.especes)} espèces, {len(j.achats)} achats, revenu {court(sum(j.animaux))}/s")
    else:
        rapport(Joueur(mode, 1).jouer(1000 * 3600))
