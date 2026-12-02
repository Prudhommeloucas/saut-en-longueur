--!nocheck
-- Décor : Jungle (zone 7). Après 00_outils.luau.
-- Lianes et cascade s'accrochent à la face du mur (mur = true) : construites contre z = 0, sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local ROUGE = "#e02a3a"
local SOUSBOIS = "#1e8a3a"

D.biome("Jungle", {
	arbres = {
		-- Cocotier : tronc courbe annelé, palmes vert vif à bout clair, noix de coco, rejets au pied
		{
			nom = "Cocotier",
			f = function(r)
				local m = D.modele("Cocotier")
				local n = r:NextInteger(6, 8)
				local lacet = E(r, 0, 360)
				local penche = D.dir(lacet, 0)
				local pos = v3(0, 0, 0)
				local b1, b2 = V(r, "#a0784a"), V(r, "#8a643c")
				C(m, 2.6, 0.6, 2.6, 0, 0, 0, D.nuance(b2, -0.1), { nom = "Tronc" })
				for i = 1, n do
					C(m, 1.7, 2, 1.7, pos.X, pos.Y, pos.Z, (i % 2 == 0) and b1 or b2)
					C(m, 1.9, 0.3, 1.9, pos.X, pos.Y + 1.7, pos.Z, D.nuance(b2, -0.12))
					pos += v3(0, 1.9, 0) + penche * (i / n) ^ 2 * 1.3
				end
				local sommet = pos + v3(0, 0.2, 0)
				local vert = V(r, "#2fae4a", 0.06)
				local nb = r:NextInteger(8, 9)
				for i = 1, nb do
					local bout = D.palme(
						m,
						sommet,
						i * 360 / nb + E(r, -12, 12),
						E(r, 6.5, 8),
						1.7,
						V(r, vert, 0.08),
						E(r, 20, 35),
						E(r, -55, -35)
					)
					C(m, 0.7, 0.3, 0.7, bout.X, bout.Y - 0.3, bout.Z, D.nuance(vert, 0.2))
				end
				for k = 1, 4 do
					local a = D.dir(lacet + k * 90, 0) * 0.9
					C(m, 1, 1, 1, sommet.X + a.X, sommet.Y - 1.5, sommet.Z + a.Z, (k == 4) and "#7aa03a" or "#6a4426")
				end
				for k = 1, 2 do
					local p = D.dir(lacet + 150 + k * 60, 0) * 2.2
					for j = 1, 3 do
						D.poutre(
							m,
							v3(p.X, 0, p.Z),
							v3(p.X, 0, p.Z) + D.dir(j * 120 + k * 30, 50) * 1.8,
							0.7,
							0.2,
							SOUSBOIS
						)
					end
				end
				return D.finir(m)
			end,
		},
		-- Arbre géant : contreforts, grand houppier en masses, lianes à feuilles, fleurs rouges en hauteur
		{
			nom = "ArbreGeant",
			f = function(r)
				local m = D.modele("ArbreGeant")
				local bois = V(r, "#7a5a3a", 0.05)
				local h = E(r, 12, 14)
				D.tronc(m, r, 2.6, h, bois, { racines = false, traits = 5 })
				for i = 0, 3 do
					local a = i * 90 + 45
					local d = D.dir(a, 0)
					C(m, 0.6, 3.4, 2.6, d.X * 2, 0, d.Z * 2, D.nuance(bois, -0.06), { rot = { 0, 90 - a, 0 } })
					C(m, 0.6, 1.6, 1.4, d.X * 3.4, 0, d.Z * 3.4, D.nuance(bois, -0.1), { rot = { 0, 90 - a, 0 } })
				end
				local vert = V(r, "#1e7a32", 0.05)
				local w = E(r, 12, 13)
				D.masseEn(m, r, w, 2.8, w * 0.85, 0, h, 0, vert, 0, { bosses = 5 })
				D.masseEn(
					m,
					r,
					w * 0.7,
					2.4,
					w * 0.6,
					E(r, -1, 1),
					h + 3.1,
					E(r, -1, 1),
					D.nuance(vert, 0.08),
					E(r, -15, 15),
					{ bosses = 3, dessous = false }
				)
				for _ = 1, r:NextInteger(4, 5) do
					local cote = D.choix(r, { -1, 1 })
					local l = E(r, 4, 7)
					local z = E(r, -w * 0.35, w * 0.35)
					local x = cote * (w / 2 - 0.3)
					C(m, 0.3, l, 0.3, x, h - l, z, "#3a9a3a")
					C(m, 0.8, 0.25, 0.6, x + cote * 0.3, h - l * 0.5, z, "#4aba4a")
					C(m, 0.6, 0.6, 0.6, x, h - l - 0.3, z, "#4aba4a")
				end
				for _ = 1, 3 do
					local d = D.dir(E(r, 0, 360), 0) * (w * 0.42)
					C(m, 0.9, 0.5, 0.9, d.X, h + 2.9, d.Z, ROUGE, { rot = { 0, 45, 0 } })
				end
				D.touffes(m, r, 5, 3, 4.5, SOUSBOIS)
				return D.finir(m)
			end,
		},
		-- Bananier : tronc vert, grandes feuilles à nervure, régime de bananes en étages, fleur violette
		{
			nom = "Bananier",
			f = function(r)
				local m = D.modele("Bananier")
				local h = E(r, 4, 5.5)
				D.tronc(m, r, 1.6, h, V(r, "#7a8a3a"), { traits = 2 })
				local vert = V(r, "#6ad04a", 0.06)
				local n = r:NextInteger(6, 7)
				local sommet = v3(0, h - 0.2, 0)
				for i = 1, n do
					local lac = i * 360 / n + E(r, -15, 15)
					local bout =
						D.palme(m, sommet, lac, E(r, 6, 7.5), 2.4, V(r, vert, 0.08), E(r, 40, 55), E(r, -10, 10))
					D.poutre(m, sommet + v3(0, 0.2, 0), bout + v3(0, 0.2, 0), 0.25, 0.2, D.nuance(vert, 0.25))
					if r:NextNumber() < 0.3 then
						C(m, 0.6, 0.3, 0.6, bout.X, bout.Y - 0.1, bout.Z, "#c8a83a")
					end
				end
				for k = 0, 2 do
					C(
						m,
						1.4 - k * 0.25,
						0.6,
						1.4 - k * 0.25,
						1.1,
						h - 2 - k * 0.65,
						0,
						(k == 0) and "#f2d23a" or "#c8d83a"
					)
				end
				C(m, 0.25, 1.4, 0.25, 1.1, h - 1.4, 0, "#5a6a2a")
				C(m, 0.8, 1.1, 0.8, 1.1, h - 4.1, 0, "#8a2a5a")
				D.touffes(m, r, 4, 1.4, 2.8, SOUSBOIS)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Grandes feuilles au sol, à nervure claire
		{
			nom = "GrandesFeuilles",
			petit = true,
			f = function(r)
				local m = D.modele("GrandesFeuilles")
				local vert = V(r, "#2a9a3e", 0.06)
				local n = r:NextInteger(5, 6)
				local depart = E(r, 0, 360)
				for i = 1, n do
					local lac = depart + i * 360 / n
					local b = D.dir(lac, E(r, 35, 55)) * E(r, 1.8, 2.6)
					local c = b + D.dir(lac, E(r, -15, 10)) * E(r, 2, 2.8)
					D.poutre(m, v3(0, 0, 0), b, 0.3, nil, "#1e6a2a")
					D.poutre(m, b, c, 2.2, 0.25, V(r, vert, 0.08))
					D.poutre(m, b + v3(0, 0.15, 0), c + v3(0, 0.15, 0), 0.2, 0.1, D.nuance(vert, 0.3))
				end
				return D.finir(m)
			end,
		},
		-- Fleurs tropicales : grandes fleurs à cinq pétales, cœur jaune, feuilles et boutons
		{
			nom = "FleursTropicales",
			petit = true,
			f = function(r)
				local m = D.modele("FleursTropicales")
				D.masseEn(
					m,
					r,
					2.8,
					0.9,
					2.8,
					0,
					0,
					0,
					V(r, "#2a8a3a", 0.06),
					E(r, 0, 45),
					{ bosses = 2, dessous = false }
				)
				for i = 1, r:NextInteger(2, 3) do
					local a = D.dir(i * 120 + E(r, -20, 20), 0) * 0.8
					local h = E(r, 1.5, 2.6)
					C(m, 0.35, h, 0.35, a.X, 0.7, a.Z, "#2a7a2a")
					local y = h + 0.7
					local c = D.choix(r, { ROUGE, ROUGE, "#ff7a2a", "#ff4aa0" })
					for k = 0, 4 do
						local p = D.dir(k * 72, 0) * 0.55
						C(m, 0.7, 0.25, 0.7, a.X + p.X, y, a.Z + p.Z, c, { rot = { 0, k * 72, 0 } })
					end
					C(m, 0.4, 0.5, 0.4, a.X, y + 0.1, a.Z, "#ffd23a")
				end
				C(m, 0.4, 0.7, 0.4, -0.6, 0.9, 0.6, D.nuance(ROUGE, 0.2))
				return D.finir(m)
			end,
		},
		-- Lianes qui descendent le long du mur, avec feuilles et quelques fleurs
		{
			nom = "Lianes",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("Lianes")
				local H = (ctx and ctx.hauteur or 30)
				C(m, 6, 0.6, 1.4, 0, -0.6, -0.7, "#2a8a3a", { nom = "Accroche" })
				C(m, 4, 0.5, 1.6, E(r, -1, 1), -0.2, -0.9, "#3aaa4a")
				for i = 1, r:NextInteger(4, 5) do
					local x = -2.6 + (i - 1) * 1.3 + E(r, -0.3, 0.3)
					local l = H * E(r, 0.25, 0.7)
					C(m, 0.4, l, 0.4, x, -l, -0.3, V(r, "#2a7a32", 0.08))
					for k = 1, 3 do
						C(m, 1, 0.3, 0.8, x + D.choix(r, { -0.5, 0.5 }), -l * k / 4, -0.6, V(r, "#3aaa4a", 0.1))
					end
					if r:NextNumber() < 0.4 then
						C(m, 0.6, 0.6, 0.4, x, -l * E(r, 0.3, 0.8), -0.7, D.choix(r, { ROUGE, "#ff4aa0" }))
					end
					C(m, 0.6, 0.6, 0.6, x, -l - 0.3, -0.3, "#3aaa4a")
				end
				return D.finir(m)
			end,
		},
		-- Cascade du haut du mur jusqu'au sol : rochers au départ, filets clairs, écume, bassin
		{
			nom = "Cascade",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("Cascade")
				local H = (ctx and ctx.hauteur or 30)
				local L = E(r, 5, 6.5)
				C(m, L + 1, 0.6, 1.6, 0, -0.6, -0.8, "#e8f8ff", { nom = "Accroche" })
				C(m, 1.4, 1.4, 1.6, -L / 2 - 0.6, -0.8, -0.8, "#6a7a6a")
				C(m, 1.2, 1.2, 1.6, L / 2 + 0.5, -0.9, -0.8, "#5a6a5a")
				C(
					m,
					L,
					H,
					0.5,
					0,
					-H,
					-0.4,
					"#5ac8f0",
					{ transp = 0.25, mat = Enum.Material.SmoothPlastic, ombre = false }
				)
				for k = 1, 4 do
					C(m, 0.3, H, 0.1, -L / 2 + k * L / 5, -H, -0.7, "#c8f0ff", { transp = 0.25, ombre = false })
				end
				C(m, L + 2.4, 0.4, 4, 0, -H, -2, "#5ac8f0", { transp = 0.2, mat = Enum.Material.SmoothPlastic })
				C(m, L + 1, 0.8, 2, 0, -H, -1.1, "#ffffff", { transp = 0.1 })
				for k = 1, 3 do
					C(m, 0.7, 0.7, 0.7, E(r, -L / 2, L / 2), -H + 0.6, -E(r, 1.5, 3), "#ffffff", { transp = 0.2 })
				end
				for _, s in { -1, 1 } do
					C(m, 1.4, 1, 1.4, s * (L / 2 + 1.6), -H, -2.2, "#6a7a6a")
					C(m, 0.8, 0.8, 0.6, s * (L / 2 + 1.6), -H + 1, -2.2, "#2aa04a")
				end
				return D.finir(m)
			end,
		},
		-- Rocher moussu fleuri : mousse qui coule, fleurs rouges, petite fougère
		{
			nom = "RocherFleuri",
			f = function(r)
				local m = D.modele("RocherFleuri")
				local gris = V(r, "#6a7a6a", 0.06)
				local a = E(r, 3, 4)
				local lac = E(r, 0, 40)
				D.masseEn(m, r, a, a * 0.75, a * 0.9, 0, 0, 0, gris, lac, { bosses = 2, dessous = false })
				C(m, a * 0.8, 0.4, a * 0.7, 0, a * 0.75 + 0.5, 0, "#2aa04a", { rot = { 0, lac, 0 } })
				for k = 1, 3 do
					C(
						m,
						0.5,
						E(r, 0.6, 1.4),
						0.5,
						-a * 0.3 + k * a * 0.2,
						a * 0.75 - 0.6,
						-a * 0.46,
						"#2aa04a",
						{ rot = { 0, lac, 0 } }
					)
				end
				for _ = 1, 3 do
					C(
						m,
						0.7,
						0.4,
						0.7,
						E(r, -a / 4, a / 4),
						a * 0.75 + 0.9,
						E(r, -a / 4, a / 4),
						ROUGE,
						{ rot = { 0, 45, 0 } }
					)
				end
				for j = 1, 4 do
					D.poutre(
						m,
						v3(a * 0.6, 0, a * 0.3),
						v3(a * 0.6, 0, a * 0.3) + D.dir(j * 90, 45) * 1.6,
						0.6,
						0.2,
						SOUSBOIS
					)
				end
				return D.finir(m)
			end,
		},
	},
})

return "Jungle chargée"
