-- T-216 : remplace les blocs de la ville et des collines (construction_t216.luau) par les vrais modèles.
-- 1. Prépare les 14 modèles importés par Fichier → Importer (Workspace.<nom>) : aplatis, meshes renommés par leur
--    couleur et colorés, sans collision, pivot au sol, rangés dans ReplicatedStorage.Assets.Decor ; pièces mobiles
--    regroupées (Rotor, Toile, Panneau, Etoile).
-- 2. Pose : immeubles des rangs 1 et 2 (public en blocs sur les balcons, enseignes), voitures, éoliennes, statues,
--    bannières, monument des 500 m. Les blocs remplacés vont dans ServerStorage.Modeles.BlocsT216.
--    Restent en blocs : sol, route, tunnels, linge, silhouettes lointaines, buttes et collines.
-- Relançable. Blender (x, y, z) → Roblox (-x, z, y) : l'import inverse X ; l'avant -Y de Blender est -Z.
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local monde = workspace.Mondes.Monde1
local paliers = monde.Paliers
local range = SS.Modeles.BlocsT216
local NUIT = Color3.fromHex("16213E")

local COUL = {
	Or = "F2C230",
	Bande = "F2C230",
	OrClair = "FFE58A",
	Lumiere = "FFE58A",
	Blanc = "FFFFFF",
	Bleu = "1E90FF",
	Nuit = "16213E",
	Gris = "9AA3AE",
	Vitre = "2E4A7A",
	Corps = "F4A259",
	Corniche = "C9773A",
	Caisse = "E63946",
	Verre = "CDEBFF",
	Noir = "1F2229",
	Feu = "B3122E",
	Turquoise = "4ECDC4",
	Rouge = "E63946",
	Chaine = "7A8290",
}
local GROUPES = { "Rotor_", "Toile_", "Panneau_", "Etoile_" }

