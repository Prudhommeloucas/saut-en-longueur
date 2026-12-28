-- Atterrissage selon le biome (H-057) : matière et couleurs des cubes projetés, particules et son de l'impact.
-- Lu par le contrôleur Saut (cubes, particules) et par le service Saut (son et poussière, pour tous). Aucun effet sur la distance ni sur les animaux.
local Atterrissage = {}

-- Particules : carrés projetés en gerbe. nombre : à pleine puissance ; taille (studs) ; vitesse (studs/s) ;
-- gravite : studs/s² vers le bas (négatif : elles montent) ; duree (s) ; lumiere : 0 (mat) à 1 (lumineux)
export type Particules = {
	nombre: number,
	taille: number,
	vitesse: number,
	gravite: number,
	duree: number,
	lumiere: number,
	couleurs: { Color3 }?, -- sinon celles des cubes
}
-- couleurs : une au hasard par cube. son : clé de Config/Sons.IMPACTS
export type Reglage = {
	matiere: Enum.Material,
	couleurs: { Color3 },
	particules: Particules,
	son: string,
	volume: number,
	vitesse: number?,
}

-- Part des cubes dorés et lumineux, dans tous les biomes (0,25 dans le reste du jeu : ils cachaient la matière)
Atterrissage.BRILLANTS = 0.08
-- Volume des impacts (service Saut), multiplié par celui du biome
Atterrissage.VOLUME = 1.5

local rgb = Color3.fromRGB
local LISSE, NEON, VERRE = Enum.Material.SmoothPlastic, Enum.Material.Neon, Enum.Material.Glass

local function particules(
	nombre: number,
	taille: number,
	vitesse: number,
	gravite: number,
	duree: number,
	lumiere: number,
	couleurs: { Color3 }?
): Particules
	return {
		nombre = nombre,
		taille = taille,
		vitesse = vitesse,
		gravite = gravite,
		duree = duree,
		lumiere = lumiere,
		couleurs = couleurs,
	}
end

local TERRE_HERBE = { rgb(104, 178, 70), rgb(132, 204, 88), rgb(122, 84, 52) }

