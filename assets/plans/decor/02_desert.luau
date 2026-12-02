--!nocheck
-- Décor : Désert (zone 2). Après 00_outils.luau.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local SABLE = "#e8c26a"
local TURQUOISE = "#2ec4b6"

-- Épines blanches sur les faces d'une colonne de cactus (centre x, z ; largeur l ; de y0 à y1)
local function epines(m, r, x, z, l, y0, y1, n)
	for _ = 1, n do
		local face = r:NextInteger(1, 4)
		local y = E(r, y0 + 0.3, y1 - 0.3)
		local s = (face % 2 == 0) and 1 or -1
		if face <= 2 then
			C(m, 0.15, 0.15, 0.3, x + E(r, -l * 0.3, l * 0.3), y, z + s * (l / 2 + 0.1), "#fff6dc")
		else
			C(m, 0.3, 0.15, 0.15, x + s * (l / 2 + 0.1), y, z + E(r, -l * 0.3, l * 0.3), "#fff6dc")
		end
	end
end

D.biome("Desert", {
	arbres = {
		-- Cactus à bras (saguaro) : côtes plus claires, épines, bras coudés, fleur, petite butte de sable
		{
			nom = "Cactus",
			f = function(r)
				local m = D.modele("Cactus")
				local vert = V(r, "#4f9e3a", 0.06)
				local cote = D.nuance(vert, 0.16)
				local h = E(r, 8, 12)
				C(m, 2.4, h, 2.4, 0, 0, 0, vert, { nom = "Tronc" })
				C(m, 1.6, 0.8, 1.6, 0, h, 0, D.nuance(vert, 0.08))
				C(m, 0.35, h - 0.6, 0.2, 0, 0.3, -1.25, cote)
				C(m, 0.35, h - 0.6, 0.2, 0, 0.3, 1.25, cote)
				C(m, 0.2, h - 0.6, 0.35, 1.25, 0.3, 0, cote)
				C(m, 0.2, h - 0.6, 0.35, -1.25, 0.3, 0, cote)
				epines(m, r, 0, 0, 2.4, 0.5, h, 6)
				local sens = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
				local depart = r:NextInteger(1, 4)
				for i = 1, r:NextInteger(1, 3) do
					local s = sens[(depart + i * 2 - 1) % 4 + 1]
					local y = h * E(r, 0.3, 0.5)
					-- Bras : un coude horizontal qui s'écarte du tronc, puis une colonne qui remonte
					local l = E(r, 2.6, 3.4)
					local hb = E(r, 3, 5)
					local c = 1.2 + l / 2
					C(m, s[1] ~= 0 and l or 1.4, 1.4, s[2] ~= 0 and l or 1.4, s[1] * c, y, s[2] * c, vert)
					local b = 1.2 + l - 0.75
					C(m, 1.5, hb + 1.4, 1.5, s[1] * b, y, s[2] * b, V(r, vert, 0.04))
					C(m, 1, 0.5, 1, s[1] * b, y + 1.4 + hb, s[2] * b, D.nuance(vert, 0.08))
					epines(m, r, s[1] * b, s[2] * b, 1.5, y + 1.4, y + 1.4 + hb, 2)
				end
				if r:NextNumber() < 0.6 then
					local fleur = D.choix(r, { "#ff6fa8", "#fff3b0", "#ffd23a" })
					C(m, 1.4, 0.4, 0.5, 0, h + 0.8, 0, fleur)
					C(m, 0.5, 0.4, 1.4, 0, h + 0.8, 0, fleur)
					C(m, 0.4, 0.5, 0.4, 0, h + 0.85, 0, "#ffb02e")
				end
				C(m, 4, 0.5, 4, 0, 0, 0, D.nuance(SABLE, 0.06))
				D.cailloux(m, r, 2, 2.2, 3.2, "#c98f4d")
				return D.finir(m)
			end,
		},
		-- Palmier dattier : tronc annelé qui penche, couronne dense, grappes de dattes, palmes sèches
		{
			nom = "Palmier",
			f = function(r)
				local m = D.modele("Palmier")
				local n = r:NextInteger(5, 7)
				local lacet = E(r, 0, 360)
				local penche = D.dir(lacet, 0) * E(r, 0.25, 0.5)
				local pos = v3(0, 0, 0)
				local brun1, brun2 = V(r, "#a8784a"), V(r, "#8f633c")
				C(m, 2.8, 0.6, 2.8, 0, 0, 0, D.nuance(brun2, -0.1), { nom = "Tronc" })
				for i = 1, n do
					C(m, 1.9, 2.2, 1.9, pos.X, pos.Y, pos.Z, (i % 2 == 0) and brun1 or brun2)
					C(m, 2.1, 0.35, 2.1, pos.X, pos.Y + 1.85, pos.Z, D.nuance(brun2, -0.12))
					pos += v3(0, 2.1, 0) + penche * (i / n) * 1.6
				end
				local sommet = pos + v3(0, 0.3, 0)
				C(m, 2.4, 1.2, 2.4, sommet.X, sommet.Y - 0.8, sommet.Z, "#6f8a2e")
				local vert = V(r, "#3f9a2e", 0.06)
				local nb = r:NextInteger(7, 8)
				for i = 1, nb do
					local bout = D.palme(
						m,
						sommet,
						i * 360 / nb + E(r, -10, 10),
						E(r, 6.5, 8),
						1.8,
						V(r, vert, 0.08),
						E(r, 15, 30),
						E(r, -50, -30)
					)
					C(m, 0.8, 0.3, 0.8, bout.X, bout.Y - 0.3, bout.Z, D.nuance(vert, 0.15))
				end
				for k = 1, 3 do
					D.palme(
						m,
						sommet + v3(0, 0.4, 0),
						k * 120 + lacet,
						E(r, 3, 4),
						1.2,
						D.nuance(vert, 0.12),
						E(r, 55, 70),
						E(r, 20, 40)
					)
				end
				for k = 1, 2 do
					local a = D.dir(lacet + k * 140, 0) * 1.3
					D.poutre(m, sommet + v3(a.X, -1, a.Z), sommet + v3(a.X * 1.6, -3.8, a.Z * 1.6), 1.2, 1.2, "#e8a83a")
					C(
						m,
						1.4,
						1.4,
						1.4,
						sommet.X + a.X * 1.5,
						sommet.Y - 3.6,
						sommet.Z + a.Z * 1.5,
						D.choix(r, { "#c4652a", "#a84a22" })
					)
				end
				D.poutre(m, sommet + v3(0, -1, 0), sommet + D.dir(lacet + 200, -70) * 4.5, 1.4, 0.3, "#b89a5a")
				C(m, 4, 0.5, 4, 0, 0, 0, D.nuance(SABLE, 0.06))
				return D.finir(m)
			end,
		},
		-- Arbre sec : tronc gris tordu, branches et rameaux, touffes vert olive, pierres au pied
		{
			nom = "ArbreSec",
			f = function(r)
				local m = D.modele("ArbreSec")
				local bois = V(r, "#8a7560", 0.06)
				local h = E(r, 4, 5.5)
				D.tronc(m, r, 1.6, h, bois)
				local feuilles = r:NextNumber() < 0.65
				local base = v3(0, h - 0.3, 0)
				local n = r:NextInteger(3, 4)
				local depart = E(r, 0, 360)
				for i = 1, n do
					local lac = depart + i * 360 / n + E(r, -20, 20)
					local bout = base + D.dir(lac, E(r, 35, 60)) * E(r, 3.5, 4.5)
					D.poutre(m, base, bout, 0.8, nil, bois)
					local bout2 = bout + D.dir(lac + E(r, -40, 40), E(r, 50, 80)) * E(r, 1.5, 2.5)
					D.poutre(m, bout, bout2, 0.5, nil, bois)
					local bout3 = bout + D.dir(lac + 70, E(r, 10, 30)) * E(r, 1, 1.6)
					D.poutre(m, bout, bout3, 0.35, nil, bois)
					if feuilles then
						D.masseEn(
							m,
							r,
							2.2,
							1.1,
							2.2,
							bout2.X,
							bout2.Y - 0.3,
							bout2.Z,
							V(r, "#8a9a4a", 0.08),
							E(r, 0, 45),
							{ bosses = 1, dessous = false }
						)
					end
				end
				D.cailloux(m, r, 3, 1.4, 2.8, "#c98f4d")
				D.touffes(m, r, 2, 1.4, 2.6, "#b8a84a")
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Dune : couches de sable, rides plus claires, une touffe sèche
		{
			nom = "Dune",
			f = function(r)
				local m = D.modele("Dune")
				local sable = V(r, "#ecc67a", 0.04)
				local L, P = E(r, 9, 12), E(r, 5.5, 7)
				local dx = E(r, -1.2, 1.2)
				C(m, L, 1.1, P, 0, 0, 0, sable)
				C(m, L * 0.72, 1.1, P * 0.72, dx, 1.1, 0, D.nuance(sable, 0.05))
				C(m, L * 0.45, 1, P * 0.45, dx * 1.8, 2.2, 0, D.nuance(sable, 0.1))
				C(m, L * 0.2, 0.8, P * 0.25, dx * 2.4, 3.2, 0, D.nuance(sable, 0.14))
				for k = 1, 3 do
					C(
						m,
						L * (0.9 - k * 0.15),
						0.12,
						0.3,
						dx * k * 0.5,
						1.1 * k,
						-P * (0.42 - k * 0.1),
						D.nuance(sable, 0.2)
					)
				end
				D.touffes(m, r, 2, L * 0.4, L * 0.55, "#b8a84a")
				D.cailloux(m, r, 2, L * 0.4, L * 0.6, "#c98f4d")
				return D.finir(m)
			end,
		},
		-- Crâne de bœuf blanchi : orbites, naseaux, dents, cornes en trois morceaux
		{
			nom = "Crane",
			petit = true,
			f = function(r)
				local m = D.modele("Crane")
				local os = V(r, "#f4efe2", 0.03)
				local sombre = "#3a2f28"
				C(m, 2, 1.5, 1.8, 0, 0, 0, os)
				C(m, 1.6, 0.4, 1.4, 0, 1.5, 0.1, D.nuance(os, -0.05))
				C(m, 1.2, 1, 1.5, 0, 0, -1.6, os)
				C(m, 1.3, 0.3, 0.8, 0, 0, -1.9, D.nuance(os, -0.08))
				C(m, 0.5, 0.5, 0.1, -0.5, 0.8, -0.92, sombre)
				C(m, 0.5, 0.5, 0.1, 0.5, 0.8, -0.92, sombre)
				C(m, 0.3, 0.3, 0.1, -0.25, 0.45, -2.37, sombre)
				C(m, 0.3, 0.3, 0.1, 0.25, 0.45, -2.37, sombre)
				for k = -1, 1 do
					C(m, 0.2, 0.25, 0.1, k * 0.3, 0, -2.37, "#fffaf0")
				end
				local corne = "#e8dcc0"
				for _, s in { -1, 1 } do
					local a = v3(s * 1, 1.25, 0)
					local b = a + v3(s * 1.3, 0.2, 0)
					local c = b + v3(s * 0.6, 0.9, -0.3)
					D.poutre(m, a, b, 0.5, nil, corne)
					D.poutre(m, b, c, 0.4, nil, corne)
					D.poutre(m, c, c + v3(s * -0.1, 0.6, -0.3), 0.28, nil, "#d8c8a0")
				end
				C(m, 3, 0.25, 2.2, 0.3, 0, 0.6, D.nuance(SABLE, 0.08))
				return D.finir(m)
			end,
		},
		-- Petite pyramide de grès à gradins : arêtes plus sombres, porte encadrée, pointe dorée
		{
			nom = "Pyramide",
			f = function(r)
				local m = D.modele("Pyramide")
				local gres = V(r, "#d9b06a", 0.04)
				local l = E(r, 7.5, 8.5)
				local l0 = l
				local y = 0
				local k = 0
				while l > 1.2 do
					C(m, l, 1.4, l, 0, y, 0, (k % 2 == 0) and gres or D.nuance(gres, -0.06))
					C(m, l + 0.1, 0.2, l + 0.1, 0, y + 1.2, 0, D.nuance(gres, 0.1))
					y += 1.4
					l -= 1.6
					k += 1
				end
				C(m, 1.1, 1, 1.1, 0, y, 0, "#ffd23a")
				C(m, 0.6, 0.5, 0.6, 0, y + 1, 0, "#fff3b0")
				C(m, 2, 2.4, 0.25, 0, 0, -l0 / 2 - 0.05, D.nuance(gres, -0.2))
				C(m, 1.4, 1.9, 0.3, 0, 0, -l0 / 2 - 0.1, TURQUOISE)
				C(m, 0.4, 0.4, 0.1, 0, 2.6, -l0 / 2 - 0.1, TURQUOISE)
				for _ = 1, 2 do
					C(
						m,
						E(r, 1.5, 2.5),
						0.5,
						E(r, 1, 1.6),
						D.choix(r, { -1, 1 }) * (l0 / 2 + 0.6),
						0,
						E(r, -l0 / 3, l0 / 3),
						D.nuance(SABLE, 0.06)
					)
				end
				D.cailloux(m, r, 3, l0 * 0.6, l0 * 0.8, gres)
				return D.finir(m)
			end,
		},
		-- Oasis : eau turquoise, rives de sable et de pierres, jeune palmier, roseaux et herbes
		{
			nom = "Oasis",
			f = function(r)
				local m = D.modele("Oasis")
				local sable = V(r, "#e2bb6c", 0.03)
				local L, P = E(r, 7.5, 8.5), E(r, 5, 6)
				C(m, L + 1.8, 0.4, P + 1.8, 0, 0, 0, sable)
				C(m, L, 0.12, P, 0, 0.4, 0, TURQUOISE, { transp = 0.1, mat = Enum.Material.SmoothPlastic })
				C(m, L * 0.5, 0.13, P * 0.45, -L * 0.1, 0.4, 0, "#5ad8cc", { mat = Enum.Material.SmoothPlastic })
				for _ = 1, 4 do
					local t = E(r, 0.7, 1.1)
					C(
						m,
						t,
						t * 0.6,
						t,
						D.choix(r, { -1, 1 }) * (L / 2 + 0.4),
						0.3,
						E(r, -P / 2, P / 2),
						V(r, "#c98f4d", 0.1)
					)
				end
				for _ = 1, 3 do
					local cx, cz = E(r, -L / 2, L / 2), D.choix(r, { -1, 1 }) * (P / 2 + 0.5)
					C(m, 1.2, 0.7, 1.2, cx, 0.4, cz, "#58b83c")
					C(m, 0.22, E(r, 1.5, 2.6), 0.22, cx, 1.1, cz, "#3f9a2e")
					C(m, 0.35, 0.8, 0.35, cx, 2.2, cz, "#7a5a2a")
				end
				local px = L / 2 + 0.2
				C(m, 0.9, 3, 0.9, px, 0.4, -P / 2 - 0.2, "#a8784a")
				for k = 1, 5 do
					D.palme(m, v3(px, 3.4, -P / 2 - 0.2), k * 72, 3.2, 1, "#4fae38", 20, -40)
				end
				return D.finir(m)
			end,
		},
		-- Jarres en terre cuite : bandes turquoise, anses, couvercle, tesson cassé
		{
			nom = "Jarres",
			petit = true,
			f = function(r)
				local m = D.modele("Jarres")
				local places = { v3(0, 0, 0), v3(1.9, 0, 0.7), v3(-0.7, 0, 1.9) }
				for i = 1, r:NextInteger(2, 3) do
					local p = places[i]
					local s = (i == 1) and 1 or E(r, 0.6, 0.8)
					local terre = V(r, "#c8693a", 0.08)
					C(m, 1.4 * s, 0.4 * s, 1.4 * s, p.X, 0, p.Z, D.nuance(terre, -0.1))
					C(m, 1.9 * s, 1.8 * s, 1.9 * s, p.X, 0.3 * s, p.Z, terre)
					C(m, 2 * s, 0.3 * s, 2 * s, p.X, 1.1 * s, p.Z, TURQUOISE)
					C(m, 2 * s, 0.12 * s, 2 * s, p.X, 0.7 * s, p.Z, "#f4efe2")
					C(m, 1.1 * s, 0.6 * s, 1.1 * s, p.X, 2.1 * s, p.Z, terre)
					C(m, 1.5 * s, 0.3 * s, 1.5 * s, p.X, 2.7 * s, p.Z, D.nuance(terre, 0.1))
					C(m, 0.3 * s, 0.8 * s, 0.3 * s, p.X + 1.1 * s, 1.4 * s, p.Z, terre)
					C(m, 0.3 * s, 0.8 * s, 0.3 * s, p.X - 1.1 * s, 1.4 * s, p.Z, terre)
					if i == 1 and r:NextNumber() < 0.5 then
						C(m, 1.2, 0.3, 1.2, p.X, 3, p.Z, "#8a5a3c")
					end
				end
				C(m, 0.8, 0.2, 0.5, 1.2, 0, -1.4, "#c8693a", { rot = { 0, 30, 10 } })
				C(m, 2.2, 0.2, 1.8, 0.4, 0, -0.3, D.nuance(SABLE, 0.06))
				return D.finir(m)
			end,
		},
	},
})

return "Désert chargé"
