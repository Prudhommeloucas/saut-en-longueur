--!nocheck
-- Surprises à repérer en vol (H-054, 2026-12-28, P2, idée de Mathieu) : un détail amusant par zone, sur la corniche
-- (ou contre la face du mur pour l'œil de l'Orage), jamais sur le sol : l'atterrissage reste libre.
-- Tout bouge par le tag DecorAnime (Controleurs/DecorAnime, Config/Decor), sans collision.
-- Les animaux qui « sortent » (taupe, baleine, géant…) attendent cachés dans l'épaisseur du mur.
--
-- Après 00_outils.luau, 99_placement.luau et 97_murs.luau (les places déjà prises sont évitées), dans execute_luau du
-- MCP Roblox Studio (contexte Edit). Relancer remplace Map.Couloir.ZoneN.Surprises, et rien d'autre.
local D = _G.Decor
assert(D, "Lancer d'abord decor/00_outils.luau")
local CollectionService = game:GetService("CollectionService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local couloir = workspace.Map.Couloir
local LISSE, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local LARGEUR_ZONE_1 = 80
local ECHELLE = 1.5 -- vues de loin et en vitesse : plus grandes que le décor

-- Tag et attributs. Les longueurs (Hauteur, Amplitude d'un Saut ou d'une Navette) sont en unités du modèle, avant échelle.
local k = 1 -- échelle de la zone en cours
local function animer(objet, typ, attributs)
	for nom, v in attributs or {} do
		local longueur = nom == "Hauteur" or (nom == "Amplitude" and typ ~= "Balancement" and typ ~= "Pulsation")
		objet:SetAttribute(nom, if longueur then v * k else v)
	end
	objet:SetAttribute("Type", typ)
	if objet:IsA("Model") then
		objet.ModelStreamingMode = Enum.ModelStreamingMode.Atomic -- jamais animé à moitié chargé
	end
	CollectionService:AddTag(objet, "DecorAnime")
end
-- Sous-modèle qui bouge, posé dans m par son pivot
local function partie(m, nom, cf, construire)
	local s = D.modele(nom)
	construire(s)
	D.finir(s)
	s:PivotTo(cf)
	s.Parent = m
	return s
end
-- Deux yeux devant la tête (l'avant d'un modèle est -Z)
local function yeux(m, x, y, z, t, couleur)
	for _, s in { -1, 1 } do
		D.cube(m, t, t * 1.3, 0.2, s * x, y, z, couleur or "#1b1b2f", { ombre = false })
	end
end

-- Une surprise construit un modèle, bas à y = 0, avant vers -Z (le couloir). largeur : place prise le long du mur.
local SURPRISES = {}

-- 1 : une taupe sort de sa taupinière
SURPRISES.Plaine = {
	largeur = 8,
	f = function(m)
		D.cube(m, 6, 1, 6, 0, 0, 0, "#7a4a2a")
		D.cube(m, 4.4, 0.9, 4.4, 0, 1, 0, "#8f5a34")
		local t = partie(m, "Taupe", CFrame.new(0, -4.2, 0), function(s)
			D.cube(s, 2.4, 3.6, 2.2, 0, 0, 0, "#4b4252")
			D.cube(s, 1, 0.8, 0.8, 0, 2, -1.4, "#ff9ab8")
			yeux(s, 0.6, 2.7, -1.15, 0.35)
			D.cube(s, 0.8, 0.8, 0.5, -1.4, 1.4, -0.9, "#ff9ab8")
			D.cube(s, 0.8, 0.8, 0.5, 1.4, 1.4, -0.9, "#ff9ab8")
		end)
		animer(t, "Saut", { Periode = 4, Duree = 2, Hauteur = 6 })
	end,
}

-- 2 : un serpent se dresse hors d'une jarre
SURPRISES.Desert = {
	largeur = 7,
	f = function(m)
		D.cube(m, 3.4, 0.6, 3.4, 0, 0, 0, "#a8552a")
		for _, c in { { 4.4, 4.4, 0, -1.9, 0.6 }, { 4.4, 4.4, 0, 1.9, 0.6 } } do
			D.cube(m, c[1], 3.4, 0.6, c[3], 0.6, c[4], "#c96f3a")
		end
		D.cube(m, 0.6, 3.4, 4.4, -1.9, 0.6, 0, "#c96f3a")
		D.cube(m, 0.6, 3.4, 4.4, 1.9, 0.6, 0, "#c96f3a")
		D.cube(m, 4.8, 0.6, 0.6, 0, 2.2, -2.1, "#2fc4b2")
		local s = partie(m, "Serpent", CFrame.new(0, -5, 0), function(s)
			D.cube(s, 1.3, 7, 1.3, 0, 0, 0, "#4caf50")
			D.cube(s, 2, 1.4, 2.4, 0, 7, -0.5, "#66c96a")
			yeux(s, 0.65, 7.5, -1.8, 0.4, "#ffe14a")
			D.cube(s, 0.3, 0.15, 1.2, 0, 7.2, -2.2, "#e02a3a", { ombre = false })
		end)
		animer(s, "Saut", { Periode = 6, Duree = 3.5, Hauteur = 5.5 })
	end,
}

-- 3 : un bonhomme de neige fait coucou
SURPRISES.Banquise = {
	largeur = 9,
	f = function(m)
		D.cube(m, 5, 4, 5, 0, 0, 0, "#ffffff")
		D.cube(m, 3.8, 3, 3.8, 0, 4, 0, "#f4faff")
		D.cube(m, 2.9, 2.6, 2.9, 0, 7, 0, "#ffffff")
		D.cube(m, 0.5, 0.5, 1.8, 0, 8, -2.2, "#ff8a1a")
		yeux(m, 0.7, 8.6, -1.5, 0.4)
		D.cube(m, 4.2, 0.7, 4.2, 0, 6.7, 0, "#e02a3a")
		D.cube(m, 3.6, 0.4, 3.6, 0, 9.6, 0, "#22304a")
		D.cube(m, 2.4, 2, 2.4, 0, 10, 0, "#22304a")
		D.cube(m, 3.4, 0.5, 0.5, 3.2, 4.6, 0, "#6b4226", { rot = { 0, 0, -30 } })
		local b = partie(m, "Bras", CFrame.new(-1.8, 5.8, 0) * CFrame.Angles(0, 0, math.rad(35)), function(s)
			D.cube(s, 0.6, 4.4, 0.6, 0, 0, 0, "#6b4226")
			D.cube(s, 1.4, 1.4, 1.2, 0, 4.2, 0, "#e02a3a")
		end)
		animer(b, "Balancement", { Vitesse = 1, Amplitude = 28 })
	end,
}

-- Poisson (lave, marais) : saute d'un bassin à l'autre bout
local function bassin(liquide, neon, bord, corps, nageoire)
	return function(m)
		local o = { mat = neon and NEON or LISSE, transp = neon and 0 or 0.2, ombre = false }
		D.cube(m, 16, 0.8, 7, 0, 0, 0, bord)
		D.cube(m, 14.4, 0.2, 5.4, 0, 0.8, 0, liquide, o)
		local p = partie(m, "Poisson", CFrame.new(-5, -1.6, 0) * CFrame.Angles(0, math.rad(-90), 0), function(s)
			D.cube(s, 1.4, 2, 3.4, 0, -1, 0, corps)
			D.cube(s, 0.6, 2.4, 1.3, 0, -1.2, 2.2, nageoire)
			D.cube(s, 0.5, 1, 1.6, 0, 1, 0.2, nageoire)
			D.cube(s, 1.6, 0.5, 0.5, 0, 0, -1, "#1b1b2f", { ombre = false })
		end)
		animer(p, "Saut", { Periode = 4.5, Duree = 1.6, Hauteur = 11, Amplitude = 10 })
	end
end
-- 4, 8, 17
SURPRISES.Volcan = { largeur = 17, f = bassin("#ff6a1a", true, "#2a2422", "#ffb03a", "#e02a1a") }
SURPRISES.Marais = { largeur = 17, f = bassin("#4f9a78", false, "#5a4a2e", "#ff8a1a", "#ffd23a") }
SURPRISES.EnfersLave = { largeur = 17, f = bassin("#ff3a0a", true, "#1a1214", "#3a2030", "#ff8a1a") }

-- 5 : un hibou cligne des yeux dans un tronc creux
SURPRISES.Foret = {
	largeur = 8,
	f = function(m)
		D.cube(m, 5.4, 11, 5, 0, 0, 0, "#6b4226")
		D.cube(m, 6.2, 1, 5.8, 0, 11, 0, "#4f8a3a")
		D.cube(m, 3.8, 4.8, 0.3, 0, 4.4, -2.5, "#1c120c", { ombre = false })
		D.cube(m, 2.8, 3.8, 0.8, 0, 4.5, -2.8, "#a8794a")
		D.cube(m, 0.6, 0.7, 0.5, 0, 6, -3.4, "#ffb03a")
		for _, s in { -1, 1 } do
			D.cube(m, 0.6, 1, 0.6, s * 1, 8.1, -2.8, "#7a5230")
			local o =
				D.cube(m, 1.1, 1.3, 0.3, s * 0.7, 6.7, -3.3, "#ffe14a", { nom = "Oeil", mat = NEON, ombre = false })
			local p = D.cube(m, 0.5, 0.7, 0.2, s * 0.7, 7, -3.5, "#1b1b2f", { nom = "Pupille", ombre = false })
			animer(o, "Clignement", { Periode = 3, Duree = 0.35, Phase = 0.2 })
			animer(p, "Clignement", { Periode = 3, Duree = 0.35, Phase = 0.2 })
		end
	end,
}

-- 6 : trois suricates montent la garde, chacun son tour
SURPRISES.Savane = {
	largeur = 14,
	f = function(m)
		for i = -1, 1 do
			D.cube(m, 3.6, 0.9, 3.6, i * 4.4, 0, 0, "#a8703a")
			local s = partie(m, "Suricate", CFrame.new(i * 4.4, -5, 0), function(s)
				D.cube(s, 1.5, 4.4, 1.3, 0, 0, 0, "#d9a860")
				D.cube(s, 1.6, 1.4, 1.6, 0, 4.4, -0.2, "#e8bd7a")
				D.cube(s, 0.6, 0.5, 0.6, 0, 4.6, -1.2, "#5a3a22")
				yeux(s, 0.45, 5, -1.05, 0.35)
			end)
			animer(s, "Saut", { Periode = 5, Duree = 2.4, Hauteur = 6, Phase = (i + 1) / 3 })
		end
	end,
}

-- 7 : un singe se balance à une branche
SURPRISES.Jungle = {
	largeur = 12,
	f = function(m)
		D.cube(m, 1.6, 15, 1.6, 5, 0, 0, "#6b4226")
		D.cube(m, 11, 1.2, 1.2, 0, 14, 0, "#7a4d2c")
		D.cube(m, 6, 2, 5, 4.6, 15, 0, "#2fae4a")
		local s = partie(m, "Singe", CFrame.new(-2.4, 14.2, 0), function(s)
			D.cube(s, 0.4, 6, 0.4, 0, -6, 0, "#3f8a3a")
			D.cube(s, 0.6, 2.4, 0.6, 0.7, -6.4, 0, "#7a4a2a")
			D.cube(s, 2, 2.6, 1.6, 0, -8.8, 0, "#7a4a2a")
			D.cube(s, 2.2, 2, 2, 0, -6.5, -0.3, "#8f5a34")
			D.cube(s, 1.5, 1.1, 0.3, 0, -6.4, -1.4, "#e8bd8a")
			yeux(s, 0.45, -5.5, -1.4, 0.35)
			D.cube(s, 0.6, 1.6, 0.6, -0.6, -10.2, 0, "#7a4a2a")
			D.cube(s, 0.6, 1.6, 0.6, 0.6, -10.2, 0, "#7a4a2a")
		end)
		animer(s, "Balancement", { Vitesse = 0.35, Amplitude = 30 })
	end,
}

-- 9 : un wagonnet plein d'or passe d'un tunnel à l'autre
SURPRISES.Canyon = {
	largeur = 42,
	f = function(m)
		D.cube(m, 40, 0.4, 0.5, 0, 0.3, -1.2, "#8d939c")
		D.cube(m, 40, 0.4, 0.5, 0, 0.3, 1.2, "#8d939c")
		for i = 0, 5 do
			D.cube(m, 0.9, 0.3, 4, -10 + i * 4, 0, 0, "#6b4226")
		end
		for _, s in { -1, 1 } do
			D.cube(m, 8, 7, 1, s * 16.5, 0, -3, "#a8502c")
			D.cube(m, 8, 7, 1, s * 16.5, 0, 3, "#a8502c")
			D.cube(m, 8.6, 1.4, 7.6, s * 16.5, 7, 0, "#c0623a")
			D.cube(m, 1, 7, 6, s * 20, 0, 0, "#a8502c")
			D.cube(m, 0.8, 7.4, 1.2, s * 12.3, 0, -3, "#6b4226")
			D.cube(m, 0.8, 1.2, 7, s * 12.3, 6.4, 0, "#6b4226")
		end
		local w = partie(m, "Wagonnet", CFrame.new(0, 0.7, 0), function(s)
			D.cube(s, 4.6, 2.4, 3.2, 0, 0.8, 0, "#5a6270")
			D.cube(s, 5, 0.5, 3.6, 0, 3, 0, "#3a404a")
			D.cube(s, 3.6, 1, 2.4, 0, 3.4, 0, "#ffd23a")
			D.cube(s, 1.4, 1, 1.2, 0.4, 4.2, 0, "#ffe88a")
			for _, x in { -1.4, 1.4 } do
				D.cube(s, 1.1, 1.1, 3.4, x, 0, 0, "#22262e")
			end
		end)
		animer(w, "Navette", { Vitesse = 0.12, Amplitude = 16.5, AxeRotation = Vector3.xAxis })
	end,
}

-- 10 : une chèvre bondit d'un rocher à l'autre
SURPRISES.Montagne = {
	largeur = 20,
	f = function(m)
		D.cube(m, 5.6, 5, 5, -6.5, 0, 0, "#8f8f8f")
		D.cube(m, 5.6, 5, 5, 6.5, 0, 0, "#8f8f8f")
		D.cube(m, 5, 0.6, 4.4, -6.5, 5, 0, "#ffffff")
		D.cube(m, 5, 0.6, 4.4, 6.5, 5, 0, "#ffffff")
		local c = partie(m, "Chevre", CFrame.new(-6.5, 5.6, 0) * CFrame.Angles(0, math.rad(-90), 0), function(s)
			D.cube(s, 1.8, 1.8, 3.2, 0, 1.6, 0, "#f2ede2")
			D.cube(s, 1.3, 1.5, 1.6, 0, 3, -2, "#ffffff")
			D.cube(s, 0.4, 1, 0.4, 0, 2.2, -2.4, "#c9c2b2")
			for _, x in { -0.6, 0.6 } do
				D.cube(s, 0.35, 1.5, 0.35, x * 0.7, 4.4, -1.7, "#5a4a3a", { rot = { 25, 0, 0 } })
				D.cube(s, 0.5, 1.6, 0.5, x, 0, -1.1, "#c9c2b2")
				D.cube(s, 0.5, 1.6, 0.5, x, 0, 1.1, "#c9c2b2")
			end
		end)
		animer(c, "Saut", { Periode = 3.5, Duree = 1.1, Hauteur = 5, Amplitude = 13 })
	end,
}

-- 11 : une baleine de nuage bondit hors de la corniche et y replonge
SURPRISES.Nuages = {
	largeur = 44,
	profondeur = 11,
	f = function(m)
		D.cube(m, 9, 1.6, 9, -15, 0, 0, "#ffffff", { mat = LISSE, ombre = false })
		D.cube(m, 9, 1.6, 9, 15, 0, 0, "#ffffff", { mat = LISSE, ombre = false })
		local b = partie(m, "Baleine", CFrame.new(-15, -10, 0) * CFrame.Angles(0, math.rad(-90), 0), function(s)
			local o = { mat = LISSE }
			D.cube(s, 7, 6, 13, 0, -3, 0, "#a9d0ee", o)
			D.cube(s, 6, 1.6, 11.4, 0, -4.2, -0.4, "#ffffff", o)
			D.cube(s, 4, 3.4, 5, 0, -1.2, 8, "#a9d0ee", o)
			D.cube(s, 9, 1, 3.4, 0, 0.4, 11, "#86b8de", o)
			D.cube(s, 12, 0.9, 3, 0, -2.4, -1.5, "#86b8de", o)
			D.cube(s, 7.3, 0.9, 0.9, 0, -0.4, -4.4, "#22304a", { ombre = false })
			D.cube(s, 1.2, 3, 1.2, 0, 3, -3, "#ffffff", { mat = LISSE, transp = 0.2, ombre = false })
			D.cube(s, 3.6, 1.2, 2.4, 0, 6, -3, "#ffffff", { mat = LISSE, transp = 0.2, ombre = false })
		end)
		animer(b, "Saut", { Periode = 9, Duree = 4.5, Hauteur = 28, Amplitude = 30 })
	end,
}

-- 12 : un bonhomme de pain d'épice salue
SURPRISES.Bonbons = {
	largeur = 9,
	f = function(m)
		local PAIN, SUCRE = "#b8743a", "#ffffff"
		for _, s in { -1, 1 } do
			D.cube(m, 1.9, 3.4, 1.8, s * 1.3, 0, 0, PAIN)
			D.cube(m, 2, 0.4, 1.9, s * 1.3, 0.8, 0, SUCRE)
		end
		D.cube(m, 4.6, 4.2, 1.9, 0, 3.4, 0, PAIN)
		D.cube(m, 0.8, 0.8, 0.3, 0, 4.2, -1, "#e02a3a", { ombre = false })
		D.cube(m, 0.8, 0.8, 0.3, 0, 5.8, -1, "#2fc48a", { ombre = false })
		D.cube(m, 4.2, 3.8, 2, 0, 7.6, 0, PAIN)
		yeux(m, 0.9, 9.4, -1.05, 0.6)
		D.cube(m, 1.8, 0.4, 0.2, 0, 8.5, -1.05, SUCRE, { ombre = false })
		D.cube(m, 3.2, 1.6, 1.7, 3, 4.6, 0, PAIN, { rot = { 0, 0, -30 } })
		local b = partie(m, "Bras", CFrame.new(-2, 6.8, 0) * CFrame.Angles(0, 0, math.rad(45)), function(s)
			D.cube(s, 1.6, 4.2, 1.7, 0, 0, 0, PAIN)
			D.cube(s, 1.7, 0.4, 1.8, 0, 3.2, 0, SUCRE)
		end)
		animer(b, "Balancement", { Vitesse = 0.9, Amplitude = 25 })
	end,
}

-- 13 : un golem de cristal endormi ouvre les yeux
SURPRISES.Cristaux = {
	largeur = 12,
	f = function(m)
		D.cube(m, 8, 7, 5, 0, 0, 0, "#8a4fd0")
		D.cube(m, 5, 4.4, 4.2, 0, 7, -0.4, "#b57bff")
		D.cube(m, 3, 6, 3.4, -5, 0, -0.6, "#9a5fe0")
		D.cube(m, 3, 6, 3.4, 5, 0, -0.6, "#9a5fe0")
		for i, x in { -3, 0, 3 } do
			D.cube(
				m,
				1.2,
				4 + (i % 2) * 1.6,
				1.2,
				x,
				i == 2 and 11 or 6.6,
				1,
				"#5ff3ff",
				{ mat = NEON, ombre = false, rot = { 0, 45, x * -6 } }
			)
		end
		for _, s in { -1, 1 } do
			local o =
				D.cube(m, 1.1, 1.3, 0.3, s * 1.2, 8.8, -2.6, "#5ff3ff", { nom = "Oeil", mat = NEON, ombre = false })
			animer(o, "Clignement", { Periode = 5, Duree = 1.4, Phase = 0.4 })
		end
	end,
}

-- 14 : un œil géant cligne dans une grotte de la face du mur (pivot au milieu de l'ouverture)
SURPRISES.Orage = {
	largeur = 18,
	face = true,
	f = function(m)
		D.cube(m, 16, 10, 0.4, 0, -5, -0.2, "#0c0c16", { ombre = false })
		D.cube(m, 12, 13, 0.4, 0, -6.5, -0.2, "#0c0c16", { ombre = false })
		for _, c in { { 0, 6.2, 13, 2 }, { 0, -8, 13, 2 }, { -8.4, -5, 2, 10 }, { 8.4, -5, 2, 10 } } do
			D.cube(m, c[3], c[4], 1.8, c[1], c[2], -0.9, "#4a5266")
		end
		for i, c in { { 9.5, 7, "#e8dcb0" }, { 5, 5.6, "#ffb01a" }, { 2, 5, "#12121c" } } do
			local o = D.cube(
				m,
				c[1],
				c[2],
				0.5,
				0,
				-c[2] / 2,
				-0.4 - i * 0.35,
				c[3],
				{ nom = "Oeil", mat = LISSE, ombre = false }
			)
			animer(o, "Clignement", { Periode = 3.5, Duree = 0.5, Phase = 0.5 })
		end
	end,
}

-- 15 : une fée tourne autour d'un champignon
SURPRISES.ForetEnchantee = {
	largeur = 14,
	f = function(m)
		D.cube(m, 2.2, 6, 2.2, 0, 0, 0, "#f4ead8")
		D.cube(m, 8, 2.4, 8, 0, 6, 0, "#ff5ab0")
		D.cube(m, 5.4, 1.2, 5.4, 0, 8.4, 0, "#ff7ad9")
		D.cube(m, 1.4, 0.3, 1.4, 1.6, 9.5, -1, "#ffffff", { ombre = false })
		D.cube(m, 1.6, 1.6, 0.3, -1.6, 6.4, -4, "#ffffff", { ombre = false })
		local s = D.modele("Fee")
		local corps =
			D.bloc(s, Vector3.new(0.9, 0.9, 1.8), CFrame.new(), "#fff07a", { nom = "Corps", mat = NEON, ombre = false })
		s.PrimaryPart = corps
		for _, nom in { "AileG", "AileD" } do
			D.bloc(
				s,
				Vector3.new(2.6, 0.2, 2),
				CFrame.new(),
				"#7af0ff",
				{ nom = nom, mat = NEON, transp = 0.3, ombre = false }
			)
		end
		D.finir(s)
		s:PivotTo(CFrame.new(0, 10, 0))
		s.Parent = m
		animer(s, "Papillon", { Amplitude = 5, Vitesse = 0.2 })
	end,
}

-- 16 : un géant se redresse derrière le bord de la corniche
SURPRISES.RoyaumeGeants = {
	largeur = 18,
	profondeur = 9,
	f = function(m)
		D.cube(m, 0.4, 0.4, 0.4, 0, 0, 0, "#8f8f8f") -- point d'appui : le reste attend dans le mur
		local g = partie(m, "Geant", CFrame.new(0, -17, 0), function(s)
			local PEAU = "#e8b48a"
			D.cube(s, 12, 4, 6, 0, 0, 0, "#3a6ab0")
			D.cube(s, 9, 9, 8, 0, 4, 0, PEAU)
			D.cube(s, 10, 3, 9, 0, 12, 0, "#8a4a22")
			D.cube(s, 2, 2.4, 2, 0, 7.4, -4.8, D.nuance(PEAU, -0.08))
			D.cube(s, 7, 2.4, 1, 0, 4, -4.4, "#8a4a22")
			for _, x in { -2.4, 2.4 } do
				D.cube(s, 2, 2, 0.3, x, 9, -4.1, "#ffffff", { ombre = false })
				D.cube(s, 0.9, 1.2, 0.3, x, 9.2, -4.3, "#1b1b2f", { ombre = false })
				D.cube(s, 3, 2, 3, x * 3, 1.5, -3, PEAU)
			end
		end)
		animer(g, "Saut", { Periode = 9, Duree = 5, Hauteur = 17 })
	end,
}

-- 18 : une fusée décolle de temps en temps
SURPRISES.Lune = {
	largeur = 11,
	f = function(m)
		D.cube(m, 8, 0.8, 8, 0, 0, 0, "#5a6270")
		D.cube(m, 6, 0.3, 6, 0, 0.8, 0, "#ffd23a")
		D.cube(m, 1, 12, 1, 4.6, 0, 2, "#e02a3a")
		local f = partie(m, "Fusee", CFrame.new(0, 1.1, 0), function(s)
			D.cube(s, 3.4, 9, 3.4, 0, 1.8, 0, "#f4f4f4")
			D.cube(s, 2.6, 1.6, 2.6, 0, 10.8, 0, "#e02a3a")
			D.cube(s, 1.4, 1.6, 1.4, 0, 12.4, 0, "#e02a3a")
			D.cube(s, 1.6, 1.6, 0.3, 0, 7.4, -1.8, "#5ac8f0", { mat = LISSE, ombre = false })
			for _, c in { { 2.3, 0 }, { -2.3, 0 }, { 0, 2.3 }, { 0, -2.3 } } do
				D.cube(s, c[1] ~= 0 and 1.4 or 0.6, 3.4, c[2] ~= 0 and 1.4 or 0.6, c[1], 0.4, c[2], "#e02a3a")
			end
			D.cube(s, 2, 1.8, 2, 0, 0, 0, "#ff8a1a", { mat = NEON, ombre = false })
			D.cube(s, 1.1, 2.8, 1.1, 0, -1, 0, "#ffe14a", { mat = NEON, ombre = false })
		end)
		animer(f, "Decollage", { Periode = 10, Duree = 4.5, Hauteur = 150 })
	end,
}

-- 19 : une soucoupe volante et son pilote
SURPRISES.Planetes = {
	largeur = 14,
	f = function(m)
		local s = partie(m, "Soucoupe", CFrame.new(0, 9, 0), function(s)
			D.cube(s, 12, 1.4, 8, 0, 0, 0, "#9aa8b8")
			D.cube(s, 8, 1.4, 12, 0, 0, 0, "#b8c4d0")
			D.cube(s, 5, 0.9, 5, 0, -0.9, 0, "#7af0a0", { mat = NEON, ombre = false })
			D.cube(s, 2.2, 2.4, 2, 0, 1.4, 0, "#6fd84a")
			yeux(s, 0.55, 2.4, -1.1, 0.7)
			D.cube(s, 5, 3.4, 5, 0, 1.4, 0, "#bfe8ff", { mat = LISSE, transp = 0.6, ombre = false })
		end)
		animer(s, "Flottement", { Vitesse = 0.25, Amplitude = 3 })
	end,
}

-- 20 : un astronaute perdu tourne sur lui-même
SURPRISES.Galaxie = {
	largeur = 12,
	f = function(m)
		local s = partie(m, "Astronaute", CFrame.new(0, 10, 0), function(s)
			D.cube(s, 3.4, 4, 2.2, 0, -2, 0, "#f4f4f4")
			D.cube(s, 3.2, 3, 3, 0, 2, 0, "#ffffff")
			D.cube(s, 2.4, 1.8, 0.4, 0, 2.6, -1.5, "#ffb03a", { mat = LISSE, ombre = false })
			D.cube(s, 2.6, 3, 1.2, 0, -1.4, 1.6, "#b8c4d0")
			for _, x in { -1, 1 } do
				D.cube(s, 1.3, 3.4, 1.3, x * 2.6, 0, 0, "#f4f4f4", { rot = { 0, 0, x * -40 } })
				D.cube(s, 1.4, 3, 1.4, x * 1, -4.8, 0, "#f4f4f4", { rot = { 0, 0, x * 10 } })
			end
		end)
		animer(s, "Rotation", { Vitesse = 22, AxeRotation = Vector3.new(0.25, 0.15, 1) })
	end,
}

---------------------------------------------------------------------------------------------------------------------
-- Pose

local function aabb(p)
	return p.Position - p.Size / 2, p.Position + p.Size / 2
end

-- Bouts, le long du couloir, du décor déjà posé qui touche la bande z0 à z1 entre les hauteurs y0 et y1
local function occupes(zone, y0, y1, z0, z1)
	local t = {}
	for _, nom in { "Decor", "DecorMurs" } do
		local dossier = zone:FindFirstChild(nom)
		for _, m in dossier and dossier:GetChildren() or {} do
			if m:IsA("Model") and m.Name ~= "Oiseaux" then
				for _, p in m:GetDescendants() do
					if p:IsA("BasePart") then
						local demi = p.ExtentsSize / 2
						local a, b = p.Position - demi, p.Position + demi
						if a.Y < y1 and b.Y > y0 and a.Z < z1 and b.Z > z0 then
							table.insert(t, { a.X, b.X })
						end
					end
				end
			end
		end
	end
	return t
end

local enregistrement = ChangeHistoryService:TryBeginRecording("Surprises à repérer en vol (H-054)")
local detail, total = {}, 0
for i = 1, #couloir:GetChildren() do
	local zone = couloir["Zone" .. i]
	local def = SURPRISES[zone:GetAttribute("Biome")]
	local murs = zone:FindFirstChild("Murs")
	if not def or not murs then
		continue
	end
	local r = Random.new(5400 + i)
	-- côté opposé à la grotte de H-050 (qui alterne), pour répartir ce qu'il y a à voir
	local cote = i % 2 == 0 and "Gauche" or "Droit"
	local b0, b1 = aabb(murs["Mur" .. cote .. "BasHerbe"])
	local h0, h1 = aabb(murs["Mur" .. cote .. "HautHerbe"])
	local g0, g1 = aabb(murs.MurGaucheBasHerbe)
	local d0 = aabb(murs.MurDroitBasHerbe)
	k = (d0.Z - g1.Z) / LARGEUR_ZONE_1 * ECHELLE
	local sens = cote == "Gauche" and 1 or -1 -- vers le couloir
	local bord = cote == "Gauche" and b1.Z or b0.Z
	local fond = cote == "Gauche" and h1.Z or h0.Z

	local m = D.modele("Surprise")
	def.f(m)
	D.finir(m)
	m:ScaleTo(k)

	-- Position en travers : au milieu de la corniche, ou un peu plus loin du bord si le modèle le demande
	local recul = math.min((def.profondeur or 6) * k, math.abs(bord - fond) / 2)
	local z, y = bord - sens * recul, b1.Y
	local zoneZ0, zoneZ1 = math.min(bord, z - sens * 4 * k), math.max(bord, z - sens * 4 * k)
	local y0, y1 = y + 0.5, y + 12 * k
	if def.face then
		z = bord - sens * 0.5 -- la face du mur est un demi-stud derrière l'herbe qui déborde
		y = b1.Y - (b1.Y - 2) * 0.35
		zoneZ0, zoneZ1 = z - 4, z + 4
		y0, y1 = y - 9 * k, y + 9 * k
	end

	-- Place la moins encombrée dans la partie centrale de la zone ; le décor qui gênerait encore est signalé
	local demi = def.largeur * k / 2
	local pris = occupes(zone, y0, y1, zoneZ0, zoneZ1)
	local x, moins = nil, math.huge
	for _ = 1, 60 do
		local essai = D.entre(r, b0.X + demi + 8, b1.X - demi - 8)
		local gene = 0
		for _, o in pris do
			gene += math.max(0, math.min(o[2], essai + demi) - math.max(o[1], essai - demi))
		end
		if gene < moins then
			x, moins = essai, gene
		end
	end
	m:PivotTo(CFrame.lookAt(Vector3.new(x, y, z), Vector3.new(x, y, z + sens)))

	local dossier = Instance.new("Folder")
	dossier.Name = "Surprises"
	m.Parent = dossier
	local ancien = zone:FindFirstChild("Surprises")
	if ancien then
		ancien:Destroy()
	end
	dossier.Parent = zone
	local n = 0
	for _, d in m:GetDescendants() do
		n += d:IsA("BasePart") and 1 or 0
	end
	total += n
	table.insert(
		detail,
		("Zone%d %s : %d pièces, x %.0f y %.0f z %.0f, gêne %.0f"):format(
			i,
			zone:GetAttribute("Biome"),
			n,
			x,
			y,
			z,
			moins
		)
	)
end
if enregistrement then
	ChangeHistoryService:FinishRecording(enregistrement, Enum.FinishRecordingOperation.Commit)
end
return ("Surprises : %d pièces\n%s"):format(total, table.concat(detail, "\n"))
