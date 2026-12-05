-- Capture (T-304) : le serveur tire l'animal attrapé à l'atterrissage, en trois tirages indépendants (espèce, mutation,
-- taille ; Conception/Animaux.md), avec les chaussures portées, et note l'espèce à l'index ; le service Saut confie
-- ensuite l'animal à l'enclos (Enclos.ajouter). Les espèces sont lues sur les modèles d'Assets.Animaux
-- (attributs Zone et Rang ; rang 0 = secret de la sous-zone 3).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local AnimauxConfig = require(Config:WaitForChild("Animaux"))
local Mutations = require(Config:WaitForChild("Mutations"))
local Tailles = require(Config:WaitForChild("Tailles"))
local Donnees = require(script.Parent.Donnees)
local Index = require(script.Parent.Index)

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

-- Une au plus, tirée d'un seul nombre : chaque entrée garde exactement sa chance
local function parmi(liste: { { id: string, chance: number } }, rnd: Random): string?
	local x = rnd:NextNumber()
	for i = #liste, 1, -1 do -- de la plus rare à la plus commune
		x -= liste[i].chance
		if x < 0 then
			return liste[i].id
		end
	end
	return nil
end

-- Tirage pur (testable) : sous-zone `sous` de la zone `zone`, paire de chaussures n° `paire`. nil : rien d'attrapé.
function Capture.tirer(zone: number, sous: number, paire: number, rnd: Random): Animal?
	local liste = especes[zone]
	local rangs = AnimauxConfig.RANGS[sous]
	if not (liste and rangs) then
		return nil
	end
	local premier = PREMIER_RANG[sous]
	local retard = 3 * (zone - 1) + sous - paire
	local espece: string?
	if retard > 0 then
		-- chaussures en retard : seulement le plus commun, et pas toujours
		if rnd:NextNumber() >= (AnimauxConfig.CAPTURE_RETARD[retard] or AnimauxConfig.CAPTURE_RETARD_MAX) then
			return nil
		end
		espece = liste[premier]
	else
		local bonus = AnimauxConfig.BONUS_CHANCE_PAIRE ^ math.min(-retard, AnimauxConfig.BONUS_PAIRES_MAX)
		if sous == 3 and liste[0] and rnd:NextNumber() < AnimauxConfig.SECRET.chance * bonus then
			espece = liste[0]
		else
			local poids, total = {}, 0
			for k, r in rangs do
				poids[k] = r.chance * (if k > 1 then bonus else 1)
				total += poids[k]
			end
			local x = rnd:NextNumber() * total
			for k, p in poids do
				x -= p
				if x < 0 or k == #poids then
					espece = liste[premier + k - 1]
					break
				end
			end
		end
	end
	if not espece then
		return nil
	end
	return { espece = espece, mutation = parmi(Mutations.LISTE, rnd), taille = parmi(Tailles.LISTE, rnd) }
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
	local a = Capture.tirer(zone, sous, paire, rnd)
	if not a then
		return nil
	end
	local nouveau = d.index.trouves[a.espece] == nil
	-- l'index retient chaque variante attrapée : trouves[espece]["mutation:taille"] = true
	local connu = not Index.enregistrer(player, a.espece, (a.mutation or "Aucune") .. ":" .. (a.taille or "Normale"))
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
