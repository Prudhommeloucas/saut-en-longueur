--!nocheck
-- Modèles des chaussures : les cinq premières paires de la note Chaussures, en cubes simples à studs
-- (Direction artistique).
--   1 Chaussons (gratuits)   2 Baskets   3 Crampons   4 Sandales   5 Bottes de cowboy
-- Version 1 (2026-12-02, P1) : formes de base. Version 2 (2026-12-02, P1, demande de KHALDI) : modèles plus
-- représentatifs et plus détaillés : bouts arrondis par paliers, semelles en couches, laçage et œillets,
-- coutures, chaussons lapin, éclair des baskets, crampons sous la semelle, brides et fleur des sandales, bottes
-- à bout pointu, talon, tige festonnée, tirants, étoile et éperon.
--
-- Un Model par paire dans ReplicatedStorage.Assets.Chaussures, nommé par son identifiant. Il contient UNE
-- chaussure : le code la clone sur chaque pied (LeftFoot et RightFoot en R15, Left Leg et Right Leg en R6).
-- Les décorations sont symétriques, la même chaussure va donc aux deux pieds.
-- Convention de pose (service Personnage) :
--   - PrimaryPart « Poignee » : petite Part invisible, au centre du dessous du pied ; le code fait
--     modele:PivotTo(pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0)) puis la soude au pied ;
--   - la pointe est vers −Z (l'avant du personnage), le dessus vers +Y ;
--   - rien ne monte au-dessus de 1,25 : le genou du R15 est vers 1 au-dessus du dessous du pied, et la
--     chaussure, soudée au pied, ne suit pas la jambe quand elle plie ;
--   - le pied (1 × 1 au sol en R6, plus petit en R15, 0,6 × 0,86 sur l'avatar testé) est enfermé dans des blocs
--     pleins un peu plus larges : la chaussure l'habille sans laisser voir le membre au travers.
-- Dans le stockage, les Parts sont ancrées et sans soudure : au clonage, le code les désancre, les rend
-- sans collision ni masse et les soude à la Poignee.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles.
-- VITRINE = true construit aussi Workspace.VitrineChaussures loin de la map : chaque paire en grand sur un
-- socle, portée par un mannequin R15 et un mannequin R6. La supprimer après usage.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VITRINE = true
local ORIGINE_VITRINE = Vector3.new(0, 300, 3000)

local V = Vector3.new

local function rgb(hex)
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16))
end

-- Part à studs sur toutes les faces (dessous en Inlet), comme les briques classiques.
-- pos : centre dans le repère de la chaussure ; rot : rotation en degrés (x, y, z), facultative.
local function bloc(parent, nom, couleur, taille, pos, rot)
	local p = Instance.new("Part")
	p.Name = nom
	p.Color = couleur
	p.Size = taille
	p.Material = Enum.Material.Plastic
	local cf = CFrame.new(pos)
	if rot then
		cf *= CFrame.Angles(math.rad(rot.X), math.rad(rot.Y), math.rad(rot.Z))
	end
	p.CFrame = cf
	p.TopSurface = Enum.SurfaceType.Studs
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.Parent = parent
	return p
end

-- Bloc donné par ses bornes : x de x0 à x1, y de y0 à y1, z de z0 à z1
local function boite(m, nom, couleur, x0, x1, y0, y1, z0, z1, rot)
	return bloc(m, nom, couleur, V(x1 - x0, y1 - y0, z1 - z0), V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), rot)
end

-- Même boîte à droite (x0 à x1, x0 ≥ 0) et en miroir à gauche
local function deux(m, nom, couleur, x0, x1, y0, y1, z0, z1)
	boite(m, nom, couleur, x0, x1, y0, y1, z0, z1)
	boite(m, nom, couleur, -x1, -x0, y0, y1, z0, z1)
end

-- Barre sur le flanc (x = ±x, des deux côtés), du point (z0, y0) au point (z1, y1), d'épaisseur e
local function trait(m, nom, couleur, x, z0, y0, z1, y1, e, saillie)
	local dz, dy = z1 - z0, y1 - y0
	local longueur = math.sqrt(dz * dz + dy * dy)
	local angle = math.deg(math.atan2(-dy, dz))
	for _, s in { 1, -1 } do
		bloc(m, nom, couleur, V(saillie or 0.04, e, longueur), V(s * x, (y0 + y1) / 2, (z0 + z1) / 2), V(angle, 0, 0))
	end
