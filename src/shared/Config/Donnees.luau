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
-- v2 (T-309) : clés de l'ancien jeu retirées ; v3 et v4 (T-410, 2026-12-12 et 2026-12-17) : espèces renommées
Donnees.VERSION = 4

-- Forme d'un profil neuf. Une clé ajoutée ici est remplie toute seule chez les anciens joueurs.
-- Ne stocker que des nombres, textes, booléens et tables à clés texte (ou listes sans trous).
Donnees.MODELE = {
	version = Donnees.VERSION,
	creeLe = 0, -- os.time() de la création du profil
	derniereSauvegarde = 0, -- os.time() de la dernière sauvegarde réussie (base des gains hors ligne)
	-- absentDepuis (service Revenus) : début d'une absence pas encore payée ; absent du modèle, retiré au versement
	pieces = 0,
	record = 0, -- en mètres
	index = {
		trouves = {}, -- [espece] = { ["mutation:taille"] = true } (T-304 : « Aucune:Normale », « Dore:Grand »…)
		pages = {}, -- ["zone:N"] = true quand la récompense de la page de cette zone est prise
	},
	enclos = { niveau = 1 }, -- T-305 : niveau de l'enclos (Config/Enclos), de 1 à 7
	-- T-306 : paires de chaussures (Config/Chaussures) : possede[id] = true, porte = id ; la première est offerte
	chaussures = { possede = { Chaussons = true }, porte = "Chaussons" },
	-- T-302 : niveau de squat, sueur dans la barre du niveau en cours, niveau de la cage à squat (Config/Squat)
	squat = { niveau = 1, sueur = 0, cage = 1 },
	-- T-304, T-305 : animaux attrapés, dans l'ordre de capture : { espece, mutation?, taille?, dansEnclos, x?, z?,
	-- garde? } (x, z : place dans l'enclos, repère du Sol à sa taille maximale ; garde : sous cadenas, ne se vend pas)
	animaux = {},
	-- T-701 : passes possédés, copie de ce que dit Roblox (passes[cle] = true, Config/Passes), si Roblox ne répond pas
	passes = {},
	-- T-702 : reçus de produits déjà livrés (recus[PurchaseId] = os.time(), les Produits.RECUS_GARDES plus récents),
	-- et sauts chanceux en réserve (Config/Produits)
	recus = {},
	sautsChanceux = 0,
	-- T-801 : étape des premières minutes guidées (Config/Guide) : 0 pas commencé, 1 à 9 en cours, Guide.FIN fini.
	-- Un ancien profil (animaux, captures ou squats déjà faits) passe à Guide.FIN au chargement (service Guide).
	guide = 0,
	-- T-801 : rappels déjà montrés (rappels[cle] = true, Config/Guide.RAPPELS)
	rappels = {},
	-- H-026 : temps passé en jeu, en secondes, cumulé entre les sessions (compté par le service Donnees), et Robux
	-- dépensés dans le jeu (prix réel des produits livrés et des passes achetés en jeu, service Achats). Classements.
	tempsDeJeu = 0,
	robuxDepenses = 0,
}

return Donnees
