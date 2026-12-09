-- Cris des animaux (cri_<espece>, Sons et musique.md, T-405) : un cri court par espèce, joué à la capture, à la
-- révélation et de temps en temps dans l'enclos. Sons gratuits du Creator Store choisis à l'écoute par Loucas,
-- inscrits au registre des sons. On les joue par Util/Cri (Cri.jouer(espece, parent)).
local Cris = {}

-- Distance (studs) au-delà de laquelle le cri d'un animal posé dans le monde ne s'entend plus, et distance jusqu'à
-- laquelle il garde tout son volume (Sons et musique.md : sons des autres limités en distance)
Cris.DISTANCE_MAX = 80
Cris.DISTANCE_MIN = 10
-- Hauteur tirée au hasard autour de la hauteur du cri (± VARIATION), pour qu'il ne lasse pas dans l'enclos
Cris.VARIATION = 0.06

-- Par espèce (noms des modèles de Assets.Animaux) : son, volume, hauteur (PlaybackSpeed, 1 par défaut), `duree`
-- (secondes du son gardées, pour couper un enregistrement trop long) et, au besoin, une couche jouée par-dessus après
-- `decalage` secondes.
Cris.ESPECES = {
	-- Zone 1, Plaine (2026-12-09)
	Poussin = { son = "rbxassetid://9117006323", volume = 0.6 }, -- Mouse Vocal 2 (ProSoundEffects), couin aigu
	Lapin = { son = "rbxassetid://9119235894", volume = 0.7 }, -- Small Creature Whinnying 14 (ProSoundEffects)
	Mouton = { son = "rbxassetid://97263108343290", volume = 0.7 }, -- sheep baa (ThatsFaciAgain)
	Cochon = { son = "rbxassetid://82686142684077", volume = 0.7 }, -- pig oink (Aarvinen)
	Vache = { son = "rbxassetid://138037895676585", volume = 0.7 }, -- Cow moo (BestEverNova2516)
	Ane = { son = "rbxassetid://7104445740", volume = 0.7 }, -- Donkey sound (Pixelnyan_XD)
	Cheval = { son = "rbxassetid://609578817", volume = 0.7 }, -- horse_exterior_whinny_05 (HeyOverHere)
	Cerf = { son = "rbxassetid://77355791369120", volume = 0.7 }, -- Roe Deer Warning Call 1 (StultusBoi)
	-- Secret : le cri du lapin plus grave, avec un tintement magique par-dessus
	LapinCornu = {
		son = "rbxassetid://9119235894",
		volume = 0.8,
		vitesse = 0.7,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 }, -- bling_diamond_pickup_2
	},

	-- Zone 2, Désert (2026-12-09)
	Gerboise = { son = "rbxassetid://9117010372", volume = 0.6 }, -- Mouse Vocal 3 (ProSoundEffects)
	Scorpion = { son = "rbxassetid://9119531802", volume = 0.7 }, -- Sprite Chitter 4 (ProSoundEffects)
	Lezard = { son = "rbxassetid://9113989919", volume = 0.7 }, -- Creature Vocal Spider Hiss Exhale 1 (ProSoundEffects)
	Fennec = { son = "rbxassetid://134287003226008", volume = 0.7 }, -- bark (kubuspower)
	Tatou = { son = "rbxassetid://9113239707", volume = 0.6 }, -- Baby Pigs 1 (ProSoundEffects)
	SerpentASonnette = { son = "rbxassetid://9118064045", volume = 0.7, duree = 2.2 }, -- Rattlesnake Hisses 4 (ProSoundEffects)
	Dromadaire = { son = "rbxassetid://9113666460", volume = 0.7, duree = 2.2 }, -- Camel Grunts Groans 9 (ProSoundEffects)
	Caracal = { son = "rbxassetid://9120043112", volume = 0.7 }, -- Tiger Hiss 12 (ProSoundEffects)
	-- Secret : sifflement de tigre plus grave, avec le tintement magique par-dessus (même famille que le Lapin cornu)
	Sphinx = {
		son = "rbxassetid://9120043112",
		volume = 0.8,
		vitesse = 0.75,
		duree = 2.2,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 },
	},

	-- Zone 3, Banquise (2026-12-09)
	Manchot = { son = "rbxassetid://9117282431", volume = 0.7, duree = 2.2 }, -- Penguin Gentoo 2 (ProSoundEffects)
	Phoque = { son = "rbxassetid://85646833995606", volume = 0.7, duree = 2.2 }, -- Sea Lion Barking SFX (the_turtlem)
	LievreArctique = { son = "rbxassetid://9117009157", volume = 0.6 }, -- Mouse Vocal 32 (ProSoundEffects)
	RenardPolaire = { son = "rbxassetid://9113950627", volume = 0.7, duree = 2.2 }, -- Coyote Barks Howls 7 (ProSoundEffects)
	Morse = { son = "rbxassetid://9113630344", volume = 0.7 }, -- Bull Breaths 14 (ProSoundEffects)
	LoupBlanc = { son = "rbxassetid://9120790529", volume = 0.7, duree = 2.2 }, -- Wolf Howl Two Versions 1 (ProSoundEffects)
	OursPolaire = { son = "rbxassetid://9125470784", volume = 0.7 }, -- Creature Growls Lion Deep 18 (ProSoundEffects)
	Orque = { son = "rbxassetid://7971843171", volume = 0.7, duree = 2.2 }, -- Whale Song 3 (tarPuddle)
	-- Secret : voix grondante de géant, avec le tintement magique par-dessus
	Yeti = {
		son = "rbxassetid://9114628321", -- Goliath Vocal Deep Growling Voice 17 (ProSoundEffects)
		volume = 0.8,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 },
	},

	-- Zone 4, Volcan (2026-12-09)
	Salamandre = { son = "rbxassetid://9118884310", volume = 0.6, duree = 2.2 }, -- Searing Bursts 7 (ProSoundEffects)
	CrabeDesBraises = { son = "rbxassetid://9113957586", volume = 0.7 }, -- Crab Claw Repetitive Clicks 8 (ProSoundEffects)
	ChauveSouris = { son = "rbxassetid://117491181431951", volume = 0.6, duree = 2.2 }, -- bat-sound-squeak (marcos964)
	BelierDeCendre = { son = "rbxassetid://9113443288", volume = 0.7 }, -- Billy Goat 5 (ProSoundEffects)
	-- Le sifflement du lézard, plus grave
	TortueVolcanique = { son = "rbxassetid://9113989919", volume = 0.7, vitesse = 0.7 },
	LionDeMagma = { son = "rbxassetid://9116295546", volume = 0.7 }, -- Lion Roar Cu 3 (ProSoundEffects)
	GolemDeLave = { son = "rbxassetid://9114628818", volume = 0.7, duree = 2.2 }, -- Goliath Vocal 22 (ProSoundEffects)
	Phenix = { son = "rbxassetid://9117889959", volume = 0.7, duree = 2.2 }, -- Prehistoric Bird 1 (ProSoundEffects)
	-- Secret : rugissement de dragon, avec le tintement magique par-dessus
	DragonDeLave = {
		son = "rbxassetid://122225901664901", -- Dragon Roar (vavasad)
		volume = 0.8,
		duree = 2.2,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 },
	},

	-- Zone 5, Forêt (2026-12-09)
	Ecureuil = { son = "rbxassetid://9125475743", volume = 0.6, duree = 2.2 }, -- Spider Chirking Squirrel-Like 9 (ProSoundEffects)
	-- Souffle de taureau accéléré : un reniflement
	Herisson = { son = "rbxassetid://9113630344", volume = 0.6, vitesse = 1.6 }, -- Bull Breaths 14 (ProSoundEffects)
	Blaireau = { son = "rbxassetid://9116311708", volume = 0.7, vitesse = 1.2 }, -- Lion Snarl 7 (ProSoundEffects)
	RenardRoux = { son = "rbxassetid://5378013663", volume = 0.6, duree = 2.2 }, -- Screaming fox (militarfox89)
	HibouGrandDuc = { son = "rbxassetid://138183136", volume = 0.7, duree = 2.2 }, -- owl-hoot (bitdecay)
	Sanglier = { son = "rbxassetid://1251737398", volume = 0.7 }, -- Wild_Boar_Grunt_4 (LudicrousCunningFox)
	Lynx = { son = "rbxassetid://9116288693", volume = 0.7 }, -- Lion Cub Roar 4 (ProSoundEffects)
	OursBrun = { son = "rbxassetid://911714442", volume = 0.7 }, -- Grizzly Bear Roar (Skana_Ria)
	-- Secret : le cri du cerf de la zone 1 plus grave, avec le tintement magique par-dessus
	CerfBlanc = {
		son = "rbxassetid://77355791369120", -- Roe Deer Warning Call 1 (StultusBoi)
		volume = 0.8,
		vitesse = 0.8,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 },
	},
}

return Cris