end

-- Repère commun : le pied occupe x ∈ [−0,5 ; 0,5], z ∈ [−0,5 ; 0,5], à partir de y = 0. Les chaussures font
-- environ 1,3 de large et vont de z ≈ −1 (pointe) à z ≈ 0,65 (talon) : un peu grosses, pour se lire de loin.

local PAIRES = {
	{
		id = "Chaussons",
		numero = 1,
		nom = "Chaussons",
		-- Chaussons lapin : corps rose tout rond, col en fourrure, oreilles, yeux, nez, joues, queue en pompon
		construire = function(m)
			local ROSE, ROSE_FONCE, ROSE_PALE = rgb("#ff9fcf"), rgb("#f772b4"), rgb("#ffd3ea")
			local CREME, BLANC, NOIR, NEZ = rgb("#fff1d6"), rgb("#ffffff"), rgb("#2a2230"), rgb("#ff5d9e")
			-- Semelle épaisse, bout arrondi
			boite(m, "Semelle", CREME, -0.62, 0.62, -0.05, 0.12, -0.88, 0.6)
			boite(m, "Semelle bout", CREME, -0.48, 0.48, -0.05, 0.12, -1, -0.88)
			boite(m, "Semelle talon", CREME, -0.48, 0.48, -0.05, 0.12, 0.6, 0.68)
			-- Corps bombé
			boite(m, "Corps", ROSE, -0.6, 0.6, 0.12, 0.48, -0.85, 0.58)
			boite(m, "Corps bout", ROSE, -0.46, 0.46, 0.12, 0.44, -0.97, -0.85)
			boite(m, "Corps talon", ROSE, -0.46, 0.46, 0.12, 0.44, 0.58, 0.66)
			boite(m, "Tete", ROSE, -0.5, 0.5, 0.48, 0.62, -0.82, -0.18)
			boite(m, "Tete dessus", ROSE, -0.36, 0.36, 0.62, 0.68, -0.72, -0.3)
			-- Col en fourrure blanche, avec des touffes
			boite(m, "Fourrure", BLANC, -0.66, 0.66, 0.48, 0.7, -0.18, 0.64)
			deux(m, "Touffe", BLANC, 0.42, 0.62, 0.7, 0.78, -0.12, 0.08)
			deux(m, "Touffe", BLANC, 0.42, 0.62, 0.7, 0.78, 0.3, 0.5)
			boite(m, "Touffe", BLANC, -0.16, 0.16, 0.7, 0.78, 0.44, 0.64)
			-- Visage sur le devant de la tête
			deux(m, "Oeil", NOIR, 0.14, 0.28, 0.5, 0.62, -0.85, -0.82)
			deux(m, "Reflet", BLANC, 0.2, 0.25, 0.57, 0.61, -0.86, -0.85)
			boite(m, "Nez", NEZ, -0.08, 0.08, 0.36, 0.45, -1, -0.97)
			deux(m, "Joue", ROSE_FONCE, 0.26, 0.4, 0.28, 0.36, -0.98, -0.96)
			-- Oreilles dressées, intérieur pâle
			deux(m, "Oreille", ROSE, 0.12, 0.3, 0.68, 1.12, -0.52, -0.38)
			deux(m, "Oreille bout", ROSE, 0.15, 0.27, 1.12, 1.17, -0.52, -0.38)
			deux(m, "Oreille dedans", ROSE_PALE, 0.16, 0.26, 0.74, 1.08, -0.54, -0.52)
			-- Queue en pompon au talon
			boite(m, "Queue", BLANC, -0.14, 0.14, 0.26, 0.54, 0.66, 0.82)
		end,
	},
	{
		id = "Baskets",
		numero = 2,
		nom = "Baskets",
		-- Baskets montantes blanches : semelle en couches, bout et contrefort gris, laçage noir, languette et col
		-- rouges, éclair rouge sur chaque flanc
		construire = function(m)
			local BLANC, GRIS, GRIS_FONCE = rgb("#f7f8fa"), rgb("#cfd4db"), rgb("#7d8590")
			local ROUGE, NOIR = rgb("#f0233a"), rgb("#26262c")
			-- Semelle : dessous gris foncé, semelle blanche, liseré rouge
			boite(m, "Dessous", GRIS_FONCE, -0.62, 0.62, -0.06, 0.02, -0.98, 0.64)
			boite(m, "Dessous bout", GRIS_FONCE, -0.5, 0.5, -0.06, 0.02, -1.06, -0.98)
			boite(m, "Semelle", BLANC, -0.64, 0.64, 0.02, 0.22, -0.98, 0.66)
			boite(m, "Semelle bout", BLANC, -0.52, 0.52, 0.02, 0.22, -1.07, -0.98)
			boite(m, "Lisere", ROUGE, -0.65, 0.65, 0.1, 0.14, -0.98, 0.67)
			boite(m, "Lisere bout", ROUGE, -0.53, 0.53, 0.1, 0.14, -1.08, -0.98)
			-- Dessus : avant, laçage, arrière montant
			boite(m, "Avant", BLANC, -0.6, 0.6, 0.22, 0.46, -0.98, -0.5)
			boite(m, "Avant dessus", BLANC, -0.5, 0.5, 0.46, 0.53, -0.94, -0.5)
			boite(m, "Nez", GRIS, -0.48, 0.48, 0.22, 0.42, -1.05, -0.98)
			boite(m, "Bout renforce", GRIS, -0.61, 0.61, 0.22, 0.34, -0.99, -0.72)
			boite(m, "Lacage", BLANC, -0.62, 0.62, 0.22, 0.64, -0.5, 0.06)
			boite(m, "Arriere", BLANC, -0.63, 0.63, 0.22, 0.9, 0.06, 0.66)
			boite(m, "Contrefort", GRIS, -0.64, 0.64, 0.22, 0.6, 0.42, 0.67)
			boite(m, "Col", ROUGE, -0.65, 0.65, 0.86, 0.98, 0.02, 0.68)
			boite(m, "Tirant", ROUGE, -0.18, 0.18, 0.72, 1.1, 0.66, 0.72)
			-- Languette rouge à étiquette blanche
			boite(m, "Languette", ROUGE, -0.3, 0.3, 0.6, 1.04, -0.36, -0.04)
			boite(m, "Etiquette", BLANC, -0.18, 0.18, 0.9, 0.98, -0.37, -0.36)
			-- Laçage : œillets gris, lacets noirs
			for i, z in { -0.46, -0.34, -0.22, -0.1 } do
				deux(m, "Oeillet" .. i, GRIS_FONCE, 0.32, 0.42, 0.64, 0.67, z - 0.035, z + 0.035)
				boite(m, "Lacet" .. i, NOIR, -0.34, 0.34, 0.64, 0.69, z - 0.025, z + 0.025)
			end
			-- Éclair rouge sur chaque flanc
			trait(m, "Eclair", ROUGE, 0.635, -0.9, 0.52, -0.44, 0.3, 0.09)
			trait(m, "Eclair", ROUGE, 0.64, -0.46, 0.3, -0.38, 0.5, 0.09)
			trait(m, "Eclair", ROUGE, 0.645, -0.4, 0.5, 0.2, 0.28, 0.09)
		end,
	},
	{
		id = "Crampons",
		numero = 3,
		nom = "Crampons",
		-- Chaussures de foot vert fluo : semelle noire et sept crampons, bout plus foncé, flash noir et ballon
		-- sur chaque flanc, col chaussette noir à liseré orange, lacets blancs
		construire = function(m)
			local VERT, VERT_FONCE = rgb("#7cff2e"), rgb("#3fbf12")
			local NOIR, BLANC, GRIS, ORANGE = rgb("#1e1e24"), rgb("#ffffff"), rgb("#d9dde2"), rgb("#ff8a1f")
			-- Semelle et crampons
			boite(m, "Semelle", NOIR, -0.6, 0.6, -0.04, 0.08, -0.98, 0.62)
			boite(m, "Semelle bout", NOIR, -0.46, 0.46, -0.04, 0.08, -1.06, -0.98)
			for i, z in { -0.85, -0.45 } do
				deux(m, "Crampon" .. i, GRIS, 0.26, 0.46, -0.22, -0.04, z - 0.1, z + 0.1)
			end
			deux(m, "Crampon talon", GRIS, 0.24, 0.44, -0.22, -0.04, 0.3, 0.5)
			boite(m, "Crampon milieu", GRIS, -0.1, 0.1, -0.22, -0.04, -0.75, -0.55)
			-- Dessus vert, bout plus foncé
			boite(m, "Avant", VERT, -0.6, 0.6, 0.08, 0.44, -0.98, -0.5)
			boite(m, "Avant dessus", VERT, -0.48, 0.48, 0.44, 0.5, -0.92, -0.5)
			boite(m, "Nez", VERT_FONCE, -0.46, 0.46, 0.08, 0.4, -1.06, -0.98)
			boite(m, "Bout", VERT_FONCE, -0.61, 0.61, 0.08, 0.3, -0.99, -0.74)
			boite(m, "Lacage", VERT, -0.61, 0.61, 0.08, 0.6, -0.5, 0.62)
			boite(m, "Contrefort", NOIR, -0.62, 0.62, 0.08, 0.55, 0.4, 0.64)
			-- Col chaussette
			boite(m, "Chaussette", NOIR, -0.62, 0.62, 0.6, 0.94, -0.3, 0.6)
			boite(m, "Lisere col", ORANGE, -0.64, 0.64, 0.92, 0.98, -0.32, 0.62)
			boite(m, "Languette", NOIR, -0.28, 0.28, 0.6, 0.86, -0.5, -0.3)
			for i, z in { -0.44, -0.32, -0.2, -0.08 } do
				boite(m, "Lacet" .. i, BLANC, -0.3, 0.3, 0.6, 0.64, z - 0.025, z + 0.025)
			end
			-- Flash noir le long du flanc, ballon près du talon
			trait(m, "Flash", NOIR, 0.625, -0.92, 0.14, 0.12, 0.5, 0.11)
			trait(m, "Flash fin", ORANGE, 0.63, -0.84, 0.1, 0.02, 0.4, 0.04)
			deux(m, "Ballon", BLANC, 0.62, 0.65, 0.18, 0.34, 0.16, 0.32)
			deux(m, "Ballon tache", NOIR, 0.65, 0.66, 0.23, 0.29, 0.21, 0.27)
		end,
	},
	{
		id = "Sandales",
		numero = 4,
		nom = "Sandales",
		-- Sandales en cuir : semelle en liège à la longueur du pied, brides avant et milieu, bride de cheville à
		-- boucles dorées, contrefort, fleur jaune sur la bride avant. Le pied reste visible.
		construire = function(m)
			local DESSOUS, LIEGE = rgb("#5a3a20"), rgb("#d8a66a")
			local CUIR, CUIR_CLAIR = rgb("#8a4f22"), rgb("#b06d33")
			local OR, JAUNE, COEUR = rgb("#ffcf3a"), rgb("#ffd23f"), rgb("#ff7a2e")
			-- Semelle : dessous foncé, liège, bord en cuir
			boite(m, "Dessous", DESSOUS, -0.6, 0.6, -0.06, 0.04, -0.66, 0.58)
			boite(m, "Dessous bout", DESSOUS, -0.46, 0.46, -0.06, 0.04, -0.76, -0.66)
			boite(m, "Liege", LIEGE, -0.58, 0.58, 0.04, 0.2, -0.64, 0.56)
			boite(m, "Liege bout", LIEGE, -0.44, 0.44, 0.04, 0.2, -0.74, -0.64)
			boite(m, "Bord", CUIR_CLAIR, -0.6, 0.6, 0.2, 0.24, -0.66, 0.58)
			boite(m, "Bord bout", CUIR_CLAIR, -0.46, 0.46, 0.2, 0.24, -0.76, -0.66)
			-- Brides
			boite(m, "Bride avant", CUIR, -0.57, 0.57, 0.24, 0.44, -0.48, -0.26)
			boite(m, "Bride milieu", CUIR, -0.57, 0.57, 0.24, 0.46, -0.1, 0.1)
			boite(m, "Couture avant", CUIR_CLAIR, -0.58, 0.58, 0.4, 0.42, -0.49, -0.25)
			boite(m, "Couture milieu", CUIR_CLAIR, -0.58, 0.58, 0.42, 0.44, -0.11, 0.11)
			deux(m, "Montant", CUIR, 0.53, 0.58, 0.24, 0.66, 0.14, 0.26)
			boite(m, "Bride cheville", CUIR, -0.58, 0.58, 0.58, 0.72, -0.1, 0.6)
			boite(m, "Contrefort", CUIR, -0.57, 0.57, 0.24, 0.58, 0.44, 0.6)
			-- Boucles dorées de chaque côté de la bride de cheville
			deux(m, "Boucle", OR, 0.58, 0.62, 0.56, 0.74, 0.12, 0.32)
			deux(m, "Ardillon", CUIR, 0.62, 0.63, 0.62, 0.68, 0.16, 0.28)
			-- Fleur sur le devant de la bride avant
			boite(m, "Coeur de fleur", COEUR, -0.06, 0.06, 0.3, 0.42, -0.51, -0.48)
			boite(m, "Petale haut", JAUNE, -0.06, 0.06, 0.42, 0.52, -0.5, -0.48)
			boite(m, "Petale bas", JAUNE, -0.06, 0.06, 0.2, 0.3, -0.5, -0.48)
			deux(m, "Petale", JAUNE, 0.06, 0.16, 0.3, 0.42, -0.5, -0.48)
		end,
	},
	{
		id = "BottesCowboy",
		numero = 5,
		nom = "Bottes de cowboy",
		-- Bottes de cowboy : bout pointu en paliers à pointe d'argent, talon haut, coutures claires, tige festonnée
		-- (plus haute sur les côtés), tirants, étoile dorée devant, éperon d'argent à molette dorée
		construire = function(m)
			local CUIR, CUIR_FONCE, FONCE = rgb("#8b4e24"), rgb("#6e3a18"), rgb("#3f220e")
			local CLAIR, OR, ARGENT = rgb("#d39a5b"), rgb("#ffc83a"), rgb("#d9dde2")
			-- Semelle et talon
			boite(m, "Semelle", FONCE, -0.62, 0.62, -0.02, 0.1, -0.7, 0.4)
			boite(m, "Semelle bout", FONCE, -0.46, 0.46, -0.02, 0.1, -0.95, -0.7)
			boite(m, "Semelle pointe", FONCE, -0.28, 0.28, -0.02, 0.1, -1.15, -0.95)
			boite(m, "Talon", FONCE, -0.5, 0.5, -0.22, 0.1, 0.28, 0.66)
			boite(m, "Talon filet", CUIR_FONCE, -0.51, 0.51, -0.1, -0.06, 0.27, 0.67)
			-- Pied et bout pointu
			boite(m, "Pied", CUIR, -0.6, 0.6, 0.1, 0.5, -0.7, 0.62)
			boite(m, "Bout", CUIR, -0.44, 0.44, 0.1, 0.42, -0.95, -0.7)
			boite(m, "Bout fin", CUIR, -0.26, 0.26, 0.1, 0.34, -1.15, -0.95)
			boite(m, "Pointe", ARGENT, -0.11, 0.11, 0.1, 0.26, -1.25, -1.15)
			boite(m, "Couture bout", CLAIR, -0.04, 0.04, 0.42, 0.44, -0.95, -0.72)
			boite(m, "Couture pied", CLAIR, -0.5, 0.5, 0.5, 0.52, -0.62, -0.56)
			-- Tige festonnée : plus basse devant et derrière, ailes sur les côtés
			boite(m, "Tige", CUIR_FONCE, -0.62, 0.62, 0.5, 1.06, -0.5, 0.62)
			deux(m, "Aile", CUIR_FONCE, 0.36, 0.62, 1.06, 1.18, -0.44, 0.56)
			deux(m, "Revers aile", CLAIR, 0.36, 0.63, 1.18, 1.22, -0.45, 0.57)
			boite(m, "Revers avant", CLAIR, -0.36, 0.36, 1.04, 1.08, -0.51, -0.47)
			boite(m, "Revers arriere", CLAIR, -0.36, 0.36, 1.04, 1.08, 0.61, 0.65)
			deux(m, "Tirant", FONCE, 0.62, 0.68, 0.96, 1.24, -0.06, 0.06)
			-- Décor de la tige : coutures en ailes et étoile dorée
			deux(m, "Couture tige", CLAIR, 0.16, 0.42, 0.74, 0.77, -0.52, -0.5)
			deux(m, "Couture tige", CLAIR, 0.2, 0.36, 0.86, 0.89, -0.52, -0.5)
			deux(m, "Couture flanc", CLAIR, 0.62, 0.64, 0.6, 0.98, 0.02, 0.06)
			bloc(m, "Etoile", OR, V(0.18, 0.18, 0.04), V(0, 0.8, -0.52), V(0, 0, 45))
			bloc(m, "Etoile", OR, V(0.18, 0.18, 0.04), V(0, 0.8, -0.525))
			-- Éperon : bride sur le cou-de-pied, branche d'argent, molette dorée en étoile
			boite(m, "Bride eperon", FONCE, -0.63, 0.63, 0.34, 0.42, 0.04, 0.16)
			boite(m, "Branche", ARGENT, -0.04, 0.04, 0.3, 0.36, 0.62, 0.86)
			bloc(m, "Molette", OR, V(0.05, 0.22, 0.22), V(0, 0.33, 0.94))
			bloc(m, "Molette", OR, V(0.05, 0.22, 0.22), V(0, 0.33, 0.94), V(45, 0, 0))
		end,
	},
}

