-- Habillage d'un animal (T-404, servira aussi à l'enclos, T-408) : clone le modèle de l'espèce
-- (ReplicatedStorage.Assets.Animaux) et y pose les effets de sa rareté, de sa mutation et de sa taille, puis
-- l'échelle de sa zone et de sa taille, dans l'ordre de Réalisation/Contrats.md.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local AnimauxConfig = require(Config:WaitForChild("Animaux"))
local Mutations = require(Config:WaitForChild("Mutations"))
local Tailles = require(Config:WaitForChild("Tailles"))
local Index = require(Config:WaitForChild("Index"))
local EffetsConfig = require(Config:WaitForChild("Effets"))

local HabillageAnimal = {}

local function assets(): Folder
	return ReplicatedStorage:WaitForChild("Assets") :: Folder
end

local function estOeil(p: Instance): boolean
	return string.sub(p.Name, 1, 4) == "Oeil" or string.sub(p.Name, 1, 6) == "Reflet"
end

local function clonerEnfants(dossier: Instance, cible: Instance, sauf: string?)
	for _, enfant in dossier:GetChildren() do
		if enfant.Name ~= sauf then
			enfant:Clone().Parent = cible
		end
	end
end

function HabillageAnimal.mutation(id: string?): { id: string, nom: string, valeur: number, revelation: string }?
	for _, m in Mutations.LISTE do
		if m.id == id then
			return m
		end
	end
	return nil
end

function HabillageAnimal.taille(
	id: string?
): { id: string, nom: string, valeur: number, echelle: number, revelation: string? }
	for _, t in Tailles.LISTE do
		if t.id == id then
			return t
		end
	end
	return Tailles.NORMALE
end

-- Couleur d'une mutation (attribut Couleur de son dossier d'effets), blanc sinon
function HabillageAnimal.couleurMutation(id: string?): Color3
	local dossier = id and assets():WaitForChild("Effets"):WaitForChild("Mutations"):FindFirstChild(id)
	local c = dossier and dossier:GetAttribute("Couleur")
	return if typeof(c) == "Color3" then c else Color3.new(1, 1, 1)
end

-- Nom affiché de l'espèce : celui de l'index pour les rangs 1 à 8 ; pour le secret, son identifiant découpé
-- (« LapinCornu » → « Lapin cornu »)
function HabillageAnimal.nom(modele: Model): string
	local zone, rang = modele:GetAttribute("Zone"), modele:GetAttribute("Rang")
	local z = type(zone) == "number" and Index.ZONES[zone]
	if z and type(rang) == "number" and z.especes[rang] then
		return z.especes[rang]
	end
	local nom = string.gsub(modele.Name, "(%l)(%u)", function(a, b)
		return a .. " " .. string.lower(b)
	end)
	return nom
end

-- Échelle finale du modèle : celle de sa zone × celle de sa taille
function HabillageAnimal.echelle(modele: Model, tailleId: string?): number
	local zone = modele:GetAttribute("Zone")
	return AnimauxConfig.echelle(if type(zone) == "number" then zone else 1) * HabillageAnimal.taille(tailleId).echelle
end

-- Clone l'espèce et l'habille ; nil si l'espèce n'existe pas. Le modèle rendu n'a pas de parent et garde ses
-- Parts ancrées, sans collision, à l'échelle finale.
function HabillageAnimal.creer(espece: string, mutationId: string?, tailleId: string?): Model?
	local source = assets():WaitForChild("Animaux"):FindFirstChild(espece)
	if not (source and source:IsA("Model")) then
		return nil
	end
	local modele = source:Clone()
	local corps = modele:FindFirstChild("Corps") :: BasePart?
	if not corps then
		return modele
	end
	local effets = assets():WaitForChild("Effets")

	-- Rareté
	local rarete = modele:GetAttribute("Rarete")
	local dossierRarete = type(rarete) == "string" and effets.Raretes:FindFirstChild(rarete)
	if dossierRarete then
		clonerEnfants(dossierRarete, corps)
		local sol = corps:FindFirstChild("SolLueur") :: Attachment?
		if sol then
			sol.Position = corps.PivotOffset.Position
		end
	end

	-- Mutation : matière de toutes les Parts sauf les yeux, puis ses effets
	local dossierMut = mutationId and effets.Mutations:FindFirstChild(mutationId)
	if dossierMut then
		local couleur = dossierMut:GetAttribute("Couleur")
		local melange = dossierMut:GetAttribute("Melange") or 0
		local materiau = dossierMut:GetAttribute("Materiau")
		local parties = dossierMut:FindFirstChild("Parties")
		local porteurs: { BasePart } = {}
		for _, p in modele:GetDescendants() do
			if p:IsA("BasePart") and not estOeil(p) then
				if typeof(couleur) == "Color3" then
					p.Color = p.Color:Lerp(couleur, melange)
				end
				if type(materiau) == "string" and p.Material ~= Enum.Material.Neon then
					p.Material = (Enum.Material :: any)[materiau]
				end
				p.Reflectance = dossierMut:GetAttribute("Reflectance") or p.Reflectance
				p.Transparency = dossierMut:GetAttribute("Transparence") or p.Transparency
				-- Pas sur les blocs d'arrondi (_X, _Z, _R, D-44) : ils doublent le bloc qui porte le nom
				if
					parties
					and p ~= corps
					and not string.match(p.Name, "_[XZR]$")
					and p.Size.X * p.Size.Y * p.Size.Z >= 1
				then
					table.insert(porteurs, p)
				end
			end
		end
		-- Les particules des pièces ne vont que sur les plus grandes (H-023 : un émetteur par pièce en mettait
		-- jusqu'à 60 par animal) ; leur débit grandit pour garder le même total, plafonné
		if parties and #porteurs > 0 then
			table.sort(porteurs, function(a, b)
				return a.Size.X * a.Size.Y * a.Size.Z > b.Size.X * b.Size.Y * b.Size.Z
			end)
			local n = math.min(#porteurs, EffetsConfig.MUTATION_PIECES_MAX)
			local facteur = math.min(#porteurs, EffetsConfig.MUTATION_DEBIT_MAX) / n
			for i = 1, n do
				for _, enfant in parties:GetChildren() do
					local copie = enfant:Clone()
					if copie:IsA("ParticleEmitter") then
						copie.Rate *= facteur
					end
					copie.Parent = porteurs[i]
				end
			end
		end
		clonerEnfants(dossierMut, corps, "Parties")
		if parties then
			clonerEnfants(parties, corps)
		end
	end

	-- Taille
	local dossierTaille = tailleId and effets.Tailles:FindFirstChild(tailleId)
	if dossierTaille then
		clonerEnfants(dossierTaille, corps)
		local sol = corps:FindFirstChild("TailleSol") :: Attachment?
		if sol then
			sol.Position = corps.PivotOffset.Position + Vector3.new(0, 0.2, 0)
		end
	end

	modele:ScaleTo(HabillageAnimal.echelle(modele, tailleId))
	-- Décor pur : aucun code ne touche ni ne vise les pièces d'un animal (H-023), elles sortent des calculs de
	-- contact et des rayons
	for _, p in modele:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanTouch = false
			p.CanQuery = false
		end
	end
	return modele
end

return HabillageAnimal
