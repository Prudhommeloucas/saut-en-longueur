--!nocheck
-- Modèle de progression, version Luau de `progression.py` (2026-12-10, P2, T-610) : mêmes règles et mêmes joueurs
-- automatiques, à lancer sans Python, dans execute_luau du MCP Roblox Studio (contexte Edit) ou dans la barre de
-- commande de Studio. Il renvoie son rapport en texte. Choisir le mode plus bas (MODE).
--   "rythme" : médiane de 4 parties des trois joueurs types, arrivée au début de chaque zone
--   "debut"  : les 25 premières minutes du joueur appliqué, événement par événement
--   "tables" : prix de la cage, des paires et de l'enclos, revenu du plus commun par sous-zone
-- Les valeurs ici doivent rester celles de src/shared/Config/ (Squat, Animaux, Chaussures, Enclos) et de
-- Conception/Progression.md : si on en change une, on relance le modèle et on met les trois à jour.
-- Nouveau à T-610 (2026-12-10) : prix en × 3 par niveau (au lieu de × 3,95) pour finir le couloir en 5 à 6 h, et remise
-- du début (REMISE_*) pour des 25 premières minutes sans blocage ; la durée d'un saut peut compter la marche (MARCHE).
-- Depuis T-610, c'est ce modèle qui fait foi : progression.py garde les réglages du 2026-12-09.
-- T-308 (2026-12-15) : durée d'un saut (SAUT_BASE) et temps utile (GESTION) mesurés en jeu avec le joueur automatique
-- (joueur_auto.luau, profil « bot » ici) ; sueur et prix réglés d'après eux (D-58).