-- Modèles ---------------------------------------------------------------------------------------------------

local assets = ReplicatedStorage:WaitForChild("Assets")
local dossier = assets:FindFirstChild("Chaussures")
if not dossier then
	dossier = Instance.new("Folder")
	dossier.Name = "Chaussures"
	dossier.Parent = assets
end

local modeles = {}
for _, def in PAIRES do
	local ancien = dossier:FindFirstChild(def.id)
	if ancien then
		ancien:Destroy()
	end
	local m = Instance.new("Model")
	m.Name = def.id
	local poignee = Instance.new("Part")
	poignee.Name = "Poignee"
	poignee.Size = V(0.2, 0.2, 0.2)
	poignee.CFrame = CFrame.new()
	poignee.Transparency = 1
	poignee.Anchored = true
	poignee.CanCollide = false
	poignee.CanTouch = false
	poignee.CanQuery = false
	poignee.Massless = true
	poignee.Parent = m
	m.PrimaryPart = poignee
	def.construire(m)
	m:SetAttribute("Numero", def.numero)
	m:SetAttribute("Nom", def.nom)
	m.Parent = dossier
	modeles[def.numero] = m
end

-- Vitrine ---------------------------------------------------------------------------------------------------

local function mannequin(type, cfRacine, parent)
	local d = Instance.new("HumanoidDescription")
	local gris = rgb("#8c929c") -- gris moyen : le blanc des chaussures ressort
	d.HeadColor, d.TorsoColor = gris, gris
	d.LeftArmColor, d.RightArmColor, d.LeftLegColor, d.RightLegColor = gris, gris, gris, gris
	local v = Players:CreateHumanoidModelFromDescription(d, type)
	local animate = v:FindFirstChild("Animate")
	if animate then
		animate:Destroy()
	end
	local h = v:FindFirstChildOfClass("Humanoid")
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	for _, p in v:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
		end
	end
	-- Hors simulation, les Motor6D ne placent pas les membres : on les pose un à un d'après leur joint
	local root = v:FindFirstChild("HumanoidRootPart")
	root.CFrame = cfRacine
	local poses = { [root] = true }
	local encore = true
	while encore do
		encore = false
		for _, j in v:GetDescendants() do
			if j:IsA("Motor6D") and poses[j.Part0] and not poses[j.Part1] then
				j.Part1.CFrame = j.Part0.CFrame * j.C0 * j.C1:Inverse()
				poses[j.Part1] = true
				encore = true
			end
		end
		-- Le R15 sort sans Motor6D : ses membres se posent d'après leurs attachments « …RigAttachment »,
		-- dont le nom est le même des deux côtés de l'articulation
		for _, a in v:GetDescendants() do
			if a:IsA("Attachment") and a.Name:match("RigAttachment$") and poses[a.Parent] then
				for _, p in v:GetChildren() do
					local b = p:IsA("BasePart") and not poses[p] and p:FindFirstChild(a.Name)
					if b and b:IsA("Attachment") then
						p.CFrame = a.WorldCFrame * b.CFrame:Inverse()
						poses[p] = true
						encore = true
					end
				end
			end
		end
	end
	v.PrimaryPart = root
	-- Pieds au sol : on cale le bas des pieds sur la hauteur voulue
	local bas = math.huge
	for _, nom in { "LeftFoot", "RightFoot", "Left Leg", "Right Leg" } do
		local pied = v:FindFirstChild(nom)
		if pied then
			bas = math.min(bas, (pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0)).Position.Y)
		end
	end
	v:PivotTo(v:GetPivot() + V(0, cfRacine.Position.Y - bas, 0))
	v.Parent = parent
	return v
