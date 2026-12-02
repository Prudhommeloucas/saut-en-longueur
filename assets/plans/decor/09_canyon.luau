--!nocheck
-- Décor : Canyon (zone 9). Après 00_outils.luau.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local STRATES = { "#a8522b", "#c86a3a", "#d49058", "#b85e32" }
local SABLE = "#d49058"
local SEC = "#c8a060"

D.biome("Canyon", {
	arbres = {
		-- Genévrier tordu : tronc en zigzag sur un rocher, touffes bleu-vert, baies bleues
		{
			nom = "Genevrier",
			f = function(r)
				local m = D.modele("Genevrier")
				local bois = V(r, "#7a5a44", 0.05)
				D.masseEn(m, r, 3, 1, 2.6, 0, 0, 0, STRATES[1], E(r, 0, 45), { bosses = 2, dessous = false })
				C(m, 1.6, 1.4, 1.6, 0, 0.8, 0, bois, { nom = "Tronc" })
				local lac = E(r, 0, 360)
				local a = v3(0, 2, 0)
				local b = a + D.dir(lac, 60) * E(r, 2.5, 3.5)
				local c = b + D.dir(lac + 150, 55) * E(r, 2.5, 3.5)
				local d = c + D.dir(lac + 20, 65) * E(r, 1.5, 2.5)
				D.poutre(m, a, b, 1.1, nil, bois)
				D.poutre(m, b, c, 0.9, nil, bois)
				D.poutre(m, c, d, 0.7, nil, bois)
				D.poutre(m, b, b + D.dir(lac - 60, 20) * 2, 0.5, nil, bois)
				local vert = V(r, "#5a8a6a", 0.06)
				for _, p in { b + D.dir(lac - 60, 20) * 2, c, d } do
					local s = E(r, 2.6, 3.4)
					D.masseEn(m, r, s, s * 0.55, s, p.X, p.Y - 0.4, p.Z, V(r, vert, 0.06), E(r, 0, 45), { bosses = 2 })
					C(m, 0.4, 0.4, 0.4, p.X + s / 2, p.Y, p.Z, "#4a6ac8")
				end
				D.cailloux(m, r, 3, 1.8, 3, STRATES[2])
				return D.finir(m)
			end,
		},
		-- Cactus cierge : colonnes à côtes claires, fleurs au sommet de certaines, épines
		{
			nom = "CactusCierge",
			f = function(r)
				local m = D.modele("CactusCierge")
				local vert = V(r, "#5a9a4a", 0.06)
				C(m, 3, 1, 3, 0, 0, 0, D.nuance(vert, -0.1), { nom = "Tronc" })
				local n = r:NextInteger(5, 7)
				for i = 1, n do
					local a = D.dir(i * 360 / n + E(r, -15, 15), 0) * ((i == 1) and 0 or 1)
					local h = (i == 1) and E(r, 8, 10) or E(r, 4.5, 8.5)
					local inc = (i == 1) and 0 or E(r, 4, 9)
					local base = v3(a.X, 0.6, a.Z)
					local dir = (v3(a.X, 0, a.Z) * math.sin(math.rad(inc)) + v3(0, math.cos(math.rad(inc)), 0)).Unit
					local bout = base + dir * h
					local col = V(r, vert, 0.04)
					D.poutre(m, base, bout, 1.1, nil, col)
					D.poutre(m, base + v3(0, 0.3, 0), bout - dir * 0.3, 1.25, 0.25, D.nuance(col, 0.14))
					C(m, 0.8, 0.4, 0.8, bout.X, bout.Y - 0.1, bout.Z, D.nuance(vert, 0.2))
					if r:NextNumber() < 0.35 then
						C(
							m,
							0.9,
							0.4,
							0.9,
							bout.X,
							bout.Y + 0.25,
							bout.Z,
							D.choix(r, { "#ff6fa8", "#fff3b0" }),
							{ rot = { 0, 45, 0 } }
						)
					end
				end
				D.cailloux(m, r, 3, 2, 3, SABLE)
				return D.finir(m)
			end,
		},
		-- Arbre de Josué : tronc hirsute, branches qui se divisent, touffes piquantes au bout
		{
			nom = "ArbreDeJosue",
			f = function(r)
				local m = D.modele("ArbreDeJosue")
				local bois = V(r, "#8a7a5a", 0.05)
				local h = E(r, 3.5, 4.5)
				D.tronc(m, r, 1.5, h, bois, { traits = 4 })
				C(m, 1.7, h * 0.4, 1.7, 0, h * 0.2, 0, D.nuance(bois, -0.1))
				local base = v3(0, h - 0.2, 0)
				local depart = E(r, 0, 360)
				for i = 1, r:NextInteger(2, 3) do
					local lac = depart + i * 130
					local b = base + D.dir(lac, E(r, 40, 60)) * E(r, 2.5, 3.5)
					D.poutre(m, base, b, 0.9, nil, bois)
					for k = 1, r:NextInteger(1, 2) do
						local c = b + D.dir(lac + (k == 1 and -35 or 35), E(r, 55, 75)) * E(r, 1.5, 2.5)
						D.poutre(m, b, c, 0.7, nil, bois)
						local touffe = V(r, "#4a6a3a", 0.06)
						C(m, 1.8, 1.4, 1.8, c.X, c.Y - 0.3, c.Z, touffe)
						C(m, 1.4, 1.4, 1.4, c.X, c.Y - 0.1, c.Z, D.nuance(touffe, 0.1), { rot = { 0, 45, 0 } })
						C(m, 0.5, 1.2, 0.5, c.X, c.Y + 0.9, c.Z, D.nuance(touffe, 0.18))
						C(m, 1, 0.6, 1, c.X, c.Y - 0.9, c.Z, "#8a7a4a")
					end
				end
				D.touffes(m, r, 3, 1.4, 2.6, SEC)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Pilier rocheux : strates en retrait et en saillie, chapeau de roche dure, éboulis
		{
			nom = "PilierRocheux",
			f = function(r)
				local m = D.modele("PilierRocheux")
				local y = 0
				local l = E(r, 3.8, 4.4)
				local n = r:NextInteger(5, 6)
				local depart = r:NextInteger(0, 3)
				for i = 1, n do
					local h = E(r, 1.4, 2.2)
					local c = STRATES[(depart + i) % 4 + 1]
					C(m, l, h, l * E(r, 0.85, 1), E(r, -0.15, 0.15), y, E(r, -0.15, 0.15), c)
					C(m, l + 0.3, 0.25, l * 0.9 + 0.3, 0, y + h - 0.25, 0, D.nuance(c, 0.1))
					y += h
					l *= E(r, 0.85, 0.95)
				end
				C(m, l * 1.8, 1.2, l * 1.6, 0, y, 0, "#7a3a22")
				C(m, l * 1.4, 0.4, l * 1.2, 0, y + 1.2, 0, "#8a4a2a")
				D.cailloux(m, r, 5, 2.4, 3.8, STRATES[2])
				return D.finir(m)
			end,
		},
		-- Petite arche de roche en strates, éboulis sous l'arche
		{
			nom = "Arche",
			f = function(r)
				local m = D.modele("Arche")
				local L = E(r, 8, 10)
				local h = E(r, 5.5, 7)
				for _, s in { -1, 1 } do
					local x = s * (L / 2 - 1.2)
					C(m, 2.8, 0.8, 2.8, x, 0, 0, STRATES[4])
					C(m, 2.4, h * 0.45, 2.4, x, 0.8, 0, STRATES[1])
					C(m, 2.2, h * 0.5, 2.2, x, 0.8 + h * 0.45, 0, STRATES[2])
				end
				C(m, L, 1.4, 2.4, 0, h + 0.6, 0, STRATES[3])
				C(m, L - 1, 1.2, 2.2, 0, h + 2, 0, STRATES[4])
				C(m, L - 2.6, 0.5, 2, 0, h + 0.1, 0, D.nuance(STRATES[3], -0.1))
				C(m, L - 3, 0.4, 1.8, 0, h + 3.2, 0, D.nuance(STRATES[1], 0.1))
				D.cailloux(m, r, 4, 0.5, L * 0.4, STRATES[2])
				return D.finir(m)
			end,
		},
		-- Buisson sec en boule (virevoltant), brindilles qui dépassent
		{
			nom = "Virevoltant",
			petit = true,
			f = function(r)
				local m = D.modele("Virevoltant")
				local c = V(r, "#c8a878", 0.06)
				local t = E(r, 1.8, 2.4)
				C(m, t, t, t, 0, 0, 0, c, { transp = 0.15, rot = { E(r, 0, 45), E(r, 0, 45), E(r, 0, 45) } })
				C(
					m,
					t * 0.9,
					t * 0.9,
					t * 0.9,
					0,
					0.1,
					0,
					D.nuance(c, -0.12),
					{ transp = 0.2, rot = { E(r, 0, 45), E(r, 0, 45), 45 } }
				)
				C(m, t * 0.7, t * 0.7, t * 0.7, 0.2, 0.3, 0.1, D.nuance(c, 0.1), { rot = { 45, E(r, 0, 45), 0 } })
				for i = 1, 5 do
					local o = v3(0, t / 2, 0)
					D.poutre(m, o, o + D.dir(i * 72, E(r, -30, 50)) * (t * 0.75), 0.15, nil, "#8a6a4a")
				end
				return D.finir(m)
			end,
		},
		-- Cactus raquette (figuier de Barbarie) : raquettes à points d'épines, fruits
		{
			nom = "CactusRaquette",
			petit = true,
			f = function(r)
				local m = D.modele("CactusRaquette")
				local vert = V(r, "#6aa84a", 0.06)
				local fruit = D.choix(r, { "#e83a6a", "#ffb02e" })
				local pieces = {
					{ 0, 0, 0, 0 },
					{ 0.9, 2, 0, -25 },
					{ -0.9, 2, 0, 25 },
					{ 0.4, 3.8, 0, -10 },
					{ 1.8, 3.6, 0, -40 },
					{ -1.6, 3.8, 0, 35 },
				}
				for i = 1, r:NextInteger(4, 6) do
					local p = pieces[i]
					local rot = { 0, E(r, -20, 20), p[4] }
					C(m, 1.8, 2.3, 0.5, p[1], p[2], p[3], V(r, vert, 0.05), { rot = rot })
					C(m, 1.3, 1.6, 0.55, p[1], p[2] + 0.35, p[3], D.nuance(vert, 0.12), { rot = rot })
					if i >= 3 and r:NextNumber() < 0.6 then
						C(m, 0.5, 0.6, 0.5, p[1], p[2] + 2.2, p[3], fruit)
					end
				end
				C(m, 2.6, 0.3, 1.6, 0, 0, 0, SABLE)
				return D.finir(m)
			end,
		},
		-- Rocher en strates : couches de couleurs, fissure, cailloux et herbe sèche
		{
			nom = "RocherEnStrates",
			f = function(r)
				local m = D.modele("RocherEnStrates")
				local L, P = E(r, 4.5, 5.5), E(r, 3.2, 4)
				local lac = E(r, 0, 40)
				local y = 0
				local depart = r:NextInteger(0, 3)
				for i = 1, 4 do
					local h = E(r, 0.7, 1.1)
					C(
						m,
						L,
						h,
						P,
						E(r, -0.2, 0.2),
						y,
						E(r, -0.2, 0.2),
						STRATES[(depart + i) % 4 + 1],
						{ rot = { 0, lac, 0 } }
					)
					y += h
					L *= 0.86
					P *= 0.9
				end
				C(m, 0.2, y * 0.8, P * 0.6, 0.3, 0.2, 0, "#6a2a18", { rot = { 0, lac, 0 } })
				D.cailloux(m, r, 4, L * 0.7, L * 1.1, STRATES[3])
				D.touffes(m, r, 3, L * 0.7, L * 1.1, SEC)
				return D.finir(m)
			end,
		},
	},
})

return "Canyon chargé"
