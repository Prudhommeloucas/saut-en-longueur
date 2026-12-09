-- Cadenas des cartes d'animaux (T-305, vente, 2026-12-09, P1) : ajoute « Vignette.Cadenas » au ModeleCarte des écrans
-- EcranAnimaux et EcranVente (à lancer après ecran_animaux.luau et ecran_vente.luau, qui ne le font pas).
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace le cadenas s'il existe.
-- Rond sombre en haut à gauche de la vignette, cadenas en blocs (anse + corps). Le contrôleur EcranAnimaux le colore :
-- or et fermé quand l'animal est gardé, gris et ouvert sinon. Un clic pose ou ôte le cadenas.
local StarterGui = game:GetService("StarterGui")

local FOND = Color3.fromHex("1E2026")
local BORD = Color3.fromHex("111111")
local GRIS = Color3.fromHex("9AA4B2")

local function nouveau(classe: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(classe)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function cadenas(vignette: Instance)
	local ancien = vignette:FindFirstChild("Cadenas")
	if ancien then
		ancien:Destroy()
	end
	local b = nouveau("ImageButton", {
		Name = "Cadenas",
		Position = UDim2.fromOffset(-5, -5),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = FOND,
		BackgroundTransparency = 0.45,
		ZIndex = 3,
	}, vignette)
	nouveau("UICorner", { CornerRadius = UDim.new(0.5, 0) }, b)
	nouveau("UIStroke", { Color = BORD, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	-- Anse : rectangle arrondi vide, dont le bas est caché par le corps ; le contrôleur la soulève quand c'est ouvert
	local anse = nouveau("Frame", {
		Name = "Anse",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.56),
		Size = UDim2.fromScale(0.4, 0.36),
		BackgroundTransparency = 1,
		ZIndex = 1,
	}, b)
	nouveau("UICorner", { CornerRadius = UDim.new(0.5, 0) }, anse)
	nouveau("UIStroke", { Color = GRIS, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, anse)
	local corps = nouveau("Frame", {
		Name = "Corps",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.44),
		Size = UDim2.fromScale(0.58, 0.38),
		BackgroundColor3 = GRIS,
		ZIndex = 2,
	}, b)
	nouveau("UICorner", { CornerRadius = UDim.new(0, 3) }, corps)
	nouveau("UIStroke", { Color = BORD, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, corps)
end

local faits = {}
for _, nom in { "EcranAnimaux", "EcranVente" } do
	local gui = StarterGui:FindFirstChild(nom)
	local carte = gui and gui:FindFirstChild("ModeleCarte", true)
	local vignette = carte and carte:FindFirstChild("Vignette")
	if vignette then
		cadenas(vignette)
		table.insert(faits, nom)
	end
end
return "Cadenas ajouté : " .. table.concat(faits, ", ")