-- Réglages d'un essai sans toucher au fichier (T-308) : _G.PROGRESSION_REGLAGES = { MODE = "debut", PROFIL_DEBUT = "bot",
-- SAUT_BASE = 16, NIVEAUX_ENCLOS = 7, ... } avant de lancer le modèle (clé = nom d'une valeur réglable plus bas)
local R = _G.PROGRESSION_REGLAGES or {} -- selene: allow(global_usage)
local MODE = R.MODE or "rythme"
local GRAINES = R.GRAINES or 4

-- Map
local SOUS_ZONES = R.SOUS_ZONES or 60
local LARGEUR_SZ = R.LARGEUR_SZ or 60

-- Puissance et niveaux (Config/Squat)
local PUISSANCE_DEPART = R.PUISSANCE_DEPART or 40
local STUDS_PAR_PUISSANCE = R.STUDS_PAR_PUISSANCE or 0.5
local SUEUR_NIVEAU_1 = R.SUEUR_NIVEAU_1 or 4.5 -- T-308 (D-58), avant 6
local CROISSANCE_NIVEAU = R.CROISSANCE_NIVEAU or 1.00579

-- Cage (Config/Squat)
local REPS_PAR_S = R.REPS_PAR_S or 2
local CAGES = R.CAGES or 60
local MULT_CAGE = R.MULT_CAGE or 2
local PRIX_CAGE_2 = R.PRIX_CAGE_2 or 50
local CROISSANCE_PRIX_CAGE = R.CROISSANCE_PRIX_CAGE or 2.95 -- T-308 (D-58), avant 3

-- Remise du début (Config/Squat.remise) : prix du niveau n × REMISE_DEPART au niveau 2, × REMISE au niveau REPRISE,
-- entre les deux en progression géométrique, puis la remise s'efface jusqu'à FIN_REMISE (prix pleins). L'enclos a ses
-- propres bornes (REPRISE_ENCLOS, FIN_REMISE_ENCLOS). REMISE_DEPART = REMISE = 1 : pas de remise.
local REMISE_DEPART = R.REMISE_DEPART or 0.12
local REMISE = R.REMISE or 0.1
local REPRISE = R.REPRISE or 18
local FIN_REMISE = R.FIN_REMISE or 34
local REPRISE_ENCLOS = R.REPRISE_ENCLOS or 8
local FIN_REMISE_ENCLOS = R.FIN_REMISE_ENCLOS or 15

-- Pastille : moyenne du multiplicateur de répétitions sur le temps de squat
-- « bot » : le joueur automatique de joueur_auto.luau (T-308), toutes les pastilles touchées, aucun anneau ; réel :
-- une pastille toutes les 4 à 6 s, × 2 pendant 2,5 s puis × 2,5 après dix de suite (Config/Squat), soit ≈ 1,75
local QTE = { actif = 1.55, occasionnel = 1.25, afk = 1.0, bot = 1.75 }

-- Animaux
local REVENU_1 = R.REVENU_1 or 1
local CROISSANCE_SZ = R.CROISSANCE_SZ or 2.45
local RANGS = {
	{ { 1, 0.75 }, { 2, 0.20 }, { 5, 0.05 } },
	{ { 1, 0.80 }, { 3, 0.20 } },
	{ { 1, 0.75 }, { 2, 0.20 }, { 5, 0.05 } },
}
local SECRET = { 100, 0.001 }
local MUTATIONS = {
	{ "Dore", 1.5, 0.10 },
	{ "Cristal", 3, 0.03 },
	{ "Emeraude", 4, 0.02 },
	{ "Flamme", 5, 0.01 },
	{ "Foudre", 10, 0.003 },
	{ "Diamant", 15, 0.001 },
	{ "Galaxie", 25, 0.0005 },
}
local TAILLES = {
	{ "Grand", 1.5, 0.15 },
	{ "Enorme", 2.5, 0.03 },
	{ "Geant", 4, 0.008 },
	{ "Colossal", 8, 0.0015 },
	{ "Titan", 20, 0.0002 },
}
local VENTE = R.VENTE or 20
local DEBUT = {
	[1] = { rang = 1 },
	[2] = { rang = 2 },
	[3] = { mutation = "Dore" },
	[5] = { taille = "Grand" },
	[7] = { rang = 3 },
	[10] = { mutation = "Cristal" },
	[14] = { rang = 3, taille = "Enorme" },
	[20] = { mutation = "Flamme" },
}

-- Chaussures
local PRIX_PAIRE_2 = R.PRIX_PAIRE_2 or 120
local CROISSANCE_PRIX_PAIRE = R.CROISSANCE_PRIX_PAIRE or 2.95 -- T-308 (D-58), avant 3
local CHANCE_PAIRE = R.CHANCE_PAIRE or 0.15 -- D-46 (2026-12-10), avant 0,75

-- Enclos
local PLACES_ENCLOS =
	{ 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 42, 44, 46, 48, 50, 52, 54, 56, 58, 60 }
-- Niveaux d'enclos achetables (le jeu n'en a que 7 tant que T-409 n'a pas fait les clôtures suivantes)
local NIVEAUX_ENCLOS = R.NIVEAUX_ENCLOS or #PLACES_ENCLOS
local PRIX_ENCLOS_2 = R.PRIX_ENCLOS_2 or 80
local CROISSANCE_PRIX_ENCLOS = 3 ^ 2.35

-- Saut : 25 % du temps à gérer (poser, vendre, acheter ; 10 % avant la mesure de T-308) ; la marche de l'enclos à l'aire de saut et retour compte
-- dans chaque saut : MARCHE studs à VITESSE_MARCHE (Config/Personnage).
local ANNEAU_BONUS = R.ANNEAU_BONUS or 0.02
local ANNEAUX = { actif = 3, occasionnel = 2, afk = 1, bot = 0 }
local PART_SAUT = { actif = 0.40, occasionnel = 0.30, afk = 0.12, bot = 0.40 }
-- Durée d'un saut, du départ vers l'aire au retour à la machine : SAUT_BASE + min(3,5, distance / 300) + 0,6 par anneau
local SAUT_BASE = R.SAUT_BASE or 15.7 -- mesuré en jeu par le joueur automatique (T-308) ; 10,5 avant
local PROFIL_DEBUT = R.PROFIL_DEBUT or "actif" -- joueur suivi par le mode "debut"
local GESTION = R.GESTION or 0.75 -- part du temps utile, calée sur le joueur automatique (T-308) ; 0,9 avant
local MARCHE = R.MARCHE or 0 -- studs aller-retour par saut (0 : comme progression.py, la marche est dans la durée de base)
local VITESSE_MARCHE = R.VITESSE_MARCHE or 24

local function joli(x)
	if x < 100 then
		return math.round(x)
	end
	local e = 10 ^ (math.floor(math.log10(x)) - 1)
	return math.round(x / e) * e
end

local function remise(n, reprise, fin)
	if n <= reprise then
		local a = math.clamp((n - 2) / (reprise - 2), 0, 1)
		return REMISE_DEPART ^ (1 - a) * REMISE ^ a
	end
	return REMISE ^ math.clamp((fin - n) / (fin - reprise), 0, 1)
end

local function sueurNiveau(n)
	return SUEUR_NIVEAU_1 * CROISSANCE_NIVEAU ^ (n - 1)
end

local function prixCage(c)
	return if c <= 1 then 0 else joli(PRIX_CAGE_2 * CROISSANCE_PRIX_CAGE ^ (c - 2) * remise(c, REPRISE, FIN_REMISE))
end

local function prixPaire(p)
	return if p <= 1 then 0 else joli(PRIX_PAIRE_2 * CROISSANCE_PRIX_PAIRE ^ (p - 2) * remise(p, REPRISE, FIN_REMISE))
end

local function prixEnclos(e)
	return if e <= 1
		then 0
		else joli(PRIX_ENCLOS_2 * CROISSANCE_PRIX_ENCLOS ^ (e - 2) * remise(e, REPRISE_ENCLOS, FIN_REMISE_ENCLOS))
end

local function revenuEspece(s, rang)
	local base = REVENU_1 * CROISSANCE_SZ ^ (s - 1)
	if rang == 0 then
		return base * SECRET[1]
	end
	return base * RANGS[(s - 1) % 3 + 1][rang][1]
end

local function dureeSaut(d, anneaux)
	return SAUT_BASE + math.min(3.5, d / 300) + 0.6 * anneaux + MARCHE / VITESSE_MARCHE
end

local function zs(s)
	return string.format("%d-%d", (s - 1) // 3 + 1, (s - 1) % 3 + 1)
end

local function hms(t)
	if t == math.huge then
		return "-"
	end
	local h, m = t // 3600, t % 3600 // 60
	if h > 0 then
		return string.format("%d h %02d", h, m)
	end
	return string.format("%d min %02d", m, t % 60)
end

local SUFFIXES = {
	{ 1e36, " Ud" },
	{ 1e33, " Dc" },
	{ 1e30, " No" },
	{ 1e27, " Oc" },
	{ 1e24, " Sp" },
	{ 1e21, " Sx" },
	{ 1e18, " Qi" },
	{ 1e15, " Qa" },
	{ 1e12, " T" },
	{ 1e9, " B" },
	{ 1e6, " M" },
	{ 1e3, " K" },
}
local function court(x)
	for _, s in SUFFIXES do
		if x >= s[1] then
			return string.format("%.3g%s", x / s[1], s[2])
		end
	end
	return string.format("%.3g", x)
end

-- Joueur automatique
local Joueur = {}
Joueur.__index = Joueur

function Joueur.new(profil, graine, journal)
	local j = setmetatable({}, Joueur)
	j.rng = Random.new(graine)
	j.qte, j.anneaux, j.partSaut = QTE[profil], ANNEAUX[profil], PART_SAUT[profil]
	j.t, j.pieces = 0, 0
	j.niveau, j.sueur, j.cage, j.paire, j.enclos = 1, 0, 1, 1, 1
	j.animaux = {}
	j.captures = 0
	j.especes = {}
	j.nbEspeces = 0
	j.jalons = {}
	j.nbJalons = 0
	j.achats = 0
	j.dernierAchat = 0
	j.attentes = {}
	j.resteSaut = 0
	j.journal = if journal then {} else nil
	return j
end

function Joueur:note(texte)
	if self.journal then
		table.insert(self.journal, string.format("%11s  %s", hms(self.t), texte))
	end
end

function Joueur:distance()
	return (PUISSANCE_DEPART + self.niveau - 1) * STUDS_PAR_PUISSANCE * (1 + ANNEAU_BONUS * self.anneaux)
end

function Joueur:sz()
	return math.clamp(math.floor(self:distance() / LARGEUR_SZ) + 1, 1, SOUS_ZONES)
end

function Joueur:parmi(liste, bonus, impose)
	if impose then
		for _, e in liste do
			if e[1] == impose then
				return e[2]
			end
		end
	end
	local x = self.rng:NextNumber()
	for i = #liste, 1, -1 do
		x -= liste[i][3] * bonus
		if x < 0 then
			return liste[i][2]
		end
	end
	return 1
end

function Joueur:tirage(s)
	self.captures += 1
	local k = (s - 1) % 3 + 1
	local regle = DEBUT[self.captures] or {}
	local rang
	if regle.rang then
		rang = math.min(regle.rang, #RANGS[k])
	elseif k == 3 and self.rng:NextNumber() < SECRET[2] then
		rang = 0
	else
		local x = self.rng:NextNumber()
		rang = 1
		for i, e in RANGS[k] do
			x -= e[2]
			if x < 0 then
				rang = i
				break
			end
		end
	end
	local b = 1 + CHANCE_PAIRE * math.log(math.max(self.paire, 1))
	local mut = self:parmi(MUTATIONS, b, regle.mutation)
	local tai = self:parmi(TAILLES, b, regle.taille)
	local cle = s * 10 + rang
	if not self.especes[cle] then
		self.especes[cle] = true
		self.nbEspeces += 1
		self:note(string.format("nouvelle espèce (%s, rang %s)", zs(s), if rang == 0 then "secret" else rang))
	end
	return revenuEspece(s, rang) * mut * tai
end

function Joueur:places()
	return PLACES_ENCLOS[self.enclos]
end

function Joueur:attraper(v)
	local a = self.animaux
	if #a < self:places() then
		table.insert(a, v)
	elseif v > a[#a] then
		self.pieces += VENTE * a[#a]
		a[#a] = v
	else
		self.pieces += VENTE * v
	end
	table.sort(a, function(x, y)
		return x > y
	end)
end

function Joueur:acheter()
	while true do
		local prix, quoi = math.huge, nil
		if self.paire < SOUS_ZONES and prixPaire(self.paire + 1) < prix then
			prix, quoi = prixPaire(self.paire + 1), "paire"
		end
		if self.cage < CAGES and prixCage(self.cage + 1) < prix then
			prix, quoi = prixCage(self.cage + 1), "cage"
		end
		if self.enclos < NIVEAUX_ENCLOS and prixEnclos(self.enclos + 1) < prix then
			prix, quoi = prixEnclos(self.enclos + 1), "enclos"
		end
		if not quoi or prix > self.pieces then
			return
		end
		self.pieces -= prix
		self[quoi] += 1
		for _, limite in { 900, 1500, 3600 } do
			if self.t <= limite then
				self.attentes[limite] = math.max(self.attentes[limite] or 0, self.t - self.dernierAchat)
			end
		end
		self.dernierAchat = self.t
		self.achats += 1
		self:note(string.format("achat %s %d (%s)", quoi, self[quoi], court(prix)))
	end
end

function Joueur:squat(dt)
	self.sueur += dt * GESTION * REPS_PAR_S * MULT_CAGE ^ (self.cage - 1) * self.qte
	while self.sueur >= sueurNiveau(self.niveau) do
		self.sueur -= sueurNiveau(self.niveau)
		self.niveau += 1
	end
end

function Joueur:somme()
	local t = 0
	for _, v in self.animaux do
		t += v
	end
	return t
end

function Joueur:jouer(duree)
	local pas = 5
	while self.t < duree and self.nbJalons < SOUS_ZONES do
		local s = self:sz()
		if not self.jalons[s] then
			self.jalons[s] = self.t
			self.nbJalons += 1
			self:note("arrivée en " .. zs(s))
		end
		local a = self.animaux
		local utile = #a < self:places() or revenuEspece(s, 1) * 2 > a[#a]
		local part = if #a == 0 then 1 else (if utile then self.partSaut else 0)
		local tempsSaut = pas * GESTION * part
		if tempsSaut > 0 then
			self.resteSaut += tempsSaut
			while true do
				local ds = dureeSaut(self:distance(), self.anneaux)
				if self.resteSaut < ds then
					break
				end
				self.resteSaut -= ds
				self:attraper(self:tirage(s))
			end
		end
		self:squat(pas * (1 - part))
		self.pieces += self:somme() * pas
		self.t += pas
		self:acheter()
	end
	return self
end

local lignes = {}
local function sortie(x)
	table.insert(lignes, x)
end

if MODE == "rythme" then
	local profils = R.PROFILS or { "actif", "occasionnel", "afk" }
	local parties = {}
	for _, p in profils do
		parties[p] = {}
		for g = 1, GRAINES do
			table.insert(parties[p], Joueur.new(p, g):jouer(R.DUREE or 1000 * 3600))
			task.wait()
		end
	end
	sortie("arrivée en | " .. table.concat(profils, " | "))
	local cibles = { 2, 3 }
	for s = 4, SOUS_ZONES, 3 do
		table.insert(cibles, s)
	end
	table.insert(cibles, SOUS_ZONES)
	for _, s in cibles do
		local cases = {}
		for _, p in profils do
			local ts = {}
			for _, j in parties[p] do
				table.insert(ts, j.jalons[s] or math.huge)
			end
			table.sort(ts)
			table.insert(cases, hms((ts[GRAINES // 2] + ts[GRAINES // 2 + 1]) / 2))
		end
		sortie(zs(s) .. " | " .. table.concat(cases, " | "))
	end
	local j = parties[profils[1]][1]
	sortie(
		string.format(
			"%s : plus longue attente entre deux achats %s (15 min), %s (25 min), %s (1 h)",
			profils[1],
			hms(j.attentes[900] or 0),
			hms(j.attentes[1500] or 0),
			hms(j.attentes[3600] or 0)
		)
	)
elseif MODE == "debut" then
	local j = Joueur.new(PROFIL_DEBUT, 1, true):jouer(1500)
	for _, l in j.journal do
		sortie(l)
	end
	sortie(
		string.format(
			"niveau %d, %d espèces, %d achats, revenu %s/s ; attente max %s",
			j.niveau,
			j.nbEspeces,
			j.achats,
			court(j:somme()),
			hms(j.attentes[1500] or 0)
		)
	)
else
	sortie("sous-zone | revenu commun | paire | cage | enclos")
	for s = 1, SOUS_ZONES do
		sortie(
			string.format(
				"%s | %s | %s | %s | %s",
				zs(s),
				court(revenuEspece(s, 1)),
				court(prixPaire(s)),
				court(prixCage(s)),
				if s <= #PLACES_ENCLOS then court(prixEnclos(s)) else ""
			)
		)
	end
end

return table.concat(lignes, "\n")
