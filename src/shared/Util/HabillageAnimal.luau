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

-- Couleurs d'une mutation (H-043). La couleur qui couvre le plus de surface et ses nuances forment le corps, peint en
-- dégradé du bas vers le haut ; les parties sombres (crin, rayures, sabots) et le reste prennent des couleurs franches.
local function peindre(modele: Model, dossier: Instance)
	local bas, milieu, haut = dossier:GetAttribute("Bas"), dossier:GetAttribute("Corps"), dossier:GetAttribute("Haut")
	local crin, accent = dossier:GetAttribute("Crin"), dossier:GetAttribute("Accent")
	local pieces: { BasePart } = {}
	local surfaces: { [string]: number } = {}
	local base: Color3? = nil
	for _, p in modele:GetDescendants() do
		if p:IsA("BasePart") and not estOeil(p) then
			table.insert(pieces, p)
			local c = p.Color:ToHex()
			local d = p.Size
			surfaces[c] = (surfaces[c] or 0) + d.X * d.Y + d.Y * d.Z + d.X * d.Z
			if not base or surfaces[c] > surfaces[base:ToHex()] then
				base = p.Color
			end
		end
	end
	if not (base and milieu) then
		return
	end
	local teinte, saturation = base:ToHSV()
	local cadre, dimensions = modele:GetBoundingBox()
	for _, p in pieces do
		local h, s, v = p.Color:ToHSV()
		local ecart = math.abs(h - teinte)
		local memeTeinte = math.min(ecart, 1 - ecart) < 0.04 or math.max(s, saturation) < 0.15
		if p.Color == base or (memeTeinte and math.abs(s - saturation) < 0.2 and v > 0.25) then
			local t = math.clamp((p.Position.Y - cadre.Y) / dimensions.Y + 0.55, 0, 1)
			p.Color = if t < 0.5 then bas:Lerp(milieu, t * 2) else milieu:Lerp(haut, t * 2 - 1)
		else
			p.Color = if v < 0.25 then crin else accent
		end
	end
end

-- Ruban de lumière autour de l'animal : quatre Beam en quart d'ellipse, copies du modèle MutRuban
local function tracerRuban(modele: Model, corps: BasePart, ruban: Beam)
	local cadre, dimensions = modele:GetBoundingBox()
	local cote = dimensions.X / 2 + (ruban:GetAttribute("Cote") :: number)
	local long = dimensions.Z * (ruban:GetAttribute("Longueur") :: number)
	local hauteur = corps.Position.Y - cadre.Y + (ruban:GetAttribute("Hauteur") :: number)
	local pente = ruban:GetAttribute("Pente") :: number
	local points: { Attachment } = {}
	local courbes: { number } = {}
	for i = 1, 4 do
		local a = i * math.pi / 2
		local tangente = Vector3.new(-math.sin(a) * cote, math.cos(a) * pente, math.cos(a) * long)
		local x = cadre:VectorToWorldSpace(tangente.Unit)
		local z = x:Cross(Vector3.yAxis).Unit
		local point = Instance.new("Attachment")
		point.Name = "MutPoint" .. i
		point.Parent = corps
		point.WorldCFrame = CFrame.fromMatrix(
			cadre * Vector3.new(math.cos(a) * cote, hauteur + math.sin(a) * pente, math.sin(a) * long),
			x,
			z:Cross(x)
		)
		points[i] = point
		courbes[i] = tangente.Magnitude * 0.5523 -- quart d'ellipse en courbe de Bézier
	end
	for i = 1, 4 do
		local suivant = i % 4 + 1
		local arc = ruban:Clone()
		arc.Attachment0, arc.Attachment1 = points[i], points[suivant]
		arc.CurveSize0, arc.CurveSize1 = courbes[i], courbes[suivant]
		arc.Parent = corps
	end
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

	-- Mutation : couleurs, puis effets, réglés pour un animal de MUTATION_HAUTEUR studs de haut
	local dossierMut = mutationId and effets.Mutations:FindFirstChild(mutationId)
	if dossierMut then
		peindre(modele, dossierMut)
		local echelle = modele:GetScale()
		modele:ScaleTo(echelle * EffetsConfig.MUTATION_HAUTEUR / modele:GetExtentsSize().Y)
		clonerEnfants(dossierMut, corps, "MutRuban")
		local ruban = dossierMut:FindFirstChild("MutRuban")
		if ruban then
			tracerRuban(modele, corps, ruban :: Beam)
		end
		modele:ScaleTo(echelle)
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
