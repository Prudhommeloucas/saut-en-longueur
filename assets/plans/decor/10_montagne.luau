--!nocheck
-- Décor : Montagne (zone 10). Après 00_outils.luau.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local NEIGE = "#f6fbff"
local OMBRE = "#d6e6f3"
local ROC = "#8a8f96"
local HERBE = "#5aa84a"

D.biome("Montagne", {
	arbres = {
		-- Sapin de montagne : étroit et haut, étages tournés à bords sombres, neige sur chaque étage
		{
			nom = "SapinDeMontagne",
			f = function(r)
				local m = D.modele("SapinDeMontagne")
				D.tronc(m, r, 1.4, 3, V(r, "#5a3e2a"), { traits = 2 })
				local vert = V(r, "#24603a", 0.06)
				local n = r:NextInteger(6, 7)
				local l = E(r, 6.5, 7.5)
				local y = 2.4
				for i = 1, n do
					local rot = (i % 2 == 0) and 45 or 0
					C(m, l, 2, l, 0, y, 0, V(r, vert, 0.04), { rot = { 0, rot, 0 } })
					C(m, l * 0.86, 0.35, l * 0.86, 0, y - 0.35, 0, D.nuance(vert, -0.2), { rot = { 0, rot, 0 } })
					if r:NextNumber() < 0.7 then
						C(
							m,
							l * 0.7,
							0.35,
							l * 0.7,
							E(r, -0.3, 0.3),
							y + 2,
							E(r, -0.3, 0.3),
							NEIGE,
							{ rot = { 0, rot, 0 } }
						)
					end
					y += 1.9
					l -= 5.5 / n
				end
				C(m, 0.9, 1.6, 0.9, 0, y, 0, D.nuance(vert, 0.1))
				C(m, 0.6, 0.4, 0.6, 0, y + 1.6, 0, NEIGE)
				C(m, 4, 0.4, 3.6, 0, 0, 0, NEIGE)
				D.cailloux(m, r, 2, 2, 3.2, ROC)
				return D.finir(m)
			end,
		},
		-- Mélèze : tronc droit, branches horizontales en étages avec touffes jaune d'or, petites pommes
		{
			nom = "Meleze",
			f = function(r)
				local m = D.modele("Meleze")
				local bois = V(r, "#7a4a2a", 0.05)
				local h = E(r, 11, 13.5)
				D.tronc(m, r, 1.3, h, bois, { traits = 3 })
				local or_ = V(r, "#e0a82a", 0.06)
				local n = r:NextInteger(5, 6)
				local a0 = E(r, 0, 360)
				for i = 1, n do
					local y = h * (0.3 + 0.62 * (i - 1) / (n - 1))
					local L = 4.2 * (1 - 0.6 * (i - 1) / n)
					for k = 0, 1 do
						local lac = a0 + i * 70 + k * 180
						local b = v3(0, y, 0) + D.dir(lac, -8) * L
						D.poutre(m, v3(0, y, 0), b, 0.4, nil, bois)
						D.masseEn(
							m,
							r,
							L * 0.75,
							1.2,
							L * 0.75,
							b.X * 0.7,
							y - 0.3,
							b.Z * 0.7,
							V(r, or_, 0.06),
							lac,
							{ bosses = 1, dessous = false }
						)
						if r:NextNumber() < 0.4 then
							C(m, 0.4, 0.5, 0.4, b.X, y - 0.6, b.Z, "#8a5a2a")
						end
					end
				end
				D.masseEn(m, r, 2.2, 2, 2.2, 0, h - 0.5, 0, D.nuance(or_, 0.08), 0, { bosses = 1 })
				D.touffes(m, r, 3, 1.2, 2.6, HERBE)
				return D.finir(m)
			end,
		},
		-- Pin tordu : tronc couché par le vent sur un rocher, couronne en plateaux, racines sur la roche
		{
			nom = "PinTordu",
			f = function(r)
				local m = D.modele("PinTordu")
				local bois = V(r, "#6a4a32", 0.05)
				D.masseEn(m, r, 4, 1.4, 3.4, 0, 0, 0, ROC, E(r, 0, 45), { bosses = 2, dessous = false })
				C(m, 1.6, 1.2, 1.6, 0, 1, 0, bois, { nom = "Tronc" })
				local lac = E(r, 0, 360)
				local a = v3(0, 1.8, 0)
				local b = a + D.dir(lac, 40) * E(r, 3, 4)
				local c = b + D.dir(lac + 30, 15) * E(r, 3, 4)
				D.poutre(m, a, b, 1.2, nil, bois)
				D.poutre(m, b, c, 0.9, nil, bois)
				D.poutre(m, a + v3(0, -0.6, 0), a + D.dir(lac + 160, -20) * 2.4, 0.6, nil, bois)
				D.poutre(m, a + v3(0, -0.6, 0), a + D.dir(lac + 230, -20) * 2, 0.5, nil, bois)
				local vert = V(r, "#2f6a3a", 0.06)
				D.masseEn(m, r, 5.5, 1.4, 4, c.X, c.Y - 0.3, c.Z, vert, -lac, { bosses = 3 })
				C(m, 4, 0.4, 3, c.X, c.Y + 1.1, c.Z, NEIGE, { rot = { 0, -lac, 0 } })
				local p = a:Lerp(b, 0.8)
				D.masseEn(m, r, 3.4, 1.2, 2.8, p.X, p.Y + 0.2, p.Z, D.nuance(vert, 0.06), -lac + 30, { bosses = 2 })
				C(m, 2.6, 0.35, 2, p.X, p.Y + 1.4, p.Z, NEIGE, { rot = { 0, -lac + 30, 0 } })
				D.cailloux(m, r, 3, 2.2, 3.4, ROC)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Rochers enneigés : gros bloc et satellites, calottes de neige qui débordent
		{
			nom = "RochersEnneiges",
			f = function(r)
				local m = D.modele("RochersEnneiges")
				local gris = V(r, ROC, 0.06)
				local a = E(r, 3.5, 4.5)
				local lac = E(r, 0, 45)
				D.masseEn(m, r, a, a * 0.8, a * 0.9, 0, 0, 0, gris, lac, { bosses = 2, dessous = false })
				C(m, a * 0.9, 0.5, a * 0.8, 0, a * 0.8 + 0.4, 0, NEIGE, { rot = { 0, lac, 0 } })
				C(m, a * 0.5, 0.3, a * 0.4, -a * 0.1, a * 0.8 + 0.9, 0, "#ffffff", { rot = { 0, lac + 20, 0 } })
				for k = 1, 2 do
					local d = D.dir(lac + k * 150, 0) * a * 0.8
					local t = a * E(r, 0.4, 0.55)
					D.masseEn(
						m,
						r,
						t,
						t * 0.8,
						t,
						d.X,
						0,
						d.Z,
						D.nuance(gris, -0.06),
						lac + k * 30,
						{ bosses = 1, dessous = false }
					)
					C(m, t * 0.85, 0.35, t * 0.85, d.X, t * 0.8 + 0.4, d.Z, NEIGE, { rot = { 0, lac + k * 30, 0 } })
				end
				C(m, a * 2, 0.3, a * 1.6, 0, 0, 0, OMBRE)
				return D.finir(m)
			end,
		},
		-- Plaques de neige sur l'herbe, avec bords plus bleutés et quelques touffes qui percent
		{
			nom = "PlaquesDeNeige",
			petit = true,
			f = function(r)
				local m = D.modele("PlaquesDeNeige")
				for i = 1, r:NextInteger(3, 4) do
					local L, P = E(r, 2, 3.6), E(r, 1.6, 2.8)
					local x, z = E(r, -2, 2), E(r, -1.6, 1.6)
					local rot = E(r, 0, 90)
					C(m, L + 0.4, 0.25, P + 0.4, x, 0, z, OMBRE, { rot = { 0, rot, 0 } })
					C(m, L, 0.35, P, x, 0.05, z, NEIGE, { rot = { 0, rot, 0 } })
					if i == 1 then
						C(m, L * 0.5, 0.3, P * 0.5, x, 0.4, z, "#ffffff", { rot = { 0, rot + 20, 0 } })
					end
				end
				D.touffes(m, r, 3, 0.5, 2.5, HERBE)
				return D.finir(m)
			end,
		},
		-- Cairn : pierres plates empilées et décalées, petit fanion, neige sur le sommet
		{
			nom = "Cairn",
			petit = true,
			f = function(r)
				local m = D.modele("Cairn")
				local y = 0
				local l = E(r, 2.8, 3.2)
				local n = r:NextInteger(5, 7)
				for i = 1, n do
					local h = E(r, 0.5, 0.8)
					C(
						m,
						l,
						h,
						l * E(r, 0.75, 0.95),
						E(r, -0.25, 0.25),
						y,
						E(r, -0.25, 0.25),
						V(r, ROC, 0.1),
						{ rot = { 0, E(r, 0, 60), 0 } }
					)
					y += h
					l *= E(r, 0.78, 0.88)
					if i == n then
						C(m, l + 0.2, 0.25, l + 0.2, 0, y, 0, NEIGE)
					end
				end
				if r:NextNumber() < 0.5 then
					C(m, 0.15, 2, 0.15, 0, y, 0, "#6a4a32")
					C(m, 0.9, 0.6, 0.08, 0.5, y + 1.3, 0, D.choix(r, { "#d63a3a", "#2a7ad6", "#fbe627" }))
				end
				D.cailloux(m, r, 3, 1.6, 2.4, ROC)
				return D.finir(m)
			end,
		},
		-- Fleurs alpines : coussins d'herbe rase, petites fleurs bleues, blanches et violettes
		{
			nom = "FleursAlpines",
			petit = true,
			f = function(r)
				local m = D.modele("FleursAlpines")
				local couleurs = { "#4a7ae8", "#ffffff", "#a86ae0", "#fbe627" }
				for i = 1, r:NextInteger(2, 3) do
					local x, z = (i == 1) and 0 or E(r, -1.6, 1.6), (i == 1) and 0 or E(r, -1.4, 1.4)
					local t = E(r, 1.6, 2.4)
					C(m, t, 0.5, t, x, 0, z, V(r, "#4a9a3a", 0.08), { rot = { 0, E(r, 0, 45), 0 } })
					local c = D.choix(r, couleurs)
					for _ = 1, r:NextInteger(3, 5) do
						local fx, fz = x + E(r, -t / 3, t / 3), z + E(r, -t / 3, t / 3)
						C(m, 0.15, 0.5, 0.15, fx, 0.5, fz, "#2a7a2a")
						C(m, 0.5, 0.2, 0.5, fx, 1, fz, c, { rot = { 0, 45, 0 } })
						C(m, 0.2, 0.22, 0.2, fx, 1.02, fz, "#ffd23a")
					end
				end
				return D.finir(m)
			end,
		},
		-- Éboulis : pierres anguleuses de tailles décroissantes, une dalle debout, neige dans les creux
		{
			nom = "Eboulis",
			f = function(r)
				local m = D.modele("Eboulis")
				local gris = V(r, ROC, 0.06)
				C(m, 2.4, 3, 1, 0, 0, 0, D.nuance(gris, -0.06), { rot = { 8, E(r, 0, 45), 0 } })
				for _ = 1, r:NextInteger(7, 10) do
					local d = D.dir(E(r, 0, 360), 0) * E(r, 0.8, 3.6)
					local t = E(r, 0.6, 1.8) * (1 - d.Magnitude / 6)
					C(
						m,
						t * E(r, 1, 1.5),
						t,
						t,
						d.X,
						0,
						d.Z,
						V(r, gris, 0.1),
						{ rot = { E(r, -15, 15), E(r, 0, 90), E(r, -15, 15) } }
					)
				end
				for _ = 1, 2 do
					C(m, E(r, 1, 1.8), 0.25, E(r, 0.8, 1.4), E(r, -2, 2), 0, E(r, -2, 2), NEIGE)
				end
				return D.finir(m)
			end,
		},
	},
})

return "Montagne chargée"
