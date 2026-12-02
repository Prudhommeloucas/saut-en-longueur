--!nocheck
-- Décor : Savane (zone 6). Après 00_outils.luau.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local PAILLE = "#d8b850"
local TERRE = "#b5793e"

D.biome("Savane", {
	arbres = {
		-- Acacia : tronc fourchu, rameaux, houppier plat en parasol à plusieurs étages, herbes sèches
		{
			nom = "Acacia",
			f = function(r)
				local m = D.modele("Acacia")
				local bois = V(r, "#6e5440", 0.05)
				local h = E(r, 3.5, 4.5)
				D.tronc(m, r, 1.5, h, bois)
				local haut = E(r, 9, 10.5)
				local lac = E(r, 0, 180)
				local base = v3(0, h - 0.3, 0)
				local a = base + D.dir(lac, 0) * 3 + v3(0, haut - h, 0)
				local b = base + D.dir(lac + 180, 0) * 2.6 + v3(0, haut - h - 0.8, 0)
				D.poutre(m, base, a, 1, nil, bois)
				D.poutre(m, base, b, 1, nil, bois)
				D.poutre(m, a, a + D.dir(lac + 60, 30) * 2.2, 0.5, nil, bois)
				D.poutre(m, b, b + D.dir(lac + 230, 30) * 2, 0.5, nil, bois)
				local vert = V(r, "#7a9a2e", 0.06)
				local cx, cz = (a.X + b.X) / 2, (a.Z + b.Z) / 2
				local L, P = E(r, 11.5, 13), E(r, 7.5, 8.5)
				D.masseEn(m, r, L, 1.4, P, cx, haut, cz, vert, -lac, { bosses = 4 })
				D.masseEn(
					m,
					r,
					L * 0.7,
					1.2,
					P * 0.65,
					cx + E(r, -0.8, 0.8),
					haut + 1.6,
					cz,
					D.nuance(vert, 0.06),
					-lac + E(r, -10, 10),
					{ bosses = 2, dessous = false }
				)
				D.masseEn(
					m,
					r,
					L * 0.35,
					0.8,
					P * 0.35,
					a.X,
					haut - 0.8,
					a.Z,
					D.nuance(vert, -0.06),
					0,
					{ bosses = 1, dessous = false }
				)
				D.touffes(m, r, 6, 1.4, 3.6, PAILLE)
				return D.finir(m)
			end,
		},
		-- Baobab : tronc énorme rainuré, branches courtes et rameaux, petites touffes, fruits pendants
		{
			nom = "Baobab",
			f = function(r)
				local m = D.modele("Baobab")
				local bois = V(r, "#a8907a", 0.05)
				local h = E(r, 7, 8.5)
				D.tronc(m, r, 4.2, h, bois, { traits = 6 })
				C(m, 3.4, 1.6, 3.4, 0, h, 0, D.nuance(bois, 0.06))
				C(m, 4.4, 0.6, 4.4, 0, h * 0.5, 0, D.nuance(bois, -0.06))
				local n = r:NextInteger(5, 6)
				local depart = E(r, 0, 360)
				local base = v3(0, h + 1.2, 0)
				for i = 1, n do
					local lac = depart + i * 360 / n
					local b = base + D.dir(lac, E(r, 35, 60)) * E(r, 2.8, 3.6)
					D.poutre(m, base + D.dir(lac, 0) * 1, b, 1.1, nil, bois)
					local c = b + D.dir(lac + 40, 50) * 1.2
					D.poutre(m, b, c, 0.5, nil, bois)
					D.masseEn(
						m,
						r,
						1.9,
						1.1,
						1.9,
						b.X,
						b.Y - 0.3,
						b.Z,
						V(r, "#7aa03a", 0.08),
						E(r, 0, 45),
						{ bosses = 1, dessous = false }
					)
					if r:NextNumber() < 0.4 then
						C(m, 0.1, 1, 0.1, b.X, b.Y - 1.4, b.Z, "#5a4a3a")
						C(m, 0.6, 1, 0.6, b.X, b.Y - 2.2, b.Z, "#b8a888")
					end
				end
				D.touffes(m, r, 5, 2.8, 4.2, PAILLE)
				return D.finir(m)
			end,
		},
		-- Palmier rônier : tronc fin annelé et renflé, feuilles en éventail, palmes sèches pendantes
		{
			nom = "PalmierRonier",
			f = function(r)
				local m = D.modele("PalmierRonier")
				local bois = V(r, "#8a7a62", 0.05)
				local h = E(r, 12, 14.5)
				D.tronc(m, r, 1.3, h, bois, { traits = 0 })
				for k = 1, 5 do
					C(m, 1.45, 0.25, 1.45, 0, h * k / 6, 0, D.nuance(bois, -0.12))
				end
				C(m, 1.8, 2.2, 1.8, 0, h * E(r, 0.45, 0.6), 0, D.nuance(bois, -0.05))
				C(m, 1.8, 1.2, 1.8, 0, h - 0.6, 0, "#5a4a3a")
				local vert = V(r, "#9aae3a", 0.06)
				local n = r:NextInteger(7, 8)
				local sommet = v3(0, h + 0.3, 0)
				for i = 1, n do
					local lac = i * 360 / n + E(r, -10, 10)
					local b = sommet + D.dir(lac, E(r, 10, 40)) * E(r, 3.5, 4.5)
					D.poutre(m, sommet, b, 2.4, 0.3, V(r, vert, 0.06))
					C(m, 1.4, 0.32, 1.4, b.X, b.Y - 0.16, b.Z, D.nuance(vert, 0.12), { rot = { 0, -lac, 0 } })
				end
				for k = 1, 3 do
					D.poutre(m, sommet - v3(0, 0.8, 0), sommet + D.dir(k * 120, -75) * 3.2, 1.6, 0.25, "#b8a06a")
				end
				D.touffes(m, r, 4, 1, 2.6, PAILLE)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Hautes herbes sèches avec épis
		{
			nom = "HautesHerbes",
			petit = true,
			f = function(r)
				local m = D.modele("HautesHerbes")
				C(m, 2.6, 0.3, 2.6, 0, 0, 0, "#b8963a")
				for _ = 1, r:NextInteger(8, 11) do
					local x, z = E(r, -1.1, 1.1), E(r, -1.1, 1.1)
					local h = E(r, 2, 4)
					local rot = { E(r, -14, 14), E(r, 0, 90), E(r, -14, 14) }
					C(m, 0.3, h, 0.3, x, 0.2, z, D.choix(r, { "#e2c25a", "#c9a640", "#d8b850" }), { rot = rot })
					if r:NextNumber() < 0.4 then
						C(m, 0.5, 0.8, 0.5, x, 0.2 + h - 0.2, z, "#f0d88a", { rot = rot })
					end
				end
				return D.finir(m)
			end,
		},
		-- Termitière : butte d'argile en étages bosselés, trous sombres, flèches latérales
		{
			nom = "Termitiere",
			f = function(r)
				local m = D.modele("Termitiere")
				local argile = V(r, "#b0703a", 0.05)
				local tailles = { { 3.8, 2.2 }, { 3, 2.2 }, { 2.2, 2 }, { 1.4, 1.6 } }
				local y = 0
				for i, t in tailles do
					D.masseEn(
						m,
						r,
						t[1],
						t[2],
						t[1],
						E(r, -0.2, 0.2),
						y,
						E(r, -0.2, 0.2),
						(i % 2 == 0) and argile or D.nuance(argile, 0.06),
						E(r, 0, 20),
						{ bosses = (i < 3) and 2 or 0, dessous = false }
					)
					y += t[2]
				end
				C(m, 1.4, 3.6, 1.4, 1.8, 0, 0.9, D.nuance(argile, -0.05))
				C(m, 0.8, 1.2, 0.8, 1.8, 3.6, 0.9, argile)
				C(m, 1, 2.4, 1, -1.6, 0, -1, D.nuance(argile, 0.04))
				C(m, 0.6, 0.6, 0.12, 0, 1, -1.95, "#3a2416")
				C(m, 0.5, 0.5, 0.12, 0.4, 3.4, -1.55, "#3a2416")
				D.cailloux(m, r, 3, 2.2, 3.2, TERRE)
				D.touffes(m, r, 4, 2.2, 3.4, PAILLE)
				return D.finir(m)
			end,
		},
		-- Rocher plat : grandes dalles décalées, fissure, herbes et cailloux
		{
			nom = "RocherPlat",
			f = function(r)
				local m = D.modele("RocherPlat")
				local pierre = V(r, "#a89070", 0.05)
				local L, P = E(r, 7, 9), E(r, 4.5, 6)
				D.masseEn(m, r, L, 1.3, P, 0, 0, 0, pierre, 0, { bosses = 3, dessous = false })
				C(m, L * 0.85, 1.2, P * 0.9, E(r, 0.6, 1.2), 1.8, 0.2, D.nuance(pierre, 0.07))
				C(m, 0.2, 1.25, P * 0.6, L * 0.1, 1.8, 0.2, D.nuance(pierre, -0.25))
				if r:NextNumber() < 0.6 then
					C(m, L * 0.5, 1, P * 0.6, E(r, 1.2, 2), 3, -0.3, D.nuance(pierre, 0.12))
				end
				D.cailloux(m, r, 3, L * 0.5, L * 0.7, pierre)
				D.touffes(m, r, 4, L * 0.45, L * 0.65, PAILLE)
				return D.finir(m)
			end,
		},
		-- Buisson sec : masses vert olive, brindilles, baies rouges
		{
			nom = "BuissonSec",
			petit = true,
			f = function(r)
				local m = D.modele("BuissonSec")
				local vert = V(r, "#9a8a4a", 0.06)
				D.masseEn(m, r, 2.4, 1.6, 2.2, 0, 0, 0, vert, E(r, 0, 45), { bosses = 2, dessous = false })
				D.masseEn(
					m,
					r,
					1.6,
					1.2,
					1.6,
					1.2,
					0,
					0.6,
					D.nuance(vert, 0.08),
					E(r, 0, 45),
					{ bosses = 1, dessous = false }
				)
				for i = 1, 4 do
					local b = v3(0, 1.4, 0) + D.dir(i * 90 + E(r, -20, 20), E(r, 40, 65)) * E(r, 1.4, 2)
					D.poutre(m, v3(0, 1.4, 0), b, 0.2, nil, "#6e5440")
				end
				for _ = 1, 3 do
					C(m, 0.4, 0.4, 0.4, E(r, -1, 1), E(r, 0.6, 1.6), D.choix(r, { -1.2, 1.2 }), "#c8302a")
				end
				return D.finir(m)
			end,
		},
		-- Point d'eau : rive de boue, eau, reflet, pierres, herbes et traces de sabots
		{
			nom = "PointDEau",
			f = function(r)
				local m = D.modele("PointDEau")
				local L, P = E(r, 6.5, 8), E(r, 4.5, 5.5)
				C(m, L + 1.4, 0.25, P + 1.4, 0, 0, 0, "#8a6a40")
				C(m, L, 0.1, P, 0, 0.25, 0, "#5aa0b0", { mat = Enum.Material.SmoothPlastic })
				C(m, L * 0.4, 0.11, P * 0.3, -L * 0.15, 0.25, P * 0.1, "#8ac8d4", { mat = Enum.Material.SmoothPlastic })
				for _ = 1, r:NextInteger(3, 4) do
					local t = E(r, 0.7, 1.2)
					C(
						m,
						t,
						t * 0.7,
						t,
						D.choix(r, { -1, 1 }) * (L / 2 + 0.3),
						0.2,
						E(r, -P / 2, P / 2),
						V(r, "#a89070", 0.1)
					)
				end
				for k = 1, 3 do
					C(m, 0.4, 0.08, 0.5, L / 2 + 1, 0.25, -P / 3 + k * 0.9, "#5a4428")
				end
				D.touffes(m, r, 5, L * 0.5, L * 0.65, PAILLE)
				return D.finir(m)
			end,
		},
	},
})

return "Savane chargée"
