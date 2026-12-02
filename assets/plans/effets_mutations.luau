--!nocheck
-- T-403 : effets des mutations et des tailles, dans ReplicatedStorage.Assets.Effets.Mutations et .Tailles.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les effets.
--
-- Mutations (Dore, Cristal, Emeraude, Flamme, Foudre, Diamant, Galaxie) : un dossier par mutation, nommé comme l'attribut Mutation.
--   - Attributs du dossier : la matière du corps (Couleur, Melange, Materiau, Reflectance, Transparence).
--     Pour chaque Part de l'animal sauf les yeux et les reflets (noms qui commencent par « Oeil » ou « Reflet ») :
--     Color = Color:Lerp(Couleur, Melange) ; Material = Materiau (sauf les Parts en Neon, qui le restent) ;
--     Reflectance et Transparency = valeurs du dossier.
--   - Enfants directs : à cloner dans la Part « Corps », sans rien déplacer (« MutCentre » au centre du corps).
--   - Sous-dossier « Parties » : chaque enfant se clone dans chaque Part de l'animal d'au moins 1 stud³
--     (yeux et reflets exclus), pour que la tête brille comme le corps.
-- Tailles (Geant, Colossal, Titan ; rien pour Normale, Grand, Enorme) : enfants à cloner dans « Corps ».
--   - « TailleSol » (Attachment) : se place juste au-dessus du sol,
--     Position = corps.PivotOffset.Position + Vector3.new(0, 0.2, 0), avant Model:ScaleTo. Contient l'ombre
--     (permanente) et « Poussiere » (Rate 0 : le code l'émet quand l'animal retombe d'un bond).
--   - L'échelle du modèle (Model:ScaleTo) suit le tableau des tailles de Conception/Animaux.md.
-- Noms préfixés « Mut » et « Taille » pour ne pas se mélanger aux effets de rareté (Contrats).
-- Réglés pour un animal de base (4 à 6 studs) en plein jour ; Model:ScaleTo agrandit aussi les particules.

local CARRE = "rbxasset://textures/particles/SquareParticle.png"
local ETOILE = "rbxasset://textures/particles/sparkles_main.dds"
local FUMEE = "rbxasset://textures/particles/smoke_main.dds"
local FEU = "rbxasset://textures/particles/fire_main.dds"
local ONDE = "rbxasset://textures/particles/explosion01_shockwave_main.dds"

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local function seq(...)
	local t = { ... }
	local k = {}
	for i = 1, #t, 2 do
		table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1]))
	end
	return NumberSequence.new(k)
