-- Produits en Robux (T-702, Conception/Monétisation.md) : achats répétables, livrés par le service Achats dans le
-- traitement officiel des reçus (reçu noté dans le profil, confirmé à Roblox après une sauvegarde réussie).
-- Numéros Roblox : Registre des produits (renommés et mis en vente à T-703, 2026-12-21 ; id = 0 :
-- produit encore à créer, il ne se vend pas). Pour vendre : MarketplaceService:PromptProductPurchase(player, id).
-- Genres :
--   sauts   : `sauts` sauts chanceux mis en réserve (profil sautsChanceux) ; le contrôleur SautChanceux les dépense
--   argent  : revenus de l'enclos pendant `secondes` (au moins le prix de la prochaine paire par quart d'heure)
--   sueur   : sueur de `secondes` de squat avec la cage du joueur, au rythme d'un joueur qui touche les pastilles
--   serveur : chance × `multiplicateur` pour tout le serveur pendant CHANCE_SERVEUR_DUREE
local Squat = require(script.Parent:WaitForChild("Squat"))
local Chaussures = require(script.Parent:WaitForChild("Chaussures"))
local Passes = require(script.Parent:WaitForChild("Passes"))
local Textes = require(script.Parent:WaitForChild("Textes"))

local Produits = {}

export type Produit = {
	id: number,
	nom: string,
	prix: number, -- prix de départ (Monétisation), le vrai est celui de Roblox
	genre: "sauts" | "argent" | "sueur" | "serveur",
	sauts: number?,
	secondes: number?,
	multiplicateur: number?,
}

Produits.LISTE = {
	SautChanceux = { id = 3738084186, nom = "Saut chanceux", prix = 9, genre = "sauts", sauts = 1 },
	SautsChanceux3 = { id = 3738084341, nom = "3 sauts chanceux", prix = 27, genre = "sauts", sauts = 3 },
	SautsChanceux10 = { id = 3738084556, nom = "10 sauts chanceux", prix = 69, genre = "sauts", sauts = 10 },
	SautsChanceux35 = { id = 3738084623, nom = "35 sauts chanceux", prix = 299, genre = "sauts", sauts = 35 },
	SautsChanceux60 = { id = 3738084743, nom = "60 sauts chanceux", prix = 499, genre = "sauts", sauts = 60 },
	Argent15 = { id = 3738084811, nom = "Petit lot d'argent", prix = 24, genre = "argent", secondes = 15 * 60 },
	Argent45 = { id = 3738084931, nom = "Lot d'argent", prix = 59, genre = "argent", secondes = 45 * 60 },
	Argent90 = { id = 3738085005, nom = "Gros lot d'argent", prix = 79, genre = "argent", secondes = 90 * 60 },
	Argent300 = { id = 3738085116, nom = "Coffre d'argent", prix = 199, genre = "argent", secondes = 5 * 3600 },
	Sueur30 = { id = 3738085156, nom = "Petit lot de puissance", prix = 39, genre = "sueur", secondes = 30 * 60 },
	Sueur90 = { id = 3738105075, nom = "Lot de puissance", prix = 99, genre = "sueur", secondes = 90 * 60 },
	Sueur240 = { id = 3738104929, nom = "Gros lot de puissance", prix = 179, genre = "sueur", secondes = 4 * 3600 },
	ChanceServeur2 = {
		id = 3738105184,
		nom = "Chance du serveur × 2",
		prix = 19,
		genre = "serveur",
		multiplicateur = 2,
	},
	ChanceServeur4 = {
		id = 3738105245,
		nom = "Chance du serveur × 4",
		prix = 39,
		genre = "serveur",
		multiplicateur = 4,
	},
	ChanceServeur8 = {
		id = 3738105363,
		nom = "Chance du serveur × 8",
		prix = 79,
		genre = "serveur",
		multiplicateur = 8,
	},
	ChanceServeur16 = {
		id = 3749649032,
		nom = "Chance du serveur × 16",
		prix = 159,
		genre = "serveur",
		multiplicateur = 16,
	},
} :: { [string]: Produit }

-- Saut chanceux : chances de mutation et de taille × SAUT_CHANCEUX pour un saut (avec les chaussures, le passe
-- Chance × 2 et la chance du serveur). × 10 et non × 100 (D-56) : avec nos chances, × 100 donnait
-- toujours au moins Flamme et Géant, et Galaxie à coup sûr avec le passe et la chance du serveur.
Produits.SAUT_CHANCEUX = 10

-- Chance du serveur : un achat ajoute CHANCE_SERVEUR_DUREE au temps restant (au plus CHANCE_SERVEUR_MAX) ; le
-- multiplicateur en cours devient le plus grand des deux.
Produits.CHANCE_SERVEUR_DUREE = 15 * 60
Produits.CHANCE_SERVEUR_MAX = 60 * 60

-- Règles par pays (PolicyService.ArePaidRandomItemsRestricted) : ces genres augmentent les chances d'un tirage, ils
-- ne sont ni proposés ni offerts là où les tirages payants sont interdits.
Produits.TIRAGE = { sauts = true, serveur = true }