local function preparer(nom)
	local decor = RS.Assets.Decor
	local deja = decor:FindFirstChild(nom)
	if deja then
		return deja
	end
	local importe = workspace:FindFirstChild(nom)
	assert(importe, nom .. " : importer d'abord le .fbx")
	for _, p in importe:GetDescendants() do
		if p:IsA("MeshPart") then
			p.Parent = importe
		end
	end
	for _, c in importe:GetChildren() do
		if not c:IsA("MeshPart") then
			c:Destroy()
		end
	end
	for _, p in importe:GetChildren() do
		p.Name = string.gsub(p.Name, "^" .. nom .. "_", "")
		local couleur = string.match(p.Name, "(%a+)$")
		if COUL[couleur] then
			p.Color = Color3.fromHex(COUL[couleur])
		end
		p.Material = if couleur == "Lumiere" then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
	end
	-- pivot : au sol, au centre de la corniche pour les immeubles (le balcon et le store débordent devant),
	-- au centre de la boîte englobante pour le reste
	local cf, taille = importe:GetBoundingBox()
	local bas = cf.Y - taille.Y / 2
	local corniche = importe:FindFirstChild("Corniche")
	local centre = if corniche then corniche.Position else cf.Position
	importe.WorldPivot = CFrame.new(centre.X, bas, centre.Z)
	importe:PivotTo(CFrame.new())
	for _, prefixe in GROUPES do
		local m
		for _, p in importe:GetChildren() do
			if p:IsA("MeshPart") and string.sub(p.Name, 1, #prefixe) == prefixe then
				if not m then
					m = Instance.new("Model")
					m.Name = string.sub(prefixe, 1, -2)
					m.Parent = importe
				end
				p.Parent = m
			end
		end
	end
	importe.Parent = decor
	return importe
end

local function anime(objet, type_, attrs)
	CS:AddTag(objet, "DecorAnime")
	objet:SetAttribute("Type", type_)
	for k, v in attrs do
		objet:SetAttribute(k, v)
	end
end

local function part(parent, nom, taille, cf, couleur, opts)
	opts = opts or {}
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = taille
	p.CFrame = cf
	p.Color = couleur or Color3.new(1, 1, 1)
	p.Material = opts.matiere or Enum.Material.SmoothPlastic
	p.Shape = opts.forme or Enum.PartType.Block
	p.Anchored = true
	p.Transparency = opts.transparence or 0
	p.CanCollide = opts.collision == true
	p.CanTouch = false
	p.CanQuery = opts.collision == true
	p.CastShadow = opts.ombre ~= false
	p.Parent = parent
	return p
end

local function collision(parent, taille, cf, forme)
	return part(parent, "Collision", taille, cf, nil, { collision = true, transparence = 1, forme = forme })
end

local function texte(p, face, contenu, couleur)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 25
	sg.LightInfluence = 0
	sg.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = couleur
	t.Text = contenu
	t.Parent = sg
end

local function poser(source, parent, nom, cf, echelle)
	local m = source:Clone()
	m.Name = nom
	if echelle and echelle ~= 1 then
		m:ScaleTo(echelle)
	end
	m:PivotTo(cf)
	m.Parent = parent
	return m
end

local function vider(parent, nom)
	local ancien = parent:FindFirstChild(nom)
	if ancien then
		ancien.Parent = range
		ancien.Name = nom .. "Blocs"
	end
end

local M = {}
for _, nom in
	{
		"ville_immeuble_etroit",
		"ville_immeuble_moyen",
		"ville_immeuble_large",
		"ville_voiture",
		"ville_enseigne",
		"collines_eolienne",
		"collines_banniere",
		"collines_statue_appel",
		"collines_statue_vol",
		"collines_statue_reception",
		"collines_statue_sprint",
		"collines_statue_victoire",
		"collines_statue_salut",
		"collines_monument",
	}
do
	M[nom] = preparer(nom)
end
task.wait()

local ville = paliers.Ville
local collines = paliers.Collines

-- Ville : le linge reste en blocs, on le sort de Rang1 avant de ranger les blocs -------------------------------
if ville:FindFirstChild("Rang1") and not ville:FindFirstChild("Linge") then
	local linge = Instance.new("Model")
	linge.Name = "Linge"
	for _, l in ville.Rang1:GetChildren() do
		if l.Name == "Linge" then
			l.Parent = linge
		end
	end
	linge.Parent = ville
end
for _, nom in { "Rang1", "Rang2" } do
	local ancien = ville:FindFirstChild(nom)
	local premier = ancien and (ancien:FindFirstChild("I1Nord") or ancien:FindFirstChild("R1Nord"))
	local corps = premier and premier:FindFirstChild("Corps")
	if corps and corps.ClassName == "Part" then
		vider(ville, nom) -- blocs de construction_t216
	elseif ancien then
		ancien:Destroy() -- vrais modèles d'un passage précédent
	end
end

-- Immeubles du rang 1 : { nom, X du centre, modèle, échelle } ; la largeur suit celle des blocs
local IMM = {
	[-1] = {
		{ "I1", 1350, "etroit", 1 },
		{ "I2", 1400, "moyen", 1 },
		{ "I3", 1461, "large", 1 },
		{ "I4", 1569, "etroit", 1.05 },
		{ "I5", 1617.5, "moyen", 0.9 },
		{ "I6", 1672.5, "large", 0.89 },
	},
	[1] = {
		{ "I1", 1350, "moyen", 0.8 },
		{ "I2", 1400, "etroit", 1.25 },
		{ "I3", 1461, "large", 1 },
		{ "I4", 1569, "moyen", 0.84 },
		{ "I5", 1617.5, "etroit", 1.12 },
		{ "I6", 1672.5, "moyen", 1.1 },
	},
}
local COULEURS = {
	[-1] = { "F4A259", "5DA9E9", "F7D154", "F28482", "84C77E", "B392F0" },
	[1] = { "84C77E", "F28482", "B392F0", "F7D154", "5DA9E9", "F4A259" },
}
local LARG = { etroit = 40, moyen = 50, large = 62 }
local HAUT = { etroit = 48, moyen = 55, large = 45 }
local PUBLIC = {
	Color3.fromHex("E63946"),
	Color3.fromHex("1E90FF"),
	Color3.fromHex("FFD93D"),
	Color3.new(1, 1, 1),
	Color3.fromHex("9B5CFF"),
	Color3.fromHex("FF7A1A"),
}

local function colorer(m, couleur)
	for _, p in m:GetDescendants() do
		if p:IsA("MeshPart") and p.Name == "Corps" then
			p.Color = couleur
		elseif p:IsA("MeshPart") and p.Name == "Corniche" then
			p.Color = couleur:Lerp(NUIT, 0.35)
		end
	end
end

local rang1 = Instance.new("Model")
rang1.Name = "Rang1"
for _, s in { -1, 1 } do
	-- façade (avant -Z du modèle) tournée vers le bac
	local rot = if s < 0 then CFrame.Angles(0, math.pi, 0) else CFrame.identity
	for i, im in IMM[s] do
		local sorte, sc = im[3], im[4]
		local cf = CFrame.new(im[2], 0, s * 65) * rot
		local m = poser(M["ville_immeuble_" .. sorte], rang1, im[1] .. (s < 0 and "Nord" or "Sud"), cf, sc)
		colorer(m, Color3.fromHex(COULEURS[s][i]))
		local L, H = LARG[sorte] * sc, HAUT[sorte] * sc
		collision(m, Vector3.new(L, H, 50 * sc), cf * CFrame.new(0, H / 2, 0))
		-- public en blocs sur le balcon (dessus du balcon à 12 × échelle, 26,6 × échelle devant le centre)
		local public = Instance.new("Model")
		public.Name = "Public"
		local largB = (LARG[sorte] - 6 - (sorte == "large" and 16 or 0)) * sc
		local xb = (sorte == "large" and 8 or 0) * sc -- balcon décalé par la tour (X inversé à l'import)
		local n = 0
		for x = -largB / 2 + 2.5, largB / 2 - 2.5, 4 do
			n += 1
			part(
				public,
				"Spectateur",
				Vector3.new(1.6, 3, 1.2),
				cf * CFrame.new(xb + x, 12 * sc + 1.5, -26.4 * sc),
				PUBLIC[(n + i) % #PUBLIC + 1],
				{ ombre = false }
			)
		end
		CS:AddTag(public, "Public")
		public:SetAttribute("Rang", math.floor((im[2] - 20) / 20) + 1) -- suite des rangs des tribunes (20 studs par rang)
		public.Parent = m
		-- enseigne sur un immeuble sur deux, accrochée à la façade, potence vers le bac
		if (i + (s > 0 and 1 or 0)) % 2 == 0 then
			local dir = -s -- vers le bac
			local pied = Vector3.new(im[2] + L * 0.2, 15, s * 40 + dir * 3.5)
			local e = poser(M.ville_enseigne, m, "Enseigne", CFrame.new(pied) * CFrame.Angles(0, math.rad(90 * dir), 0))
			local panneau = e:FindFirstChild("Panneau")
			if panneau then
				panneau.WorldPivot = CFrame.new(im[2] + L * 0.2, 19.8, s * 40 + dir * 3.5)
				anime(panneau, "Balancement", { Amplitude = 6, Vitesse = 0.4, AxeRotation = Vector3.zAxis })
				for _, p in panneau:GetChildren() do
					if p.Name == "Panneau_Turquoise" then
						p.Color = PUBLIC[(i % #PUBLIC) + 1]
					end
				end
			end
		end
	end
end
rang1.Parent = ville
task.wait()

-- Rang 2 : mêmes immeubles agrandis, couleurs éclaircies, sans collision
local rang2 = Instance.new("Model")
rang2.Name = "Rang2"
local R2 = { { 1380, "moyen", 1.6 }, { 1460, "large", 1.13 }, { 1582.5, "etroit", 1.875 }, { 1665, "moyen", 1.6 } }
for _, s in { -1, 1 } do
	local rot = if s < 0 then CFrame.Angles(0, math.pi, 0) else CFrame.identity
	for i, r in R2 do
		local m = poser(
			M["ville_immeuble_" .. r[2]],
			rang2,
			"R" .. i .. (s < 0 and "Nord" or "Sud"),
			CFrame.new(r[1], 0, s * (100 + 25 * r[3])) * rot,
			r[3]
		)
		colorer(m, Color3.fromHex(COULEURS[s][i + 1]):Lerp(Color3.new(1, 1, 1), 0.4))
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				p.CastShadow = false
			end
		end
	end
end
rang2.Parent = ville
task.wait()

-- Voitures : remplacent les blocs, même trajet (Navette le long de l'avant du modèle)
local route = ville.Route
for i, v in
	{
		{ 1510, 0, 1, "E63946", 0.08 },
		{ 1510, 7, 1, "FFD93D", 0.08 },
		{ 1530, 0, -1, "4ECDC4", 0.07 },
		{ 1530, 7, -1, "FF7A1A", 0.07 },
	}
do
	vider(route, "Voiture" .. i)
	local rot = if v[3] > 0 then CFrame.Angles(0, math.pi, 0) else CFrame.identity
	local car = poser(M.ville_voiture, route, "Voiture" .. i, CFrame.new(v[1], -14, v[2]) * rot)
	car:FindFirstChild("Caisse").Color = Color3.fromHex(v[4])
	anime(car, "Navette", { Vitesse = v[5], Amplitude = 195, AxeRotation = Vector3.new(0, 0, -1) })
end
task.wait()

-- Éoliennes : à la place des blocs, pied du mât au même endroit, rotor tourné vers le bac
local eol = collines:FindFirstChild("Eoliennes")
local eoliennes = Instance.new("Model")
eoliennes.Name = "Eoliennes"
if eol and eol:FindFirstChild("E1") and eol.E1:FindFirstChild("Mat") then
	for _, e in eol:GetChildren() do
		local mat = e.Mat
		local pied = Vector3.new(mat.Position.X, mat.Position.Y - 30, mat.Position.Z)
		local rot = if pied.Z < 0 then CFrame.Angles(0, math.pi, 0) else CFrame.identity
		local m = poser(M.collines_eolienne, eoliennes, e.Name, CFrame.new(pied) * rot)
		local rotor = m:FindFirstChild("Rotor")
		rotor.WorldPivot = m:GetPivot() * CFrame.new(0, 61, -3.85)
		anime(rotor, "Rotation", { Vitesse = 25, AxeRotation = Vector3.zAxis })
	end
	vider(collines, "Eoliennes")
	eoliennes.Parent = collines
end

-- Statues : six poses, tournées vers le joueur qui arrive (-X) et vers le bac ; la lueur des blocs est gardée
local POSES = { "appel", "vol", "reception", "sprint", "victoire", "salut" }
local ATTR = { "Appel", "Vol", "Reception", "Sprint", "Victoire", "Salut" }
local st = collines:FindFirstChild("Statues")
if st and st:FindFirstChild("S1") and st.S1:FindFirstChild("Corps") then
	local statues = Instance.new("Model")
	statues.Name = "Statues"
	local n = 0
	for _, x in { 1780, 1880, 1980 } do
		for _, s in { -1, 1 } do
			n += 1
			local ancienne = st:FindFirstChild("S" .. n)
			local rot = CFrame.Angles(0, math.rad(if s < 0 then 135 else 45), 0)
			local m = poser(M["collines_statue_" .. POSES[n]], statues, "S" .. n, CFrame.new(x, 0, s * 44) * rot)
			CS:AddTag(m, "StatueChampion")
			m:SetAttribute("Pose", ATTR[n])
			collision(m, Vector3.new(12, 6, 12), CFrame.new(x, 3, s * 44) * rot)
			local lueur = ancienne and ancienne:FindFirstChild("Lueur")
			if lueur then
				lueur.Parent = m
			end
		end
	end
	vider(collines, "Statues")
	statues.Parent = collines
end
task.wait()

-- Bannières : toile vers l'extérieur, faces vers ±X ; bleues au sud
local ban = collines:FindFirstChild("Bannieres")
if ban and ban:FindFirstChild("Banniere") and ban.Banniere:FindFirstChild("Mat") then
	local bannieres = Instance.new("Model")
	bannieres.Name = "Bannieres"
	for _, b in ban:GetChildren() do
		local mat = b.Mat.Position
		local s = if mat.Z < 0 then -1 else 1
		local pole = Vector3.new(mat.X, 0, mat.Z)
		local cf = CFrame.new(pole + Vector3.new(0, 0, s * 2)) * CFrame.Angles(0, math.rad(90 * s), 0)
		local m = poser(M.collines_banniere, bannieres, "Banniere", cf)
		local toile = m:FindFirstChild("Toile")
		if s > 0 then
			toile.Toile_Rouge.Color = Color3.fromHex("1E90FF")
		end
		toile.WorldPivot = CFrame.new(pole)
		anime(toile, "Balancement", { Amplitude = 10, Vitesse = 0.3, AxeRotation = Vector3.yAxis })
	end
	vider(collines, "Bannieres")
	bannieres.Parent = collines
end

-- Monument des 500 m : largeur en travers du bac, plaque face au joueur ------------------------------------------
local arches = paliers.Arches
local ancien = arches:FindFirstChild("Monument500")
if ancien and ancien:FindFirstChild("Pilier") then
	local MX = 2143
	local cf = CFrame.new(MX, -0.6, 0) * CFrame.Angles(0, math.rad(90), 0)
	local mon = poser(M.collines_monument, arches, "Monument500", cf)
	CS:AddTag(mon, "ArchePalier")
	mon:SetAttribute("Distance", 500)
	mon:SetAttribute("Monde", 1)
	for _, s in { -1, 1 } do
		collision(mon, Vector3.new(14, 72, 14), CFrame.new(MX, 36, s * 40))
	end
	collision(mon, Vector3.new(30, 2, 104), CFrame.new(MX, 0.4, 0))
	local plaque = part(mon, "Plaque", Vector3.new(15.4, 6.6, 36), cf * CFrame.new(0, 78.8, 0), nil, {
		transparence = 1,
	})
	plaque.CFrame = CFrame.new(MX, plaque.Position.Y, 0)
	texte(plaque, Enum.NormalId.Left, "500 m", NUIT)
	texte(plaque, Enum.NormalId.Right, "500 m", NUIT)
	for _, g in plaque:GetChildren() do
		g.PixelsPerStud = 12 -- à 25, TextScaled plafonne vers 4 studs : le texte paraissait minuscule
	end
	local etoile = mon:FindFirstChild("Etoile")
	etoile.WorldPivot = cf * CFrame.new(0, 99, 0)
	anime(etoile, "Rotation", { Vitesse = 20, AxeRotation = Vector3.zAxis })
	for _, l in ancien:GetChildren() do
		if CS:HasTag(l, "LanceurFeuArtifice") then
			l.Parent = mon
		end
	end
	ancien.Parent = range
	ancien.Name = "Monument500Blocs"
end

local n = 0
for _, racine in { ville, collines, arches.Monument500 } do
	for _, d in racine:GetDescendants() do
		if d:IsA("MeshPart") then
			n += 1
		end
	end
end
return n .. " MeshParts posées dans la ville, les collines et le monument"
