-- Sauvegarde des joueurs (DataStore, verrou de session). Voir Réalisation/Sauvegarde.md.
local Donnees = {}

-- En Studio : "reel" lit et écrit le vrai magasin (il faut l'accès aux API activé), "fictif" n'appelle jamais
-- le DataStore (profil neuf à chaque Play, rien n'est écrit). En jeu publié, toujours le vrai magasin.
Donnees.MODE_STUDIO = "reel"

-- Magasin des profils. Ne jamais renommer : ce serait repartir de zéro pour tous les joueurs.
Donnees.MAGASIN = "SautEnLongueur_Joueurs"
Donnees.PREFIXE_CLE = "joueur_" -- clé = PREFIXE_CLE .. UserId

Donnees.EXPIRATION_VERROU = 600 -- s ; un verrou plus vieux est repris. Doit rester au-dessus d'AUTOSAUVEGARDE
Donnees.AUTOSAUVEGARDE = 180 -- s entre deux sauvegardes ; premier délai tiré au hasard dans [0, AUTOSAUVEGARDE]
Donnees.TENTATIVES = 5 -- par opération DataStore
Donnees.ATTENTE_BASE = 1 -- s ; attente avant la tentative n + 1 = ATTENTE_BASE × 2^(n - 1) + aléa
Donnees.ALEA = 1 -- s ; aléa ajouté dans [0, ALEA]

-- Version de la forme des données. À chaque changement de forme qu'une clé ajoutée ne suffit pas à décrire
-- (renommer, déplacer, convertir) : +1 et une migration dans le service Donnees.
Donnees.VERSION = 1

-- Forme d'un profil neuf. Une clé ajoutée ici est remplie toute seule chez les anciens joueurs.
-- Ne stocker que des nombres, textes, booléens et tables à clés texte (ou listes sans trous).
Donnees.MODELE = {
	version = Donnees.VERSION,
	creeLe = 0, -- os.time() de la création du profil
	derniereSauvegarde = 0, -- os.time() de la dernière sauvegarde réussie (base des gains hors ligne)
	pieces = 0,
	record = 0, -- en mètres
	stats = { Puissance = 0, Vitesse = 0 },
	-- possede : [identifiant du catalogue] = niveau ; porte : [famille] = identifiant ; materiel : palier (T-202)
	equipement = { possede = {}, porte = {}, materiel = 0 },
	compagnons = {
		liste = {}, -- [uid] = { espece, version, niveau, xp }
		equipes = {}, -- liste d'uid, dans l'ordre d'affichage
		prochainId = 1,
	},
	gemmes = 0,
	index = {
		trouves = {}, -- [espece] = { ["mutation:taille"] = true } (T-304 : « Aucune:Normale », « Dore:Grand »…)
		pages = {}, -- ["oeuf_stade:Normal"] = true quand la page est complète
		chance = 0, -- bonus permanent de chance aux œufs (0,05 = +5 %)
	},
	oeufsOuverts = 0,
	enclos = { niveau = 1 }, -- T-305 : niveau de l'enclos (Config/Enclos), de 1 à 7
	-- T-306 : paires de chaussures (Config/Chaussures) : possede[id] = true, porte = id ; la première est offerte
	chaussures = { possede = { Chaussons = true }, porte = "Chaussons" },
	-- T-302 : niveau de squat, sueur dans la barre du niveau en cours, niveau de la cage à squat (Config/Squat)
	squat = { niveau = 1, sueur = 0, cage = 1 },
	-- T-304, T-305 : animaux attrapés, dans l'ordre de capture : { espece, mutation?, taille?, dansEnclos, x?, z?,
	-- garde? } (x, z : place dans l'enclos, repère du Sol à sa taille maximale ; garde : sous cadenas, ne se vend pas)
	animaux = {},
}

return Donnees
