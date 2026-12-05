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
-- et son volume. La plaine (zone 1) reste à T-406 : sans entrée, la zone est silencieuse.
Ambiance.BIOMES = {
	Desert = {
		{ son = "rbxassetid://5516579371", volume = 0.25 }, -- Howling Wind
		{ son = "rbxassetid://9112864013", volume = 0.15 }, -- Rural Mexican Ambience 2 (ProSoundEffects)
	},
	Banquise = {
		{ son = "rbxassetid://551546110", volume = 0.35 }, -- Snowstorm
	},
	Volcan = {
		{ son = "rbxassetid://318794788", volume = 0.35 }, -- Lava Bubbling Boiling Loop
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
}

return Ambiance
