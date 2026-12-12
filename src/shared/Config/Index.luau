-- Index (écran EcranIndex) : zones, espèces, raretés et récompense d'une page complète. Voir Conception/Animaux.md.
-- Noms des zones : ceux de la map en jeu (assets/plans/map.luau). Espèces : liste de T-102 (Animaux.md), rangées
-- du rang 1 au rang 8 ; le secret n'est pas encore montré dans l'index. Zones 1 à 20.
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
	-- Zones 5 à 10 : forêt, savane, jungle, marais, canyon, montagne (T-604 à T-609), style réaliste (D-36)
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
			"Suricate",
			"Gazelle",
			"Hyène",
			"Zèbre",
			"Rhinocéros",
			"Léopard",
			"Girafe",
			"Éléphant",
		},
	},
	{
		nom = "Jungle",
		couleur = "2FAE4A",
		especes = {
			"Grenouille dorée",
			"Toucan",
			"Paresseux",
			"Perroquet ara",
			"Singe capucin",
			"Tapir",
			"Gorille",
			"Tigre",
		},
	},
	{
		nom = "Marais",
		couleur = "6B7D3A",
		especes = {
			"Libellule",
			"Crapaud",
			"Tortue des marais",
			"Canard colvert",
			"Castor",
			"Héron",
			"Loutre",
			"Crocodile",
		},
	},
	{
		nom = "Canyon",
		couleur = "D2733F",
		especes = {
			"Chien de prairie",
			"Lapin à queue blanche",
			"Monstre de Gila",
			"Coyote",
			"Mouflon canadien",
			"Vautour",
			"Bison",
			"Puma",
		},
	},
	{
		nom = "Montagne",
		couleur = "8D8D8D",
		especes = {
			"Marmotte",
			"Lagopède",
			"Chamois",
			"Bouquetin",
			"Gypaète barbu",
			"Lynx boréal",
			"Ours noir",
			"Léopard des neiges",
		},
	},
	-- Zones 11 à 20 : fantaisie, du ciel au cosmos (T-611 à T-620, D-39), animaux de P2 en « réaliste féerique »
	{
		nom = "Nuages",
		couleur = "A6CFF7",
		especes = {
			"Colombe",
			"Agneau nuage",
			"Papillon céleste",
			"Hibou du ciel",
			"Raie volante",
			"Aigle tempête",
			"Pégase",
			"Dragon cerf-volant",
		},
	},
	{
		nom = "Bonbons",
		couleur = "FF9CCF",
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
		nom = "Cristaux",
		couleur = "9B5DE5",
		especes = {
			"Taupe de quartz",
			"Hérisson cristal",
			"Lézard améthyste",
			"Tortue géode",
			"Chauve-souris prisme",
			"Bélier améthyste",
			"Cerf de cristal",
			"Panthère améthyste",
		},
	},
	{
		nom = "Orage",
		couleur = "4A5568",
		especes = {
			"Grenouille des flaques",
			"Corbeau d'orage",
			"Lapin tonnerre",
			"Chat éclair",
			"Renard foudre",
			"Coq girouette",
			"Tigre foudre",
			"Lion de l'orage",
		},
	},
	{
		nom = "Forêt enchantée",
		couleur = "3FC1B0",
		especes = {
			"Souris des mousses",
			"Luciole géante",
			"Crapaud champignon",
			"Raton lanterne",
			"Biche de mousse",
			"Paon turquoise",
			"Élan des racines",
			"Renard à trois queues",
		},
	},
	{
		nom = "Royaume des géants",
		couleur = "D4A537",
		especes = {
			"Pigeon messager",
			"Lapin écuyer",
			"Chèvre des remparts",
			"Faucon royal",
			"Ours porte-bannière",
			"Sanglier cuirassé",
			"Cheval de joute",
			"Aigle à deux têtes",
		},
	},
	{
		nom = "Enfers de lave",
		couleur = "B3261E",
		especes = {
			"Scarabée de braise",
			"Rat des cendres",
			"Iguane d'obsidienne",
			"Vipère de magma",
			"Loup des enfers",
			"Taureau de lave",
			"Rhinocéros d'obsidienne",
			"Cerbère",
		},
	},
	{
		nom = "Lune",
		couleur = "B8B8BC",
		especes = {
			"Tardigrade lunaire",
			"Chinchilla des cratères",
			"Kangourou lunaire",
			"Chien de l'espace",
			"Grue lunaire",
			"Lama des étoiles",
			"Méduse de lune",
			"Chat de l'éclipse",
		},
	},
	{
		nom = "Planètes",
		couleur = "C4502C",
		especes = {
			"Gerboise de Mars",
			"Escargot planète",
			"Tatou comète",
			"Chameau de Mars",
			"Caméléon de Jupiter",
			"Flamant de Vénus",
			"Lémurien des anneaux",
			"Orque de Neptune",
		},
	},
	{
		nom = "Galaxie",
		couleur = "5B3A9E",
		especes = {
			"Hamster des étoiles",
			"Coccinelle constellation",
			"Manchot nébuleuse",
			"Koala stellaire",
			"Panda galactique",
			"Fennec des étoiles",
			"Cygne de la Voie lactée",
			"Guépard supernova",
		},
	},
}

return Index
