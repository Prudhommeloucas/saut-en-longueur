-- Météo par biome (H-052) : particules autour de la caméra du joueur quand il est au-dessus d'une zone du couloir
-- (biome lu par le contrôleur Ambiance). Rien au spawn. Côté joueur seulement, rien n'est envoyé au serveur.
local Meteo = {}

-- Zone d'émission : un carré de TAILLE studs, à HAUTEUR au-dessus de la caméra (au-dessous pour ce qui monte),
-- décalé de AVANCE studs devant elle, à plat : en vol, les particules apparaissent devant le joueur
Meteo.TAILLE = 150
Meteo.HAUTEUR = 30
-- Profondeur sous la caméra d'où partent ce qui monte (braises, étincelles de lave)
Meteo.PROFONDEUR = 15
Meteo.AVANCE = 35
-- Débit multiplié sur téléphone et tablette (écran tactile sans clavier)
Meteo.FACTEUR_TACTILE = 0.6
-- Allongement des particules étirées dans le sens de leur chute (Squash : plus négatif = plus long et plus fin)
Meteo.ETIREMENT = -2.5

local CARRE = "rbxasset://textures/particles/SquareParticle.png"
local ETOILE = "rbxasset://textures/particles/sparkles_main.dds"

-- Genres de particules. taille et vitesse : de … à (studs, studs par seconde) ; duree : de … à (s) ;
-- sens : "bas" (tombe), "haut" (monte, émis sous la caméra) ou "tous" (flotte) ; rotation : degrés par seconde au plus ;
-- ecart : angle de dispersion (degrés) ; lumiere : 0 à 1 (brille dans le noir) ; scintille : s'allume et s'éteint ;
-- etire : particule allongée dans le sens du mouvement (pluie, étoiles filantes) ; fin : taille à la fin (part du début)
Meteo.GENRES = {
	neige = {
		texture = CARRE,
		taille = { 0.35, 0.6 },
		vitesse = { 6, 9 },
		sens = "bas",
		duree = { 6, 8 },
		rotation = 60,
		ecart = 15,
	},
	plumes = {
		texture = CARRE,
		taille = { 0.5, 0.8 },
		vitesse = { 2, 4 },
		sens = "bas",
		duree = { 8, 10 },
		rotation = 90,
		ecart = 30,
	},
	feuilles = {
		texture = CARRE,
		taille = { 0.6, 0.9 },
		vitesse = { 3, 5 },
		sens = "bas",
		duree = { 8, 10 },
		rotation = 140,
		ecart = 25,
		acceleration = Vector3.new(1.5, 0, 1),
	},
	pluie = {
		texture = CARRE,
		taille = { 0.3, 0.4 },
		vitesse = { 70, 85 },
		sens = "bas",
		duree = { 1, 1.4 },
		ecart = 3,
		etire = true,
	},
	sable = {
		texture = CARRE,
		taille = { 0.15, 0.3 },
		vitesse = { 1, 3 },
		sens = "tous",
		duree = { 4, 6 },
		rotation = 90,
		ecart = 180,
		acceleration = Vector3.new(14, -1, 5),
	},
	poussiere = {
		texture = CARRE,
		taille = { 0.15, 0.3 },
		vitesse = { 0.3, 1 },
		sens = "tous",
		duree = { 6, 9 },
		ecart = 180,
		fin = 0.3,
	},
	braises = {
		texture = CARRE,
		taille = { 0.4, 0.7 },
		vitesse = { 5, 9 },
		sens = "haut",
		duree = { 4, 6 },
		rotation = 120,
		ecart = 25,
		lumiere = 1,
		fin = 0,
		acceleration = Vector3.new(0, 2, 0),
	},
	etincellesLave = {
		texture = CARRE,
		taille = { 0.25, 0.4 },
		vitesse = { 25, 38 },
		sens = "haut",
		duree = { 2, 3 },
		ecart = 35,
		lumiere = 1,
		fin = 0.3,
		etire = true,
		acceleration = Vector3.new(0, -30, 0),
	},
	cendres = {
		texture = CARRE,
		taille = { 0.25, 0.4 },
		vitesse = { 2, 4 },
		sens = "bas",
		duree = { 7, 9 },
		rotation = 60,
		ecart = 30,
	},
	lucioles = {
		texture = CARRE,
		taille = { 0.25, 0.35 },
		vitesse = { 0.5, 1.5 },
		sens = "tous",
		duree = { 5, 8 },
		ecart = 180,
		lumiere = 1,
		scintille = true,
	},
	pollen = {
		texture = CARRE,
		taille = { 0.15, 0.25 },
		vitesse = { 0.5, 1.5 },
		sens = "tous",
		duree = { 6, 9 },
		ecart = 180,
		scintille = true,
	},
	confettis = {
		texture = CARRE,
		taille = { 0.4, 0.6 },
		vitesse = { 4, 6 },
		sens = "bas",
		duree = { 6, 8 },
		rotation = 200,
		ecart = 20,
	},
	etincelles = {
		texture = ETOILE,
		taille = { 0.5, 0.9 },
		vitesse = { 0.3, 1 },
		sens = "tous",
		duree = { 2, 4 },
		ecart = 180,
		lumiere = 1,
		scintille = true,
	},
	filantes = {
		texture = CARRE,
		taille = { 0.5, 0.7 },
		vitesse = { 80, 110 },
		sens = "bas",
		duree = { 1.2, 1.6 },
		ecart = 50,
		lumiere = 1,
		etire = true,
	},
}

