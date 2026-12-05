--!nocheck
-- Décor : Forêt enchantée (zone 15, D-39). Après 00_outils.luau.
-- Arbre-monde, champignons géants lumineux, saules à lianes qui brillent, lucioles, racines géantes ;
-- des lianes lumineuses pendent de la face du mur (mur = true) : construites contre z = 0, sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local MOUSSE = "#2f9d78"
local TURQUOISE = "#3fc1b0"
local ECORCE = "#5a3a28"
local ROSE = "#ff6ad8"
local LUCIOLE = "#d8ff6a"
local LUMIERES = { ROSE, "#6ae8ff", "#b88aff", LUCIOLE }
local NEON = Enum.Material.Neon

-- Lucioles : petits cubes lumineux qui flottent autour d'un point
local function lucioles(m, r, n, centre, rayon, haut)
	for _ = 1, n do
		local d = D.dir(E(r, 0, 360), 0) * E(r, 0.5, rayon)
		C(m, 0.25, 0.25, 0.25, centre.X + d.X, centre.Y + E(r, 0.5, haut), centre.Z + d.Z, LUCIOLE, {
			mat = NEON,
			ombre = false,
		})
	end
end

-- Champignon : pied, chapeau en étages, dessous plus clair, points lumineux
local function champignon(m, r, x, z, h, l, couleur)
	C(m, l * 0.3, h, l * 0.3, x, 0, z, "#f4ecd8")
	C(m, l, l * 0.22, l, x, h, z, couleur)
	C(m, l * 0.72, l * 0.2, l * 0.72, x, h + l * 0.22, z, D.nuance(couleur, 0.08))
	C(m, l * 0.4, l * 0.15, l * 0.4, x, h + l * 0.42, z, D.nuance(couleur, 0.15))
	C(m, l * 0.9, 0.12, l * 0.9, x, h - 0.12, z, D.nuance(couleur, 0.4), { mat = NEON, ombre = false })
	for _ = 1, r:NextInteger(2, 4) do
		local d = D.dir(E(r, 0, 360), 0) * E(r, l * 0.15, l * 0.4)
		C(m, l * 0.12, 0.1, l * 0.12, x + d.X, h + l * 0.22, z + d.Z, "#ffffff", { mat = NEON, ombre = false })
	end
end

