-- Sons du décor (H-057) : boucles entendues de près et sons joués quand une surprise se met en mouvement.
-- Le contrôleur SonsDecor les accroche aux modèles de la map d'après leur nom : rien à poser dans Studio.
local SonsDecor = {}

-- Volume de l'ensemble, et nombre de boucles jouées en même temps (les plus proches)
SonsDecor.VOLUME_GROUPE = 0.8
SonsDecor.MAX = 5
-- Secondes entre deux recherches des modèles proches
SonsDecor.INTERVALLE = 0.4

-- portee : distance (studs) où le son s'éteint ; pres : distance en dessous de laquelle il est à pleine force
export type Boucle = { id: string, volume: number, vitesse: number?, pres: number, portee: number }

local EAU = "rbxassetid://9120550180" -- Waterfall Cu 1 (ProSoundEffects), 27 s
local LAVE = "rbxassetid://9125410138" -- bulles de lave, déjà dans l'ambiance du Volcan
local FEU = "rbxassetid://9112887827" -- Toxic Fire 2, déjà dans l'ambiance des Enfers
local VENT = "rbxassetid://5516579371" -- vent, déjà dans l'ambiance de la Montagne

local cascade: Boucle = { id = EAU, volume = 0.45, pres = 12, portee = 110 }
local lave: Boucle = { id = LAVE, volume = 0.45, pres = 8, portee = 70 }

-- Nom du modèle → boucle
SonsDecor.BOUCLES = {
	Fontaine = { id = EAU, volume = 0.22, vitesse = 1.25, pres = 8, portee = 60 },
	Cascade = cascade,
	CascadeNuage = { id = EAU, volume = 0.3, vitesse = 1.15, pres = 12, portee = 90 },
	CascadeChocolat = { id = EAU, volume = 0.35, vitesse = 0.7, pres = 12, portee = 90 },
	RuissellementMur = { id = EAU, volume = 0.3, vitesse = 1.3, pres = 10, portee = 80 },
	CascadeLave = { id = LAVE, volume = 0.6, vitesse = 0.85, pres = 12, portee = 100 },
	BassinLave = lave,
	FlaqueDeLave = lave,
	Brasero = { id = FEU, volume = 0.35, pres = 6, portee = 55 },
	ArbreDeFeu = { id = FEU, volume = 0.3, vitesse = 0.9, pres = 8, portee = 60 },
	Cairn = { id = VENT, volume = 0.3, pres = 10, portee = 80 },
	Montgolfiere = { id = VENT, volume = 0.25, vitesse = 1.1, pres = 10, portee = 80 },
} :: { [string]: Boucle }

-- Son joué au départ d'un objet animé (types Saut et Decollage de DecorAnime), par nom du modèle
-- duree : secondes gardées avant un fondu
export type Depart = { id: string, volume: number, vitesse: number?, pres: number, portee: number, duree: number }
SonsDecor.DEPARTS = {
	Fusee = { id = "rbxassetid://12222065", volume = 0.6, vitesse = 0.7, pres = 40, portee = 260, duree = 4 },
	-- le cri de la baleine du jeu (Config/Cris), plus grave
	Baleine = { id = "rbxassetid://7971843171", volume = 0.6, vitesse = 0.7, pres = 50, portee = 280, duree = 5 },
	-- les poissons des biomes de lave (Volcan, Enfers) sautent aussi dans un liquide
	Poisson = { id = "rbxassetid://9125703162", volume = 0.6, pres = 20, portee = 120, duree = 1.5 },
} :: { [string]: Depart }

return SonsDecor
