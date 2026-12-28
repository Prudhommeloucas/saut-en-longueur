-- Identifiants des sons (voir le registre des sons).
return {
	Atterrissage = "rbxassetid://9118767941",
	Pieces = "rbxassetid://135483737426662", -- Coin Collect (G00byBBQSauce) : pièces récupérées (« Bon retour ! »), stand de chaussures
	Record = "rbxassetid://9067124098",
	Amelioration = "rbxassetid://80736831159506", -- UpgradeBought (Teriyaki's Games), amélioration d'enclos (choisi par Loucas, 2026-12-14)
	-- Cinématique du saut (Sons et musique.md) : sons gratuits du Creator Store, candidats
	SautCharge = "rbxassetid://130114397986399", -- Charging Power Up Sound Effect (MrGrumpycat19)
	SautImpulsion = "rbxassetid://9114036511", -- Deep Impacts 7 (ProSoundEffects), aussi à l'atterrissage
	SautSouffle = "rbxassetid://9119466852", -- Spirit Pass Bys Fast Overlapping Whooshes 2 (ProSoundEffects)
	VolVent = "rbxassetid://5113213873", -- wind_loop_02 (WOOFER137), en boucle
	VolPassage = "rbxassetid://127183292018512", -- whoosh! (LEV10_LEV20), à la descente
	-- Impact de l'atterrissage selon le biome (H-057, Config/Atterrissage), par-dessus SautImpulsion : Creator Store,
	-- gratuits, à valider à l'écoute
	IMPACTS = {
		Sable = "rbxassetid://9118767941", -- Sand Impacts 3 (ProSoundEffects)
		Neige = "rbxassetid://9125965109", -- Snow Impact Big Hits 2 (ProSoundEffects)
		Eclaboussure = "rbxassetid://9125703162", -- Mud Puddle Splash 19 (ProSoundEffects)
		Feuillage = "rbxassetid://9114519078", -- Foliage Rustle 1 (ProSoundEffects)
		Roche = "rbxassetid://9125869504", -- Rock Cracks Impact Debris 6 (ProSoundEffects)
		Doux = "rbxassetid://9116146300", -- Kelp Impact Small, chocs mous (ProSoundEffects)
		Feu = "rbxassetid://127373861091178", -- fireblast_mushroom_03, comme la mutation Flamme
		Cristal = "rbxassetid://97831431233822", -- Crystal bell chime, comme la mutation Cristal
		Etincelles = "rbxassetid://117011707307950", -- Glitter Sparkle Magic Sound
		Carillon = "rbxassetid://9116394545", -- Magic Glows Chiming Hits 1 (ProSoundEffects)
	},
	Jetpack = "rbxasset://sounds/action_falling.ogg",
	-- Interface (HUD.md) : sons Roblox gratuits du Creator Store, gardés par Loucas le 2026-12-14
	UiSurvol = "rbxassetid://10066931761", -- RBLX UI Hover 01
	UiClic = "rbxassetid://10128760939", -- RBLX UI Select 01
	UiOuvrir = "rbxassetid://10128766965", -- RBLX UI Swipe
	UiFermer = "rbxassetid://10066914500", -- RBLX UI Back
	-- Messages du serveur (contrôleur Notifications, T-406) : choisis à l'écoute par Loucas le 2026-12-14
	UiErreur = "rbxassetid://117724084168887", -- error_buzzer_gentle (GladGhost6), refus
	UiNotification = "rbxassetid://120772108672568", -- W18_Notification_Ding (Iampopo1701), information
	-- Squat et jauge du saut (T-406, Sons et musique.md) : Creator Store, gratuits
	SquatRep = "rbxassetid://106984966606682", -- Cartoon Pop (Daily Sounds), à chaque répétition
	Niveau = "rbxassetid://127199850989931", -- sfx celeste Level Up (eldani2056), niveau de squat gagné
	AchatCage = "rbxassetid://120891770644830", -- cash-register-sound-fx (hotmoldybanana), cage achetée
	JaugeCharge = "rbxassetid://93541357134683", -- UFO Hover (Daily Sounds), en boucle tant que la jauge bouge
	JaugeParfait = "rbxassetid://4612374393", -- bling_diamond_pickup_2 (thienbao2109), « Parfait ! »
	-- Suite de T-406 : choisis à l'écoute par Loucas le 2026-12-09, Creator Store, gratuits
	AnneauRafale = "rbxassetid://110536638811166", -- wind_gust (Ragdoll Labs), anneau de vent traversé (AnneauxSaut)
	RetourSpawn = "rbxassetid://113381279319015", -- 279-S_appear (2Exclusive_Cory), téléportation au spawn (Audio)
	SquatBonus = "rbxassetid://119697580657161", -- Bubble Pop Hitsound (Randommiked), pastille du squat (Audio.jouer)
	Annonce = "rbxassetid://1846126524", -- Fanfare Announcement (APM), annonce au serveur (AnnonceCapture) : à valider à l'écoute

	-- Progression (choisis à l'écoute par Loucas le 2026-12-14, Creator Store, gratuits), joués par Audio.jouer
	Vente = "rbxassetid://10066947742", -- RBLX UI Purchase (Roblox), animal vendu (SacADos)
	EnclosArrivee = "rbxassetid://18145114696", -- cartoon plop sound (sup3rthe), animal posé dans l'enclos, avant son cri
	ChanceServeur = "rbxassetid://9116394545", -- Magic Glows Soft Clusters Of Chiming Hits 1 (ProSoundEffects), carillon

	-- Révélation de la capture (T-405, Sons et musique.md) : Creator Store, gratuits, choisis par Claude pour Loucas le
	-- 2026-12-10 (à valider à l'écoute). Chaque son : id, volume, vitesse (hauteur), duree (secondes gardées) et, au
	-- besoin, une couche jouée `decalage` secondes après. Joués par le contrôleur Revelation.
	REVELATION = {
		-- Roulement pendant le compteur « 1 in N » (coupé en fondu à la fin du compteur), de plus en plus aigu
		roulement = { id = "rbxassetid://1840444182", volume = 0.5, vitesse = 1, vitesseFin = 1.25 }, -- Drum Rolls (A) (APM)
		-- Coup à chaque puissance de 10 franchie, de plus en plus aigu (vitesse + PAS par puissance, au plus MAX)
		palier = { id = "rbxassetid://120214050697813", volume = 0.45, vitesse = 0.9, duree = 0.9 }, -- Magic_Sparkle
		palierPas = 0.06,
		palierMax = 1.8,
		-- Battement de cœur du suspense
		coeur = { id = "rbxassetid://176554627", volume = 0.9, vitesse = 1 }, -- Slow Heartbeat (turohabaneero)
		-- Signature de rareté à l'apparition, de plus en plus spectaculaire
		rarete = {
			Commun = { id = "rbxassetid://117011707307950", volume = 0.5, duree = 1.5 }, -- Glitter Sparkle Magic Sound
			PeuCommun = { id = "rbxassetid://134821092416328", volume = 0.55, duree = 2.5 }, -- Rewards Level Up - Next Tier
			Rare = { id = "rbxassetid://128460880879263", volume = 0.6, duree = 3 }, -- Rare Achievement (pasha323434)
			Epique = { id = "rbxassetid://1844584698", volume = 0.6, duree = 3.5 }, -- Winner (APM)
			Legendaire = { id = "rbxassetid://1845411858", volume = 0.65, duree = 4 }, -- Top Prize (APM)
			Mythique = { id = "rbxassetid://1844584907", volume = 0.7, duree = 4.5 }, -- Glamour Fanfare 7 (APM)
			Secret = {
				id = "rbxassetid://1844584907",
				volume = 0.75,
				vitesse = 0.9,
				duree = 5,
				-- Deep Hits Big Reverberant Booms (ProSoundEffects) sous la fanfare
				couche = { id = "rbxassetid://9125484526", volume = 0.6, decalage = 0, duree = 3 },
			},
		},
		-- Signature de mutation, jouée MUTATION_DECALAGE secondes après la signature de rareté
		mutation = {
			Dore = { id = "rbxassetid://135483737426662", volume = 0.6, vitesse = 1.15 }, -- pièces
			Cristal = { id = "rbxassetid://97831431233822", volume = 0.6 }, -- Crystal bell chime (CringeMustache)
			Emeraude = { id = "rbxassetid://97831431233822", volume = 0.6, vitesse = 0.8 }, -- la cloche, plus grave
			Flamme = { id = "rbxassetid://127373861091178", volume = 0.6 }, -- fireblast_mushroom_03
			Foudre = { id = "rbxassetid://72827145254925", volume = 0.6, duree = 2 }, -- thunder crack (DundeiEh)
			Diamant = { id = "rbxassetid://4612374393", volume = 0.7, vitesse = 1.1 }, -- bling_diamond_pickup_2
			Galaxie = { id = "rbxassetid://1841354575", volume = 0.6, duree = 2.5 }, -- Deep Gaia Soft breath impact (APM)
		},
		mutationDecalage = 0.6,
		-- Grondement des grandes tailles (Géant et plus), plus fort et plus grave pour Colossal et Titan
		taille = { id = "rbxassetid://9113222322", volume = 0.5, duree = 2.5 }, -- Avalanche Rumble 8 (ProSoundEffects)
		tailles = {
			Geant = { volume = 0.5, vitesse = 1 },
			Colossal = { volume = 0.7, vitesse = 0.9 },
			Titan = { volume = 0.9, vitesse = 0.8 },
		},
		-- Cri de l'animal à l'apparition (Config/Cris), CRI_DECALAGE secondes après le coup
		criDecalage = 0.25,
	},

	-- Volumes des sons d'interface (Audio.ui)
	VOLUMES_UI = { Survol = 0.25, Clic = 0.5, Ouvrir = 0.4, Fermer = 0.4, Erreur = 0.5, Notification = 0.5 },
	-- Bandeaux des messages du serveur : durée affichée (s), nombre à la fois, hauteur du premier (pixels)
	NOTIF_DUREE = 3.5,
	NOTIF_MAX = 3,
	NOTIF_HAUT = 120,
	-- Volumes de ces sons
	VOLUMES = {
		SquatRep = 0.35,
		Niveau = 0.6,
		AchatCage = 0.55,
		JaugeCharge = 0.2,
		JaugeParfait = 0.7,
		AnneauRafale = 0.8,
		RetourSpawn = 0.5,
		SquatBonus = 0.6,
		Pieces = 0.7,
		Vente = 0.6,
		EnclosArrivee = 0.6,
		ChanceServeur = 0.6,
		Amelioration = 0.7,
	},
	-- Rafale de l'anneau : de plus en plus aiguë dans une série (hauteur de base + PAS par anneau, plafonnée)
	RAFALE_VITESSE = 1,
	RAFALE_VITESSE_PAS = 0.08,
	RAFALE_VITESSE_MAX = 1.4,
	-- Retour au spawn : saut de position du personnage d'une image à l'autre (studs) compté comme une téléportation
	RETOUR_SEUIL = 150,
	-- … et seulement si le personnage arrive à moins de RETOUR_RAYON studs du point de retour (RetourSpawn)
	RETOUR_RAYON = 30,
	-- Arrivée d'un animal posé dans l'enclos : cri de l'espèce joué ARRIVEE_CRI_DECALAGE secondes après le plop ;
	-- la pose doit être confirmée par le serveur dans les ARRIVEE_DELAI secondes
	ARRIVEE_CRI_DECALAGE = 0.15,
	ARRIVEE_DELAI = 3,
	-- Carillon de la chance du serveur : hauteur au début (ou quand elle monte) et à la fin
	CHANCE_VITESSE_DEBUT = 1,
	CHANCE_VITESSE_FIN = 0.8,
	-- Hauteur (PlaybackSpeed) du son de la jauge : curseur en bas, puis en haut
	JAUGE_VITESSE_BAS = 0.7,
	JAUGE_VITESSE_HAUT = 1.5,
	-- Hauteur de la répétition de squat tirée au hasard entre ces deux valeurs, pour qu'elle ne lasse pas
	SQUAT_VITESSE_MIN = 0.92,
	SQUAT_VITESSE_MAX = 1.1,
}
