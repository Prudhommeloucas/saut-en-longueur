--!nocheck
-- Articule les animaux de ReplicatedStorage.Assets.Animaux (demande de KHALDI, 2026-12-04, prépare T-408).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit), APRÈS un script animaux_zN.luau : relancer un
-- script de zone recrée des modèles sans articulations. Relancer celui-ci refait les articulations à l'identique.
--
-- Chaque animal reçoit des membres : cou, tête, pattes, bras, ailes, queue (voir MEMBRES). Un Motor6D du nom du
-- membre, rangé dans `Corps`, relie `Corps` (Part0) à la pièce principale du membre (Part1), au point où le membre
-- touche le corps (hanche, épaule, base du cou ou de la queue). S'il y a un cou, la tête lui est reliée (Part0 =
-- `Cou`), au point où elle touche le cou : tourner le cou emporte la tête. Chaque autre pièce est soudée (Weld) à son membre, ou au corps.
-- `Corps` reste ancré, toutes les autres pièces sont désancrées : le code bouge l'animal par PivotTo et ses membres
-- par le Transform des Motor6D (T-408). Voir Réalisation/Contrats.md.

-- Pièces principales des membres, par ordre de préférence : la première présente donne le membre.
-- Une cuisse passe avant la patte : l'articulation est en haut de la jambe.
local MEMBRES = {
	{ "Cou", { "Cou" } },
	{ "Tete", { "Tete", "Visage" } },
	{ "PatteAvG", { "BrasG", "PatteAvG", "PiedAvG", "NageoireAvG" } },
	{ "PatteAvD", { "BrasD", "PatteAvD", "PiedAvD", "NageoireAvD" } },
	{ "PatteArG", { "CuisseArG", "CuisseG", "PatteArG", "JambeG", "PatteG", "PiedArG", "PiedG" } },
	{ "PatteArD", { "CuisseArD", "CuisseD", "PatteArD", "JambeD", "PatteD", "PiedArD", "PiedD" } },
	{ "AileG", { "AileG" } },
	{ "AileD", { "AileD" } },
	{ "Queue", { "Queue", "Queue1", "QueueAvant" } },
}

-- Débuts de noms qui vont toujours avec la tête
local TETE = {
	"Oeil",
	"Reflet",
	"Pupille",
	"BlancOeil",
	"Sourcil",
	"Paupiere",
	"Cil",
	"Oreille",
	"Joue",
	"Nez",
	"Narine",
	"Museau",
	"Bouche",
	"Levre",
	"Langue",
	"Dent",
	"Croc",
	"Machoire",
	"Menton",
	"Moustache",
	"Barbe",
	"Front",
	"Visage",
	"Masque",
	"Corne",
	"Bois",
	"Andouiller",
	"Ossicone",
	"Bec",
	"Crete",
	"Huppe",
	"Aigrette",
	"Toupet",
	"Meche",
	"Trompe",
	"Defense",
	"Groin",
	"Caroncule",
	"Bonnet",
	"Chapeau",
	"Couronne",
	"Coiffe",
	"Casque",
	"Barrette",
	"TacheTete",
	"RayureTete",
	"RayureFront",
	"MotifTete",
	"TacheYeux",
	"TacheMuseau",
	"PointMuseau",
	"TouffeJoue",
	"TacheFront",
	"TacheJoue",
	"FissureTete",
	"EtoileTete",
	"NeigeTete",
	"Calotte",
	"Bandeau",
}

-- Membre forcé pour une pièce d'une espèce, quand la règle générale se trompe : SURCHARGES.Espece.Piece = "Membre"
local SURCHARGES = {}

