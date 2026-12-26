--!nocheck
-- H-043 : textures des mutations, en MaterialVariant dans MaterialService.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les variantes.
-- Trois variantes par mutation, mêmes images, motif de plus en plus grand (Mut<Id>P, M, G) : HabillageAnimal choisit
-- selon la taille de l'animal, pour que le motif se lise autant sur un lapin que sur un Titan.
-- Images dessinées par assets/images/mutations/generer.py (identifiants aussi dans le Registre des images).
local MaterialService = game:GetService("MaterialService")

local MOTIFS = { P = 4, M = 10, G = 26 } -- studs par répétition de l'image

local POLI, MAT = 80281071324299, 106825035871842
-- Pas de carte de métal pour Doré : un métal pur ne montre que le reflet du ciel et devient orange terne.
local TEXTURES = {
	Dore = { couleur = 122391365970646, relief = 127620609442979, rugosite = POLI },
	Cristal = {
		couleur = 118144702738424,
		relief = 126570468054861,
		rugosite = POLI,
		lueur = 112433221490411,
		force = 0.6,
	},
	Emeraude = { couleur = 116953123851454, relief = 90126625030998, rugosite = POLI },
	Flamme = { couleur = 134530713157615, relief = 115281485308175, rugosite = MAT, lueur = 77355504168389, force = 3 },
	Foudre = { couleur = 87732615667352, relief = 74305206710792, rugosite = MAT, lueur = 123715502359587, force = 2.5 },
	Diamant = {
		couleur = 127651950406556,
		relief = 116764014399730,
		rugosite = POLI,
		lueur = 135060248905297,
		force = 0.4,
	},
	Galaxie = {
		couleur = 99211741744796,
		relief = 84290591800347,
		rugosite = MAT,
		lueur = 116724604321385,
		force = 2.5,
	},
}

local function image(id)
	return if id then Content.fromAssetId(id) else Content.none
end

for id, t in TEXTURES do
	for cle, studs in MOTIFS do
		local nom = "Mut" .. id .. cle
		local ancienne = MaterialService:FindFirstChild(nom)
		if ancienne then
			ancienne:Destroy()
		end
		local v = Instance.new("MaterialVariant")
		v.Name = nom
		v.BaseMaterial = Enum.Material.Plastic
		v.StudsPerTile = studs
		v.ColorMapContent = image(t.couleur)
		v.NormalMapContent = image(t.relief)
		v.RoughnessMapContent = image(t.rugosite)
		v.EmissiveMaskContent = image(t.lueur)
		v.EmissiveStrength = t.force or 0
		v.Parent = MaterialService
	end
end
