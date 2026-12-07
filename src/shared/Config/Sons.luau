-- Identifiants des sons (voir le registre des sons).
return {
	Atterrissage = "rbxassetid://9118767941",
	Pieces = "rbxassetid://135483737426662",
	Record = "rbxassetid://9067124098",
	Amelioration = "rbxassetid://9067124098", -- amélioration d'enclos (T-305) : provisoire, le son du record
	-- Cinématique du saut (Sons et musique.md) : sons gratuits du Creator Store, candidats
	SautCharge = "rbxassetid://130114397986399", -- Charging Power Up Sound Effect (MrGrumpycat19)
	SautImpulsion = "rbxassetid://9114036511", -- Deep Impacts 7 (ProSoundEffects), aussi à l'atterrissage
	SautSouffle = "rbxassetid://9119466852", -- Spirit Pass Bys Fast Overlapping Whooshes 2 (ProSoundEffects)
	VolVent = "rbxassetid://5113213873", -- wind_loop_02 (WOOFER137), en boucle
	VolPassage = "rbxassetid://127183292018512", -- whoosh! (LEV10_LEV20), à la descente
	Jetpack = "rbxasset://sounds/action_falling.ogg",
	-- Interface (HUD.md) : sons Roblox gratuits du Creator Store, provisoires
	UiSurvol = "rbxassetid://10066931761", -- RBLX UI Hover 01
	UiClic = "rbxassetid://10128760939", -- RBLX UI Select 01
	UiOuvrir = "rbxassetid://10128766965", -- RBLX UI Swipe
	UiFermer = "rbxassetid://10066914500", -- RBLX UI Back
	-- Squat et jauge du saut (T-406, Sons et musique.md) : Creator Store, gratuits
	SquatRep = "rbxassetid://106984966606682", -- Cartoon Pop (Daily Sounds), à chaque répétition
	Niveau = "rbxassetid://127199850989931", -- sfx celeste Level Up (eldani2056), niveau de squat gagné
	AchatCage = "rbxassetid://120891770644830", -- cash-register-sound-fx (hotmoldybanana), cage achetée
	JaugeCharge = "rbxassetid://93541357134683", -- UFO Hover (Daily Sounds), en boucle tant que la jauge bouge
	JaugeParfait = "rbxassetid://4612374393", -- bling_diamond_pickup_2 (thienbao2109), « Parfait ! »

	-- Volumes de ces sons
	VOLUMES = {
		SquatRep = 0.35,
		Niveau = 0.6,
		AchatCage = 0.55,
		JaugeCharge = 0.2,
		JaugeParfait = 0.7,
	},
	-- Hauteur (PlaybackSpeed) du son de la jauge : curseur en bas, puis en haut
	JAUGE_VITESSE_BAS = 0.7,
	JAUGE_VITESSE_HAUT = 1.5,
	-- Hauteur de la répétition de squat tirée au hasard entre ces deux valeurs, pour qu'elle ne lasse pas
	SQUAT_VITESSE_MIN = 0.92,
	SQUAT_VITESSE_MAX = 1.1,
}