D.biome("ForetEnchantee", {
	arbres = {
		-- Arbre-monde : tronc énorme à racines, petite porte de fée et fenêtre éclairée, houppier turquoise,
		-- fruits lumineux
		{
			nom = "ArbreMonde",
			f = function(r)
				local m = D.modele("ArbreMonde")
				local bois = V(r, ECORCE, 0.05)
				local h = E(r, 8, 10)
				D.tronc(m, r, 3.4, h, bois, { traits = 5 })
				C(m, 1.2, 1.8, 0.2, 0, 0, -1.75, "#8a4a2a", { nom = "Porte" })
				C(m, 0.25, 0.25, 0.1, 0.35, 0.9, -1.88, "#ffd23a")
				C(m, 0.8, 0.8, 0.15, 0.6, h * 0.55, -1.75, "#ffd86a", { mat = NEON, ombre = false })
				for i = 1, 3 do
					local d = D.dir(i * 120 + E(r, -20, 20), E(r, 25, 45))
					D.poutre(m, v3(0, h - 1.5, 0), v3(0, h - 1.5, 0) + d * E(r, 3, 4.5), 1.3, nil, bois)
				end
				local w = E(r, 11, 13)
				local verts = { MOUSSE, TURQUOISE, "#25806a" }
				D.masseEn(m, r, w, 4.8, w * 0.9, 0, h + 1, 0, V(r, verts[1], 0.05), E(r, -10, 10), { bosses = 5 })
				for i = 1, 4 do
					local d = D.dir(i * 90 + E(r, -20, 20), 0) * w * 0.32
					local b = w * E(r, 0.45, 0.55)
					D.masseEn(
						m,
						r,
						b,
						3.6,
						b,
						d.X,
						h + E(r, 3, 4.5),
						d.Z,
						V(r, verts[(i % 3) + 1], 0.06),
						E(r, 0, 45),
						{ bosses = 2, dessous = false }
					)
				end
				D.masseEn(m, r, w * 0.5, 3, w * 0.45, 0, h + 7, 0, V(r, TURQUOISE, 0.05), 0, {
					bosses = 2,
					dessous = false,
				})
				for _ = 1, r:NextInteger(5, 8) do
					local d = D.dir(E(r, 0, 360), 0) * (w / 2 + 0.2)
					C(m, 0.7, 0.7, 0.7, d.X, h + E(r, 1, 4), d.Z, D.choix(r, LUMIERES), { mat = NEON, ombre = false })
				end
				lucioles(m, r, 6, v3(0, h, 0), w * 0.6, 6)
				return D.finir(m)
			end,
		},
		-- Champignon géant lumineux, avec deux petits à son pied
		{
			nom = "ChampignonGeant",
			f = function(r)
				local m = D.modele("ChampignonGeant")
				local c = D.choix(r, { ROSE, "#b88aff", "#4ab8ff", "#ff8a5a" })
				C(m, 2.4, 0.4, 2.4, 0, 0, 0, V(r, MOUSSE, 0.05), { nom = "Tronc" })
				champignon(m, r, 0, 0, E(r, 6, 8), E(r, 6, 7.5), c)
				champignon(m, r, E(r, 2, 2.6), E(r, -1, 1), E(r, 1.2, 1.8), E(r, 1.6, 2.2), D.choix(r, LUMIERES))
				champignon(m, r, -E(r, 1.8, 2.4), E(r, -1, 1), E(r, 0.8, 1.2), E(r, 1.2, 1.6), c)
				return D.finir(m)
			end,
		},
		-- Saule lumineux : tronc tordu, lianes qui pendent au bout lumineux
		{
			nom = "SauleLumineux",
			f = function(r)
				local m = D.modele("SauleLumineux")
				local bois = V(r, "#4a3a4a", 0.05)
				local h = E(r, 7, 9)
				C(m, 1.4, 1, 1.4, 0, 0, 0, bois, { nom = "Tronc" })
				local a = v3(0, 1, 0)
				local b = v3(E(r, -1, 1), h * 0.5, E(r, -1, 1))
				local c = v3(E(r, -0.5, 0.5), h, E(r, -0.5, 0.5))
				D.poutre(m, a, b, 1.3, nil, bois)
				D.poutre(m, b, c, 1.1, nil, bois)
				local w = E(r, 7, 8.5)
				D.masseEn(m, r, w, 2.4, w, c.X, c.Y, c.Z, V(r, "#3a8a8a", 0.05), E(r, 0, 45), { bosses = 3 })
				local lum = D.choix(r, LUMIERES)
				for i = 1, 14 do
					local d = D.dir(i * (360 / 14) + E(r, -8, 8), 0) * (w / 2 - 0.3)
					local haut = v3(c.X + d.X, c.Y + 0.2, c.Z + d.Z)
					local l = E(r, 3, c.Y - 1.5)
					D.poutre(m, haut, haut - v3(0, l, 0), 0.2, nil, "#3a9a7a")
					C(m, 0.35, 0.35, 0.35, haut.X, haut.Y - l - 0.35, haut.Z, lum, { mat = NEON, ombre = false })
				end
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Cercle de petits champignons lumineux
		{
			nom = "CercleChampignons",
			petit = true,
			f = function(r)
				local m = D.modele("CercleChampignons")
				local c = D.choix(r, LUMIERES)
				local n = r:NextInteger(6, 8)
				for i = 1, n do
					local d = D.dir(i * 360 / n, 0) * E(r, 1.6, 2)
					champignon(m, r, d.X, d.Z, E(r, 0.5, 0.9), E(r, 0.8, 1.2), c)
				end
				return D.finir(m)
			end,
		},
		-- Souche moussue et nuée de lucioles
		{
			nom = "Lucioles",
			petit = true,
			f = function(r)
				local m = D.modele("Lucioles")
				C(m, 1.8, 1.2, 1.8, 0, 0, 0, V(r, ECORCE, 0.05))
				C(m, 1.6, 0.2, 1.6, 0, 1.2, 0, "#c79a64")
				C(m, 1.9, 0.3, 0.8, 0, 1.1, 0.5, MOUSSE)
				lucioles(m, r, 10, v3(0, 1, 0), 2.5, 3.5)
				return D.finir(m)
			end,
		},
		-- Fleurs lumineuses à quatre pétales
		{
			nom = "FleursLumineuses",
			petit = true,
			f = function(r)
				local m = D.modele("FleursLumineuses")
				D.masseEn(
					m,
					r,
					2.4,
					0.6,
					2.4,
					0,
					0,
					0,
					V(r, MOUSSE, 0.06),
					E(r, 0, 45),
					{ bosses = 2, dessous = false }
				)
				for i = 1, r:NextInteger(3, 5) do
					local d = D.dir(i * 80 + E(r, -20, 20), 0) * E(r, 0.4, 1)
					local h = E(r, 1, 2)
					C(m, 0.2, h, 0.2, d.X, 0.5, d.Z, "#3a9a5a")
					local c = D.choix(r, LUMIERES)
					for k = 0, 3 do
						local p = D.dir(k * 90 + 45, 0) * 0.35
						C(m, 0.45, 0.15, 0.45, d.X + p.X, h + 0.5, d.Z + p.Z, c, { mat = NEON, ombre = false })
					end
					C(m, 0.25, 0.25, 0.25, d.X, h + 0.5, d.Z, "#ffffff", { mat = NEON, ombre = false })
				end
				return D.finir(m)
			end,
		},
		-- Racine géante qui sort du sol en arche, mousse et champignons dessus
		{
			nom = "RacineGeante",
			f = function(r)
				local m = D.modele("RacineGeante")
				local bois = V(r, ECORCE, 0.05)
				local L = E(r, 7, 9)
				local h = E(r, 3.5, 5)
				local prec = v3(-L / 2, 0, 0)
				for k = 1, 6 do
					local t = k / 6
					local p = v3(-L / 2 + L * t, math.sin(math.pi * t) * h, E(r, -0.3, 0.3))
					D.poutre(m, prec, p, 1.6 - math.abs(t - 0.5), nil, bois)
					if k == 3 then
						C(m, 2, 0.4, 1.4, p.X, p.Y + 0.4, p.Z, MOUSSE)
						champignon(m, r, p.X + 0.5, p.Z, p.Y + 0.6, 1, ROSE)
					end
					prec = p
				end
				C(m, 2, 0.8, 2, -L / 2, 0, 0, D.nuance(bois, -0.1))
				C(m, 1.6, 0.6, 1.6, L / 2, 0, 0, D.nuance(bois, -0.1))
				lucioles(m, r, 4, v3(0, 0, 0), 2.5, h + 1)
				return D.finir(m)
			end,
		},
		-- Lianes lumineuses qui pendent de la corniche le long du mur
		{
			nom = "LianesLumineuses",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("LianesLumineuses")
				local H = (ctx and ctx.hauteur or 30)
				C(m, 6, 0.6, 1.4, 0, -0.6, -0.7, MOUSSE, { nom = "Accroche" })
				local lum = D.choix(r, LUMIERES)
				for _ = 1, r:NextInteger(4, 6) do
					local x = E(r, -2.6, 2.6)
					local fin = -H * E(r, 0.45, 0.9)
					D.poutre(m, v3(x, -0.6, -0.6), v3(x + E(r, -0.4, 0.4), fin, -0.6), 0.3, nil, "#2f8a5a")
					local y = -2
					while y > fin + 1 do
						C(
							m,
							0.7,
							0.2,
							0.5,
							x + E(r, -0.3, 0.3),
							y,
							-0.75,
							V(r, TURQUOISE, 0.1),
							{ rot = { 0, 0, E(r, -30, 30) } }
						)
						if r:NextNumber() < 0.35 then
							C(m, 0.35, 0.35, 0.35, x, y - 0.4, -0.85, lum, { mat = NEON, ombre = false })
						end
						y -= E(r, 1.8, 3)
					end
					C(m, 0.5, 0.5, 0.5, x, fin - 0.5, -0.6, lum, { mat = NEON, ombre = false })
				end
				return D.finir(m)
			end,
		},
	},
})

return "Forêt enchantée chargée"
