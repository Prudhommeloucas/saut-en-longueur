-- Ambiances des biomes (ambiance_<biome>, Sons et musique.md) : boucles jouées quand le joueur est au-dessus d'une
-- zone du couloir, à pied, en vol ou à l'atterrissage. Sons gratuits du Creator Store, inscrits au registre des sons.
local Ambiance = {}

-- Fondu d'une ambiance à l'autre (s)
Ambiance.FONDU = 2.5
-- Intervalle de vérification de la zone sous le joueur (s)
Ambiance.INTERVALLE = 0.25
-- Volume du groupe Ambiance de SoundService, créé s'il manque
Ambiance.VOLUME_GROUPE = 1

-- Par biome (attribut Biome du dossier Map.Couloir.ZoneN) : une ou deux couches jouées ensemble, chacune un son
-- et son volume.
Ambiance.BIOMES = {
	Plaine = {
		{ son = "rbxassetid://9112832288", volume = 0.35 }, -- Mountain Birds 1, oiseaux légers et lointains (ProSoundEffects)
		{ son = "rbxassetid://9112761455", volume = 0.12 }, -- Convict Lake 1, air et vent léger (ProSoundEffects)
	},
	Desert = {
		{ son = "rbxassetid://5516579371", volume = 0.25 }, -- Howling Wind
		{ son = "rbxassetid://9112864013", volume = 0.15 }, -- Rural Mexican Ambience 2 (ProSoundEffects)
	},
	Banquise = {
		{ son = "rbxassetid://551546110", volume = 0.35 }, -- Snowstorm
	},
	Volcan = {
		{ son = "rbxassetid://9125410138", volume = 0.7 }, -- Bubbles Suds Slushy 2, bulles de lave (ProSoundEffects)
		{ son = "rbxassetid://9112795571", volume = 0.3 }, -- Hollow Rumble 2 (ProSoundEffects)
	},
	Foret = {
		{ son = "rbxassetid://9112806424", volume = 0.4 }, -- Jungle Dawn 1, « woods ambience » (ProSoundEffects)
	},
	Savane = {
		{ son = "rbxassetid://9112738331", volume = 0.35 }, -- African Island Air 1 (ProSoundEffects)
	},
	Jungle = {
		{ son = "rbxassetid://9112801967", volume = 0.4 }, -- Jungle Ambience 2 (ProSoundEffects)
	},
	Marais = {
		{ son = "rbxassetid://9112809528", volume = 0.4 }, -- Jungle Frogs 4 (ProSoundEffects)
	},
	Canyon = {
		{ son = "rbxassetid://5516579371", volume = 0.3 }, -- Howling Wind
		{ son = "rbxassetid://9113954299", volume = 0.12 }, -- Coyotes Distant Barking Echo 2 (ProSoundEffects)
	},
	Montagne = {
		{ son = "rbxassetid://9112761455", volume = 0.4 }, -- Convict Lake 1, air d'hiver et oiseaux (ProSoundEffects)
		{ son = "rbxassetid://551546110", volume = 0.12 }, -- Snowstorm, en fond
	},
	-- Zones 11 à 20 (D-39) : fantaisie, du ciel au cosmos
	Nuages = {
		{ son = "rbxassetid://9112761455", volume = 0.25 }, -- Convict Lake 1, air calme (ProSoundEffects)
		{ son = "rbxassetid://9120750072", volume = 0.2 }, -- Wind Chimes 2, carillon délicat (ProSoundEffects)
	},
	Bonbons = {
		{ son = "rbxassetid://9043209862", volume = 0.15 }, -- Music Box 1 (APM Music)
		{ son = "rbxassetid://9112835056", volume = 0.15 }, -- Neighborhood Birds 1 (ProSoundEffects)
	},
	Cristaux = {
		{ son = "rbxassetid://9120751110", volume = 0.25 }, -- Wind Chimes 3, verre et céramique (ProSoundEffects)
		{ son = "rbxassetid://9112795583", volume = 0.12 }, -- Hollow Rumble 3, grotte (ProSoundEffects)
	},
	Orage = {
		{ son = "rbxassetid://82247046952844", volume = 0.4 }, -- Light Thunder & Rain, pt. 14 (TooLostOfficial)
		{ son = "rbxassetid://9120014718", volume = 0.2 }, -- Thunder Airy Whomps 7 (ProSoundEffects)
	},
	ForetEnchantee = {
		{ son = "rbxassetid://9114891426", volume = 0.3 }, -- Jungle Ambience 5, nuit, grillons (ProSoundEffects)
		{ son = "rbxassetid://9120750051", volume = 0.12 }, -- Wind Chimes 1 (ProSoundEffects)
	},
	RoyaumeGeants = {
		{ son = "rbxassetid://9112832288", volume = 0.35 }, -- Mountain Birds 1 (ProSoundEffects)
		{ son = "rbxassetid://9112795571", volume = 0.12 }, -- Hollow Rumble 2, pas lointains (ProSoundEffects)
	},
	EnfersLave = {
		{ son = "rbxassetid://9112887827", volume = 0.3 }, -- Toxic Fire 2, feu grondant (ProSoundEffects)
		{ son = "rbxassetid://9125410138", volume = 0.6 }, -- Bubbles Suds Slushy 2, bulles de lave (ProSoundEffects)
	},
	Lune = {
		{ son = "rbxassetid://9112795400", volume = 0.3 }, -- Hollow Rumble 3, bourdon grave (ProSoundEffects)
	},
	Planetes = {
		{ son = "rbxassetid://9112863633", volume = 0.2 }, -- Rumble Throb 1, pulsation grave (ProSoundEffects)
		{ son = "rbxassetid://9125742262", volume = 0.15 }, -- Plasma Trails, souffle aérien (ProSoundEffects)
	},
	Galaxie = {
		{ son = "rbxassetid://9125742262", volume = 0.2 }, -- Plasma Trails (ProSoundEffects)
		{ son = "rbxassetid://9120750072", volume = 0.12 }, -- Wind Chimes 2, étoiles qui scintillent (ProSoundEffects)
	},
}

return Ambiance