-- Cadeau : choix du destinataire valable CADEAU_DELAI s (le temps de l'achat) ; la chance du serveur ne s'offre pas
Produits.CADEAU_DELAI = 120
Produits.OFFRABLE = { sauts = true, argent = true, sueur = true }

Produits.RECUS_GARDES = 100 -- reçus traités gardés dans le profil (les plus récents)

-- Lots d'argent : un quart d'heure vaut au moins le prix de la prochaine paire de chaussures
Produits.SECONDES_MINIMUM_CHAUSSURES = 15 * 60

-- Clé et fiche du produit de ce numéro Roblox, ou nil
function Produits.de(id: number): (string?, Produit?)
	if id == 0 then
		return nil, nil
	end
	for cle, p in Produits.LISTE do
		if p.id == id then
			return cle, p
		end
	end
	return nil, nil
end

-- Multiplicateur de la chance du serveur en ce moment (1 s'il n'y en a pas), d'après les attributs de Workspace posés
-- par le service Achats ; lisible aussi par le client
function Produits.chanceServeur(): number
	local m = workspace:GetAttribute("ChanceServeur")
	local fin = workspace:GetAttribute("ChanceServeurFin")
	if type(m) == "number" and type(fin) == "number" and workspace:GetServerTimeNow() < fin then
		return math.max(m, 1)
	end
	return 1
end

-- Bonus des chances de mutation et de taille de ce joueur, comme le service Capture le calcule : chaussures portées
-- (attribut Chaussures) × passe Chance × 2 × chance du serveur, × SAUT_CHANCEUX si `chanceux`
function Produits.bonus(player: Player, chanceux: boolean): number
	local portee = player:GetAttribute("Chaussures")
	local numero = Chaussures.NUMERO[if type(portee) == "string" then portee else Chaussures.DEPART] or 1
	local b = Chaussures.bonus(numero)
		* (if Passes.possede(player, "Chance") then Passes.CHANCE else 1)
		* Produits.chanceServeur()
	return if chanceux then b * Produits.SAUT_CHANCEUX else b
end

-- Chances affichées (règle des tirages payants, Monétisation) : chance de chaque entrée de `liste`
-- (Mutations.LISTE ou Tailles.LISTE) avec ce bonus, exactement comme le tirage (de la plus rare à la plus commune,
-- total plafonné à 1), dans l'ordre de la liste ; puis la chance de n'en avoir aucune
function Produits.chances(liste: { { id: string, nom: string, chance: number } }, bonus: number): ({ number }, number)
	local reste = 1
	local t = {}
	for i = #liste, 1, -1 do
		local c = math.min(liste[i].chance * bonus, reste)
		t[i] = c
		reste -= c
	end
	return t, math.max(reste, 0)
end

-- Bonus de ce joueur si la chance du serveur × `multiplicateur` était achetée maintenant (le plus grand des deux compte)
function Produits.bonusServeur(player: Player, multiplicateur: number): number
	local enCours = Produits.chanceServeur()
	return Produits.bonus(player, false) / enCours * math.max(enCours, multiplicateur)
end

-- Pourcentage lisible, virgule décimale : « 85 % », « 4,8 % », « 0,05 % », « < 0,01 % », « 0 % »
function Produits.pourcent(x: number): string
	local p = x * 100
	local s
	if p <= 0 then
		s = "0"
	elseif p >= 99.95 then
		s = "100"
	elseif p >= 10 then
		s = string.format("%.0f", p)
	elseif p >= 1 then
		s = string.format("%.1f", p)
	elseif p >= 0.01 then
		s = string.format("%.2f", p)
	else
		return Textes.CHANCES_MINI
	end
	return (s:gsub("%.", ",")) .. " %"
end

-- Prix de la prochaine paire de chaussures après la paire portée (la dernière si le joueur les a toutes)
function Produits.prixProchainePaire(portee: string?): number
	local paires = Chaussures.PAIRES
	for i, p in paires do
		if p.id == portee then
			return paires[math.min(i + 1, #paires)].prix
		end
	end
	return paires[math.min(2, #paires)].prix
end

-- Pièces d'un lot d'argent de `secondes` pour un joueur qui gagne `revenu` $/s et porte la paire `portee`
function Produits.argent(secondes: number, revenu: number, portee: string?): number
	local minimum = Produits.prixProchainePaire(portee) * secondes / Produits.SECONDES_MINIMUM_CHAUSSURES
	return math.floor(math.max(revenu * secondes, minimum))
end

-- Sueur d'un lot de puissance de `secondes` avec la cage n° `cage`, au rythme d'un joueur qui touche les pastilles
-- (boost pendant BOOST_DUREE sur chaque intervalle moyen entre deux pastilles)
function Produits.sueur(secondes: number, cage: number): number
	local intervalle = (Squat.PASTILLE_MIN + Squat.PASTILLE_MAX) / 2
	local rythme = 1 + (Squat.BOOST_VITESSE - 1) * math.min(Squat.BOOST_DUREE / intervalle, 1)
	return secondes / Squat.INTERVALLE * rythme * Squat.sueurRepetition(cage)
end

-- Niveaux de squat gagnés avec `sueur` en partant du niveau n (sueur par niveau en suite géométrique)
function Produits.niveauxGagnes(n: number, sueur: number): number
	local r = Squat.CROISSANCE_NIVEAU
	return math.floor(math.log(1 + sueur * (r - 1) / Squat.sueurNiveau(n)) / math.log(r))
end

return Produits
