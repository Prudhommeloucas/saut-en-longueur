--!nocheck
-- Décor : Marais (zone 8). Après 00_outils.luau.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local EAU = "#3a6a5a"
local BOUE = "#4f4a2e"
local MOUSSE = "#9aa88a"
local HERBE = "#6a8a3a"

D.biome("Marais", {
	arbres = {
		-- Cyprès chauve : pied évasé, « genoux » autour, houppier clairsemé en plateaux, mousse qui pend
		{
			nom = "Cypres",
			f = function(r)
				local m = D.modele("Cypres")
				local bois = V(r, "#6a5a44", 0.05)
				C(m, 3.6, 1.2, 3.6, 0, 0, 0, D.nuance(bois, -0.06), { nom = "Tronc" })
				C(m, 2.8, 1.2, 2.8, 0, 1.2, 0, bois)
				local h = E(r, 9, 10.5)
				D.tronc(m, r, 2, h, bois, { racines = false, traits = 3, y = 2 })
				for _ = 1, r:NextInteger(3, 4) do
					local d = D.dir(E(r, 0, 360), 0) * E(r, 2.8, 3.8)
					local hh = E(r, 0.9, 1.6)
					C(m, 0.8, hh, 0.8, d.X, 0, d.Z, D.nuance(bois, 0.06))
					C(m, 0.5, 0.4, 0.5, d.X, hh, d.Z, D.nuance(bois, 0.12))
				end
				local vert = V(r, "#5a7a2a", 0.06)
				local haut = h + 2
				for i = 1, 3 do
					local d = D.dir(i * 130 + E(r, 0, 40), 0) * (i == 1 and 0 or 2.6)
					local w = E(r, 4.5, 6)
					local y = haut - (i - 1) * 2
					if i > 1 then
						D.poutre(m, v3(0, y - 1, 0), v3(d.X, y, d.Z), 0.5, nil, bois)
					end
					D.masseEn(m, r, w, 1.4, w * 0.8, d.X, y, d.Z, V(r, vert, 0.06), E(r, 0, 45), { bosses = 2 })
					for k = 1, 2 do
						C(
							m,
							0.35,
							E(r, 1.8, 3),
							0.35,
							d.X + (k == 1 and 1 or -1) * (w / 2 - 0.4),
							y - 2.6,
							d.Z + E(r, -1, 1),
							MOUSSE
						)
					end
				end
				return D.finir(m)
			end,
		},
		-- Saule pleureur : houppier rond et rideaux de feuilles de longueurs variées
		{
			nom = "Saule",
			f = function(r)
				local m = D.modele("Saule")
				local bois = V(r, "#6b5a3a", 0.05)
				local h = E(r, 5, 6)
				D.tronc(m, r, 2, h, bois)
				D.poutre(m, v3(0, h - 1, 0), v3(2.4, h + 1, 0), 0.8, nil, bois)
				D.poutre(m, v3(0, h - 1, 0), v3(-2.2, h + 1.2, 0.8), 0.8, nil, bois)
				local vert = V(r, "#8aa83a", 0.06)
				local w = E(r, 8.5, 9.5)
				D.masseEn(m, r, w, 3, w, 0, h, 0, vert, 0, { bosses = 3 })
				D.masseEn(
					m,
					r,
					w * 0.6,
					1.6,
					w * 0.6,
					0,
					h + 3.4,
					0,
					D.nuance(vert, 0.08),
					0,
					{ bosses = 2, dessous = false }
				)
				local n = r:NextInteger(12, 14)
				for i = 1, n do
					local a = (i - 0.5) / n * 4
					local cote = math.floor(a)
					local t = (a - cote) * w - w / 2
					local x, z
					if cote == 0 then
						x, z = t, -w / 2
					elseif cote == 1 then
						x, z = w / 2, t
					elseif cote == 2 then
						x, z = -t, w / 2
					else
						x, z = -w / 2, -t
					end
					local l = E(r, 3.5, 6.5)
					local ox, oz = (cote % 2 == 1) and 0.4 or 1, (cote % 2 == 1) and 1 or 0.4
					local c = V(r, vert, 0.1)
					C(m, ox, l, oz, x, h + 1 - l, z, c)
					C(m, ox * 0.6, 0.6, oz * 0.6, x, h + 0.4 - l, z, D.nuance(c, 0.12))
				end
				D.touffes(m, r, 4, 2, 3.5, HERBE)
				return D.finir(m)
			end,
		},
		-- Arbre mort : tronc gris qui penche, cavité, champignons en console, branches cassées
		{
			nom = "ArbreMort",
			f = function(r)
				local m = D.modele("ArbreMort")
				local bois = V(r, "#7a7468", 0.06)
				local h = E(r, 7, 9.5)
				local lac = E(r, 0, 360)
				D.tronc(m, r, 1.9, 1.4, bois, { traits = 1 })
				local sommet = v3(0, h, 0) + D.dir(lac, 0) * 1.2
				D.poutre(m, v3(0, 0.8, 0), sommet, 1.5, nil, bois)
				C(m, 1.2, 0.8, 1, sommet.X, sommet.Y - 0.2, sommet.Z, D.nuance(bois, 0.12), { rot = { 0, 0, 20 } })
				local p = v3(0, 0.8, 0):Lerp(sommet, 0.35)
				local d = D.dir(lac + 90, 0)
				C(m, 0.8, 1, 0.8, p.X + d.X * 0.6, p.Y, p.Z + d.Z * 0.6, "#2a2418")
				for k = 1, 2 do
					local q = v3(0, 0.8, 0):Lerp(sommet, 0.2 + k * 0.15)
					C(m, 1.2, 0.25, 0.9, q.X - d.X * 0.8, q.Y, q.Z - d.Z * 0.8, D.choix(r, { "#e8a050", "#d8c8a0" }))
				end
				for i = 1, r:NextInteger(3, 4) do
					local a = v3(0, 0.8, 0):Lerp(sommet, E(r, 0.45, 0.85))
					local b = a + D.dir(lac + i * 100 + E(r, -20, 20), E(r, 15, 45)) * E(r, 2, 3.5)
					D.poutre(m, a, b, 0.6, nil, bois)
					if r:NextNumber() < 0.5 then
						D.poutre(m, b, b + D.dir(lac + i * 100 + 50, 60) * 1.2, 0.4, nil, bois)
					end
					C(m, 0.3, E(r, 1, 2), 0.3, b.X, b.Y - 2, b.Z, MOUSSE)
				end
				C(m, 2, 0.6, 0.8, 2, 0, -1, D.nuance(bois, -0.05), { rot = { 0, 30, 0 } })
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Roseaux et massettes, feuilles en lame
		{
			nom = "Roseaux",
			petit = true,
			f = function(r)
				local m = D.modele("Roseaux")
				C(m, 2.8, 0.2, 2.8, 0, 0, 0, BOUE)
				for _ = 1, r:NextInteger(6, 9) do
					local x, z = E(r, -1.2, 1.2), E(r, -1.2, 1.2)
					local h = E(r, 3, 5)
					local rot = { E(r, -6, 6), 0, E(r, -6, 6) }
					C(m, 0.3, h, 0.3, x, 0, z, V(r, HERBE, 0.08), { rot = rot })
					if r:NextNumber() < 0.5 then
						C(m, 0.6, 1.2, 0.6, x, h - 1.4, z, "#6a4a2a", { rot = rot })
						C(m, 0.15, 0.5, 0.15, x, h - 0.2, z, HERBE, { rot = rot })
					end
				end
				for _ = 1, 3 do
					C(
						m,
						0.4,
						E(r, 1.5, 2.5),
						0.15,
						E(r, -1, 1),
						0,
						E(r, -1, 1),
						D.nuance(HERBE, 0.1),
						{ rot = { E(r, -20, 20), E(r, 0, 90), 0 } }
					)
				end
				return D.finir(m)
			end,
		},
		-- Mare aux nénuphars : feuilles échancrées, fleurs roses, rive de boue et d'herbes
		{
			nom = "Nenuphars",
			f = function(r)
				local m = D.modele("Nenuphars")
				local L, P = E(r, 6, 7.5), E(r, 4.5, 5.5)
				C(m, L + 1.2, 0.2, P + 1.2, 0, 0, 0, BOUE)
				C(m, L, 0.12, P, 0, 0.2, 0, EAU, { mat = Enum.Material.SmoothPlastic, transp = 0.05 })
				C(m, L * 0.4, 0.13, P * 0.3, L * 0.15, 0.2, -P * 0.15, "#5a8a7a", { mat = Enum.Material.SmoothPlastic })
				for _ = 1, r:NextInteger(3, 4) do
					local x, z = E(r, -L / 3, L / 3), E(r, -P / 3, P / 3)
					local rot = E(r, 0, 90)
					local feuille = V(r, "#4a9a3a", 0.08)
					C(m, 1.6, 0.15, 1.6, x, 0.3, z, feuille, { rot = { 0, rot, 0 } })
					C(m, 0.5, 0.16, 0.5, x, 0.3, z, EAU, { rot = { 0, rot, 0 } })
				end
				for _ = 1, 2 do
					local x, z = E(r, -L / 4, L / 4), E(r, -P / 4, P / 4)
					C(m, 0.9, 0.4, 0.9, x, 0.4, z, "#f08ab0", { rot = { 0, 45, 0 } })
					C(m, 0.4, 0.3, 0.4, x, 0.7, z, "#ffd23a")
				end
				D.touffes(m, r, 5, L * 0.5, L * 0.6, HERBE)
				return D.finir(m)
			end,
		},
		-- Tronc mort couché : écorce qui se décolle, bout cassé, mousse, champignons orange
		{
			nom = "TroncMort",
			f = function(r)
				local m = D.modele("TroncMort")
				local bois = V(r, "#5a4a36", 0.05)
				local L = E(r, 6.5, 8.5)
				C(m, L, 2, 2, 0, 0, 0, bois)
				for k = 1, 3 do
					C(m, 0.3, 2.1, 2.1, -L / 2 + k * L / 4, -0.05, 0, D.nuance(bois, -0.12))
				end
				C(m, 1.4, 1.6, 1.6, L / 2 + 0.5, 0, 0, D.nuance(bois, -0.1), { rot = { 0, 0, -25 } })
				C(m, 0.15, 1.4, 1.4, -L / 2 - 0.05, 0.3, 0, "#2a2418")
				C(m, L * 0.5, 0.3, 1.6, -L * 0.15, 2, 0, "#5a7a2a")
				C(m, 0.4, 1.2, 1.2, -L * 0.15, 0.9, 1.05, "#5a7a2a")
				for k = 1, 3 do
					C(m, 0.9, 0.25, 0.7, -L / 4 + k * 1.1, 0.7 + k * 0.25, -1.2, "#e8822a")
				end
				D.touffes(m, r, 4, 1.2, L * 0.5, HERBE)
				return D.finir(m)
			end,
		},
		-- Flaque de boue : centre plus sombre, bulles, herbes au bord
		{
			nom = "FlaqueDeBoue",
			petit = true,
			f = function(r)
				local m = D.modele("FlaqueDeBoue")
				local L, P = E(r, 4, 5.5), E(r, 3, 4)
				C(m, L, 0.2, P, 0, 0, 0, BOUE)
				C(m, L * 0.6, 0.22, P * 0.55, E(r, -0.4, 0.4), 0, 0, "#3a3624")
				for _ = 1, r:NextInteger(3, 4) do
					local t = E(r, 0.3, 0.6)
					C(m, t, t * 0.6, t, E(r, -L / 4, L / 4), 0.2, E(r, -P / 4, P / 4), "#5a5436")
				end
				D.touffes(m, r, 4, L * 0.45, L * 0.6, HERBE)
				return D.finir(m)
			end,
		},
		-- Grands champignons beiges tachetés, en touffe sur la mousse
		{
			nom = "ChampignonsDuMarais",
			petit = true,
			f = function(r)
				local m = D.modele("ChampignonsDuMarais")
				C(m, 3, 0.25, 3, 0, 0, 0, "#5a7a2a")
				for i = 1, r:NextInteger(4, 6) do
					local a = D.dir(i * 70 + E(r, -15, 15), 0) * ((i == 1) and 0 or E(r, 0.8, 1.3))
					local h = (i == 1) and E(r, 2.5, 3.2) or E(r, 1.2, 2.2)
					local chapeau = V(r, "#c8b48a", 0.08)
					C(m, 0.45, h, 0.45, a.X, 0.2, a.Z, "#e8dcc0")
					C(m, 1.4, 0.45, 1.4, a.X, h + 0.2, a.Z, chapeau)
					C(m, 0.8, 0.3, 0.8, a.X, h + 0.65, a.Z, D.nuance(chapeau, -0.1))
					if i <= 2 then
						C(m, 0.3, 0.08, 0.3, a.X + 0.35, h + 0.65, a.Z, "#8a6a4a")
					end
				end
				return D.finir(m)
			end,
		},
	},
})

return "Marais chargé"
