-- Panneaux des classements (T-504, D-33 ; H-026) : quatre grands panneaux en cubes à studs au spawn, contre les
-- faces intérieures des murs est, deux de chaque côté de l'ouverture vers le couloir, tournés vers le point
-- d'apparition (-X).
--   - Pan nord (MurEst1, puis le mur du couloir derrière la barrière, Z 0 à 110 du plan) : « Temps » vers le coin,
--     « Record » vers l'ouverture (H-026).
--   - Pan sud (Z 190 à 300, stand de vente contre le mur jusqu'à Z 225) : « Revenu » vers l'ouverture, « Robux »
--     vers le coin (H-026).
--   - Bandeaux de 26 studs, 10 studs entre deux panneaux d'un même pan ; les deux paires sont symétriques par rapport
--     au milieu du couloir (Z 150), aussi près de l'ouverture que le stand de vente le permet (H-027).
--   - Chaque panneau : cadre de cubes, bandeau de titre, écran (Part « Ecran ») dont la face avant porte un
--     SurfaceGui « Tableau » : un titre et dix lignes « Ligne1 » … « Ligne10 » (Rang, Avatar, Nom, Valeur), plus une
--     ligne « Vide » montrée tant que personne n'est classé. Le service Classements écrit dans ces lignes.
--   - Modèles tagués « Classement », attribut Type = "Record", "Revenu", "Temps" ou "Robux" (Contrats.md).
-- Se lance dans Studio (MCP execute_luau, mode Edit) ; remplace Workspace.Classements s'il existe.
local CollectionService = game:GetService("CollectionService")

local DECALAGE = Vector3.new(0, 0, 1000) -- la map est décalée de 1 000 studs en Z (Plan de la map)
local SOL = 22 -- dessus du sol du spawn
local X_MUR = 150 -- face intérieure des murs est (MurEst1Bas, MurEst2Bas)
local STUDS = "rbxassetid://100845503400947"

local LARGEUR = 24 -- studs, le long du mur (Z)
local HAUTEUR = 30 -- de SOL + PIED à SOL + PIED + HAUTEUR
local PIED = 1
local EPAISSEUR = 2
local CADRE = 1.5 -- largeur du cadre de cubes autour de l'écran
local BANDEAU = 5 -- hauteur du bandeau de titre (en haut, dans le cadre)
local PIXELS = 40 -- pixels par stud du SurfaceGui

local function rgb(hex: string): Color3
	return Color3.fromHex(hex)
end

-- Sur une seule ligne (le texte se replie seul) : un retour à la ligne dans textes.csv deviendrait CRLF sous Windows
local VIDE_SAUT = "Personne pour l'instant ! Saute pour être le premier."

-- z : centre du panneau le long du mur (repère du plan)
local PANNEAUX = {
	{
		nom = "ClassementRecord",
		type = "Record",
		z = 60, -- pan nord, côté ouverture
		titre = "MEILLEURS SAUTS",
		vide = VIDE_SAUT,
		cadre = rgb("#ffb020"),
		cadreSombre = rgb("#e08a00"),
		bandeau = rgb("#ff7a1a"),
	},
	{
		nom = "ClassementRevenu",
		type = "Revenu",
		z = 240, -- pan sud, côté ouverture (2 studs après le stand de vente)
		titre = "PLUS GROS REVENUS",
		vide = VIDE_SAUT,
		cadre = rgb("#5fd35f"),
		cadreSombre = rgb("#33a833"),
		bandeau = rgb("#1fa85a"),
	},
	{
		nom = "ClassementTemps",
		type = "Temps",
		z = 24, -- pan nord, côté coin
		titre = "TEMPS DE JEU",
		vide = "Personne pour l'instant ! Joue pour être le premier.",
		cadre = rgb("#4fb6ff"),
		cadreSombre = rgb("#1f86e0"),
		bandeau = rgb("#2f6cf0"),
	},
	{
		nom = "ClassementRobux",
		type = "Robux",
		z = 276, -- pan sud, côté coin
		titre = "ROBUX DÉPENSÉS",
		vide = "Personne pour l'instant ! Sois le premier à soutenir le jeu.",
		cadre = rgb("#c27bff"),
		cadreSombre = rgb("#9446e6"),
		bandeau = rgb("#b03ad8"),
	},
}

local FOND = rgb("#22252e")
local LIGNE_A = rgb("#2d313c")
local LIGNE_B = rgb("#272a34")
local PODIUM = { rgb("#ffd23f"), rgb("#d7dde6"), rgb("#e0934a") } -- or, argent, bronze

local function studs(p: BasePart)
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
		local t = Instance.new("Texture")
		t.Name = "Studs"
		t.Texture = STUDS
		t.Face = face
		t.StudsPerTileU = 1
		t.StudsPerTileV = 1
		t.Parent = p
	end
end

-- Part dans le repère du panneau : u le long du mur (vers -Z), v vers le haut depuis le pied, w vers la salle (-X)
local function piece(parent: Instance, nom: string, repere: CFrame, u, v, w, su, sv, sw, couleur: Color3): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = Vector3.new(su, sv, sw)
	p.CFrame = repere * CFrame.new(u, v, -w)
	p.Color = couleur
	p.Material = Enum.Material.Plastic
	studs(p)
	p.Parent = parent
	return p
end

local function texte(parent: Instance, nom: string, contenu: string, x, y, w, h, couleur: Color3, ax): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = nom
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, h)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.Text = contenu
	l.TextColor3 = couleur
	l.TextXAlignment = ax or Enum.TextXAlignment.Left
	local trait = Instance.new("UIStroke")
	trait.Thickness = 3
	trait.Color = rgb("#111111")
	trait.Parent = l
	l.Parent = parent
	return l
