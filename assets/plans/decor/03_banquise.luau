--!nocheck
-- Décor : Banquise (zone 3). Après 00_outils.luau.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local NEIGE = "#f6fbff"
local OMBRE = "#d6e6f3"
local GLACE = "#a8dcf5"
local NUIT = "#1d3557"
local ICE = Enum.Material.Ice

-- Coulures de neige sur le bord d'un étage carré de côté l (centré, à la hauteur y, tourné de rot)
local function coulures(m, r, l, y, rot, n)
	local cf = CFrame.Angles(0, math.rad(rot), 0)
	for _ = 1, n do
		local face = r:NextInteger(1, 4)
		local t = E(r, -l * 0.35, l * 0.35)
		local s = (face % 2 == 0) and 1 or -1
		local p = (face <= 2) and v3(t, 0, s * l / 2) or v3(s * l / 2, 0, t)
		local w = cf * p
		local hh = E(r, 0.5, 1.1)
		D.bloc(m, v3(0.8, hh, 0.8), CFrame.new(w.X, y - hh / 2 + 0.1, w.Z) * cf, NEIGE)
	end
end

-- Butte de neige au pied
local function butte(m, r, rayon)
	C(m, rayon * 2, 0.5, rayon * 1.8, 0, 0, 0, NEIGE)
	C(m, rayon * 1.2, 0.35, rayon * 1.1, E(r, -0.5, 0.5), 0.5, E(r, -0.5, 0.5), OMBRE)
end

