-- Capture (T-304) : le serveur tire l'animal attrapé à l'atterrissage, en trois tirages indépendants (espèce, mutation,
-- taille ; Conception/Animaux.md), les chaussures portées n'aidant que la mutation et la taille (D-41), et note
-- l'espèce à l'index ; le service Saut confie
-- ensuite l'animal à l'enclos (Enclos.ajouter). Les espèces sont lues sur les modèles d'Assets.Animaux
-- (attributs Zone et Rang ; rang 0 = secret de la sous-zone 3). Un animal assez rare (secret, Titan… : Config/Annonce)
-- est annoncé à tout le serveur (événement AnnonceCapture).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local AnimauxConfig = require(Config:WaitForChild("Animaux"))
local AnnonceConfig = require(Config:WaitForChild("Annonce"))
local ChaussuresConfig = require(Config:WaitForChild("Chaussures"))
local Mutations = require(Config:WaitForChild("Mutations"))
local Tailles = require(Config:WaitForChild("Tailles"))
local Passes = require(Config:WaitForChild("Passes"))
local Produits = require(Config:WaitForChild("Produits"))
local Donnees = require(script.Parent.Donnees)
local Index = require(script.Parent.Index)
local Remotes = require(Shared:WaitForChild("Remotes"))

local Capture = {}

export type Animal = { espece: string, mutation: string?, taille: string? }

local PREMIER_RANG = { 1, 4, 6 } -- premier rang (dans la zone) de chaque sous-zone

local especes: { [number]: { [number]: string } } = {} -- [zone][rang] = identifiant (rang 0 : secret)
local fiches: { [string]: { zone: number, rang: number } } = {}

local function lireEspeces()
	for _, m in ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animaux"):GetChildren() do
		local zone, rang = m:GetAttribute("Zone"), m:GetAttribute("Rang")
		if m:IsA("Model") and type(zone) == "number" and type(rang) == "number" then
			especes[zone] = especes[zone] or {}
			especes[zone][rang] = m.Name
			fiches[m.Name] = { zone = zone, rang = rang }
		end
	end
end

-- Une au plus, tirée d'un seul nombre : chaque entrée garde exactement sa chance (× bonus des chaussures)
local function parmi(liste: { { id: string, chance: number } }, bonus: number, rnd: Random): string?
	local x = rnd:NextNumber()
	for i = #liste, 1, -1 do -- de la plus rare à la plus commune
		x -= liste[i].chance * bonus
		if x < 0 then
			return liste[i].id
		end
	end
	return nil
end