local function commencePar(nom: string, debut: string): boolean
	return string.sub(nom, 1, #debut) == debut
end

-- Nom qui prolonge un autre : même début, puis une majuscule, un chiffre ou rien (Cou2, CouArriere, mais pas Coussinet)
local function prolonge(nom: string, base: string): boolean
	return commencePar(nom, base) and not string.match(string.sub(nom, #base + 1, #base + 1), "%l")
end

-- Distance d'un point à la boîte d'une pièce (0 dedans)
local function distanceBoite(part: BasePart, point: Vector3): number
	local l = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	local d = Vector3.new(
		math.max(math.abs(l.X) - h.X, 0),
		math.max(math.abs(l.Y) - h.Y, 0),
		math.max(math.abs(l.Z) - h.Z, 0)
	)
	return d.Magnitude
end

-- Point de la pièce le plus proche d'un autre point (l'articulation : là où le membre touche le corps)
local function pointLePlusProche(part: BasePart, point: Vector3): Vector3
	local l = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	return part.CFrame:PointToWorldSpace(
		Vector3.new(math.clamp(l.X, -h.X, h.X), math.clamp(l.Y, -h.Y, h.Y), math.clamp(l.Z, -h.Z, h.Z))
	)
end

local function articuler(m: Model): string
	local corps = m:FindFirstChild("Corps")
	assert(corps and corps:IsA("BasePart"), m.Name .. " : pas de Corps")

	-- Anciennes articulations
	for _, d in m:GetDescendants() do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
			d:Destroy()
		end
	end

	-- Membres présents
	local membres = {} -- nom du membre -> pièce principale
	local principal = {} -- pièce principale -> nom du membre
	for _, def in MEMBRES do
		for _, nom in def[2] do
			local p = m:FindFirstChild(nom)
			if p and p:IsA("BasePart") and not principal[p] then
				membres[def[1]] = p
				principal[p] = def[1]
				break
			end
		end
	end

	-- Membre de chaque autre pièce
	local surcharges = SURCHARGES[m.Name] or {}
	local function membreDe(part: BasePart): string
		local nom = part.Name
		if surcharges[nom] then
			return surcharges[nom]
		end
		if membres.Tete then
			for _, debut in TETE do
				if commencePar(nom, debut) then
					return "Tete"
				end
			end
		end
		-- Même côté et même avant/arrière qu'une patte (SabotAvG, GriffesArD, PiedAvG…)
		local cote = string.match(nom, "([GD])%d*$")
		local avar = string.match(nom, "(A[vr])[GD]%d*$")
		if cote then
			local cle = if avar == "Av" then "PatteAv" .. cote elseif avar == "Ar" then "PatteAr" .. cote else nil
			if cle and membres[cle] then
				return cle
			end
		end
		-- Nom qui prolonge celui d'une pièce principale (QueueBout, AileGPlume, Queue2…)
		local meilleur, long = nil, 0
		for p, membre in principal do
			if prolonge(nom, p.Name) and #p.Name > long then
				meilleur, long = membre, #p.Name
			end
		end
		if meilleur then
			return meilleur
		end
		-- Sinon : la pièce principale la plus proche, le corps en cas d'égalité
		local choix, dmin = "Corps", distanceBoite(corps, part.Position)
		for p, membre in principal do
			local d = distanceBoite(p, part.Position)
			if d < dmin - 0.01 then
				choix, dmin = membre, d
			end
		end
		return choix
	end

	-- Motor6D des membres
	for membre, p in membres do
		local parent = if membre == "Tete" and membres.Cou then membres.Cou else corps
		local j = pointLePlusProche(p, parent.Position)
		local mot = Instance.new("Motor6D")
		mot.Name = membre
		mot.Part0 = parent
		mot.Part1 = p
		mot.C0 = parent.CFrame:Inverse() * CFrame.new(j)
		mot.C1 = p.CFrame:Inverse() * CFrame.new(j)
		mot.Parent = corps
	end

	-- Soudures des autres pièces
	local compte = {}
	for _, part in m:GetDescendants() do
		if part:IsA("BasePart") and part ~= corps and not principal[part] then
			local membre = membreDe(part)
			local p0 = if membre == "Corps" then corps else membres[membre]
			local w = Instance.new("Weld")
			w.Name = "Soudure"
			w.Part0 = p0
			w.Part1 = part
			w.C0 = p0.CFrame:Inverse() * part.CFrame
			w.Parent = part
			compte[membre] = (compte[membre] or 0) + 1
		end
	end

	for _, part in m:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = part == corps
		end
	end
	m:SetAttribute("Articule", true)

	local noms = {}
	for membre in membres do
		table.insert(noms, membre .. "+" .. (compte[membre] or 0))
	end
	table.sort(noms)
	return m.Name .. " : " .. table.concat(noms, " ")
end

-- Cibles : tous les animaux, ou seulement ceux listés ici (par exemple { "Vache" })
local SEULEMENT = nil
local dossier = game:GetService("ReplicatedStorage").Assets.Animaux
local bilan = {}
for _, m in dossier:GetChildren() do
	if m:IsA("Model") and (not SEULEMENT or table.find(SEULEMENT, m.Name)) then
		table.insert(bilan, articuler(m))
	end
end
table.sort(bilan)
return table.concat(bilan, "\n")
