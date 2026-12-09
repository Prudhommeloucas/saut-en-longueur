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

-- Par espèce (identifiants de Conception/Animaux.md) : son, volume, hauteur (PlaybackSpeed, 1 par défaut) et, au
-- besoin, une couche jouée par-dessus après `decalage` secondes.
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
}

return Cris