-- Tirage pur (testable) : sous-zone `sous` de la zone `zone`, paire de chaussures n° `paire`. nil : rien d'attrapé.
-- L'espèce ne dépend que de la sous-zone (chances de base) ; les chaussures augmentent seulement les chances de
-- mutation et de taille (D-41, Config/Chaussures.bonus). impose : capture scénarisée (Config/Animaux.DEBUT).
function Capture.tirer(
	zone: number,
	sous: number,
	paire: number,
	rnd: Random,
	impose: { [string]: any }?,
	chance: number?
): Animal?
	local liste = especes[zone]
	local rangs = AnimauxConfig.RANGS[sous]
	if not (liste and rangs) then
		return nil
	end
	local premier = PREMIER_RANG[sous]
	local espece: string?
	impose = impose or {}
	if impose.rang then
		espece = liste[premier + math.min(impose.rang, #rangs) - 1]
	elseif sous == 3 and liste[0] and rnd:NextNumber() < AnimauxConfig.SECRET.chance then
		espece = liste[0]
	else
		local total = 0
		for _, r in rangs do
			total += r.chance
		end
		local x = rnd:NextNumber() * total
		for k, r in rangs do
			x -= r.chance
			if x < 0 or k == #rangs then
				espece = liste[premier + k - 1]
				break
			end
		end
	end
	if not espece then
		return nil
	end
	local bonus = ChaussuresConfig.bonus(paire) * (chance or 1) -- chance : passe « Chance × 2 » (T-701)
	return {
		espece = espece,
		mutation = impose.mutation or parmi(Mutations.LISTE, bonus, rnd),
		taille = impose.taille or parmi(Tailles.LISTE, bonus, rnd),
	}
end

-- Revenu par seconde d'un animal : espèce × mutation × taille (0 si l'espèce est inconnue)
function Capture.revenu(a: Animal): number
	local f = fiches[a.espece]
	if not f then
		return 0
	end
	local sous = if f.rang == 0 then 3 elseif f.rang <= 3 then 1 elseif f.rang <= 5 then 2 else 3
	local s = 3 * (f.zone - 1) + sous
	local base = AnimauxConfig.revenu(s, if f.rang == 0 then "Secret" else f.rang - PREMIER_RANG[sous] + 1)
	local mut, taille = 1, 1
	for _, m in Mutations.LISTE do
		if m.id == a.mutation then
			mut = m.valeur
		end
	end
	for _, t in Tailles.LISTE do
		if t.id == a.taille then
			taille = t.valeur
		end
	end
	return base * mut * taille
end

local rnd = Random.new()

-- L'animal est-il assez rare pour être annoncé à tout le serveur ? (secret, ou mutation ou taille de Config/Annonce)
function Capture.annoncee(a: Animal): boolean
	local fiche = fiches[a.espece]
	return (AnnonceConfig.SECRET and fiche ~= nil and fiche.rang == 0)
		or (a.taille ~= nil and AnnonceConfig.TAILLES[a.taille] == true)
		or (a.mutation ~= nil and AnnonceConfig.MUTATIONS[a.mutation] == true)
end

-- Atterrissage du joueur sur cette sous-zone, chaussures n° paire (Chaussures.numero) : tire, enregistre, et rend ce que la révélation montre
-- ({ espece, mutation, taille, revenu, nouveau, connu }), ou nil si rien n'est attrapé. nouveau : l'espèce manquait à
-- l'index ; connu : le joueur a déjà eu exactement cet animal (même mutation, même taille), il peut passer la révélation.
function Capture.attraper(player: Player, sousZone: BasePart?, paire: number): { [string]: any }?
	local d = Donnees.donnees(player)
	local zone = sousZone and sousZone:GetAttribute("Zone")
	local sous = sousZone and sousZone:GetAttribute("SousZone")
	if not (d and type(zone) == "number" and type(sous) == "number") then
		return nil
	end
	local n = (d.captures or 0) + 1 -- captures du joueur depuis toujours (profil : captures)
	local chance = (if Passes.possede(player, "Chance") then Passes.CHANCE else 1) * Produits.chanceServeur()
	-- saut chanceux (T-702) : un de la réserve par saut tant que le joueur l'a activé
	local chanceux = player:GetAttribute("SautChanceuxActif") == true
		and (d.sautsChanceux or 0) > 0
		and AnimauxConfig.DEBUT[n] == nil -- pas sur une capture scénarisée du début
	if chanceux then
		chance *= Produits.SAUT_CHANCEUX
	end
	local a = Capture.tirer(zone, sous, paire, rnd, AnimauxConfig.DEBUT[n], chance)
	if not a then
		return nil
	end
	d.captures = n
	if chanceux then
		d.sautsChanceux -= 1
		player:SetAttribute("SautsChanceux", d.sautsChanceux)
		if d.sautsChanceux <= 0 then
			player:SetAttribute("SautChanceuxActif", false)
		end
	end
	local nouveau = d.index.trouves[a.espece] == nil
	-- l'index retient chaque variante attrapée : trouves[espece]["mutation:taille"] = true
	local connu = not Index.enregistrer(player, a.espece, (a.mutation or "Aucune") .. ":" .. (a.taille or "Normale"))
	if Capture.annoncee(a) then
		Remotes.AnnonceCapture:FireAllClients(player.UserId, player.DisplayName, a.espece, a.mutation, a.taille)
	end
	return {
		espece = a.espece,
		mutation = a.mutation,
		taille = a.taille,
		revenu = Capture.revenu(a),
		nouveau = nouveau,
		connu = connu,
	}
end

function Capture.demarrer()
	lireEspeces()
end

return Capture
