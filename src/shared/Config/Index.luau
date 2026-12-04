-- Index (écran EcranIndex) : zones, espèces, raretés et récompense d'une page complète. Voir Conception/Animaux.md.
-- Noms des zones : ceux de la map en jeu (assets/plans/map.luau). Espèces : liste de T-102 (Animaux.md), rangées
-- du rang 1 au rang 8 ; le secret n'est pas encore montré dans l'index.
local Index = {}

-- Raretés dans l'ordre, avec la couleur des cases
Index.RARETES = {
	{ nom = "Commun", couleur = "9AA4B2" },
	{ nom = "Peu commun", couleur = "3DCB6C" },
	{ nom = "Rare", couleur = "1E90FF" },
	{ nom = "Épique", couleur = "9B5CFF" },
	{ nom = "Légendaire", couleur = "FFB020" },
	{ nom = "Mythique", couleur = "FF4F8B" },
	{ nom = "Secret", couleur = "1B1B2F" },
}

-- Rareté (indice dans RARETES) de chaque rang de 1 à 8 ; le rang 8 devient Mythique à partir de la zone 3
Index.RARETE_RANG = { 1, 1, 2, 2, 3, 3, 4, 5 }
Index.ZONE_MYTHIQUE = 3

function Index.rarete(zone: number, rang: number): { nom: string, couleur: string }
	local r = Index.RARETE_RANG[rang]
	if rang == 8 and zone >= Index.ZONE_MYTHIQUE then
		r = 6
	end
	return Index.RARETES[r]
end

-- Bonus permanent d'une page complète : + 2 % d'argent et de sueur (Économie.md, T-104)
Index.BONUS_ZONE = 0.02

Index.ZONES = {
	{
		nom = "Plaine",
		couleur = "1FD40C",
		especes = { "Poussin", "Lapin", "Mouton", "Cochon", "Vache", "Âne", "Cheval", "Cerf" },
	},
	{
		nom = "Désert",
		couleur = "E8C26A",
		especes = {
			"Gerboise",
			"Scorpion",
			"Lézard",
			"Fennec",
			"Tatou",
			"Serpent à sonnette",
			"Dromadaire",
			"Caracal",
		},
	},
	{
		nom = "Banquise",
		couleur = "8CC4E8",
		especes = {
			"Manchot",
			"Phoque",
			"Lièvre arctique",
			"Renard polaire",
			"Morse",
			"Loup blanc",
			"Ours polaire",
			"Orque",
		},
	},
	{
		nom = "Volcan",
		couleur = "E2582A",
		especes = {
			"Salamandre",
			"Crabe des braises",
			"Chauve-souris",
			"Bélier de cendre",
			"Tortue volcanique",
			"Lion de magma",
			"Golem de lave",
			"Phénix",
		},
	},
	-- Zone 5 : espèces de la forêt (T-604). Zones 6 à 10 : biomes de la map ; espèces de la liste de T-102 rangées
	-- par numéro de zone (à revoir, D-29)
	{
		nom = "Forêt",
		couleur = "3F9A2E",
		especes = {
			"Écureuil",
			"Hérisson",
			"Blaireau",
			"Renard roux",
			"Hibou grand-duc",
			"Sanglier",
			"Lynx",
			"Ours brun",
		},
	},
	{
		nom = "Savane",
		couleur = "C9B45A",
		especes = {
			"Ourson gélifié",
			"Chaton guimauve",
			"Escargot sucre d'orge",
			"Grenouille réglisse",
			"Poney sucette",
			"Écureuil caramel",
			"Licorne barbe à papa",
			"Dragon chocolat",
		},
	},
	{
		nom = "Jungle",
		couleur = "2FAE4A",
		especes = {
			"Corbeau",
			"Méduse volante",
			"Furet éclair",
			"Chèvre tonnerre",
			"Loup d'orage",
			"Tigre foudre",
			"Raie électrique",
			"Oiseau-tonnerre",
		},
	},
	{
		nom = "Marais",
		couleur = "6B7D3A",
		especes = {
			"Luciole",
			"Escargot quartz",
			"Tatou améthyste",
			"Renard cristal",
			"Chouette opale",
			"Panthère saphir",
			"Serpent émeraude",
			"Dragon diamant",
		},
	},
	{
		nom = "Canyon",
		couleur = "D2733F",
		especes = {
			"Souris des cratères",
			"Tortue cosmique",
			"Poulpe astronaute",
			"Chien astronaute",
			"Méduse spatiale",
			"Axolotl astral",
			"Loup lunaire",
			"Lion céleste",
		},
	},
	{
		nom = "Montagne",
		couleur = "8D8D8D",
		especes = {
			"Étoile de mer stellaire",
			"Poisson comète",
			"Chat nébuleuse",
			"Hibou galactique",
			"Renard nova",
			"Tortue planète",
			"Serpent comète",
			"Dragon galaxie",
		},
	},
}

return Index
