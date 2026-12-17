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
-- `decalage` secondes (couche coupée à `duree` secondes si elle est donnée).

-- Zones 11 à 20 : un vrai cri d'animal (souvent repris des zones 1 à 10, plus aigu ou plus grave) avec une couche
-- propre à la zone, jouée 0,15 s après et coupée à 1,5 s (choix de Loucas à l'écoute, 2026-12-09). Les secrets gardent
-- le tintement ; quelques espèces ont leur propre couche (ailes, tonnerre, rugissement).
local function couche(son: string, volume: number, vitesse: number?, decalage: number?): { [string]: any }
	return { son = son, volume = volume, vitesse = vitesse, decalage = decalage or 0.15, duree = 1.5 }
end
local VENT = couche("rbxassetid://119611082558157", 0.3) -- wind1 (bowofhashir), zone 11
local BOING = couche("rbxassetid://9120787859", 0.35, 1.4) -- Wobble Board 6 (ProSoundEffects), zone 12
local CRISTAL = couche("rbxassetid://97831431233822", 0.4) -- Crystal bell chime (CringeMustache), zone 13
local ECLAIR = couche("rbxassetid://9114277757", 0.35) -- Electric Zaps 12 (ProSoundEffects), zone 14
local ETINCELLES = couche("rbxassetid://120214050697813", 0.35) -- Magic_Sparkle (LosPalmosLLC), zone 15
local LAVE = couche("rbxassetid://103148587203698", 0.45) -- Lava_Bubbles_Clip_2 (AirBubble Studio), zone 17
local LUNE = couche("rbxassetid://1841354575", 0.35) -- Deep Gaia Soft breath impact (APMOfficial), zone 18
local PLANETES = couche("rbxassetid://1841354575", 0.35, 0.8) -- zone 19
local GALAXIE = couche("rbxassetid://1841354575", 0.35, 1.25) -- zone 20
local TINTEMENT = { son = "rbxassetid://4612374393", volume = 0.5, vitesse = 1.2, decalage = 0.15 } -- bling_diamond_pickup_2
local TONNERRE = couche("rbxassetid://72827145254925", 0.35, 1, 0.3) -- thunder crack (DundeiEh)
local AILES = couche("rbxassetid://9125386815", 0.4, 1.2, 0.2) -- Bat Noises Bursts Of Wings Flapping 3 (ProSoundEffects)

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

	-- Zone 11, Nuages (2026-12-09) : souffle de vent
	Colombe = { son = "rbxassetid://140593595247553", volume = 0.7, couche = VENT }, -- pigeon_idle1 (Sans91537528bro)
	AgneauNuage = { son = "rbxassetid://97263108343290", volume = 0.7, vitesse = 1.25, couche = VENT }, -- le mouton, aigu
	-- Battements d'ailes accélérés et étincelles
	PapillonCeleste = {
		son = "rbxassetid://9125386815",
		volume = 0.5,
		vitesse = 1.5,
		duree = 1.2,
		couche = couche("rbxassetid://120214050697813", 0.4, 1.2, 0.1),
	},
	HibouDuCiel = { son = "rbxassetid://138183136", volume = 0.7, duree = 2.2, couche = VENT }, -- owl-hoot (bitdecay)
	RaieVolante = { son = "rbxassetid://7971843171", volume = 0.6, vitesse = 1.4, duree = 2, couche = VENT }, -- Whale Song 3
	AigleTempete = { son = "rbxassetid://133423182233493", volume = 0.7, couche = TONNERRE }, -- Eagle Screech 1 (Zelgraz)
	Pegase = { son = "rbxassetid://609578817", volume = 0.7, couche = AILES }, -- horse_exterior_whinny_05
	-- Cri d'aigle plus grave et rugissement (Dragon cerf-volant, ex-Griffon)
	DragonCerfVolant = {
		son = "rbxassetid://133423182233493",
		volume = 0.7,
		vitesse = 0.85,
		couche = couche("rbxassetid://9116295546", 0.4, 1.1, 0.25),
	},
	ColosseDeNuage = { son = "rbxassetid://7971843171", volume = 0.8, vitesse = 0.8, duree = 2.2, couche = TINTEMENT },

	-- Zone 12, Bonbons (2026-12-09) : boing
	OursonGelifie = { son = "rbxassetid://911714442", volume = 0.6, vitesse = 1.6, couche = BOING }, -- l'ours brun, très aigu
	ChatonGuimauve = { son = "rbxassetid://134699420140804", volume = 0.6, vitesse = 1.2, couche = BOING }, -- cat-meow short (xIittlekitx)
	EscargotSucreDOrge = { son = "rbxassetid://9120310416", volume = 0.6, vitesse = 1.2, couche = BOING }, -- Underwater Bubbles 6 (ProSoundEffects)
	GrenouilleReglisse = { son = "rbxassetid://73626983091367", volume = 0.7, vitesse = 1.2, couche = BOING }, -- Frog Croak 1
	PoneySucette = { son = "rbxassetid://609578817", volume = 0.7, vitesse = 1.3, couche = BOING },
	EcureuilCaramel = { son = "rbxassetid://9125475743", volume = 0.7, duree = 2.2, couche = BOING },
	LicorneBarbeAPapa = {
		son = "rbxassetid://609578817",
		volume = 0.7,
		vitesse = 1.1,
		couche = couche("rbxassetid://120214050697813", 0.4, 1, 0.2),
	},
	DragonReglisse = { son = "rbxassetid://122225901664901", volume = 0.6, vitesse = 1.25, couche = BOING }, -- Dragon Roar, aigu
	GolemPieceMontee = {
		son = "rbxassetid://9114628818",
		volume = 0.8,
		vitesse = 1.25,
		duree = 2.2,
		couche = TINTEMENT,
	}, -- le golem de lave, plus aigu

	-- Zone 13, Cristaux (2026-12-09) : cloche de cristal
	TaupeDeQuartz = { son = "rbxassetid://9117006323", volume = 0.6, vitesse = 0.8, couche = CRISTAL },
	HerissonCristal = { son = "rbxassetid://9113630344", volume = 0.6, vitesse = 1.6, couche = CRISTAL },
	LezardAmethyste = { son = "rbxassetid://9113989919", volume = 0.7, couche = CRISTAL },
	TortueGeode = { son = "rbxassetid://9113989919", volume = 0.7, vitesse = 0.7, couche = CRISTAL },
	ChauveSourisPrisme = { son = "rbxassetid://117491181431951", volume = 0.7, duree = 2.2, couche = CRISTAL },
	BelierAmethyste = { son = "rbxassetid://9113443288", volume = 0.7, couche = CRISTAL },
	CerfDeCristal = { son = "rbxassetid://77355791369120", volume = 0.7, couche = CRISTAL },
	LionPrisme = { son = "rbxassetid://9116295546", volume = 0.7, couche = CRISTAL }, -- Lion Roar Cu 3
	HydreDeCristal = {
		son = "rbxassetid://122225901664901",
		volume = 0.8,
		vitesse = 0.8,
		duree = 2.2,
		couche = TINTEMENT,
	}, -- Dragon Roar, grave

	-- Zone 14, Orage (2026-12-09) : arc électrique
	GrenouilleDesFlaques = { son = "rbxassetid://105446346126478", volume = 0.7, couche = ECLAIR },
	CorbeauDOrage = { son = "rbxassetid://127585877029699", volume = 0.7, couche = ECLAIR },
	LapinTonnerre = { son = "rbxassetid://9119235894", volume = 0.7, couche = ECLAIR },
	ChatEclair = { son = "rbxassetid://134699420140804", volume = 0.6, couche = ECLAIR },
	RenardFoudre = { son = "rbxassetid://5378013663", volume = 0.7, duree = 2.2, couche = ECLAIR },
	CoqGirouette = { son = "rbxassetid://118653062220935", volume = 0.6, duree = 2.2, couche = ECLAIR }, -- rooster_crowing (awolfem)
	TigreFoudre = { son = "rbxassetid://9120048719", volume = 0.7, couche = ECLAIR },
	KirinDOrage = { son = "rbxassetid://77355791369120", volume = 0.7, vitesse = 0.8, couche = TONNERRE }, -- le cerf, plus grave
	ManticoreDOrage = { son = "rbxassetid://9116295546", volume = 0.8, vitesse = 0.75, duree = 2.2, couche = TINTEMENT }, -- Lion Roar Cu 3, grave

	-- Zone 15, Forêt enchantée (2026-12-09) : étincelles
	SourisDesMousses = { son = "rbxassetid://9117010372", volume = 0.6, couche = ETINCELLES },
	LucioleGeante = { son = "rbxassetid://9114871631", volume = 0.5, vitesse = 1.3, couche = ETINCELLES },
	CrapaudChampignon = { son = "rbxassetid://105446346126478", volume = 0.7, vitesse = 0.7, couche = ETINCELLES },
	RatonLanterne = { son = "rbxassetid://9117009157", volume = 0.6, vitesse = 0.8, couche = ETINCELLES },
	BicheDeMousse = { son = "rbxassetid://77355791369120", volume = 0.7, vitesse = 1.2, couche = ETINCELLES },
	PaonTurquoise = { son = "rbxassetid://9117257036", volume = 0.6, duree = 2.2, couche = ETINCELLES }, -- Peacock Call 3 (ProSoundEffects)
	ElanDesRacines = { son = "rbxassetid://9113628042", volume = 0.7, vitesse = 1.1, duree = 2.2, couche = ETINCELLES },
	RenardNeufQueues = { son = "rbxassetid://134287003226008", volume = 0.7, couche = ETINCELLES },
	TortueArbreMonde = { son = "rbxassetid://9114628818", volume = 0.8, vitesse = 0.7, duree = 2.2, couche = TINTEMENT },

	-- Zone 16, Royaume des géants (2026-12-09) : pas de couche
	PigeonMessager = { son = "rbxassetid://132625515226114", volume = 0.7 }, -- pigeon_idle2 (Sans91537528bro)
	LapinEcuyer = { son = "rbxassetid://9119235894", volume = 0.7, vitesse = 0.9 },
	ChevreDesRemparts = { son = "rbxassetid://9113442509", volume = 0.7 },
	FauconRoyal = { son = "rbxassetid://133423182233493", volume = 0.7, vitesse = 1.2 },
	OursPorteBanniere = { son = "rbxassetid://911714442", volume = 0.7 },
	SanglierCuirasse = { son = "rbxassetid://1251737398", volume = 0.7 },
	ChevalDeJoute = { son = "rbxassetid://609578817", volume = 0.7, vitesse = 0.9 },
	-- Deux cris d'aigle, le second plus aigu
	AigleADeuxTetes = {
		son = "rbxassetid://133423182233493",
		volume = 0.7,
		couche = couche("rbxassetid://133423182233493", 0.5, 1.3),
	},
	MammouthCitadelle = { son = "rbxassetid://9114300941", volume = 0.8, duree = 2.2, couche = TINTEMENT },

	-- Zone 17, Enfers de lave (2026-12-09) : bulles de lave
	ScarabeeDeBraise = { son = "rbxassetid://9119531802", volume = 0.7, couche = LAVE },
	RatDesCendres = { son = "rbxassetid://9117006323", volume = 0.6, vitesse = 0.7, couche = LAVE },
	IguaneDObsidienne = { son = "rbxassetid://9113989919", volume = 0.7, vitesse = 0.9, couche = LAVE },
	VipereDeMagma = { son = "rbxassetid://9118064045", volume = 0.7, duree = 2.2, couche = LAVE },
	LoupDesEnfers = { son = "rbxassetid://9120790529", volume = 0.7, vitesse = 0.8, duree = 2.2, couche = LAVE },
	TaureauDeLave = { son = "rbxassetid://9113628042", volume = 0.7, duree = 2.2, couche = LAVE },
	RhinocerosDObsidienne = { son = "rbxassetid://123797905578450", volume = 0.7, vitesse = 0.85, couche = LAVE },
	Cerbere = { son = "rbxassetid://9113956187", volume = 0.7, vitesse = 0.7, couche = LAVE }, -- aboiements graves
	BehemothDeLave = { son = "rbxassetid://9114628818", volume = 0.8, vitesse = 0.6, duree = 2.2, couche = TINTEMENT },

	-- Zone 18, Lune (2026-12-09) : souffle cosmique
	TardigradeLunaire = { son = "rbxassetid://9117006323", volume = 0.6, vitesse = 1.4, couche = LUNE },
	ChinchillaDesCrateres = { son = "rbxassetid://9117009157", volume = 0.6, vitesse = 1.2, couche = LUNE },
	KangourouLunaire = { son = "rbxassetid://94829148292289", volume = 0.7, duree = 2.2, couche = LUNE }, -- kangaroo (SamTheTuna)
	ChienDeLEspace = { son = "rbxassetid://134287003226008", volume = 0.7, vitesse = 0.9, couche = LUNE },
	GrueLunaire = { son = "rbxassetid://4139639790", volume = 0.6, vitesse = 1.2, couche = LUNE }, -- goose_honk_b_01 (Marshenith)
	LamaDesEtoiles = { son = "rbxassetid://9113666460", volume = 0.7, vitesse = 1.3, duree = 2.2, couche = LUNE },
	MeduseDeLune = { son = "rbxassetid://9120310416", volume = 0.6, vitesse = 0.7, couche = LUNE },
	ChatDeLEclipse = { son = "rbxassetid://134699420140804", volume = 0.6, vitesse = 0.8, couche = LUNE },
	AxolotlCosmique = { son = "rbxassetid://9117006323", volume = 0.8, vitesse = 0.6, couche = TINTEMENT },

	-- Zone 19, Planètes (2026-12-09) : souffle cosmique plus grave
	GerboiseDeMars = { son = "rbxassetid://9117010372", volume = 0.6, vitesse = 0.9, couche = PLANETES },
	EscargotPlanete = { son = "rbxassetid://9120310416", volume = 0.6, couche = PLANETES },
	TatouComete = { son = "rbxassetid://9113239707", volume = 0.6, couche = PLANETES },
	ChameauDeMars = { son = "rbxassetid://9113666460", volume = 0.7, duree = 2.2, couche = PLANETES },
	CameleonDeJupiter = { son = "rbxassetid://9113989919", volume = 0.7, vitesse = 1.2, couche = PLANETES },
	FlamantDeVenus = { son = "rbxassetid://4139639790", volume = 0.6, couche = PLANETES },
	LemurienDesAnneaux = {
		son = "rbxassetid://94462529494609",
		volume = 0.7,
		vitesse = 1.2,
		duree = 2.2,
		couche = PLANETES,
	},
	HippocampeDeNeptune = {
		son = "rbxassetid://7971843171",
		volume = 0.7,
		vitesse = 1.1,
		duree = 2.2,
		couche = PLANETES,
	},
	PieuvreDeSaturne = { son = "rbxassetid://9120310416", volume = 0.8, vitesse = 0.6, couche = TINTEMENT },

	-- Zone 20, Galaxie (2026-12-09) : souffle cosmique plus aigu
	HamsterDesEtoiles = { son = "rbxassetid://9117006323", volume = 0.6, vitesse = 1.3, couche = GALAXIE },
	CoccinelleConstellation = { son = "rbxassetid://9114871631", volume = 0.5, vitesse = 1.6, couche = GALAXIE },
	ManchotNebuleuse = { son = "rbxassetid://9117282431", volume = 0.7, duree = 2.2, couche = GALAXIE },
	KoalaStellaire = { son = "rbxassetid://9113630344", volume = 0.6, vitesse = 1.3, couche = GALAXIE },
	PandaGalactique = { son = "rbxassetid://911714442", volume = 0.7, vitesse = 1.3, couche = GALAXIE },
	FennecDesEtoiles = { son = "rbxassetid://134287003226008", volume = 0.7, vitesse = 1.2, couche = GALAXIE },
	CygneDeLaVoieLactee = { son = "rbxassetid://4139639790", volume = 0.6, vitesse = 0.85, couche = GALAXIE },
	CapricorneStellaire = { son = "rbxassetid://9113442509", volume = 0.7, vitesse = 0.85, couche = GALAXIE }, -- Billy Goat 1, plus grave
	DragonGalaxie = {
		son = "rbxassetid://122225901664901",
		volume = 0.8,
		vitesse = 0.9,
		duree = 2.2,
		couche = TINTEMENT,
	}, -- Dragon Roar
}

return Cris