end

local ancien = workspace:FindFirstChild("Classements")
if ancien then
	ancien:Destroy()
end
local dossier = Instance.new("Folder")
dossier.Name = "Classements"

for _, def in PANNEAUX do
	local m = Instance.new("Model")
	m.Name = def.nom
	-- Repère : origine au pied du panneau, contre le mur ; LookVector vers la salle (-X), donc u le long de -Z
	local origine = Vector3.new(X_MUR, SOL + PIED, def.z) + DECALAGE
	local repere = CFrame.lookAt(origine, origine - Vector3.xAxis)
	local L, H = LARGEUR, HAUTEUR
	local w0 = EPAISSEUR / 2

	-- Dos et écran
	piece(m, "Dos", repere, 0, H / 2, w0 / 2, L, H, w0, def.cadreSombre)
	local ecran = piece(m, "Ecran", repere, 0, (H - BANDEAU) / 2, w0, L - 2 * CADRE, H - BANDEAU - CADRE, 0.4, FOND)
	ecran.Material = Enum.Material.SmoothPlastic
	for _, t in ecran:GetChildren() do
		t:Destroy() -- pas de studs sous l'écran
	end
	-- Cadre de cubes (alternance de deux tons) et bandeau
	local n = math.floor(L / 2)
	for i = 0, n - 1 do
		local c = if i % 2 == 0 then def.cadre else def.cadreSombre
		piece(m, "CadreBas", repere, -L / 2 + 1 + i * 2, CADRE / 2, w0 + 0.6, 2, CADRE, 1.2, c)
	end
	local nv = math.floor((H - BANDEAU) / 2)
	for j = 0, nv - 1 do
		local c = if j % 2 == 0 then def.cadreSombre else def.cadre
		for _, u in { -L / 2 + CADRE / 2, L / 2 - CADRE / 2 } do
			piece(m, "CadreCote", repere, u, CADRE + 1 + j * 2, w0 + 0.6, CADRE, 2, 1.2, c)
		end
	end
	local bandeau = piece(m, "Bandeau", repere, 0, H - BANDEAU / 2, w0 + 0.6, L + 2, BANDEAU, 1.4, def.bandeau)
	-- Pieds
	for _, u in { -L / 2 + 2, L / 2 - 2 } do
		piece(m, "Pied", repere, u, -PIED / 2, w0, 2, PIED, 2, def.cadreSombre)
	end

	-- Titre sur le bandeau
	local sgTitre = Instance.new("SurfaceGui")
	sgTitre.Name = "Titre"
	sgTitre.Face = Enum.NormalId.Front
	sgTitre.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sgTitre.PixelsPerStud = PIXELS
	sgTitre.LightInfluence = 0
	sgTitre.Parent = bandeau
	texte(
		sgTitre,
		"Texte",
		def.titre,
		40,
		20,
		(L + 2) * PIXELS - 80,
		BANDEAU * PIXELS - 40,
		Color3.new(1, 1, 1),
		Enum.TextXAlignment.Center
	)

	-- Tableau sur l'écran : dix lignes
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Tableau"
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = PIXELS
	sg.LightInfluence = 0
	sg.Parent = ecran
	local largeurPx = ecran.Size.X * PIXELS
	local hauteurPx = ecran.Size.Y * PIXELS
	local marge = 24
	local hLigne = math.floor((hauteurPx - 2 * marge) / 10)
	for i = 1, 10 do
		local f = Instance.new("Frame")
		f.Name = "Ligne" .. i
		f.Position = UDim2.fromOffset(marge, marge + (i - 1) * hLigne)
		f.Size = UDim2.fromOffset(largeurPx - 2 * marge, hLigne - 6)
		f.BackgroundColor3 = if i % 2 == 0 then LIGNE_B else LIGNE_A
		f.BorderSizePixel = 0
		local coin = Instance.new("UICorner")
		coin.CornerRadius = UDim.new(0, 14)
		coin.Parent = f
		local h = hLigne - 6
		texte(
			f,
			"Rang",
			"#" .. i,
			10,
			8,
			90,
			h - 16,
			PODIUM[i] or Color3.fromRGB(200, 205, 215),
			Enum.TextXAlignment.Center
		)
		local av = Instance.new("ImageLabel")
		av.Name = "Avatar"
		av.BackgroundColor3 = rgb("#3b4050")
		av.Position = UDim2.fromOffset(108, 6)
		av.Size = UDim2.fromOffset(h - 12, h - 12)
		av.Image = ""
		local rond = Instance.new("UICorner")
		rond.CornerRadius = UDim.new(0.5, 0)
		rond.Parent = av
		av.Parent = f
		texte(f, "Nom", "—", 108 + h, 14, largeurPx * 0.48, h - 28, Color3.new(1, 1, 1))
		local valeur =
			texte(f, "Valeur", "", largeurPx - 2 * marge - 280, 12, 264, h - 24, def.cadre, Enum.TextXAlignment.Right)
		valeur.Name = "Valeur"
		f.Visible = false
		f.Parent = sg
	end
	texte(
		sg,
		"Vide",
		def.vide,
		marge,
		hauteurPx / 2 - 80,
		largeurPx - 2 * marge,
		160,
		Color3.fromRGB(200, 205, 215),
		Enum.TextXAlignment.Center
	)

	m.PrimaryPart = ecran
	m:SetAttribute("Type", def.type)
	CollectionService:AddTag(m, "Classement")
	m.Parent = dossier
end

dossier.Parent = workspace
return "ok"