local c = Color3.fromHex

-- Par biome (attribut Biome du dossier Map.Couloir.ZoneN) : une ou plusieurs couches, chacune un genre, une couleur
-- et un débit (particules par seconde, sur téléphone × FACTEUR_TACTILE)
Meteo.BIOMES = {
	Plaine = { { genre = "pollen", couleur = c("#fff3b0"), debit = 6 } },
	Desert = { { genre = "sable", couleur = c("#e8c88a"), debit = 45 } },
	Banquise = { { genre = "neige", couleur = c("#ffffff"), debit = 60 } },
	Volcan = {
		{ genre = "braises", couleur = c("#ff7a1a"), debit = 25 },
		{ genre = "cendres", couleur = c("#5a5250"), debit = 12 },
	},
	Foret = {
		{ genre = "feuilles", couleur = c("#3f9e3a"), debit = 6 },
		{ genre = "feuilles", couleur = c("#d98a2b"), debit = 4 },
	},
	Savane = {
		{ genre = "pollen", couleur = c("#ffd86a"), debit = 8 },
		{ genre = "poussiere", couleur = c("#d9a860"), debit = 10 },
	},
	Jungle = {
		{ genre = "pluie", couleur = c("#cfefff"), debit = 70 },
		{ genre = "feuilles", couleur = c("#2fae4a"), debit = 4 },
	},
	Marais = { { genre = "lucioles", couleur = c("#b8ff6a"), debit = 12 } },
	Canyon = { { genre = "sable", couleur = c("#e0864a"), debit = 30 } },
	Montagne = { { genre = "neige", couleur = c("#ffffff"), debit = 30 } },
	Nuages = { { genre = "plumes", couleur = c("#ffffff"), debit = 10 } },
	Bonbons = {
		{ genre = "confettis", couleur = c("#ff5ab0"), debit = 5 },
		{ genre = "confettis", couleur = c("#7ad8ff"), debit = 5 },
		{ genre = "confettis", couleur = c("#ffe14a"), debit = 5 },
	},
	Cristaux = {
		{ genre = "etincelles", couleur = c("#c58bff"), debit = 10 },
		{ genre = "etincelles", couleur = c("#5ff3ff"), debit = 8 },
	},
	Orage = { { genre = "pluie", couleur = c("#b8c8e0"), debit = 200 } },
	ForetEnchantee = {
		{ genre = "lucioles", couleur = c("#ff7ad9"), debit = 10 },
		{ genre = "lucioles", couleur = c("#fff07a"), debit = 10 },
	},
	RoyaumeGeants = { { genre = "feuilles", couleur = c("#e04a2a"), debit = 8 } },
	EnfersLave = {
		{ genre = "etincellesLave", couleur = c("#ff6a00"), debit = 40 },
		{ genre = "etincellesLave", couleur = c("#ffc21a"), debit = 25 },
	},
	Lune = { { genre = "poussiere", couleur = c("#c8ccd4"), debit = 12 } },
	Planetes = {
		{ genre = "poussiere", couleur = c("#c27bff"), debit = 10 },
		{ genre = "etincelles", couleur = c("#ffd0a0"), debit = 5 },
	},
	Galaxie = {
		{ genre = "etincelles", couleur = c("#ffffff"), debit = 15 },
		{ genre = "filantes", couleur = c("#e8d8ff"), debit = 0.6 },
	},
}

return Meteo