end
local function couleurs(...)
	local t = { ... }
	if #t == 1 then
		return typeof(t[1]) == "ColorSequence" and t[1] or ColorSequence.new(t[1])
	end
	local k = {}
	for i, c in t do
		table.insert(k, ColorSequenceKeypoint.new((i - 1) / (#t - 1), c))
	end
	return ColorSequence.new(k)
end

local function attache(dossier, nom)
	local a = Instance.new("Attachment")
	a.Name = nom
	a.Parent = dossier
	return a
end

local function lumiere(parent, couleur, portee, intensite)
	local l = Instance.new("PointLight")
	l.Color = couleur
	l.Range = portee
	l.Brightness = intensite
	l.Shadows = false
	l.Parent = parent
	return l
end

-- Émetteur de base ; « opts » remplace les réglages voulus
local function emetteur(parent, nom, opts)
	local p = Instance.new("ParticleEmitter")
	p.Name = nom
	p.Texture = CARRE
	p.LightInfluence = 0
	for k, v in opts do
		p[k] = v
	end
	p.Parent = parent
	return p
end

-- Étincelles qui restent collées à la surface d'une Part et scintillent (reflets, éclats, ciel étoilé)
local function scintille(parent, nom, couleur, debit, taille, texture, duree)
	return emetteur(parent, nom, {
		Texture = texture or ETOILE,
		Color = couleurs(couleur),
		LightEmission = 0.7,
		Rate = debit,
		Lifetime = NumberRange.new(duree or 0.6, (duree or 0.6) * 1.6),
		Speed = NumberRange.new(0, 0),
		Size = seq(0, 0, 0.4, taille, 1, 0),
		Transparency = seq(0, 0.1, 1, 0.4),
		Rotation = NumberRange.new(0, 90),
		LockedToPart = true,
		Shape = Enum.ParticleEmitterShape.Box,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		ZOffset = 0.3,
	})
end

local MUTATIONS = {}

-- Doré : corps or brillant, reflets blancs qui passent, étoiles dorées
MUTATIONS.Dore = {
	matiere = { Couleur = rgb(255, 196, 45), Melange = 0.8, Materiau = "Foil", Reflectance = 0.2, Transparence = 0 },
	faire = function(d, parties)
		local centre = attache(d, "MutCentre")
		lumiere(centre, rgb(255, 205, 90), 7, 1.2)
		-- Balayage : traits clairs qui glissent sur le corps comme un reflet
		emetteur(d, "MutBalayage", {
			Color = couleurs(rgb(255, 250, 220)),
			LightEmission = 0.8,
			Rate = 3,
			Lifetime = NumberRange.new(0.5, 0.7),
			Speed = NumberRange.new(4, 5),
			EmissionDirection = Enum.NormalId.Right,
			Size = seq(0, 0.5, 1, 0.5),
			Squash = seq(0, 2.5, 1, 2.5),
			Transparency = seq(0, 1, 0.3, 0.35, 0.7, 0.35, 1, 1),
			LockedToPart = true,
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ZOffset = 0.4,
		})
		scintille(parties, "MutReflets", rgb(255, 245, 190), 2.5, 0.7)
	end,
}

-- Cristal : corps de verre bleu glace, éclats qui scintillent, lueur froide
MUTATIONS.Cristal = {
	matiere = {
		Couleur = rgb(110, 190, 255),
		Melange = 0.7,
		Materiau = "Glass",
		Reflectance = 0.25,
		Transparence = 0.25,
	},
	faire = function(d, parties)
		local centre = attache(d, "MutCentre")
		lumiere(centre, rgb(150, 220, 255), 7, 1.4)
		emetteur(centre, "MutLueur", {
			Texture = FUMEE,
			Color = couleurs(rgb(170, 235, 255)),
			LightEmission = 0.5,
			Rate = 1.2,
			Lifetime = NumberRange.new(2, 2),
			Speed = NumberRange.new(0, 0),
			Size = seq(0, 5, 0.5, 6, 1, 5),
			Transparency = seq(0, 1, 0.5, 0.75, 1, 1),
			ZOffset = -2,
			LockedToPart = true,
		})
		scintille(parties, "MutEclats", rgb(235, 250, 255), 3, 0.8)
		-- Petits éclats carrés qui se détachent et tombent en tournant
		emetteur(d, "MutPoudre", {
			Color = couleurs(rgb(200, 240, 255), rgb(150, 210, 255)),
			LightEmission = 0.5,
			Rate = 4,
			Lifetime = NumberRange.new(1, 1.4),
			Speed = NumberRange.new(0.5, 1),
			Acceleration = Vector3.new(0, -3, 0),
			Size = seq(0, 0.25, 1, 0),
			Transparency = seq(0, 0.2, 1, 0.8),
			Rotation = NumberRange.new(0, 90),
			RotSpeed = NumberRange.new(-120, 120),
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		})
	end,
}

-- Flamme : corps chauffé, flammes sur le dos, braises qui tombent
MUTATIONS.Flamme = {
	matiere = { Couleur = rgb(235, 85, 35), Melange = 0.6, Materiau = "Plastic", Reflectance = 0, Transparence = 0 },
	faire = function(d)
		local centre = attache(d, "MutCentre")
		lumiere(centre, rgb(255, 140, 50), 9, 2)
		-- Flammes : naissent dans le volume du corps et sortent par le dos
		emetteur(d, "MutFlammes", {
			Texture = FEU,
			Color = couleurs(rgb(255, 240, 140), rgb(255, 140, 30), rgb(230, 40, 20)),
			LightEmission = 0.9,
			Rate = 30,
			Lifetime = NumberRange.new(0.7, 1),
			Speed = NumberRange.new(5, 7),
			SpreadAngle = Vector2.new(15, 15),
			EmissionDirection = Enum.NormalId.Top,
			Size = seq(0, 1.8, 0.4, 2.6, 1, 0.4),
			Transparency = seq(0, 0.6, 0.15, 0.05, 0.7, 0.3, 1, 1),
			Rotation = NumberRange.new(-20, 20),
			RotSpeed = NumberRange.new(-40, 40),
			ZOffset = 0.5,
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		})
		-- Cubes de feu : rappel du style blocs, peu lumineux pour rester lisibles en plein jour
		emetteur(d, "MutCubesFeu", {
			Color = couleurs(rgb(255, 225, 80), rgb(255, 120, 20), rgb(210, 40, 20)),
			LightEmission = 0.5,
			Rate = 25,
			Lifetime = NumberRange.new(0.6, 0.9),
			Speed = NumberRange.new(5, 7),
			SpreadAngle = Vector2.new(25, 25),
			EmissionDirection = Enum.NormalId.Top,
			Size = seq(0, 0.8, 0.6, 0.6, 1, 0),
			Transparency = seq(0, 0, 0.7, 0.1, 1, 1),
			Rotation = NumberRange.new(0, 90),
			RotSpeed = NumberRange.new(-90, 90),
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		})
		-- Braises : petits carrés orange qui tombent du corps
		emetteur(d, "MutBraises", {
			Color = couleurs(rgb(255, 170, 60), rgb(200, 50, 20)),
			LightEmission = 0.6,
			Rate = 8,
			Lifetime = NumberRange.new(0.9, 1.3),
			Speed = NumberRange.new(0.5, 1.5),
			Acceleration = Vector3.new(0, -5, 0),
			Size = seq(0, 0.22, 1, 0.05),
			Rotation = NumberRange.new(0, 90),
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		})
	end,
}

-- Foudre : étincelles bleues qui crépitent sur le corps, éclairs qui font clignoter l'animal
MUTATIONS.Foudre = {
	matiere = { Couleur = rgb(40, 90, 220), Melange = 0.7, Materiau = "Plastic", Reflectance = 0.1, Transparence = 0 },
	faire = function(d, parties)
		local centre = attache(d, "MutCentre")
		lumiere(centre, rgb(120, 180, 255), 8, 1.5)
		-- Crépitement : éclats bleus très brefs qui s'allument partout sur le corps (pas de traits blancs)
		emetteur(parties, "MutCrepitement", {
			Texture = ETOILE,
			Color = couleurs(rgb(140, 220, 255), rgb(70, 140, 255)),
			LightEmission = 1,
			Rate = 22,
			Lifetime = NumberRange.new(0.1, 0.2),
			Speed = NumberRange.new(0, 0),
			Size = seq(0, 0.7, 0.5, 1.1, 1, 0),
			Rotation = NumberRange.new(0, 90),
			LockedToPart = true,
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ZOffset = 0.5,
		})
		-- Éclairs : grand flash bleu bref, de temps en temps
		emetteur(centre, "MutEclairs", {
			Texture = FUMEE,
			Color = couleurs(rgb(150, 210, 255)),
			LightEmission = 1,
			Rate = 2.5,
			Lifetime = NumberRange.new(0.1, 0.15),
			Speed = NumberRange.new(0, 0),
			Size = seq(0, 6, 1, 7),
			Transparency = seq(0, 0.5, 1, 1),
			ZOffset = -1,
			LockedToPart = true,
		})
		-- Étincelles : petits carrés bleus qui sautent du corps
		emetteur(d, "MutEtincelles", {
			Color = couleurs(rgb(170, 230, 255), rgb(60, 130, 255)),
			LightEmission = 0.8,
			Rate = 14,
			Lifetime = NumberRange.new(0.25, 0.45),
			Speed = NumberRange.new(5, 8),
			Drag = 4,
			SpreadAngle = Vector2.new(180, 180),
			Size = seq(0, 0.16, 1, 0),
			Rotation = NumberRange.new(0, 90),
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		})
	end,
}

-- Émeraude : corps de pierre verte translucide, éclats verts, petits cubes d'émeraude qui montent en tournant
MUTATIONS.Emeraude = {
	matiere = {
		Couleur = rgb(20, 175, 70),
		Melange = 0.85,
		Materiau = "Glass",
		Reflectance = 0.3,
		Transparence = 0.15,
	},
	faire = function(d, parties)
		local centre = attache(d, "MutCentre")
		lumiere(centre, rgb(60, 230, 130), 8, 1.5)
		emetteur(centre, "MutLueur", {
			Texture = FUMEE,
			Color = couleurs(rgb(80, 240, 150)),
			LightEmission = 0.5,
			Rate = 1.2,
			Lifetime = NumberRange.new(2, 2),
			Speed = NumberRange.new(0, 0),
			Size = seq(0, 5, 0.5, 6.5, 1, 5),
			Transparency = seq(0, 1, 0.5, 0.7, 1, 1),
			ZOffset = -2,
			LockedToPart = true,
		})
		scintille(parties, "MutEclats", rgb(200, 255, 220), 3, 0.7)
		emetteur(d, "MutGemmes", {
			Color = couleurs(rgb(120, 255, 170), rgb(20, 170, 90)),
			LightEmission = 0.4,
			Rate = 6,
			Lifetime = NumberRange.new(1.4, 2),
			Speed = NumberRange.new(1, 2),
			Drag = 1,
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(0, 1.5, 0),
			Size = seq(0, 0, 0.2, 0.3, 0.8, 0.3, 1, 0),
			Rotation = NumberRange.new(0, 90),
			RotSpeed = NumberRange.new(-180, 180),
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		})
	end,
}

-- Diamant : corps blanc brillant, reflets aux couleurs de l'arc-en-ciel, grandes étoiles d'éclat
MUTATIONS.Diamant = {
	matiere = { Couleur = rgb(235, 248, 255), Melange = 0.8, Materiau = "Glass", Reflectance = 0.5, Transparence = 0.1 },
	faire = function(d, parties)
		local centre = attache(d, "MutCentre")
		lumiere(centre, rgb(230, 245, 255), 9, 1.8)
		local arcEnCiel =
			couleurs(rgb(255, 120, 150), rgb(255, 220, 110), rgb(130, 255, 170), rgb(120, 200, 255), rgb(200, 140, 255))
		scintille(parties, "MutReflets", arcEnCiel, 7, 0.8)
		-- Éclat : grande étoile blanche qui s'allume de temps en temps sur le corps
		emetteur(d, "MutEclat", {
			Texture = ETOILE,
			Color = couleurs(rgb(255, 255, 255)),
			LightEmission = 1,
			Rate = 2,
			Lifetime = NumberRange.new(0.35, 0.5),
			Speed = NumberRange.new(0, 0),
			Size = seq(0, 0, 0.4, 2.2, 1, 0),
			Rotation = NumberRange.new(0, 45),
			RotSpeed = NumberRange.new(90, 90),
			LockedToPart = true,
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ZOffset = 1,
		})
		-- Poudre de diamant : grains minuscules aux couleurs changeantes, dans tous les sens
		emetteur(d, "MutPoudre", {
			Color = arcEnCiel,
			LightEmission = 0.8,
			Rate = 16,
			Lifetime = NumberRange.new(0.8, 1.3),
			Speed = NumberRange.new(1.5, 3),
			Drag = 2,
			SpreadAngle = Vector2.new(180, 180),
			Size = seq(0, 0.1, 1, 0),
			Rotation = NumberRange.new(45, 45),
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		})
	end,
}

-- Galaxie : corps bleu nuit couvert d'étoiles qui défilent, nébuleuse rose et violette autour
MUTATIONS.Galaxie = {
	matiere = { Couleur = rgb(45, 25, 100), Melange = 0.8, Materiau = "Plastic", Reflectance = 0, Transparence = 0 },
	faire = function(d, parties)
		local centre = attache(d, "MutCentre")
		lumiere(centre, rgb(170, 110, 255), 8, 1.5)
		emetteur(centre, "MutNebuleuse", {
			Texture = FUMEE,
			Color = couleurs(rgb(120, 70, 255), rgb(255, 90, 200), rgb(80, 200, 255)),
			LightEmission = 0.6,
			Rate = 2,
			Lifetime = NumberRange.new(3, 4),
			Speed = NumberRange.new(0, 0),
			Size = seq(0, 5, 0.5, 8, 1, 6),
			Transparency = seq(0, 1, 0.5, 0.55, 1, 1),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-15, 15),
			ZOffset = -2,
			LockedToPart = true,
		})
		-- Ciel : points d'étoile minuscules posés sur toute la surface, qui s'allument et s'éteignent
		emetteur(parties, "MutCiel", {
			Color = couleurs(rgb(255, 255, 255), rgb(170, 220, 255), rgb(255, 180, 240)),
			LightEmission = 0.8,
			Rate = 14,
			Lifetime = NumberRange.new(1, 2),
			Speed = NumberRange.new(0, 0),
			Size = seq(0, 0, 0.3, 0.08, 0.7, 0.08, 1, 0),
			Rotation = NumberRange.new(45, 45),
			LockedToPart = true,
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ZOffset = 0.3,
		})
		-- Poussière d'étoiles : grains minuscules qui partent du corps dans tous les sens et ralentissent
		emetteur(d, "MutPoussiereEtoiles", {
			Color = couleurs(rgb(255, 255, 255), rgb(150, 210, 255), rgb(255, 160, 235)),
			LightEmission = 0.9,
			Rate = 30,
			Lifetime = NumberRange.new(1, 1.6),
			Speed = NumberRange.new(1.5, 3.5),
			Drag = 1.5,
			SpreadAngle = Vector2.new(180, 180),
			Size = seq(0, 0.09, 0.8, 0.07, 1, 0),
			Transparency = seq(0, 0, 0.7, 0.1, 1, 1),
			Rotation = NumberRange.new(45, 45),
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		})
		scintille(parties, "MutAstres", rgb(255, 255, 255), 1.5, 0.35, ETOILE, 0.8)
	end,
}

-- Tailles au-delà de Géant : ombre plus marquée au sol, poussière quand l'animal retombe
local TAILLES = {
	Geant = { ombre = 0.4, poussiere = 14 },
	Colossal = { ombre = 0.3, poussiere = 20 },
	Titan = { ombre = 0.2, poussiere = 28 },
}

local function faireTaille(d, reglage)
	local sol = attache(d, "TailleSol")
	emetteur(sol, "Ombre", {
		Texture = FUMEE,
		Color = couleurs(rgb(20, 25, 20)),
		LightEmission = 0,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01, 0.01),
		Rate = 2,
		Lifetime = NumberRange.new(2, 2),
		Size = seq(0, 5.5, 1, 5.5),
		Transparency = seq(0, 1, 0.25, reglage.ombre, 0.75, reglage.ombre, 1, 1),
		LockedToPart = true,
		ZOffset = -0.5,
	})
	emetteur(sol, "Poussiere", {
		Texture = FUMEE,
		Color = couleurs(rgb(225, 215, 190)),
		LightInfluence = 0.6,
		Rate = 0,
		Lifetime = NumberRange.new(0.8, 1.2),
		Speed = NumberRange.new(4, 7),
		Drag = 3,
		SpreadAngle = Vector2.new(5, 180),
		EmissionDirection = Enum.NormalId.Right,
		Acceleration = Vector3.new(0, 1, 0),
		Size = seq(0, 0.8, 1, 2.2),
		Transparency = seq(0, 0.35, 1, 1),
		Rotation = NumberRange.new(0, 360),
	}):SetAttribute("Nombre", reglage.poussiere)
	emetteur(sol, "Onde", {
		Texture = ONDE,
		Color = couleurs(rgb(235, 225, 200)),
		LightEmission = 0.3,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01, 0.01),
		Rate = 0,
		Lifetime = NumberRange.new(0.5, 0.5),
		Size = seq(0, 1, 1, 7),
		Transparency = seq(0, 0.3, 1, 1),
		LockedToPart = true,
	}):SetAttribute("Nombre", 1)
end

-- Construction
local effets = game:GetService("ReplicatedStorage").Assets.Effets
for _, nom in { "Mutations", "Tailles" } do
	local ancien = effets:FindFirstChild(nom)
	if ancien then
		ancien:Destroy()
	end
end
local bilan = {}

local racine = Instance.new("Folder")
racine.Name = "Mutations"
for nom, m in MUTATIONS do
	local d = Instance.new("Folder")
	d.Name = nom
	for k, v in m.matiere do
		d:SetAttribute(k, v)
	end
	local parties = Instance.new("Folder")
	parties.Name = "Parties"
	parties.Parent = d
	m.faire(d, parties)
	if #parties:GetChildren() == 0 then
		parties:Destroy()
	end
	d.Parent = racine
	table.insert(bilan, nom .. "=" .. #d:GetDescendants())
end
racine.Parent = effets

local tailles = Instance.new("Folder")
tailles.Name = "Tailles"
for nom, reglage in TAILLES do
	local d = Instance.new("Folder")
	d.Name = nom
	faireTaille(d, reglage)
	d.Parent = tailles
	table.insert(bilan, nom .. "=" .. #d:GetDescendants())
end
tailles.Parent = effets

table.sort(bilan)
return table.concat(bilan, ", ")
