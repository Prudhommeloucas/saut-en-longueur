--!nocheck
-- H-043 : couleurs et effets 2D animés des sept mutations, dans ReplicatedStorage.Assets.Effets.Mutations.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace le dossier Mutations.
-- Un dossier par mutation, posé sur l'animal par Util/HabillageAnimal (Contrats) :
--   - attributs Bas, Corps, Haut (dégradé du corps), Crin (parties sombres), Accent (le reste), Couleur (écrans) ;
--   - enfants : émetteurs à cloner dans « Corps », réglés pour un animal de 14 studs de haut ;
--   - « MutRuban » (Beam) : modèle du ruban qui tourne autour de l'animal, tracé par le code (attributs Cote, Longueur,
--     Hauteur, Pente).
-- Images : assets/images/mutations/vfx/ (generer_vfx.py), planches de 4 × 4 images.
local FLAMME = "rbxassetid://131581988576555"
local BRUME = "rbxassetid://99897620649023"
local ECLAT = "rbxassetid://112056458826120"
local PIECE = "rbxassetid://117966958422394"
local RUBAN = "rbxassetid://134883456919237"
local DIAMANT = "rbxassetid://78194450380142"
local EMERAUDE = "rbxassetid://138483070365132"
local CRISTAL = "rbxassetid://89203230070313"
local FOUDRE = "rbxassetid://83396738195217"

local hex, plage = Color3.fromHex, NumberRange.new
local UNE_FOIS, BOUCLE = Enum.ParticleFlipbookMode.OneShot, Enum.ParticleFlipbookMode.Loop

-- Suite de (temps, valeur, écart)
local function seq(...)
	local t, k = { ... }, {}
	for i = 1, #t, 3 do
		table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1], t[i + 2]))
	end
	return NumberSequence.new(k)
