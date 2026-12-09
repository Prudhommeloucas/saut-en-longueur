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

	-- Zone 6, Savane (2026-12-09)
	Suricate = { son = "rbxassetid://9116952746", volume = 0.6, vitesse = 1.1, duree = 2.2 }, -- Monkeys Screams 6 (ProSoundEffects)
	Gazelle = { son = "rbxassetid://9113442867", volume = 0.7, vitesse = 1.3 }, -- Billy Goat 7 (ProSoundEffects)
	Hyene = { son = "rbxassetid://102518411422829", volume = 0.7 }, -- hyena laugh (Viktor_Blakee)
	Zebre = { son = "rbxassetid://1492416169", volume = 0.7 }, -- Zebra_Bray (LudicrousCunningFox)
	Rhinoceros = { son = "rbxassetid://123797905578450", volume = 0.7 }, -- rhinoceros (muydibujo)
	Leopard = { son = "rbxassetid://9116308111", volume = 0.7, duree = 2.2 }, -- Lion Roar Tired 4 (ProSoundEffects)
	Girafe = { son = "rbxassetid://83561915442689", volume = 0.7, duree = 2.2 }, -- giraffe (ScooobieSnax)
	Elephant = { son = "rbxassetid://9114300941", volume = 0.7, duree = 2.2 }, -- Elephant Trumpets Grunts 1 (ProSoundEffects)
	-- Secret : barrissement, avec le tintement magique par-dessus
	ElephantBlanc = {
		son = "rbxassetid://338655234", -- Elephant long trumpet 3 (LudicrousCunningFox)
		volume = 0.8,
		duree = 2.2,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 },
	},

	-- Zone 7, Jungle (2026-12-09)
	GrenouilleDoree = { son = "rbxassetid://73626983091367", volume = 0.7 }, -- Frog Croak 1 (Zelgraz)
	Toucan = { son = "rbxassetid://9113844972", volume = 0.6, duree = 2.2 }, -- Cockatiel Whistling Chirps 1 (ProSoundEffects)
	-- Grognement de cochon très ralenti
	Paresseux = { son = "rbxassetid://9117344730", volume = 0.7, vitesse = 0.5, duree = 2.2 },
	PerroquetAra = { son = "rbxassetid://9116332476", volume = 0.6, duree = 2.2 }, -- Macaw Various Versions 2 (ProSoundEffects)
	SingeCapucin = { son = "rbxassetid://94462529494609", volume = 0.6, duree = 2.2 }, -- Monkey sounds (angelothep0lice)
	-- Couinement de souris ralenti : le sifflement du tapir
	Tapir = { son = "rbxassetid://9117009309", volume = 0.6, vitesse = 0.8 },
	Gorille = { son = "rbxassetid://9114628598", volume = 0.7 }, -- Goliath Vocal 20 (ProSoundEffects)
	Tigre = { son = "rbxassetid://9120048719", volume = 0.7 }, -- Tiger Roars 10 (ProSoundEffects)
	-- Secret : grondement de panthère, avec le tintement magique par-dessus
	JaguarNoir = {
		son = "rbxassetid://109394652451345", -- panther growl sound effect (TheLegendOfSpyTF2)
		volume = 0.8,
		duree = 2.2,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 },
	},

	-- Zone 8, Marais (2026-12-09)
	Libellule = { son = "rbxassetid://9114871631", volume = 0.5 }, -- Individual Flies Buzz 10 (ProSoundEffects)
	-- Coassement de grenouille ralenti
	Crapaud = { son = "rbxassetid://105446346126478", volume = 0.7, vitesse = 0.7 }, -- Frog Croak 2 (Zelgraz)
	-- Le sifflement du lézard, un peu plus grave
	TortueDesMarais = { son = "rbxassetid://9113989919", volume = 0.7, vitesse = 0.8 },
	CanardColvert = { son = "rbxassetid://140601322851309", volume = 0.6, duree = 2.2 }, -- Duck Quack Sound Effect (putrananda161)
	-- Couinements de souris ralentis
	Castor = { son = "rbxassetid://9117003596", volume = 0.6, vitesse = 0.8, duree = 2.2 }, -- Mouse Vocal 2 (ProSoundEffects)
	-- Croassement de corbeau ralenti
	Heron = { son = "rbxassetid://127585877029699", volume = 0.7, vitesse = 0.8 }, -- crow_medium (Haloriur92)
	Loutre = { son = "rbxassetid://9117003596", volume = 0.6, duree = 2.2 }, -- Mouse Vocal 2 (ProSoundEffects)
	Crocodile = { son = "rbxassetid://9114808824", volume = 0.7, duree = 2.2 }, -- Hissing Alligator 1 (ProSoundEffects)
	-- Secret : le sifflement du crocodile plus grave, avec le tintement magique par-dessus
	AlligatorAlbinos = {
		son = "rbxassetid://9114808824",
		volume = 0.8,
		vitesse = 0.85,
		duree = 2.2,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 },
	},

	-- Zone 9, Canyon (2026-12-09)
	-- Jappement de coyote très accéléré
	ChienDePrairie = { son = "rbxassetid://9113956187", volume = 0.6, vitesse = 1.6 }, -- Coyotes Gruff Barking 13 (ProSoundEffects)
	-- Le cri du lapin de la zone 1, plus aigu
	LapinQueueBlanche = { son = "rbxassetid://9119235894", volume = 0.7, vitesse = 1.2 },
	-- Le sifflement du lézard, un peu plus aigu
	MonstreDeGila = { son = "rbxassetid://9113989919", volume = 0.7, vitesse = 1.1 },
	Coyote = { son = "rbxassetid://9113954502", volume = 0.7, duree = 2.2 }, -- Coyotes Distant Barking 5 (ProSoundEffects)
	MouflonCanadien = { son = "rbxassetid://9113443034", volume = 0.7, vitesse = 0.8 }, -- Billy Goat 4 (ProSoundEffects)
	Vautour = { son = "rbxassetid://337699069", volume = 0.7 }, -- Vulture Screech (LudicrousCunningFox)
	Bison = { son = "rbxassetid://9113628042", volume = 0.7, duree = 2.2 }, -- Bull Bellows 13 (ProSoundEffects)
	Puma = { son = "rbxassetid://9116288759", volume = 0.7 }, -- Lion Cub Roar 3 (ProSoundEffects)
	-- Secret : cri d'aigle, avec le tintement magique par-dessus
	AigleRoyalDore = {
		son = "rbxassetid://133423182233493", -- Eagle Screech 1 (Zelgraz)
		volume = 0.7,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 },
	},

	-- Zone 10, Montagne (2026-12-09)
	-- Couinement de souris très accéléré : le sifflement de la marmotte
	Marmotte = { son = "rbxassetid://9117009309", volume = 0.6, vitesse = 1.7 },
	-- Croassement de corbeau accéléré
	Lagopede = { son = "rbxassetid://127585877029699", volume = 0.6, vitesse = 1.3 },
	Chamois = { son = "rbxassetid://9113442509", volume = 0.7 }, -- Billy Goat 1 (ProSoundEffects)
	Bouquetin = { son = "rbxassetid://9113443034", volume = 0.7 }, -- Billy Goat 4 (ProSoundEffects)
	-- Cri d'aigle ralenti
	GypaeteBarbu = { son = "rbxassetid://133423182233493", volume = 0.7, vitesse = 0.8 },
	LynxBoreal = { son = "rbxassetid://9120039885", volume = 0.7, vitesse = 1.3 }, -- Tiger Growls 8 (ProSoundEffects)
	OursNoir = { son = "rbxassetid://6662965267", volume = 0.7, duree = 2.2 }, -- bear roar (ShaneSandwich)
	LeopardDesNeiges = { son = "rbxassetid://9120039644", volume = 0.7, duree = 2.2 }, -- Tiger Growls 6 (ProSoundEffects)
	-- Secret : hurlement de loup, avec le tintement magique par-dessus
	LoupArgente = {
		son = "rbxassetid://9120789931", -- Wolf Howl Human-Like 2 (ProSoundEffects)
		volume = 0.8,
		duree = 2.2,
		couche = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 },
	},
}

return Cris
