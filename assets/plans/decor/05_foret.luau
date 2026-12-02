--!nocheck
-- Décor : Forêt (zone 5). Après 00_outils.luau.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local TERRE = "#6b4423"
local COEUR = "#c79a64"
local MOUSSE = "#4e9a30"
local HERBE = "#3a8f2c"

D.biome("Foret", {
	arbres = {
		-- Grand chêne : tronc épais à racines, trou dans l'écorce, grosses branches, houppier en masses
		{
			nom = "GrandChene",
			f = function(r)
				local m = D.modele("GrandChene")
				local bois = V(r, TERRE, 0.05)
				local h = E(r, 6, 7.5)
				D.tronc(m, r, 2.8, h, bois, { traits = 4 })
				C(m, 0.9, 1.1, 0.15, 0.3, h * 0.5, -1.45, "#2a1a10")
				C(m, 2.9, 0.5, 0.4, 0, 0.8, 1.3, MOUSSE)
				D.poutre(m, v3(0, h - 1.5, 0), v3(3, h + 1.5, 0.6), 1.2, nil, bois)
				D.poutre(m, v3(0, h - 1, 0), v3(-2.6, h + 1.8, -1), 1.2, nil, bois)
				D.poutre(m, v3(0, h - 0.5, 0), v3(0.4, h + 2.5, 2.4), 1, nil, bois)
				local verts = { "#2f7d24", "#3a8f2c", "#276b1e" }
				local w = E(r, 9, 10.5)
				D.masseEn(m, r, w, 4.6, w * 0.9, 0, h + 1, 0, V(r, verts[1], 0.05), E(r, -10, 10), { bosses = 4 })
				for i = 1, 3 do
					local d = D.dir(i * 120 + E(r, -20, 20), 0) * w * 0.32
					local b = w * E(r, 0.48, 0.6)
					D.masseEn(
						m,
						r,
						b,
						3.6,
						b,
						d.X,
						h + E(r, 2.5, 4),
						d.Z,
						V(r, verts[(i % 3) + 1], 0.06),
						E(r, 0, 45),
						{ bosses = 2, dessous = false }
					)
				end
				D.masseEn(
					m,
					r,
					w * 0.55,
					2.8,
					w * 0.5,
					E(r, -1, 1),
					h + 6,
					E(r, -1, 1),
					V(r, verts[2], 0.05),
					0,
					{ bosses = 2, dessous = false }
				)
				for _ = 1, r:NextInteger(2, 4) do
					local d = D.dir(E(r, 0, 360), 0) * (w / 2 + 0.3)
					C(m, 0.5, 0.7, 0.5, d.X, h + E(r, 1, 3), d.Z, "#8a5a2a")
				end
				D.touffes(m, r, 4, 2, 3.4, HERBE)
				return D.finir(m)
			end,
		},
		-- Sapin : étages vert sombre qui tournent, bords à aiguilles, pommes de pin
		{
			nom = "Sapin",
			f = function(r)
				local m = D.modele("Sapin")
				D.tronc(m, r, 1.6, 3, V(r, "#5a3a22"), { traits = 2 })
				local vert = V(r, "#1f5e2a", 0.06)
				local n = r:NextInteger(5, 6)
				local l = E(r, 8.5, 9.5)
				local y = 2.6
				for i = 1, n do
					local rot = (i % 2 == 0) and 45 or 0
					C(m, l, 2.4, l, 0, y, 0, V(r, vert, 0.04), { rot = { 0, rot, 0 } })
					C(m, l * 0.86, 0.4, l * 0.86, 0, y - 0.4, 0, D.nuance(vert, -0.2), { rot = { 0, rot, 0 } })
					C(m, l * 0.6, 0.4, l * 0.6, 0, y + 2.4, 0, D.nuance(vert, 0.1), { rot = { 0, rot, 0 } })
					if i <= 3 and r:NextNumber() < 0.6 then
						local cf = CFrame.Angles(0, math.rad(rot), 0) * CFrame.new(l / 2 - 0.3, 0, E(r, -l / 4, l / 4))
						C(m, 0.6, 0.9, 0.6, cf.X, y - 0.9, cf.Z, "#7a4a22")
					end
					y += 2.3
					l -= 7 / n
				end
				C(m, 1, 1.8, 1, 0, y, 0, D.nuance(vert, 0.12))
				D.touffes(m, r, 3, 1.4, 3, HERBE)
				D.cailloux(m, r, 2, 2.5, 4, "#7a4a22")
				return D.finir(m)
			end,
		},
		-- Bouleau : tronc blanc à marques noires, rameaux fins, feuillage vert tendre en hauteur
		{
			nom = "Bouleau",
			f = function(r)
				local m = D.modele("Bouleau")
				local h = E(r, 10, 13)
				D.tronc(m, r, 1.3, h, "#ecebe4", { traits = 0 })
				for _ = 1, r:NextInteger(6, 8) do
					local face = r:NextInteger(1, 4)
					local y = E(r, 0.5, h - 2)
					local w = E(r, 0.5, 0.9)
					local s = (face % 2 == 0) and 1 or -1
					if face <= 2 then
						C(m, w, 0.3, 0.1, E(r, -0.3, 0.3), y, s * 0.68, "#2a2a2a")
					else
						C(m, 0.1, 0.3, w, s * 0.68, y, E(r, -0.3, 0.3), "#2a2a2a")
					end
				end
				for k = 1, 3 do
					local a = v3(0, h * (0.5 + k * 0.12), 0)
					D.poutre(m, a, a + D.dir(k * 130, 45) * 2.2, 0.35, nil, "#ecebe4")
				end
				local vert = V(r, "#8fd14a", 0.06)
				for i = 1, 3 do
					local s = E(r, 3.8, 5)
					local d = D.dir(i * 120 + E(r, 0, 60), 0) * (i == 1 and 0 or 1.8)
					D.masseEn(
						m,
						r,
						s,
						s * 0.85,
						s,
						d.X,
						h - 4 + i * 1.3,
						d.Z,
						V(r, vert, 0.06),
						E(r, 0, 45),
						{ bosses = 2, dessous = (i == 1) }
					)
				end
				D.touffes(m, r, 3, 1, 2.4, HERBE)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Souche moussue : cernes, mousse qui coule, champignons, petite fougère
		{
			nom = "SoucheMoussue",
			f = function(r)
				local m = D.modele("SoucheMoussue")
				local bois = V(r, TERRE, 0.05)
				local l, h = E(r, 3, 3.6), E(r, 1.6, 2.4)
				D.tronc(m, r, l, h, bois, { traits = 3 })
				C(m, l - 0.5, 0.15, l - 0.5, 0, h, 0, COEUR)
				C(m, l * 0.5, 0.17, l * 0.5, 0, h + 0.01, 0, D.nuance(COEUR, -0.12))
				C(m, l * 0.6, 0.4, l * 0.5, -l * 0.15, h, l * 0.15, MOUSSE)
				C(m, 0.4, l * 0.5, l * 0.6, l / 2 + 0.05, 0, 0, MOUSSE)
				for k = 1, 3 do
					local s = 1 - k * 0.2
					C(m, 0.35 * s, 0.9 * s, 0.35 * s, l / 2 + 0.6 + k * 0.3, 0, -0.6 + k * 0.4, "#f2ead8")
					C(m, 1.1 * s, 0.4, 1.1 * s, l / 2 + 0.6 + k * 0.3, 0.9 * s, -0.6 + k * 0.4, "#d6332e")
				end
				C(m, 1.2, 0.25, 0.5, -l / 2 - 0.2, h * 0.5, 0, "#e8a050")
				D.touffes(m, r, 4, l * 0.6, l, HERBE)
				return D.finir(m)
			end,
		},
		-- Champignons : chapeaux rouges à points blancs (ou bruns), dessous clair, mousse au pied
		{
			nom = "Champignons",
			petit = true,
			f = function(r)
				local m = D.modele("Champignons")
				local rouge = r:NextNumber() < 0.65
				C(m, 3.2, 0.25, 3, 0, 0, 0, MOUSSE)
				for i = 1, r:NextInteger(3, 5) do
					local a = D.dir(i * 95, 0) * ((i == 1) and 0 or E(r, 0.9, 1.4))
					local s = (i == 1) and 1 or E(r, 0.5, 0.8)
					local h = 1.6 * s
					local chapeau = rouge and "#d6332e" or V(r, "#9a6a3a", 0.1)
					C(m, 0.6 * s, h, 0.6 * s, a.X, 0.2, a.Z, "#f2ead8")
					C(m, 1.7 * s, 0.2, 1.7 * s, a.X, h + 0.2, a.Z, "#f6e8d0")
					C(m, 2 * s, 0.7 * s, 2 * s, a.X, h + 0.4, a.Z, chapeau)
					C(m, 1.2 * s, 0.3 * s, 1.2 * s, a.X, h + 0.4 + 0.7 * s, a.Z, chapeau)
					if rouge then
						C(m, 0.35 * s, 0.1, 0.35 * s, a.X - 0.5 * s, h + 0.4 + 0.7 * s, a.Z + 0.6 * s, "#ffffff")
						C(m, 0.35 * s, 0.1, 0.35 * s, a.X + 0.6 * s, h + 0.4 + 0.7 * s, a.Z - 0.4 * s, "#ffffff")
					end
				end
				return D.finir(m)
			end,
		},
		-- Fougère : frondes à folioles en couronne
		{
			nom = "Fougere",
			petit = true,
			f = function(r)
				local m = D.modele("Fougere")
				local vert = V(r, "#3a9a30", 0.06)
				C(m, 1, 0.5, 1, 0, 0, 0, "#2a6a22")
				local n = r:NextInteger(6, 7)
				local depart = E(r, 0, 360)
				for i = 1, n do
					local lac = depart + i * 360 / n
					local o = v3(0, 0.3, 0)
					local b = o + D.dir(lac, E(r, 40, 60)) * E(r, 1.8, 2.3)
					local c = b + D.dir(lac, E(r, -10, 10)) * E(r, 1.2, 1.6)
					D.poutre(m, o, b, 0.7, 0.2, V(r, vert, 0.05))
					D.poutre(m, b, c, 0.55, 0.2, D.nuance(vert, 0.1))
					D.poutre(m, b, b + D.dir(lac + 60, 20) * 0.9, 0.4, 0.15, D.nuance(vert, 0.05))
					D.poutre(m, b, b + D.dir(lac - 60, 20) * 0.9, 0.4, 0.15, D.nuance(vert, 0.05))
				end
				return D.finir(m)
			end,
		},
		-- Rocher moussu : mousse dessus et qui coule, cailloux, petite fleur blanche
		{
			nom = "RocherMoussu",
			f = function(r)
				local m = D.modele("RocherMoussu")
				local gris = V(r, "#8a8f88", 0.06)
				local a = E(r, 3, 4)
				local lac = E(r, 0, 60)
				D.masseEn(m, r, a, a * 0.7, a * 0.85, 0, 0, 0, gris, lac, { bosses = 2, dessous = false })
				D.masseEn(
					m,
					r,
					a * 0.6,
					a * 0.45,
					a * 0.55,
					a * 0.45,
					0,
					-a * 0.4,
					D.nuance(gris, -0.08),
					lac + 25,
					{ bosses = 1, dessous = false }
				)
				C(m, a * 0.8, 0.35, a * 0.6, -a * 0.05, a * 0.7 + 0.5, 0, MOUSSE, { rot = { 0, lac, 0 } })
				for k = 1, 3 do
					C(
						m,
						0.5,
						E(r, 0.6, 1.4),
						0.5,
						-a * 0.3 + k * a * 0.2,
						a * 0.7 + 0.5 - 1,
						-a * 0.42,
						MOUSSE,
						{ rot = { 0, lac, 0 } }
					)
				end
				C(m, 0.5, 0.3, 0.5, 0, a * 0.7 + 0.85, 0, "#ffffff", { rot = { 0, 45, 0 } })
				D.cailloux(m, r, 3, a * 0.6, a, gris)
				D.touffes(m, r, 3, a * 0.6, a, HERBE)
				return D.finir(m)
			end,
		},
		-- Tronc couché : écorce, cernes aux bouts, bout creux, mousse, champignons en console
		{
			nom = "TroncCouche",
			f = function(r)
				local m = D.modele("TroncCouche")
				local bois = V(r, TERRE, 0.05)
				local L = E(r, 7, 9.5)
				C(m, L, 2.2, 2.2, 0, 0, 0, bois)
				for k = 1, 4 do
					C(m, 0.3, 2.3, 2.3, -L / 2 + k * L / 5, -0.05, 0, D.nuance(bois, -0.12))
				end
				C(m, 0.15, 1.8, 1.8, L / 2 + 0.05, 0.2, 0, COEUR)
				C(m, 0.16, 0.8, 0.8, L / 2 + 0.06, 0.7, 0, D.nuance(COEUR, -0.15))
				C(m, 0.15, 1.6, 1.6, -L / 2 - 0.05, 0.3, 0, "#2a1a10")
				C(m, L * 0.45, 0.3, 1.6, E(r, -L / 5, L / 5), 2.2, 0, MOUSSE)
				for k = 1, 3 do
					C(m, 1, 0.25, 0.7, -L / 4 + k * 1.1, 0.8 + k * 0.3, -1.4, "#e8a050")
				end
				D.poutre(m, v3(L * 0.2, 1.8, 0.6), v3(L * 0.25, 3.2, 1.6), 0.5, nil, bois)
				D.touffes(m, r, 4, 1.4, L * 0.5, HERBE)
				return D.finir(m)
			end,
		},
	},
})

return "Forêt chargée"
