--!nocheck
-- Décor : Plaine (zone 1 et spawn). Après 00_outils.luau.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local HERBE = "#2fc41c"
local BOIS = "#8b5a3c"

D.biome("Plaine", {
	arbres = {
		-- Arbre rond : grosse masse de feuillage, masses latérales, branches visibles, quelques fleurs
		{
			nom = "ArbreRond",
			f = function(r)
				local m = D.modele("ArbreRond")
				local h = E(r, 5.5, 7.5)
				local bois = V(r, BOIS)
				D.tronc(m, r, 2, h, bois)
				D.poutre(m, v3(0, h - 2, 0), v3(2.4, h + 0.5, 0.6), 0.8, nil, bois)
				D.poutre(m, v3(0, h - 1.5, 0), v3(-2.2, h + 0.8, -0.8), 0.8, nil, bois)
				local vert = V(r, "#2fbf1f", 0.08)
				local w = E(r, 7.5, 9)
				D.masseEn(m, r, w, w * 0.7, w * 0.95, 0, h, 0, vert, E(r, -8, 8), { bosses = 4 })
				local cotes = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
				local depart = r:NextInteger(0, 3)
				for i = 1, r:NextInteger(2, 3) do
					local c = cotes[(depart + i) % 4 + 1]
					local b = w * E(r, 0.42, 0.55)
					D.masseEn(
						m,
						r,
						b,
						b * 0.8,
						b,
						c[1] * w * 0.42,
						h + E(r, -0.5, 1.5),
						c[2] * w * 0.42,
						V(r, vert, 0.08),
						0,
						{ bosses = 1 }
					)
				end
				local t = w * E(r, 0.5, 0.62)
				D.masseEn(
					m,
					r,
					t,
					t * 0.65,
					t,
					E(r, -1, 1),
					h + w * 0.7 + 0.3,
					E(r, -1, 1),
					D.nuance(vert, 0.1),
					0,
					{ bosses = 2, dessous = false }
				)
				if r:NextNumber() < 0.5 then
					local fleur = D.choix(r, { "#ffffff", "#ffd1e8", "#fbe627" })
					for _ = 1, 4 do
						local s = D.choix(r, { -1, 1 })
						C(m, 0.6, 0.6, 0.6, s * (w / 2 + 0.25), h + E(r, 1, w * 0.6), E(r, -w * 0.35, w * 0.35), fleur)
					end
				end
				D.touffes(m, r, 4, 1.6, 3, HERBE)
				return D.finir(m)
			end,
		},
		-- Peuplier : haute colonne de masses empilées, légèrement décalées
		{
			nom = "Peuplier",
			f = function(r)
				local m = D.modele("Peuplier")
				local h = E(r, 3, 4.2)
				D.tronc(m, r, 1.6, h, V(r, "#7a5236"), { traits = 2 })
				local vert = V(r, "#1f9a2c", 0.08)
				local y = h - 0.3
				local larg = { 5, 5.5, 5.2, 4.4, 3.4 }
				for i = 1, r:NextInteger(4, 5) do
					local l = larg[i] + E(r, -0.3, 0.3)
					local hh = E(r, 3, 3.8)
					D.masseEn(
						m,
						r,
						l,
						hh,
						l,
						E(r, -0.35, 0.35),
						y,
						E(r, -0.35, 0.35),
						V(r, vert, 0.06),
						(i % 2) * 12,
						{ bosses = 2, dessous = (i == 1) }
					)
					y += hh - 0.2
				end
				C(m, 1.8, 1.6, 1.8, 0, y + 0.2, 0, D.nuance(vert, 0.15))
				D.touffes(m, r, 3, 1.2, 2.4, HERBE)
				return D.finir(m)
			end,
		},
		-- Arbre fruitier : tronc fourchu, feuillage large, fruits avec queue et feuille, fruits tombés
		{
			nom = "ArbreFruitier",
			f = function(r)
				local m = D.modele("ArbreFruitier")
				local bois = V(r, BOIS)
				local h = E(r, 3.5, 4.5)
				D.tronc(m, r, 2, h, bois)
				D.poutre(m, v3(0, h - 0.5, 0), v3(-2.4, h + 2.2, 0.6), 1, nil, bois)
				D.poutre(m, v3(0, h - 0.5, 0), v3(2.2, h + 2.4, -0.7), 1, nil, bois)
				D.poutre(m, v3(-2.4, h + 2.2, 0.6), v3(-3.2, h + 3, 1.4), 0.6, nil, bois)
				local vert = V(r, "#3cc22a", 0.08)
				local w, d = E(r, 9.5, 10.5), E(r, 8, 9)
				local yc = h + 1.6
				D.masseEn(m, r, w, 4.4, d, 0, yc, 0, vert, 0, { bosses = 4 })
				D.masseEn(
					m,
					r,
					w * 0.62,
					2.6,
					d * 0.62,
					E(r, -0.8, 0.8),
					yc + 4.4,
					E(r, -0.8, 0.8),
					D.nuance(vert, 0.08),
					0,
					{ bosses = 2, dessous = false }
				)
				local fruit = D.choix(r, { "#e8302a", "#e8302a", "#f5c826", "#ff7b2a" })
				for _ = 1, r:NextInteger(6, 9) do
					local cote = r:NextInteger(1, 4)
					local x, z
					if cote == 1 then
						x, z = w / 2 + 0.4, E(r, -d * 0.4, d * 0.4)
					elseif cote == 2 then
						x, z = -w / 2 - 0.4, E(r, -d * 0.4, d * 0.4)
					elseif cote == 3 then
						x, z = E(r, -w * 0.4, w * 0.4), d / 2 + 0.4
					else
						x, z = E(r, -w * 0.4, w * 0.4), -d / 2 - 0.4
					end
					local y = yc + E(r, 0.2, 2.8)
					C(m, 1, 1, 1, x, y, z, fruit)
					C(m, 0.2, 0.4, 0.2, x, y + 1, z, "#5a3a22")
					C(m, 0.5, 0.15, 0.3, x + 0.3, y + 1.15, z, "#2a9a1c")
				end
				for _ = 1, r:NextInteger(1, 3) do
					local a = D.dir(E(r, 0, 360), 0) * E(r, 2, 3.5)
					C(m, 0.9, 0.9, 0.9, a.X, 0, a.Z, fruit, { rot = { 0, E(r, 0, 90), 0 } })
				end
				D.touffes(m, r, 4, 1.6, 3.5, HERBE)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Buisson : plusieurs masses, baies ou fleurs
		{
			nom = "Buisson",
			petit = true,
			f = function(r)
				local m = D.modele("Buisson")
				local vert = V(r, "#28b81a", 0.08)
				local b = E(r, 2.8, 3.4)
				D.masseEn(m, r, b, b * 0.8, b, 0, 0, 0, vert, E(r, 0, 30), { bosses = 2, dessous = false })
				for _ = 1, r:NextInteger(1, 2) do
					local s = b * E(r, 0.6, 0.75)
					local a = D.dir(E(r, 0, 360), 0) * b * 0.55
					D.masseEn(
						m,
						r,
						s,
						s * 0.8,
						s,
						a.X,
						0,
						a.Z,
						V(r, vert, 0.1),
						E(r, 0, 45),
						{ bosses = 1, dessous = false }
					)
				end
				local fleur = D.choix(r, { "#ffffff", "#fbe627", "#ff5a8a", "#e8302a" })
				for _ = 1, r:NextInteger(3, 5) do
					local face = D.choix(r, { -1, 1 })
					C(m, 0.55, 0.55, 0.55, face * (b / 2 + 0.2), E(r, 0.6, b * 0.7), E(r, -b / 3, b / 3), fleur)
				end
				D.touffes(m, r, 3, b * 0.6, b, HERBE)
				return D.finir(m)
			end,
		},
		-- Massif de fleurs : tiges, feuilles, pétales en croix et cœur jaune
		{
			nom = "Fleurs",
			petit = true,
			f = function(r)
				local m = D.modele("Fleurs")
				local couleurs = { "#ff5a8a", "#fbe627", "#ffffff", "#8a6cff", "#ff8a2a" }
				local c1 = D.choix(r, couleurs)
				C(m, 3.6, 0.3, 3, 0, 0, 0, V(r, HERBE), { nom = "Touffe" })
				for _ = 1, r:NextInteger(4, 6) do
					local x, z = E(r, -1.4, 1.4), E(r, -1.1, 1.1)
					local h = E(r, 0.9, 2)
					C(m, 0.25, h, 0.25, x, 0.3, z, "#2a9a1c")
					C(m, 0.6, 0.15, 0.3, x + 0.35, 0.3 + h * 0.4, z, "#3cc22a")
					local c = r:NextNumber() < 0.6 and c1 or D.choix(r, couleurs)
					local y = h + 0.3
					C(m, 1.1, 0.25, 0.4, x, y, z, c)
					C(m, 0.4, 0.25, 1.1, x, y, z, c)
					C(m, 0.35, 0.3, 0.35, x, y + 0.05, z, (c == "#fbe627") and "#ff8a2a" or "#ffd21f")
				end
				return D.finir(m)
			end,
		},
		-- Souche : cernes, racines, mousse, copeaux et petits champignons
		{
			nom = "Souche",
			f = function(r)
				local m = D.modele("Souche")
				local bois = V(r, BOIS)
				local l, h = E(r, 2.8, 3.4), E(r, 1.4, 2.2)
				D.tronc(m, r, l, h, bois, { traits = 3 })
				C(m, l - 0.5, 0.15, l - 0.5, 0, h, 0, "#d9b07a")
				C(m, l * 0.55, 0.17, l * 0.55, 0, h + 0.01, 0, "#c49660")
				C(m, l * 0.25, 0.19, l * 0.25, 0, h + 0.02, 0, "#a87a48")
				if r:NextNumber() < 0.6 then
					C(m, 1.4, 0.8, 0.4, -l / 5, h * 0.35, l / 2 + 0.1, "#2fbf1f")
				end
				for k = 1, r:NextInteger(1, 3) do
					C(m, 0.3, 0.5, 0.3, l / 2 + 0.6, 0, -0.3 + k * 0.5, "#f2ead8")
					C(m, 0.7, 0.3, 0.7, l / 2 + 0.6, 0.5, -0.3 + k * 0.5, D.choix(r, { "#d6332e", "#a8784a" }))
				end
				D.cailloux(m, r, 2, l * 0.8, l * 1.2, "#d9b07a")
				D.touffes(m, r, 3, l * 0.7, l * 1.1, HERBE)
				return D.finir(m)
			end,
		},
		-- Rocher : blocs gris imbriqués, mousse, cailloux et herbes au pied
		{
			nom = "Rocher",
			f = function(r)
				local m = D.modele("Rocher")
				local gris = V(r, "#9aa0a6", 0.08)
				local a = E(r, 2.8, 3.6)
				local lacet = E(r, -20, 20)
				D.masseEn(m, r, a, a * 0.7, a * 0.9, 0, 0, 0, gris, lacet, { bosses = 2, dessous = false })
				D.masseEn(
					m,
					r,
					a * 0.6,
					a * 0.5,
					a * 0.6,
					a * 0.6,
					0,
					a * 0.3,
					D.nuance(gris, 0.1),
					E(r, 0, 45),
					{ bosses = 1, dessous = false }
				)
				C(
					m,
					a * 0.5,
					a * 0.4,
					a * 0.45,
					-a * 0.1,
					a * 0.7 + 0.4,
					-a * 0.1,
					D.nuance(gris, -0.06),
					{ rot = { 0, lacet + 20, 0 } }
				)
				if r:NextNumber() < 0.6 then
					C(
						m,
						a * 0.45,
						0.3,
						a * 0.4,
						-a * 0.1,
						a * 1.1 + 0.4,
						-a * 0.1,
						"#3cc22a",
						{ rot = { 0, lacet + 20, 0 } }
					)
				end
				D.cailloux(m, r, 3, a * 0.7, a * 1.2, gris)
				D.touffes(m, r, 3, a * 0.6, a, HERBE)
				return D.finir(m)
			end,
		},
		-- Clôture : poteaux coiffés, deux lisses, un poteau penché parfois, herbe au pied
		{
			nom = "Cloture",
			f = function(r)
				local m = D.modele("Cloture")
				local bois = V(r, "#c59c59", 0.05)
				local n = r:NextInteger(3, 4)
				local ecart = 3.2
				local L = (n - 1) * ecart
				for i = 0, n - 1 do
					local x = -L / 2 + i * ecart
					local penche = (i == n - 1 and r:NextNumber() < 0.4) and 8 or 0
					C(m, 0.7, 3, 0.7, x, 0, 0, V(r, bois, 0.05), { rot = { 0, 0, penche } })
					C(m, 0.9, 0.3, 0.9, x, 3, 0, D.nuance(bois, 0.12))
					C(m, 0.5, 0.6, 0.4, x + 0.5, 0, 0.3, HERBE)
				end
				C(m, L + 0.6, 0.45, 0.3, 0, 1, -0.4, D.nuance(bois, 0.08))
				C(m, L + 0.6, 0.45, 0.3, 0, 2.1, -0.4, D.nuance(bois, 0.08))
				C(m, 0.8, 0.12, 0.12, -L / 4, 2.35, -0.6, "#7a5a3a")
				return D.finir(m)
			end,
		},
	},
})

return "Plaine chargée"
