--!nocheck
-- Spawn plus vivant (H-053, 2026-12-28, P2, idée de Mathieu) : fontaine contre le mur est (au nord de l'aire de saut),
-- papillons, lanternes, touffes d'herbe qui bougent, nuages qui tournent lentement au-dessus des murs.
-- L'allée devant les enclos (x 120 à 137), les stands, les classements et l'aire de saut restent libres.
-- Tout bouge par le tag DecorAnime (Controleurs/DecorAnime, Config/Decor). Seule la fontaine a une collision (un bloc).
--
-- Après 00_outils.luau, dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace
-- Workspace.Map.Spawn.DecorVivant, et rien d'autre.
local D = _G.Decor
assert(D, "Lancer d'abord decor/00_outils.luau")
local CollectionService = game:GetService("CollectionService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local spawn_ = workspace.Map.Spawn
local r = Random.new(5312)
local SOL = 22
local LISSE, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon

local dossier = Instance.new("Folder")
dossier.Name = "DecorVivant"

local function animer(objet, typ, attributs)
	for nom, v in attributs or {} do
		objet:SetAttribute(nom, v)
	end
	objet:SetAttribute("Type", typ)
	CollectionService:AddTag(objet, "DecorAnime")
end
local function ranger(m, cf)
	D.finir(m)
	m:PivotTo(cf)
	m.Parent = dossier
	return m
end

-- Fontaine : bassin octogonal, colonne, vasque, gouttes qui sautent de la vasque au bassin, un poisson
local F = CFrame.new(142.5, SOL, 1091)
local PIERRE, EAU = "#9aa3b0", "#4fc3f7"
local f = D.modele("Fontaine")
D.cube(f, 13, 0.6, 13, 0, 0, 0, D.nuance(PIERRE, -0.2))
D.cube(f, 10.4, 0.5, 10.4, 0, 1, 0, EAU, { mat = LISSE, transp = 0.2, ombre = false })
for i = 0, 3 do
	local a = i * 90
	local d, e = D.dir(a, 0), D.dir(a + 45, 0)
	D.cube(f, 1.2, 2, 8, d.X * 5.6, 0, d.Z * 5.6, PIERRE, { rot = { 0, -a, 0 } })
	D.cube(f, 1.2, 2, 4.4, e.X * 5.5, 0, e.Z * 5.5, D.nuance(PIERRE, 0.12), { rot = { 0, -a - 45, 0 } })
end
D.cube(f, 2, 5.5, 2, 0, 0.6, 0, PIERRE)
D.cube(f, 5, 0.9, 5, 0, 6, 0, D.nuance(PIERRE, 0.12))
D.cube(f, 4, 0.3, 4, 0, 6.8, 0, EAU, { mat = LISSE, transp = 0.1, ombre = false })
D.cube(f, 1.2, 1.8, 1.2, 0, 6.9, 0, D.nuance(PIERRE, -0.1))
D.cube(f, 0.8, 1.2, 0.8, 0, 8.6, 0, "#c8f0ff", { mat = LISSE, transp = 0.2, ombre = false })
for i = 0, 3 do
	local d = D.dir(i * 90, 0)
	D.cube(f, 0.9, 5.2, 0.9, d.X * 2.6, 1.4, d.Z * 2.6, "#c8f0ff", { mat = LISSE, transp = 0.35, ombre = false })
	D.cube(f, 1.8, 0.4, 1.8, d.X * 2.6, 1.4, d.Z * 2.6, "#ffffff", { mat = LISSE, transp = 0.2, ombre = false })
end
ranger(f, F)
local mur = D.bloc(
	f,
	Vector3.new(12, 2.4, 12),
	F * CFrame.new(0, 1.2, 0),
	"#ffffff",
	{ nom = "Collision", transp = 1, ombre = false }
)
mur.CanCollide = true
for i = 1, 8 do
	local g = D.bloc(
		f,
		Vector3.new(0.55, 0.55, 0.55),
		F * CFrame.new(0, 7.8, 0) * CFrame.Angles(0, math.rad(i * 45), 0),
		"#e8faff",
		{ nom = "Goutte", mat = LISSE, transp = 0.1, ombre = false }
	)
	-- retombe plus bas que son départ : la goutte finit dans la vasque, le filet la prolonge
	animer(g, "Saut", { Periode = 1.6, Duree = 0.9, Hauteur = 2.4, Amplitude = 2.6, Phase = i / 8 })
end
local poisson = D.modele("Poisson")
D.cube(poisson, 0.7, 1, 1.8, 0, -0.5, 0, "#ff8a1a")
D.cube(poisson, 0.3, 1.1, 0.7, 0, -0.55, 1.1, "#ffd23a")
D.cube(poisson, 0.8, 0.25, 0.25, 0, 0, -0.6, "#1b1b2f")
D.finir(poisson)
poisson:PivotTo(F * CFrame.new(-3.8, 0.7, 3) * CFrame.Angles(0, 0, 0))
poisson.Parent = f
animer(poisson, "Saut", { Periode = 6, Duree = 1.1, Hauteur = 4, Amplitude = 6 })

-- Lanternes : poteau, bras, cage et lumière en Neon (pas de vraie lumière : gratuit pour les téléphones)
local function lanterne(x, z, versX, versZ)
	local m = D.modele("Lanterne")
	local BOIS = "#6b4226"
	D.cube(m, 1.6, 0.8, 1.6, 0, 0, 0, "#8d939c")
	D.cube(m, 0.7, 9, 0.7, 0, 0.8, 0, BOIS)
	D.cube(m, 0.5, 0.5, 2.8, 0, 9, -1, D.nuance(BOIS, -0.15))
	local l = D.modele("Lampe")
	D.cube(l, 0.2, 0.7, 0.2, 0, -0.7, 0, "#2b2b33", { ombre = false })
	D.cube(l, 1.7, 0.4, 1.7, 0, -1.1, 0, "#2b2b33", { ombre = false })
	D.cube(l, 1.2, 1.3, 1.2, 0, -2.4, 0, "#ffd66b", { mat = NEON, ombre = false })
	D.cube(l, 1.5, 0.3, 1.5, 0, -2.7, 0, "#2b2b33", { ombre = false })
	D.finir(l)
	l:PivotTo(CFrame.new(0, 9.1, -2))
	l.Parent = m
	ranger(m, CFrame.lookAt(Vector3.new(x, SOL, z), Vector3.new(x + versX, SOL, z + versZ)))
	animer(l, "Balancement", { Vitesse = 0.3, Amplitude = 7 })
end
lanterne(147.5, 1105, -1, 0)
lanterne(147.5, 1195, -1, 0)
lanterne(147.5, 1078, -1, 0)
lanterne(124, 1003, 0, 1)
lanterne(124, 1297, 0, -1)
for _, z in { 1061.5, 1120.5, 1179.5, 1238.5 } do -- entre deux enclos, contre le mur ouest
	lanterne(33, z, 1, 0)
end

-- Herbe : touffes de trois brins, contre les murs et autour de la fontaine
local function touffe(x, z)
	local m = D.modele("Herbe")
	for i = 1, 3 do
		local h = D.entre(r, 1.3, 2.4)
		D.cube(
			m,
			0.4,
			h,
			0.4,
			(i - 2) * 0.55,
			0,
			D.entre(r, -0.4, 0.4),
			D.varie(r, "#3fbf3f", 0.18),
			{ ombre = false, rot = { 0, 0, (2 - i) * 12 } }
		)
	end
	if r:NextNumber() < 0.4 then
		D.cube(
			m,
			0.8,
			0.8,
			0.8,
			0,
			1.9,
			0,
			D.choix(r, { "#ffe14a", "#ffffff", "#ff8ad0", "#7fb8ff" }),
			{ ombre = false }
		)
	end
	ranger(m, CFrame.new(x, SOL, z) * CFrame.Angles(0, r:NextNumber(0, 6), 0))
	animer(m, "Balancement", { Vitesse = 0.45, Amplitude = 9 })
end
for _, z in { 1083, 1086, 1098, 1101, 1199, 1203, 1228, 1232 } do
	touffe(D.entre(r, 148, 149), z)
end
for i = 0, 6 do
	touffe(44 + i * 13, 1001.6)
	touffe(44 + i * 13, 1298.4)
end
for i = 0, 8 do
	touffe(31.5, 1018 + i * 33)
end

-- Papillons : près de la fontaine, des fleurs et des lanternes
local function papillon(x, y, z, couleur, rayon)
	local m = D.modele("Papillon")
	local corps = D.bloc(m, Vector3.new(0.25, 0.25, 1), CFrame.new(), "#2b2b33", { nom = "Corps", ombre = false })
	m.PrimaryPart = corps
	D.bloc(
		m,
		Vector3.new(1.1, 0.12, 1.2),
		CFrame.new(-0.55, 0, 0),
		couleur,
		{ nom = "AileG", mat = LISSE, ombre = false }
	)
	D.bloc(
		m,
		Vector3.new(1.1, 0.12, 1.2),
		CFrame.new(0.55, 0, 0),
		couleur,
		{ nom = "AileD", mat = LISSE, ombre = false }
	)
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	ranger(m, CFrame.new(x, y, z))
	animer(m, "Papillon", { Amplitude = rayon, Vitesse = D.entre(r, 0.09, 0.15) })
end
papillon(140, SOL + 6, 1100, "#ff8ad0", 4)
papillon(141, SOL + 9, 1084, "#ffb03a", 5)
papillon(139, SOL + 5, 1200, "#7fb8ff", 4)
papillon(60, SOL + 6, 1061, "#ffe14a", 5)
papillon(60, SOL + 7, 1239, "#c58bff", 5)
papillon(126, SOL + 6, 1010, "#ff8ad0", 4)
papillon(126, SOL + 6, 1290, "#ffb03a", 4)

-- Nuages : ils tournent autour du centre du spawn, plus haut que les murs (90) ; un tour en dix minutes environ
local centre = CFrame.new(90, 0, 1150)
for i = 1, 6 do
	local m = D.modele("Nuage")
	local s = D.entre(r, 0.9, 1.4)
	for _, b in
		{
			{ 26, 7, 14, 0, 0, 0 },
			{ 14, 7, 11, -5, 4, 1 },
			{ 12, 5, 10, 8, 4, -1 },
			{ 10, 5, 9, -16, 1, 0 },
			{ 9, 4, 9, 16, 1, 1 },
		}
	do
		D.cube(
			m,
			b[1] * s,
			b[2] * s,
			b[3] * s,
			b[4] * s,
			b[5] * s,
			b[6] * s,
			D.varie(r, "#cfe0ee", 0.02),
			{ mat = LISSE, ombre = false, transp = 0.08 }
		)
	end
	D.finir(m)
	local rayon = D.entre(r, 60, 150)
	m:PivotTo(
		centre
			* CFrame.Angles(0, math.rad(i * 60 + D.entre(r, -12, 12)), 0)
			* CFrame.new(rayon, D.entre(r, 122, 150), 0)
	)
	m.PrimaryPart.PivotOffset = m.PrimaryPart.CFrame:Inverse() * centre -- pivot au centre du cercle
	m.Parent = dossier
	animer(m, "Rotation", { Vitesse = 0.6, Phase = 0 })
end

local enregistrement = ChangeHistoryService:TryBeginRecording("Spawn plus vivant (H-053)")
local ancien = spawn_:FindFirstChild("DecorVivant")
if ancien then
	ancien:Destroy()
end
dossier.Parent = spawn_
if enregistrement then
	ChangeHistoryService:FinishRecording(enregistrement, Enum.FinishRecordingOperation.Commit)
end
local n = 0
for _, d in dossier:GetDescendants() do
	n += d:IsA("BasePart") and 1 or 0
end
return ("Spawn vivant : %d modèles, %d pièces"):format(#dossier:GetChildren(), n)