Atterrissage.BIOMES = {
	Plaine = {
		matiere = LISSE,
		couleurs = TERRE_HERBE,
		particules = particules(30, 0.35, 26, 50, 1, 0, { rgb(120, 200, 80), rgb(255, 220, 90) }),
		son = "Feuillage",
		volume = 0.9,
	},
	Desert = {
		matiere = LISSE,
		couleurs = { rgb(232, 200, 128), rgb(214, 176, 104) },
		particules = particules(60, 0.3, 30, 60, 1.1, 0),
		son = "Sable",
		volume = 1,
	},
	Banquise = {
		matiere = LISSE,
		couleurs = { rgb(240, 248, 255), rgb(196, 228, 248) },
		particules = particules(55, 0.35, 24, 22, 1.6, 0.1),
		son = "Neige",
		volume = 1,
	},
	Volcan = {
		matiere = NEON,
		couleurs = { rgb(255, 98, 24), rgb(255, 152, 36), rgb(60, 44, 44) },
		particules = particules(45, 0.35, 34, 40, 1.2, 0.8, { rgb(255, 130, 30), rgb(255, 200, 70) }),
		son = "Feu",
		volume = 0.6,
	},
	Foret = {
		matiere = LISSE,
		couleurs = { rgb(74, 128, 58), rgb(110, 74, 46), rgb(150, 110, 60) },
		particules = particules(40, 0.4, 24, 16, 1.8, 0, { rgb(96, 158, 66), rgb(206, 140, 56), rgb(190, 90, 44) }),
		son = "Feuillage",
		volume = 1,
	},
	Savane = {
		matiere = LISSE,
		couleurs = { rgb(214, 178, 88), rgb(176, 128, 68) },
		particules = particules(45, 0.3, 26, 40, 1.2, 0),
		son = "Sable",
		volume = 0.9,
		vitesse = 0.9,
	},
	Jungle = {
		matiere = LISSE,
		couleurs = { rgb(40, 136, 62), rgb(76, 176, 72), rgb(98, 66, 42) },
		particules = particules(45, 0.45, 26, 18, 1.8, 0, { rgb(52, 158, 70), rgb(240, 90, 130), rgb(255, 196, 60) }),
		son = "Feuillage",
		volume = 1,
		vitesse = 0.85,
	},
	Marais = {
		matiere = LISSE,
		couleurs = { rgb(84, 68, 42), rgb(104, 92, 50), rgb(70, 88, 44) },
		particules = particules(50, 0.4, 28, 70, 1, 0),
		son = "Eclaboussure",
		volume = 1,
		vitesse = 0.75,
	},
	Canyon = {
		matiere = LISSE,
		couleurs = { rgb(200, 104, 58), rgb(170, 78, 46), rgb(226, 150, 92) },
		particules = particules(45, 0.3, 28, 60, 1, 0),
		son = "Roche",
		volume = 0.8,
	},
	Montagne = {
		matiere = LISSE,
		couleurs = { rgb(134, 138, 146), rgb(104, 108, 116), rgb(240, 246, 252) },
		particules = particules(40, 0.35, 26, 35, 1.3, 0, { rgb(240, 246, 252), rgb(150, 154, 162) }),
		son = "Roche",
		volume = 0.8,
		vitesse = 0.9,
	},
	Nuages = {
		matiere = LISSE,
		couleurs = { rgb(236, 244, 255), rgb(206, 226, 252) },
		particules = particules(50, 0.7, 18, -4, 1.8, 0.1),
		son = "Doux",
		volume = 1,
	},
	Bonbons = {
		matiere = LISSE,
		couleurs = { rgb(255, 176, 208), rgb(250, 244, 236), rgb(150, 220, 236) },
		particules = particules(
			45,
			0.4,
			28,
			55,
			1.2,
			0.1,
			{ rgb(255, 90, 130), rgb(255, 214, 80), rgb(110, 214, 120), rgb(110, 170, 255) }
		),
		son = "Doux",
		volume = 1,
		vitesse = 1.25,
	},
	Cristaux = {
		matiere = VERRE,
		couleurs = { rgb(166, 104, 236), rgb(110, 196, 244), rgb(222, 150, 250) },
		particules = particules(45, 0.3, 30, 45, 1.3, 0.7),
		son = "Cristal",
		volume = 0.7,
	},
	Orage = {
		matiere = LISSE,
		couleurs = { rgb(76, 84, 104), rgb(100, 112, 138) },
		particules = particules(55, 0.3, 32, 70, 1, 0.3, { rgb(120, 170, 220), rgb(190, 222, 250) }),
		son = "Eclaboussure",
		volume = 0.9,
	},
	ForetEnchantee = {
		matiere = LISSE,
		couleurs = { rgb(70, 160, 130), rgb(140, 96, 190), rgb(84, 62, 78) },
		particules = particules(45, 0.3, 22, -3, 2, 1, { rgb(130, 255, 200), rgb(240, 150, 255), rgb(255, 240, 140) }),
		son = "Etincelles",
		volume = 0.7,
	},
	RoyaumeGeants = {
		matiere = LISSE,
		couleurs = { rgb(164, 158, 148), rgb(130, 124, 116), rgb(104, 170, 80) },
		particules = particules(45, 0.45, 30, 60, 1.1, 0),
		son = "Roche",
		volume = 0.9,
		vitesse = 0.75,
	},
	EnfersLave = {
		matiere = NEON,
		couleurs = { rgb(255, 64, 16), rgb(255, 130, 24), rgb(48, 30, 34) },
		particules = particules(60, 0.45, 38, 40, 1.4, 1, { rgb(255, 80, 20), rgb(255, 190, 50) }),
		son = "Feu",
		volume = 0.7,
		vitesse = 0.85,
	},
	-- Faible gravité : la poussière retombe lentement
	Lune = {
		matiere = LISSE,
		couleurs = { rgb(196, 198, 206), rgb(158, 160, 170) },
		particules = particules(60, 0.35, 16, 5, 2.4, 0),
		son = "Sable",
		volume = 0.8,
		vitesse = 0.6,
	},
	Planetes = {
		matiere = LISSE,
		couleurs = { rgb(214, 104, 66), rgb(240, 170, 96), rgb(108, 128, 220) },
		particules = particules(50, 0.35, 22, 12, 2, 0.4),
		son = "Roche",
		volume = 0.7,
		vitesse = 1.2,
	},
	Galaxie = {
		matiere = NEON,
		couleurs = { rgb(120, 80, 230), rgb(240, 120, 230), rgb(110, 210, 255) },
		particules = particules(
			65,
			0.35,
			24,
			-2,
			2.2,
			1,
			{ rgb(255, 255, 255), rgb(255, 236, 150), rgb(170, 190, 255) }
		),
		son = "Carillon",
		volume = 0.7,
	},
} :: { [string]: Reglage }

return Atterrissage