end

-- Même pose que le code du jeu : la Poignee sous chaque pied
local function chausser(v, modele)
	for _, nom in { "LeftFoot", "RightFoot", "Left Leg", "Right Leg" } do
		local pied = v:FindFirstChild(nom)
		if pied then
			local c = modele:Clone()
			c:PivotTo(pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0))
			c.Parent = v
		end
	end
end

-- Nom de la paire sur le devant du socle (face +Z, côté caméra)
local function etiquette(socle, texte)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Back
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 50
	g.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 0.8)
	t.Position = UDim2.fromScale(0, 0.1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Text = texte
	local s = Instance.new("UIStroke")
	s.Thickness = 4
	s.Color = rgb("#5a3a16")
	s.Parent = t
	t.Parent = g
	g.Parent = socle
end

local ancienne = workspace:FindFirstChild("VitrineChaussures")
if ancienne then
	ancienne:Destroy()
end
if VITRINE then
	local vitrine = Instance.new("Model")
	vitrine.Name = "VitrineChaussures"
	local PAS = 24
	local sol = bloc(
		vitrine,
		"Sol",
		rgb("#86ff3c"),
		V(PAS * #PAIRES + 8, 1, 26),
		ORIGINE_VITRINE + V(PAS * (#PAIRES - 1) / 2, -0.5, 0)
	)
	sol.CanCollide = true
	for i, def in PAIRES do
		local x = ORIGINE_VITRINE.X + (i - 1) * PAS
		local base = V(x, ORIGINE_VITRINE.Y, ORIGINE_VITRINE.Z)
		-- Socle et chaussure en grand (× 4), de trois quarts, nom sur le devant du socle
		local socle = bloc(vitrine, "Socle", rgb("#e3bd64"), V(6, 2, 6), base + V(0, 1, -5))
		etiquette(socle, def.numero .. ". " .. def.nom)
		local grand = modeles[def.numero]:Clone()
		grand:ScaleTo(4)
		grand:PivotTo(CFrame.new(base + V(0, 2, -5)) * CFrame.Angles(0, math.rad(145), 0)) -- pointe vers la caméra, à gauche
		local cfBoite, tailleBoite = grand:GetBoundingBox()
		-- Centrée sur le socle et posée dessus
		grand:PivotTo(
			grand:GetPivot()
				+ V(
					base.X - cfBoite.Position.X,
					base.Y + 2 - (cfBoite.Position.Y - tailleBoite.Y / 2),
					base.Z - 5 - cfBoite.Position.Z
				)
		)
		grand.Parent = vitrine
		-- Mannequins qui les portent, de part et d'autre du socle, tournés vers +Z (le côté de la caméra)
		local face = CFrame.Angles(0, math.pi, 0)
		chausser(
			mannequin(Enum.HumanoidRigType.R15, CFrame.new(base + V(-7, 0, -4)) * face, vitrine),
			modeles[def.numero]
		)
		chausser(
			mannequin(Enum.HumanoidRigType.R6, CFrame.new(base + V(7, 0, -4)) * face, vitrine),
			modeles[def.numero]
		)
	end
	vitrine.Parent = workspace
end

local n = {}
for _, def in PAIRES do
	local parts = 0
	for _, d in modeles[def.numero]:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
	table.insert(n, def.id .. " " .. parts)
end
return "Parts par chaussure : " .. table.concat(n, ", ")