D.biome("Banquise", {
	arbres = {
		-- Sapin enneigé : étages tournés, chapeaux et coulures de neige, pointe blanche, butte au pied
		{
			nom = "SapinEnneige",
			f = function(r)
				local m = D.modele("SapinEnneige")
				D.tronc(m, r, 1.4, 2.8, V(r, "#6b4a32"), { traits = 2 })
				local vert = V(r, "#2f6e4a", 0.06)
				local n = r:NextInteger(4, 5)
				local l = E(r, 8.5, 9.5)
				local y = 2.2
				for i = 1, n do
					local rot = (i % 2 == 0) and 45 or 0
					C(m, l, 2.2, l, 0, y, 0, V(r, vert, 0.05), { rot = { 0, rot, 0 } })
					C(m, l * 0.85, 0.4, l * 0.85, 0, y - 0.4, 0, D.nuance(vert, -0.18), { rot = { 0, rot, 0 } })
					C(m, l - 0.8, 0.7, l - 0.8, 0, y + 2.2, 0, NEIGE, { rot = { 0, rot, 0 } })
					coulures(m, r, l - 0.4, y + 2.2, rot, 3)
					y += 2.5
					l -= 7.5 / n
				end
				C(m, 1.4, 1.2, 1.4, 0, y, 0, NEIGE)
				C(m, 0.7, 0.8, 0.7, 0, y + 1.2, 0, NEIGE)
				butte(m, r, 2.4)
				return D.finir(m)
			end,
		},
		-- Pin givré : tronc élancé et visible, plateaux vert pâle espacés qui tournent en spirale,
		-- neige sur chaque plateau, glaçons aux coins
		{
			nom = "PinGivre",
			f = function(r)
				local m = D.modele("PinGivre")
				local h = E(r, 12, 14)
				D.tronc(m, r, 1.2, h, V(r, "#5a4030"))
				local vert = V(r, "#6fa89a", 0.05)
				local n = r:NextInteger(5, 6)
				local y0 = h * 0.32
				local a0 = E(r, 0, 90)
				for i = 1, n do
					local t = (i - 1) / (n - 1)
					local y = y0 + t * (h - y0 - 1)
					local s = 6.2 - t * 4
					local rot = a0 + i * 30
					C(m, s, 1, s * 0.9, 0, y, 0, V(r, vert, 0.05), { rot = { 0, rot, 0 } })
					C(m, s * 0.8, 0.3, s * 0.72, 0, y - 0.3, 0, D.nuance(vert, -0.2), { rot = { 0, rot, 0 } })
					C(m, s - 0.6, 0.4, s * 0.9 - 0.6, 0, y + 1, 0, NEIGE, { rot = { 0, rot, 0 } })
					for _, k in { 1, -1 } do
						local p = CFrame.Angles(0, math.rad(rot), 0) * v3(k * (s / 2 - 0.4), 0, k * (s * 0.45 - 0.4))
						local l = E(r, 0.7, 1.3)
						C(m, 0.3, l, 0.3, p.X, y - l, p.Z, GLACE, { mat = ICE, transp = 0.15 })
					end
				end
				C(m, 0.8, 1.6, 0.8, 0, h, 0, vert)
				C(m, 0.5, 0.4, 0.5, 0, h + 1.6, 0, NEIGE)
				butte(m, r, 1.8)
				return D.finir(m)
			end,
		},
		-- Arbre mort gelé : branches nues fourchues, neige posée dessus, glaçons
		{
			nom = "ArbreGele",
			f = function(r)
				local m = D.modele("ArbreGele")
				local bois = V(r, "#6e6a66", 0.05)
				local h = E(r, 6.5, 8)
				D.tronc(m, r, 1.4, h, bois)
				C(m, 1.6, 0.5, 1.6, 0, h, 0, NEIGE)
				local depart = E(r, 0, 360)
				for i = 1, 4 do
					local a = v3(0, h * E(r, 0.5, 0.9), 0)
					local lac = depart + i * 90 + E(r, -20, 20)
					local b = a + D.dir(lac, E(r, 25, 50)) * E(r, 3, 4.2)
					D.poutre(m, a, b, 0.6, nil, bois)
					C(m, 1, 0.35, 1, b.X, b.Y + 0.15, b.Z, NEIGE)
					local c = b + D.dir(lac + 40, E(r, 40, 70)) * E(r, 1.2, 2)
					D.poutre(m, b, c, 0.4, nil, bois)
					C(m, 0.6, 0.3, 0.6, c.X, c.Y + 0.1, c.Z, NEIGE)
					local g = a:Lerp(b, 0.6)
					C(m, 0.3, E(r, 0.8, 1.4), 0.3, g.X, g.Y - 1.5, g.Z, GLACE, { mat = ICE, transp = 0.15 })
				end
				butte(m, r, 2)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Igloo : briques en rangs séparés de joints bleutés, entrée voûtée, fenêtre de glace
		{
			nom = "Igloo",
			f = function(r)
				local m = D.modele("Igloo")
				local s = E(r, 0.95, 1.1)
				local tailles = { 6.6, 6, 5, 3.6, 2 }
				local y = 0
				for i, l in tailles do
					local hh = (i == 5) and 0.8 or 1.3
					C(m, l * s, hh * s, l * s, 0, y, 0, (i % 2 == 0) and NEIGE or "#eaf3fb")
					C(m, l * s + 0.06, 0.12, l * s + 0.06, 0, y + hh * s - 0.06, 0, OMBRE)
					y += hh * s
				end
				for k = 0, 3 do
					local d = D.dir(k * 90 + 45, 0) * 3.3 * s
					C(m, 0.12, 1.3 * s, 0.12, d.X, 0, d.Z, OMBRE)
				end
				C(m, 2.8 * s, 2.6 * s, 2.6 * s, 0, 0, -3.8 * s, NEIGE)
				C(m, 2 * s, 0.5 * s, 2.7 * s, 0, 2.6 * s, -3.8 * s, "#eaf3fb")
				C(m, 1.4 * s, 1.8 * s, 0.2, 0, 0, -5.15 * s, NUIT)
				C(m, 1, 1, 0.2, 2.3 * s, 2 * s, -2.4 * s, GLACE, { mat = ICE, transp = 0.1, rot = { 0, -40, 0 } })
				C(m, 2.4, 0.4, 2, -2.6 * s, 0, -3.6 * s, NEIGE)
				return D.finir(m)
			end,
		},
		-- Blocs de glace : translucides, cœur plus clair, neige sur le dessus
		{
			nom = "BlocsDeGlace",
			petit = true,
			f = function(r)
				local m = D.modele("BlocsDeGlace")
				for i = 1, r:NextInteger(3, 4) do
					local t = (i == 1) and E(r, 2.6, 3.4) or E(r, 1.4, 2.4)
					local x, z = (i == 1) and 0 or E(r, -2.2, 2.2), (i == 1) and 0 or E(r, -2.2, 2.2)
					local hh = t * E(r, 0.8, 1.3)
					local rot = { E(r, -10, 10), E(r, 0, 90), E(r, -10, 10) }
					local g = V(r, GLACE, 0.1)
					C(m, t, hh, t, x, 0, z, g, { mat = ICE, transp = 0.25, rot = rot })
					C(
						m,
						t * 0.5,
						hh * 0.6,
						t * 0.5,
						x,
						hh * 0.2,
						z,
						D.nuance(g, 0.3),
						{ mat = ICE, transp = 0.1, rot = rot }
					)
					if i == 1 then
						C(m, t * 0.8, 0.35, t * 0.7, x, hh, z, NEIGE, { rot = rot })
					end
				end
				C(m, 4, 0.3, 3, 0, 0, 0, NEIGE)
				return D.finir(m)
			end,
		},
		-- Bonhomme de neige : bras en branches, boutons, sourire, écharpe à pan, chapeau à ruban
		{
			nom = "BonhommeDeNeige",
			petit = true,
			f = function(r)
				local m = D.modele("BonhommeDeNeige")
				local echarpe = D.choix(r, { "#d63a3a", "#2a7ad6", "#2aa05a" })
				C(m, 4, 0.4, 4, 0, 0, 0, NEIGE)
				C(m, 3, 2.6, 3, 0, 0.2, 0, NEIGE)
				C(m, 2.2, 2, 2.2, 0, 2.8, 0, "#eef6fc")
				C(m, 2.5, 0.5, 2.5, 0, 4.6, 0, echarpe)
				C(m, 0.7, 1.6, 0.3, 0.7, 3.2, -1.3, echarpe)
				C(m, 1.6, 1.6, 1.6, 0, 4.8, 0, NEIGE)
				C(m, 0.3, 0.3, 1.1, 0, 5.4, -1.25, "#ff8a1f")
				C(m, 0.3, 0.3, 0.1, -0.4, 5.8, -0.82, "#222222")
				C(m, 0.3, 0.3, 0.1, 0.4, 5.8, -0.82, "#222222")
				for k = -2, 2 do
					C(m, 0.2, 0.2, 0.1, k * 0.22, 5.1 - math.abs(k) * -0.06, -0.82, "#222222")
				end
				for k = 0, 2 do
					C(m, 0.3, 0.3, 0.1, 0, 3.2 + k * 0.55, -1.12, "#222222")
				end
				for _, s in { -1, 1 } do
					local a = v3(s * 1.1, 3.9, 0)
					local b = a + v3(s * 1.6, 0.9, 0)
					D.poutre(m, a, b, 0.25, nil, "#6a4a32")
					D.poutre(m, b, b + v3(s * 0.4, 0.6, -0.2), 0.18, nil, "#6a4a32")
				end
				C(m, 2, 0.2, 2, 0, 6.4, 0, NUIT)
				C(m, 1.3, 1.1, 1.3, 0, 6.6, 0, NUIT)
				C(m, 1.35, 0.25, 1.35, 0, 6.7, 0, echarpe)
				return D.finir(m)
			end,
		},
		-- Pics de glace : aiguilles en trois étages, sur un socle de neige
		{
			nom = "PicsDeGlace",
			petit = true,
			f = function(r)
				local m = D.modele("PicsDeGlace")
				C(m, 4.4, 0.4, 4, 0, 0, 0, NEIGE)
				for i = 1, r:NextInteger(4, 6) do
					local a = D.dir(i * 70 + E(r, -20, 20), 0) * ((i == 1) and 0 or E(r, 1.2, 2))
					local h = (i == 1) and E(r, 3.5, 4.5) or E(r, 1.6, 2.8)
					local g = V(r, GLACE, 0.1)
					local rot = { E(r, -6, 6), E(r, 0, 90), E(r, -6, 6) }
					C(m, 1.3, h, 1.3, a.X, 0.3, a.Z, g, { mat = ICE, transp = 0.15, rot = rot })
					C(
						m,
						0.8,
						h * 0.45,
						0.8,
						a.X,
						0.3 + h,
						a.Z,
						D.nuance(g, 0.15),
						{ mat = ICE, transp = 0.15, rot = rot }
					)
					C(
						m,
						0.4,
						h * 0.3,
						0.4,
						a.X,
						0.3 + h * 1.45,
						a.Z,
						D.nuance(g, 0.3),
						{ mat = ICE, transp = 0.1, rot = rot }
					)
				end
				return D.finir(m)
			end,
		},
		-- Congère : couches de neige soufflée, ombre bleutée, blocs détachés, traces
		{
			nom = "Congere",
			f = function(r)
				local m = D.modele("Congere")
				local L, P = E(r, 7, 9.5), E(r, 4, 5.5)
				local dx = E(r, 0.8, 1.6)
				C(m, L, 1, P, 0, 0, 0, OMBRE)
				C(m, L * 0.8, 1, P * 0.85, dx * 0.4, 0.4, 0.2, NEIGE)
				C(m, L * 0.6, 1, P * 0.65, dx, 1.4, 0.1, NEIGE)
				C(m, L * 0.35, 0.9, P * 0.4, dx * 1.6, 2.4, 0, "#ffffff")
				C(m, L * 0.6, 0.15, 0.25, dx, 2.4, -P * 0.33, "#ffffff")
				for _ = 1, 3 do
					local t = E(r, 0.7, 1.3)
					C(
						m,
						t,
						t,
						t,
						E(r, -L / 2, -L / 4),
						0,
						E(r, -P / 2, P / 2),
						NEIGE,
						{ rot = { E(r, -10, 10), E(r, 0, 45), 0 } }
					)
				end
				for k = 1, 3 do
					C(m, 0.6, 0.1, 0.9, -L / 2 - 0.8 - k * 1.1, 0, (k % 2) * 0.7, OMBRE)
				end
				return D.finir(m)
			end,
		},
	},
})

return "Banquise chargée"