end
local function couleurs(...)
	local t, k = { ... }, {}
	if #t == 1 then
		return ColorSequence.new(t[1])
	end
	for i, c in t do
		k[i] = ColorSequenceKeypoint.new((i - 1) / (#t - 1), c)
	end
	return ColorSequence.new(k)
end

local function emetteur(dossier, nom, opts)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Mut" .. nom
	e.LightInfluence = 0
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.SpreadAngle = Vector2.new(180, 180)
	e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	for k, v in opts do
		e[k] = v
	end
	e.Parent = dossier
end

-- Ruban de lumière : cote = studs ajoutés de chaque côté, longueur = part de la longueur de l'animal
local function ruban(dossier, couleur, largeur, vitesse, cote, longueur, hauteur, pente)
	local b = Instance.new("Beam")
	b.Name = "MutRuban"
	b.Texture = RUBAN
	b.TextureMode = Enum.TextureMode.Stretch
	b.TextureLength = 1
	b.TextureSpeed = vitesse
	b.FaceCamera = true
	b.Width0, b.Width1 = largeur, largeur
	b.Segments = 10
	b.LightInfluence, b.LightEmission = 0, 0.5
	b.Color = couleurs(couleur)
	b.Transparency = NumberSequence.new(0.05)
	b:SetAttribute("Cote", cote)
	b:SetAttribute("Longueur", longueur)
	b:SetAttribute("Hauteur", hauteur)
	b:SetAttribute("Pente", pente)
	b.Parent = dossier
end

-- Objets qui tournent sur eux-mêmes autour de l'animal (pièces, pierres, cristaux)
local function objets(dossier, texture, taille, inclinaison)
	emetteur(dossier, "Objets", {
		Texture = texture,
		FlipbookMode = BOUCLE,
		FlipbookFramerate = plage(12, 17),
		FlipbookStartRandom = true,
		Rate = 2.4,
		Lifetime = plage(2.2, 2.8),
		Speed = plage(4, 6),
		Drag = 1.3,
		Acceleration = Vector3.new(0, 0.8, 0),
		Rotation = plage(-inclinaison, inclinaison),
		Size = seq(0, 0, 0, 0.18, taille, 0.35, 0.8, taille, 0.35, 1, 0, 0),
	})
end
local function eclats(dossier, couleur, taille, debit)
	emetteur(dossier, "Eclats", {
		Texture = ECLAT,
		FlipbookMode = UNE_FOIS,
		Color = couleurs(couleur),
		LightEmission = 0.5,
		Rate = debit,
		Lifetime = plage(0.6, 0.9),
		Speed = plage(5, 9),
		Drag = 3,
		Size = seq(0, taille, taille * 0.35, 1, taille, taille * 0.35),
		ZOffset = 1,
	})
end
local function brume(dossier, couleur, debit, opacite)
	emetteur(dossier, "Brume", {
		Texture = BRUME,
		FlipbookMode = UNE_FOIS,
		Color = couleur,
		LightEmission = 0.35,
		Rate = debit,
		Lifetime = plage(2, 2.8),
		Speed = plage(2.5, 4),
		Drag = 1.2,
		Rotation = plage(0, 360),
		RotSpeed = plage(20, 35),
		Transparency = seq(0, 1, 0, 0.25, 1 - opacite, 0, 0.7, 1.1 - opacite, 0, 1, 1, 0),
		Size = seq(0, 2.5, 0.5, 1, 5.5, 1),
		ZOffset = -1,
	})
end

local EFFETS = {
	Dore = function(dossier)
		objets(dossier, PIECE, 1.7, 0)
		eclats(dossier, hex("FFF0B0"), 2.6, 4)
		ruban(dossier, hex("FFD23C"), 2.4, 0.45, 3, 0.58, -0.5, 1.6)
	end,
	Diamant = function(dossier)
		objets(dossier, DIAMANT, 2, 18)
		eclats(dossier, hex("E6F6FF"), 3, 5)
	end,
	Emeraude = function(dossier)
		objets(dossier, EMERAUDE, 2, 18)
		eclats(dossier, hex("B4FFC8"), 2.8, 4)
	end,
	Cristal = function(dossier)
		objets(dossier, CRISTAL, 2.6, 28)
		brume(dossier, couleurs(hex("FFFFFF"), hex("8CE6FF")), 1.4, 0.4)
		eclats(dossier, hex("D8FAFF"), 2, 3)
	end,
	Flamme = function(dossier)
		emetteur(dossier, "Flammes", {
			Texture = FLAMME,
			FlipbookMode = UNE_FOIS,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
			EmissionDirection = Enum.NormalId.Top,
			SpreadAngle = Vector2.new(6, 6),
			LightEmission = 0.25,
			Rate = 8,
			Lifetime = plage(0.8, 1.15),
			Speed = plage(5, 7),
			Drag = 2,
			Rotation = plage(-8, 8),
			Size = seq(0, 1.6, 0.4, 0.3, 4.8, 0.8, 1, 5.2, 0.7),
			ZOffset = 0.2,
		})
		emetteur(dossier, "Braises", {
			Texture = ECLAT,
			FlipbookMode = UNE_FOIS,
			Color = couleurs(hex("FFE08A"), hex("FF6A1A")),
			LightEmission = 0.6,
			EmissionDirection = Enum.NormalId.Top,
			SpreadAngle = Vector2.new(40, 40),
			Rate = 3,
			Lifetime = plage(1.1, 1.6),
			Speed = plage(6, 10),
			Drag = 0.8,
			Size = seq(0, 1.6, 0.4, 1, 1.2, 0.3),
			ZOffset = 1,
		})
	end,
	Foudre = function(dossier)
		emetteur(dossier, "Eclairs", {
			Texture = FOUDRE,
			FlipbookMode = UNE_FOIS,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			LightEmission = 0.4,
			Rate = 4,
			Lifetime = plage(0.45, 0.7),
			Speed = plage(1, 2),
			Rotation = plage(0, 360),
			Size = seq(0, 5, 1.2, 1, 5, 1.2),
			ZOffset = 1.5,
		})
		eclats(dossier, hex("FFE650"), 1.7, 4)
	end,
	Galaxie = function(dossier)
		brume(dossier, couleurs(hex("FF6AD8"), hex("8A4DFF"), hex("4AA8FF")), 2.2, 0.65)
		eclats(dossier, hex("FFE6FA"), 2.2, 5)
		ruban(dossier, hex("C77DFF"), 3, 0.35, 4.5, 0.68, 0, 2)
	end,
}

-- Style mixte : le corps en dégradé (bas, corps, haut), le reste en couleurs franches, studs gardés
-- selene: allow(mixed_table)
local PALETTES = {
	{ "Dore", bas = "C46A00", corps = "F5A800", haut = "FFD43C", crin = "9A4E00", accent = "FFE88C" },
	{ "Diamant", bas = "2C7ED6", corps = "74BCF0", haut = "B4DCFA", crin = "2468DC", accent = "D2EAFA" },
	{ "Emeraude", bas = "04743A", corps = "12B850", haut = "62EC78", crin = "045C34", accent = "B4FFC0" },
	{ "Cristal", bas = "0A62A4", corps = "1CAACC", haut = "52D0DC", crin = "B0E4EC", accent = "C4ECF2" },
	{ "Flamme", bas = "8E1210", corps = "E8301A", haut = "FF8420", crin = "FFC21C", accent = "FF9A1A" },
	{ "Foudre", bas = "14247E", corps = "2A5CE0", haut = "4C9BFF", crin = "FFD21E", accent = "FFF08C" },
	{ "Galaxie", bas = "21156E", corps = "5A28D0", haut = "A23CF0", crin = "FF5AD0", accent = "5AD8FF" },
}

local racine = Instance.new("Folder")
racine.Name = "Mutations"
for _, p in PALETTES do
	local d = Instance.new("Folder")
	d.Name = p[1]
	d:SetAttribute("Couleur", hex(p.corps))
	d:SetAttribute("Bas", hex(p.bas))
	d:SetAttribute("Corps", hex(p.corps))
	d:SetAttribute("Haut", hex(p.haut))
	d:SetAttribute("Crin", hex(p.crin))
	d:SetAttribute("Accent", hex(p.accent))
	EFFETS[p[1]](d)
	d.Parent = racine
end

local effets = game:GetService("ReplicatedStorage").Assets.Effets
local ancien = effets:FindFirstChild("Mutations")
if ancien then
	ancien:Destroy()
end
racine.Parent = effets
