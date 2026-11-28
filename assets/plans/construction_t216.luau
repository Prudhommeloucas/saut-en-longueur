-- T-216 : voyage par paliers, seconde moitié, en blocs (plan validé le 2026-11-28, toile Claude Design
-- « Plan de la ville et des collines »). Construit Workspace.Mondes.Monde1.Paliers.Ville et .Collines, l'arche des
-- 400 m et le monument des 500 m (dans Paliers.Arches). Relançable (reconstruit ce qu'il a construit).
-- Ce qu'il remplace est rangé dans ServerStorage.Modeles.BlocsT216 : arbres de ArbresPiste au-delà de X 1320, Parts
-- d'herbe de Decor.Sol coupées pour la tranchée de la route (remplacées par des morceaux nommés « …_T216 »).
-- Repère : X le long du bac (1 m = 4 studs, 300 m = X 1320, 500 m = X 2120), Z sur le côté (nord = Z négatif),
-- sable à Z ±20, murs invisibles à Z ±21, dessus du sable Y = 0, dessus de l'herbe Y = -0,2.
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")

local monde = workspace.Mondes.Monde1
local OR = Color3.fromHex("F2C230")
local ORANGE = Color3.fromHex("FF7A1A")
local BLEU = Color3.fromHex("1E90FF")
local ROUGE = Color3.fromHex("E63946")
local NUIT = Color3.fromHex("16213E")
local BLANC = Color3.new(1, 1, 1)
local DALLE = Color3.fromHex("D9DAE3")
local TROTTOIR = Color3.fromHex("B9BBC7")
local ASPHALTE = Color3.fromHex("5B6070")
local LOIN = Color3.fromHex("9AA3C2")
local FENETRE = Color3.fromHex("2E4A7A")
local COLLINE = Color3.fromHex("7DBA4F")
local BORD = Color3.fromHex("5E9E3A")

-- Route en tranchée : X de 1500 à 1540, fond à Y -14, fermée par deux tunnels à Z ±195..215
local ROUTE_X0, ROUTE_X1, ROUTE_Y, ROUTE_Z = 1500, 1540, -14, 215

local function bloc(parent, nom, taille, cf, couleur, opts)
	opts = opts or {}
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = taille
	p.CFrame = cf
	p.Color = couleur
	p.Material = opts.matiere or Enum.Material.SmoothPlastic
	p.Shape = opts.forme or Enum.PartType.Block
	p.Anchored = true
	p.CanCollide = opts.collision == true
	p.CanTouch = false
	p.CanQuery = opts.collision == true
	p.CastShadow = opts.ombre ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function modele(parent, nom)
	local m = Instance.new("Model")
	m.Name = nom
	m.Parent = parent
	return m
end

local function anime(objet, type_, attrs)
	CS:AddTag(objet, "DecorAnime")
	objet:SetAttribute("Type", type_)
	for k, v in attrs do
		objet:SetAttribute(k, v)
	end
end

local function texte(part, face, contenu, couleur)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 25
	sg.LightInfluence = 0
	sg.Parent = part
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = couleur
	t.Text = contenu
	t.Parent = sg
end

-- Boule de colline : rayon r, sommet à la hauteur h au-dessus du sol
local function colline(parent, nom, x, z, r, h, couleur)
	return bloc(
		parent,
		nom,
		Vector3.one * r * 2,
		CFrame.new(x, h - r - 0.2, z),
		couleur,
		{ forme = Enum.PartType.Ball }
	)
end

local function surface(c, x, z)
	local d2 = (x - c[1]) ^ 2 + (z - c[2]) ^ 2
	return c[4] - c[3] - 0.2 + math.sqrt(math.max(c[3] ^ 2 - d2, 0))
end

-- Rangement ----------------------------------------------------------------------
local modeles = SS:FindFirstChild("Modeles") or Instance.new("Folder")
modeles.Name = "Modeles"
modeles.Parent = SS
local range = modeles:FindFirstChild("BlocsT216") or Instance.new("Folder")
range.Name = "BlocsT216"
range.Parent = modeles
local arbresPiste = monde.Decor:FindFirstChild("ArbresPiste")
if arbresPiste then
	for _, p in arbresPiste:GetChildren() do
		local pos = if p:IsA("Model") then p:GetPivot().Position elseif p:IsA("BasePart") then p.Position else nil
		if pos and pos.X > 1320 then
			p.Parent = range
		end
	end
end

-- Coupe de l'herbe pour la tranchée : chaque Part droite de Decor.Sol qui traverse X 1500..1540 est rangée et
-- remplacée par ses morceaux à l'ouest, à l'est, et au-delà des tunnels (|Z| > 215)
local coupees = 0
for _, p in monde.Decor.Sol:GetDescendants() do
	if p:IsA("BasePart") and not p.Name:find("_T216") and p.CFrame.Rotation:FuzzyEq(CFrame.identity, 1e-3) then
		local c, s = p.Position, p.Size
		local x0, x1, z0, z1 = c.X - s.X / 2, c.X + s.X / 2, c.Z - s.Z / 2, c.Z + s.Z / 2
		if x0 < ROUTE_X0 and x1 > ROUTE_X1 and z0 < ROUTE_Z and z1 > -ROUTE_Z then
			local function morceau(suffixe, ax0, ax1, az0, az1)
				if ax1 - ax0 > 0.05 and az1 - az0 > 0.05 then
					local m = p:Clone()
					m.Name = p.Name .. "_" .. suffixe .. "_T216"
					m.Size = Vector3.new(ax1 - ax0, s.Y, az1 - az0)
					m.CFrame = CFrame.new((ax0 + ax1) / 2, c.Y, (az0 + az1) / 2)
					m.Parent = p.Parent
				end
			end
			morceau("Ouest", x0, ROUTE_X0, z0, z1)
			morceau("Est", ROUTE_X1, x1, z0, z1)
			morceau("Nord", ROUTE_X0, ROUTE_X1, z0, math.max(z0, -ROUTE_Z))
			morceau("Sud", ROUTE_X0, ROUTE_X1, math.min(z1, ROUTE_Z), z1)
			p.Parent = range
			coupees += 1
		end
	end
end

local paliers = monde:FindFirstChild("Paliers") or Instance.new("Folder")
paliers.Name = "Paliers"
paliers.Parent = monde
for _, nom in { "Ville", "Collines" } do
	local ancien = paliers:FindFirstChild(nom)
	if ancien then
		ancien:Destroy()
	end
end
local arches = paliers:FindFirstChild("Arches") or Instance.new("Folder")
arches.Name = "Arches"
arches.Parent = paliers
for _, nom in { "Arche400", "Monument500" } do
	local ancien = arches:FindFirstChild(nom)
	if ancien then
		ancien:Destroy()
	end
end
task.wait()

-- Arche des 400 m : copie de l'arche des 300 m (vrai modèle de T-215), distance et texte changés ---------------------
local modeleArche = arches:FindFirstChild("Arche300")
if modeleArche then
	local a = modeleArche:Clone()
	a.Name = "Arche400"
	a:PivotTo(modeleArche:GetPivot() + Vector3.new(400, 0, 0))
	a:SetAttribute("Distance", 400)
	for _, d in a:GetDescendants() do
		if d:IsA("TextLabel") then
			d.Text = d.Text:gsub("300", "400")
		elseif CS:HasTag(d, "LanceurFeuArtifice") then
			d:SetAttribute("Palier", 3)
		end
	end
	a.Parent = arches
end

-- Ville (300 à 400 m) -------------------------------------------------------------
local ville = Instance.new("Model")
ville.Name = "Ville"
ville.ModelStreamingMode = Enum.ModelStreamingMode.Default

-- Sol : dalles et trottoirs de part et d'autre de la route, des deux côtés du bac
local sol = modele(ville, "Sol")
for _, s in { -1, 1 } do
	for _, r in { { 1320, ROUTE_X0 }, { ROUTE_X1, 1720 } } do
		local lx, cx = r[2] - r[1], (r[1] + r[2]) / 2
		bloc(
			sol,
			"Trottoir",
			Vector3.new(lx, 0.6, 13.5),
			CFrame.new(cx, 0.1, s * 27.25),
			TROTTOIR,
			{ collision = true }
		)
		bloc(sol, "Dalles", Vector3.new(lx, 0.4, 198), CFrame.new(cx, -0.15, s * 133), DALLE, { collision = true })
	end
end

-- Route en tranchée, murs, pont du bac, tunnels aux deux bouts
local route = modele(ville, "Route")
local profondeur = -ROUTE_Y
local rx = (ROUTE_X0 + ROUTE_X1) / 2
bloc(
	route,
	"Chaussee",
	Vector3.new(ROUTE_X1 - ROUTE_X0, 1, ROUTE_Z * 2),
	CFrame.new(rx, ROUTE_Y - 0.5, 0),
	ASPHALTE,
	{ collision = true }
)
for z = -ROUTE_Z + 8, ROUTE_Z - 8, 16 do
	bloc(route, "Ligne", Vector3.new(0.4, 0.1, 7), CFrame.new(rx, ROUTE_Y + 0.05, z), BLANC, { ombre = false })
end
for _, x in { ROUTE_X0 + 0.5, ROUTE_X1 - 0.5 } do -- dans la tranchée : face à face avec l'herbe coupée, ça scintille
	bloc(
		route,
		"Mur",
		Vector3.new(1, profondeur, ROUTE_Z * 2),
		CFrame.new(x, ROUTE_Y / 2, 0),
		TROTTOIR,
		{ collision = true }
	)
end
local pont = modele(route, "Pont")
bloc(pont, "Tablier", Vector3.new(ROUTE_X1 - ROUTE_X0 + 4, 3, 44), CFrame.new(rx, -2.2, 0), BLANC, { collision = true })
for _, s in { -1, 1 } do
	-- trottoir du pont : il porte le poteau des 350 m (Z -24) et le drapeau du vent de X 1518 (Z 25)
	bloc(
		pont,
		"Trottoir",
		Vector3.new(ROUTE_X1 - ROUTE_X0 + 8, 3.4, 6),
		CFrame.new(rx, -1.3, s * 23.5),
		TROTTOIR,
		{ collision = true }
	)
	bloc(pont, "Rambarde", Vector3.new(ROUTE_X1 - ROUTE_X0 + 8, 3, 1), CFrame.new(rx, 1.9, s * 27), BLANC)
end
for _, s in { -1, 1 } do
	local t = modele(route, "Tunnel")
	bloc(
		t,
		"Bloc",
		Vector3.new(56, 30, 20),
		CFrame.new(rx, ROUTE_Y + 15, s * (ROUTE_Z - 10)),
		LOIN,
		{ collision = true }
	)
	bloc(t, "Bouche", Vector3.new(32, 11, 0.4), CFrame.new(rx, ROUTE_Y + 5.5, s * (ROUTE_Z - 20.3)), NUIT)
end
-- Voitures : deux files, sens opposés ; elles entrent et sortent par les tunnels (DecorAnime « Navette »)
for i, v in
	{
		{ 1510, 0, 1, ROUGE, 0.08 },
		{ 1510, 7, 1, Color3.fromHex("FFD93D"), 0.08 },
		{ 1530, 0, -1, Color3.fromHex("4ECDC4"), 0.07 },
		{ 1530, 7, -1, ORANGE, 0.07 },
	}
do
	local car = modele(route, "Voiture" .. i)
	local x, z, y = v[1], v[2], ROUTE_Y
	bloc(car, "Caisse", Vector3.new(5, 2.6, 10), CFrame.new(x, y + 2.5, z), v[4])
	bloc(car, "Cabine", Vector3.new(4.4, 2.2, 5.5), CFrame.new(x, y + 4.9, z - v[3] * 0.8), Color3.fromHex("CDEBFF"))
	for _, dx in { -2.6, 2.6 } do
		for _, dz in { -3, 3 } do
			bloc(car, "Roue", Vector3.new(0.8, 2.2, 2.2), CFrame.new(x + dx, y + 1.1, z + dz), NUIT, {
				forme = Enum.PartType.Cylinder,
			})
		end
	end
	car.WorldPivot = CFrame.new(x, y, z)
	anime(car, "Navette", { Vitesse = v[5], Amplitude = ROUTE_Z - 20, AxeRotation = Vector3.new(0, 0, v[3]) })
end
ville.Parent = paliers
task.wait()

-- Immeubles du rang 1 : façade côté bac à |Z| = 40, bandes de fenêtres, un balcon avec du public
local rang1 = modele(ville, "Rang1")
local PUBLIC = { ROUGE, BLEU, Color3.fromHex("FFD93D"), BLANC, Color3.fromHex("9B5CFF"), ORANGE }
local immeubles = {
	{ "I1", 1330, 1370 },
	{ "I2", 1375, 1425 },
	{ "I3", 1430, 1492 },
	{ "I4", 1548, 1590 },
	{ "I5", 1595, 1640 },
	{ "I6", 1645, 1700 },
}
local couleurs = {
	[-1] = { "F4A259", "5DA9E9", "F7D154", "F28482", "84C77E", "B392F0" },
	[1] = { "84C77E", "F28482", "B392F0", "F7D154", "5DA9E9", "F4A259" },
}
local hauteurs = { [-1] = { 48, 42, 58, 44, 52, 46 }, [1] = { 40, 55, 45, 50, 60, 42 } }
for _, s in { -1, 1 } do
	for i, im in immeubles do
		local m = modele(rang1, im[1] .. (s < 0 and "Nord" or "Sud"))
		local x0, x1, h = im[2], im[3], hauteurs[s][i]
		local w, cx = x1 - x0, (x0 + x1) / 2
		local couleur = Color3.fromHex(couleurs[s][i])
		local facade = s * 40 -- face tournée vers le bac
		bloc(m, "Corps", Vector3.new(w, h, 50), CFrame.new(cx, h / 2, s * 65), couleur, { collision = true })
		bloc(m, "Toit", Vector3.new(w + 2, 2, 52), CFrame.new(cx, h + 1, s * 65), couleur:Lerp(NUIT, 0.35))
		for y = 8, h - 6, 10 do
			bloc(m, "Fenetres", Vector3.new(w - 6, 3.5, 0.4), CFrame.new(cx, y, facade - s * 0.1), FENETRE)
		end
		local balcon = modele(m, "Balcon")
		bloc(balcon, "Dalle", Vector3.new(w - 6, 0.6, 3), CFrame.new(cx, 12, facade - s * 1.5), BLANC)
		bloc(balcon, "GardeCorps", Vector3.new(w - 6, 1.6, 0.3), CFrame.new(cx, 13.1, facade - s * 2.9), BLANC)
		local public = modele(balcon, "Public")
		CS:AddTag(public, "Public")
		local n = 0
		for x = x0 + 5, x1 - 5, 5 do
			n += 1
			bloc(
				public,
				"Spectateur",
				Vector3.new(1.6, 3, 1.2),
				CFrame.new(x, 13.8, facade - s * 1.6),
				PUBLIC[(n + i) % #PUBLIC + 1],
				{ ombre = false }
			)
		end
		-- Enseigne qui se balance, accrochée au-dessus du trottoir, tournée vers le bac
		if (i + (s > 0 and 1 or 0)) % 2 == 0 then
			local e = modele(m, "Enseigne")
			bloc(e, "Potence", Vector3.new(0.4, 0.4, 6), CFrame.new(cx, 19, facade - s * 3), NUIT)
			bloc(e, "Panneau", Vector3.new(0.4, 4, 5), CFrame.new(cx, 16.5, facade - s * 4), PUBLIC[i])
			e.WorldPivot = CFrame.new(cx, 18.8, facade - s * 4)
			anime(e, "Balancement", { Amplitude = 6, Vitesse = 0.4, AxeRotation = Vector3.zAxis })
		end
	end
end
-- Linge tendu entre deux immeubles voisins
for _, l in { { 1372.5, -1 }, { 1427.5, -1 }, { 1592.5, 1 }, { 1642.5, 1 } } do
	local m = modele(rang1, "Linge")
	local x, s = l[1], l[2]
	bloc(m, "Corde", Vector3.new(6, 0.12, 0.12), CFrame.new(x, 24, s * 48), BLANC, { ombre = false })
	for k, dx in { -1.6, 0.2, 1.8 } do
		bloc(m, "Habit", Vector3.new(1.4, 1.8, 0.1), CFrame.new(x + dx, 23, s * 48), PUBLIC[k + 1], { ombre = false })
	end
	m.WorldPivot = CFrame.new(x, 24, s * 48)
	anime(m, "Balancement", { Amplitude = 10, Vitesse = 0.35, AxeRotation = Vector3.xAxis })
end
task.wait()

-- Rang 2 (plus haut, plus clair, sans collision) et silhouettes lointaines
local rang2 = modele(ville, "Rang2")
local hauteurs2 = { [-1] = { 70, 85, 80, 90 }, [1] = { 80, 90, 70, 85 } }
for _, s in { -1, 1 } do
	for i, r in { { 1340, 1420 }, { 1425, 1495 }, { 1545, 1620 }, { 1625, 1705 } } do
		local h = hauteurs2[s][i]
		local w, cx = r[2] - r[1], (r[1] + r[2]) / 2
		local couleur = Color3.fromHex(couleurs[s][i + 1]):Lerp(BLANC, 0.45)
		local m = modele(rang2, "R" .. i .. (s < 0 and "Nord" or "Sud"))
		bloc(m, "Corps", Vector3.new(w, h, 60), CFrame.new(cx, h / 2, s * 140), couleur)
		bloc(m, "Toit", Vector3.new(w + 2, 2, 62), CFrame.new(cx, h + 1, s * 140), couleur:Lerp(NUIT, 0.3))
		for y = 10, h - 8, 12 do
			bloc(m, "Fenetres", Vector3.new(w - 8, 4, 0.4), CFrame.new(cx, y, s * 109.9), FENETRE:Lerp(BLANC, 0.3))
		end
	end
end
local loin = modele(ville, "Silhouettes")
for _, s in { -1, 1 } do
	for k, x in { 1345, 1395, 1445, 1495, 1545, 1595, 1645, 1695 } do
		local h = 30 + ((k * 7) % 3) * 10
		bloc(loin, "Silhouette", Vector3.new(46, h, 4), CFrame.new(x, h / 2, s * 213), LOIN, { ombre = false })
	end
end
task.wait()

-- Collines des champions (400 à 500 m) ---------------------------------------------
local collines = Instance.new("Model")
collines.Name = "Collines"
collines.ModelStreamingMode = Enum.ModelStreamingMode.Default
-- Herbe : Decor.Sol s'arrête à Z ±150 et à X 2200 ; on la prolonge jusqu'à Z ±270 et X 2400 (pas sur la tranchée)
local herbe = modele(collines, "Herbe")
local HERBE = Color3.fromHex("6FAE45")
for _, s in { -1, 1 } do
	for _, r in { { 1320, ROUTE_X0, 150 }, { ROUTE_X1, 2400, 150 }, { ROUTE_X0, ROUTE_X1, ROUTE_Z } } do
		local z0 = r[3]
		bloc(
			herbe,
			"Herbe",
			Vector3.new(r[2] - r[1], 2, 270 - z0),
			CFrame.new((r[1] + r[2]) / 2, -1.2, s * (z0 + 270) / 2),
			HERBE,
			{ collision = true, matiere = Enum.Material.Grass }
		)
	end
end
bloc(
	herbe,
	"Herbe",
	Vector3.new(200, 2, 300),
	CFrame.new(2300, -1.2, 0),
	HERBE,
	{ collision = true, matiere = Enum.Material.Grass }
)
local buttes = modele(collines, "Buttes")
-- { X, Z, rayon, hauteur }
local BUTTES = {
	{ 1800, -150, 70, 40 },
	{ 1950, -170, 80, 55 },
	{ 2060, -130, 60, 35 },
	{ 1830, 160, 75, 40 },
	{ 1990, 175, 80, 55 },
	{ 2070, 140, 55, 35 },
}
for _, b in BUTTES do
	colline(buttes, "Colline", b[1], b[2], b[3], b[4], COLLINE)
end
-- Collines de bord : sur les côtés de X 1380 à 2180, puis derrière le monument
local bord = modele(collines, "Bord")
for x = 1380, 2180, 60 do
	for _, s in { -1, 1 } do
		local r = 50 + (x % 120 == 0 and 12 or 0)
		colline(bord, "Colline", x, s * (250 + r * 0.3), r, 55 + (x % 180 == 0 and 15 or 0), BORD)
	end
end
for z = -240, 240, 80 do
	for k, x in { 2250, 2340 } do
		local r = 75 + ((z / 80 + k) % 2) * 10
		colline(bord, "Colline", x, z, r, 70 + ((z / 80 + k) % 2) * 20, BORD)
	end
end
-- Second rang plus haut aux coins et au fond : depuis 60 studs au-dessus du bac, l'horizon passait entre les collines
for x = 2120, 2420, 60 do
	for _, s in { -1, 1 } do
		colline(bord, "Colline", x, s * 300, 75, 90, BORD)
	end
end
for z = -260, 260, 65 do
	colline(bord, "Colline", 2430, z, 85, 100, BORD)
end

-- Éoliennes sur les crêtes : rotor tourné vers le bac, qui tourne lentement
local eoliennes = modele(collines, "Eoliennes")
for i, e in { { 1800, -160, 1 }, { 1950, -185, 2 }, { 2060, -140, 3 }, { 1830, 170, 4 }, { 1990, 190, 5 } } do
	local m = modele(eoliennes, "E" .. i)
	local x, z = e[1], e[2]
	local y0 = surface(BUTTES[e[3]], x, z) - 1 -- pied du mât un peu enfoncé dans sa butte
	local s = if z < 0 then 1 else -1 -- vers le bac
	bloc(m, "Mat", Vector3.new(60, 3, 3), CFrame.new(x, y0 + 30, z) * CFrame.Angles(0, 0, math.rad(90)), BLANC, {
		forme = Enum.PartType.Cylinder,
	})
	bloc(m, "Nacelle", Vector3.new(4, 4, 8), CFrame.new(x, y0 + 61, z), BLANC)
	local rotor = modele(m, "Rotor")
	local centre = CFrame.new(x, y0 + 61, z + s * 4.5)
	bloc(rotor, "Moyeu", Vector3.one * 3, centre, OR, { forme = Enum.PartType.Ball })
	for k = 0, 2 do
		local angle = k * math.pi * 2 / 3
		local pale = centre * CFrame.Angles(0, 0, angle) * CFrame.new(0, 9.5, 0)
		bloc(rotor, "Pale", Vector3.new(2.2, 17, 0.5), pale, BLANC)
		bloc(rotor, "Pointe", Vector3.new(2.2, 2, 0.55), pale * CFrame.new(0, 8, 0), OR)
	end
	rotor.WorldPivot = centre
	anime(rotor, "Rotation", { Vitesse = 25, AxeRotation = Vector3.zAxis })
end
collines.Parent = paliers
task.wait()

-- Statues des champions : socle, statue dorée tournée vers le bac, lueur qui pulse
local statues = modele(collines, "Statues")
local POSES = { "Appel", "Vol", "Reception", "Sprint", "Victoire", "Salut" }
local n = 0
for _, x in { 1780, 1880, 1980 } do
	for _, s in { -1, 1 } do
		n += 1
		local m = modele(statues, "S" .. n)
		local z = s * 44
		bloc(m, "Socle", Vector3.new(12, 6, 12), CFrame.new(x, 3, z), BLANC, { collision = true })
		bloc(m, "Bande", Vector3.new(12.2, 1, 12.2), CFrame.new(x, 5.6, z), OR)
		bloc(m, "Corps", Vector3.new(4, 9, 3), CFrame.new(x, 10.5, z), OR, { matiere = Enum.Material.Metal })
		bloc(m, "Tete", Vector3.one * 3, CFrame.new(x, 16.6, z), OR, {
			forme = Enum.PartType.Ball,
			matiere = Enum.Material.Metal,
		})
		local lueur = bloc(
			m,
			"Lueur",
			Vector3.new(0.3, 15, 15),
			CFrame.new(x, 0.1, z) * CFrame.Angles(0, 0, math.rad(90)),
			Color3.fromHex("FFE58A"),
			{ forme = Enum.PartType.Cylinder, matiere = Enum.Material.Neon, ombre = false }
		)
		lueur.Transparency = 0.4
		anime(lueur, "Pulsation", { Amplitude = 0.06, Vitesse = 0.5 })
		CS:AddTag(m, "StatueChampion")
		m:SetAttribute("Pose", POSES[n])
	end
end

-- Bannières : rouge Puissance au nord, bleu Vitesse au sud, tous les 40 studs
local bannieres = modele(collines, "Bannieres")
for x = 1740, 2100, 40 do
	for _, s in { -1, 1 } do
		local m = modele(bannieres, "Banniere")
		local z = s * 32 -- les drapeaux du vent sont à Z 25
		bloc(m, "Mat", Vector3.new(0.8, 18, 0.8), CFrame.new(x, 9, z), BLANC)
		bloc(m, "Pointe", Vector3.one * 1.4, CFrame.new(x, 18.6, z), OR, { forme = Enum.PartType.Ball })
		bloc(m, "Toile", Vector3.new(0.3, 8, 3.5), CFrame.new(x, 13, z + s * 2.2), if s < 0 then ROUGE else BLEU)
		m.WorldPivot = CFrame.new(x, 9, z)
		anime(m, "Balancement", { Amplitude = 10, Vitesse = 0.3, AxeRotation = Vector3.yAxis })
	end
end
task.wait()

-- Monument des 500 m : il enjambe la fin du bac et sert d'arche du dernier palier ----------------------------------
local mon = Instance.new("Model")
mon.Name = "Monument500"
local MX = 2143
bloc(mon, "Socle", Vector3.new(54, 2, 104), CFrame.new(MX, -0.8, 0), BLANC, { collision = true })
for _, s in { -1, 1 } do
	bloc(mon, "Pilier", Vector3.new(14, 80, 14), CFrame.new(MX, 40, s * 40), OR, { collision = true })
	bloc(mon, "Chapiteau", Vector3.new(16, 3, 16), CFrame.new(MX, 81.5, s * 40), BLANC)
	for _, dx in { -13, 22 } do
		local lanceur = bloc(mon, "Lanceur", Vector3.new(2, 3, 2), CFrame.new(MX + dx, 1.5, s * 52), NUIT)
		CS:AddTag(lanceur, "LanceurFeuArtifice")
		lanceur:SetAttribute("Palier", 4)
	end
end
bloc(mon, "Poutre", Vector3.new(14, 12, 94), CFrame.new(MX, 79, 0), OR)
local plaque = bloc(mon, "Plaque", Vector3.new(14.4, 8, 40), CFrame.new(MX, 79, 0), BLANC)
texte(plaque, Enum.NormalId.Left, "500 m", NUIT)
texte(plaque, Enum.NormalId.Right, "500 m", NUIT)
local etoile = modele(mon, "Etoile")
local ce = CFrame.new(MX, 96, 0)
for k = 0, 4 do
	bloc(
		etoile,
		"Branche",
		Vector3.new(2, 9, 3),
		ce * CFrame.Angles(k * math.pi * 2 / 5, 0, 0) * CFrame.new(0, 4, 0),
		Color3.fromHex("FFE58A"),
		{ matiere = Enum.Material.Neon }
	)
end
bloc(etoile, "Coeur", Vector3.one * 5, ce, Color3.fromHex("FFF4B0"), {
	forme = Enum.PartType.Ball,
	matiere = Enum.Material.Neon,
})
etoile.WorldPivot = ce
anime(etoile, "Rotation", { Vitesse = 20, AxeRotation = Vector3.xAxis })
CS:AddTag(mon, "ArchePalier")
mon:SetAttribute("Distance", 500)
mon:SetAttribute("Monde", 1)
mon.Parent = arches

local nombre = 0
for _, racine in { paliers.Ville, paliers.Collines, mon } do
	for _, d in racine:GetDescendants() do
		if d:IsA("BasePart") then
			nombre += 1
		end
	end
end
return string.format(
	"%d Parts construites ; arche 400 : %s ; herbe coupée : %d Part(s) ; %d objet(s) dans BlocsT216",
	nombre,
	modeleArche and "copiée" or "MANQUANTE (Arche300 introuvable)",
	coupees,
	#range:GetChildren()
)
