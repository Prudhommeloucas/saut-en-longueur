--!nocheck
-- Décor : Volcan (zone 4). Après 00_outils.luau.
-- La lave est en Neon (elle luit sans lumière dynamique) ; la fumée reste légère (téléphones).
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local LAVE = "#ff6a00"
local LAVE_CLAIRE = "#ffb02e"
local NEON = Enum.Material.Neon
local CENDRE = "#6a6264"
local ROCHE = "#2e2a2c"

-- Fissures de lave sur les faces d'un pilier carré (largeur l, de y0 à y1)
local function fissures(m, r, l, y0, y1, n)
	for _ = 1, n do
		local face = r:NextInteger(1, 4)
		local y = E(r, y0, y1)
		local hh = E(r, 0.6, 1.4)
		local s = (face % 2 == 0) and 1 or -1
		if face <= 2 then
			C(m, 0.2, hh, 0.1, E(r, -l * 0.3, l * 0.3), y, s * (l / 2 + 0.03), LAVE, { mat = NEON })
		else
			C(m, 0.1, hh, 0.2, s * (l / 2 + 0.03), y, E(r, -l * 0.3, l * 0.3), LAVE, { mat = NEON })
		end
	end
end

D.biome("Volcan", {
	arbres = {
		-- Arbre calciné : bois noir fendu de lave, branches tordues, braises aux bouts, cendre au pied
		{
			nom = "ArbreCalcine",
			f = function(r)
				local m = D.modele("ArbreCalcine")
				local bois = V(r, "#2a2525", 0.06)
				local h = E(r, 6.5, 9)
				D.tronc(m, r, 1.7, h, bois, { traits = 2 })
				fissures(m, r, 1.7, 0.6, h - 1, 3)
				local depart = E(r, 0, 360)
				local n = r:NextInteger(4, 5)
				for i = 1, n do
					local a = v3(0, h * E(r, 0.5, 0.95), 0)
					local lac = depart + i * 360 / n + E(r, -25, 25)
					local b = a + D.dir(lac, E(r, 20, 50)) * E(r, 2.5, 3.8)
					D.poutre(m, a, b, 0.7, nil, bois)
					local c = b + D.dir(lac + E(r, -50, 50), E(r, 40, 75)) * E(r, 1.2, 2.2)
					D.poutre(m, b, c, 0.45, nil, D.nuance(bois, 0.06))
					if r:NextNumber() < 0.75 then
						C(m, 0.55, 0.55, 0.55, c.X, c.Y - 0.25, c.Z, LAVE_CLAIRE, { mat = NEON })
					end
				end
				C(m, 1.9, 0.6, 1.9, 0, h, 0, D.nuance(bois, 0.1))
				C(m, 4, 0.3, 3.6, 0, 0, 0, CENDRE)
				D.cailloux(m, r, 3, 1.8, 3, ROCHE)
				return D.finir(m)
			end,
		},
		-- Pin brûlé : haute silhouette noire, moignons de branches en étages, braises au pied
		{
			nom = "PinBrule",
			f = function(r)
				local m = D.modele("PinBrule")
				local bois = V(r, "#3a3232", 0.06)
				local h = E(r, 11, 14)
				D.tronc(m, r, 1.4, h, bois, { traits = 3 })
				fissures(m, r, 1.4, 0.4, h * 0.4, 2)
				local n = r:NextInteger(4, 5)
				for i = 1, n do
					local y = h * (0.3 + 0.6 * (i - 1) / n)
					local l = 6 - i * 0.9
					local rot = i * 37
					local cf = CFrame.new(0, y, 0) * CFrame.Angles(0, math.rad(rot), 0)
					D.bloc(
						m,
						v3(l, 0.45, 0.45),
						cf * CFrame.new(l * 0.15, 0, 0) * CFrame.Angles(0, 0, math.rad(12)),
						D.nuance(bois, 0.08)
					)
					D.bloc(
						m,
						v3(0.45, 0.45, l * 0.7),
						cf * CFrame.new(0, 0.6, -l * 0.1) * CFrame.Angles(math.rad(-10), 0, 0),
						D.nuance(bois, 0.08)
					)
				end
				C(m, 0.8, 1.4, 0.8, 0, h, 0, CENDRE)
				C(m, 0.4, 0.4, 0.4, 0.3, h + 1.4, 0.2, LAVE_CLAIRE, { mat = NEON })
				for _ = 1, r:NextInteger(3, 4) do
					local a = D.dir(E(r, 0, 360), 0) * E(r, 1, 1.8)
					C(m, 0.5, 0.35, 0.5, a.X, 0, a.Z, LAVE, { mat = NEON })
				end
				C(m, 3.4, 0.3, 3.4, 0, 0, 0, CENDRE)
				return D.finir(m)
			end,
		},
		-- Fougère pionnière : grandes frondes vert sombre à folioles, qui sortent d'un rocher fendu
		{
			nom = "FougereGeante",
			f = function(r)
				local m = D.modele("FougereGeante")
				D.masseEn(m, r, 2.8, 1.4, 2.8, 0, 0, 0, "#3a3436", E(r, 0, 45), { bosses = 2, dessous = false })
				C(m, 2.9, 0.15, 0.2, 0, 0.7, 0, LAVE, { mat = NEON, rot = { 0, E(r, 0, 90), 0 } })
				local vert = V(r, "#2f6b2a", 0.06)
				local n = r:NextInteger(6, 8)
				local base = v3(0, 1.2, 0)
				local depart = E(r, 0, 360)
				for i = 1, n do
					local lac = depart + i * 360 / n + E(r, -12, 12)
					local L = E(r, 5, 7.5)
					local b = base + D.dir(lac, E(r, 55, 72)) * L * 0.6
					local c = b + D.dir(lac, E(r, 5, 25)) * L * 0.5
					D.poutre(m, base, b, 1.2, 0.3, V(r, vert, 0.06))
					D.poutre(m, b, c, 1, 0.3, D.nuance(vert, 0.1))
					local p = base:Lerp(b, 0.6)
					D.poutre(m, p, p + D.dir(lac + 70, 30) * 1.2, 0.6, 0.2, D.nuance(vert, 0.05))
					D.poutre(m, p, p + D.dir(lac - 70, 30) * 1.2, 0.6, 0.2, D.nuance(vert, 0.05))
					C(m, 0.6, 0.6, 0.6, c.X, c.Y - 0.3, c.Z, D.nuance(vert, 0.22))
				end
				D.cailloux(m, r, 3, 1.8, 3, ROCHE)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Flaque de lave : deux tons de lave, bulles, bord de basalte irrégulier
		{
			nom = "FlaqueDeLave",
			f = function(r)
				local m = D.modele("FlaqueDeLave")
				local L, P = E(r, 5.5, 7), E(r, 3.8, 5)
				C(m, L, 0.3, P, 0, 0, 0, LAVE, { mat = NEON })
				C(m, L * 0.45, 0.32, P * 0.4, E(r, -0.6, 0.6), 0, E(r, -0.4, 0.4), LAVE_CLAIRE, { mat = NEON })
				for _ = 1, 3 do
					C(m, 0.5, 0.35, 0.5, E(r, -L / 3, L / 3), 0.2, E(r, -P / 3, P / 3), "#ffe08a", { mat = NEON })
				end
				for k = 1, 8 do
					local a = math.rad(k * 45 + E(r, -10, 10))
					local x, z = math.cos(a) * (L / 2 + 0.3), math.sin(a) * (P / 2 + 0.3)
					local t = E(r, 1, 1.8)
					C(m, t, E(r, 0.4, 0.9), t, x, 0, z, V(r, ROCHE, 0.12), { rot = { 0, E(r, 0, 90), 0 } })
				end
				return D.finir(m)
			end,
		},
		-- Geyser : cône de roche en étages fissurés, bouche orange, panache de fumée, pierres
		{
			nom = "Geyser",
			f = function(r)
				local m = D.modele("Geyser")
				local roche = V(r, "#4a4244", 0.06)
				D.masseEn(m, r, 5.2, 1.4, 5.2, 0, 0, 0, roche, 0, { bosses = 3, dessous = false })
				C(m, 3.8, 1.4, 3.8, 0, 1.4, 0, D.nuance(roche, -0.1), { rot = { 0, 45, 0 } })
				C(m, 2.4, 1.2, 2.4, 0, 2.8, 0, D.nuance(roche, -0.2))
				C(m, 2.6, 0.12, 0.2, 0, 2, 0, LAVE, { mat = NEON, rot = { 0, 20, 0 } })
				C(m, 0.2, 0.12, 3.6, 0, 1, 0, LAVE, { mat = NEON, rot = { 0, 60, 0 } })
				local bouche = C(m, 1.4, 0.2, 1.4, 0, 4, 0, LAVE_CLAIRE, { mat = NEON })
				C(m, 1.8, 0.3, 0.3, 0, 4, 0.75, D.nuance(roche, -0.3))
				D.fumee(bouche, 4, Color3.fromRGB(150, 145, 140))
				D.cailloux(m, r, 4, 3, 4, ROCHE)
				return D.finir(m)
			end,
		},
		-- Rocher fumant : roche noire fendue de lave, éclats autour
		{
			nom = "RocherFumant",
			f = function(r)
				local m = D.modele("RocherFumant")
				local roche = V(r, ROCHE, 0.08)
				local a = E(r, 3, 4)
				local lac = E(r, 0, 90)
				D.masseEn(m, r, a, a * 0.8, a * 0.9, 0, 0, 0, roche, lac, { bosses = 3, dessous = false })
				C(m, a * 0.6, a * 0.5, a * 0.6, 0, a * 0.8 + 0.4, 0, D.nuance(roche, 0.1), { rot = { 0, lac + 30, 0 } })
				-- Fissures de lave posées sur les faces : un trait horizontal et une branche qui descend
				local cf = CFrame.Angles(0, math.rad(lac), 0)
				local f
				for _, s in { -1, 1 } do
					local z = s * (a * 0.45 + 0.04)
					local yh = a * E(r, 0.4, 0.6)
					local xh = E(r, -a * 0.15, a * 0.15)
					f = D.bloc(m, v3(a * 0.7, 0.25, 0.12), cf * CFrame.new(xh, yh, z), LAVE, { mat = NEON })
					local xv = xh + E(r, -a * 0.2, a * 0.2)
					D.bloc(m, v3(0.25, yh * 0.7, 0.12), cf * CFrame.new(xv, yh * 0.62, z), LAVE, { mat = NEON })
				end
				D.bloc(
					m,
					v3(0.12, 0.25, a * 0.5),
					cf * CFrame.new(a / 2 + 0.04, a * 0.5, 0),
					LAVE_CLAIRE,
					{ mat = NEON }
				)
				C(m, 0.3, 0.3, 0.3, 0, a * 0.8 + 0.4 + a * 0.5, 0, LAVE_CLAIRE, { mat = NEON })
				if r:NextNumber() < 0.5 then
					D.fumee(f, 1.5)
				end
				D.cailloux(m, r, 4, a * 0.6, a, ROCHE)
				return D.finir(m)
			end,
		},
		-- Os : colonne, côtes en arceaux, crâne à orbites et cornes, os épars
		{
			nom = "Os",
			petit = true,
			f = function(r)
				local m = D.modele("Os")
				local os = V(r, "#e9e0cc", 0.04)
				local L = E(r, 4.5, 5.5)
				for k = 0, 4 do
					C(
						m,
						0.7,
						0.6,
						L / 5 - 0.1,
						0,
						0,
						-L / 2 + (k + 0.5) * L / 5,
						(k % 2 == 0) and os or D.nuance(os, -0.06)
					)
				end
				local n = r:NextInteger(3, 4)
				for i = 1, n do
					local z = -L / 2 + 0.8 + (i - 1) * (L - 1.6) / math.max(n - 1, 1)
					local h = 2.2 - i * 0.25
					for _, s in { -1, 1 } do
						D.poutre(m, v3(0, 0.6, z), v3(s * 1.2, h, z), 0.35, nil, os)
						D.poutre(m, v3(s * 1.2, h, z), v3(s * 1.5, 0.1, z), 0.35, nil, os)
					end
				end
				C(m, 1.4, 1.1, 1.4, 0, 0, -L / 2 - 0.9, os)
				C(m, 0.3, 0.3, 0.1, -0.35, 0.6, -L / 2 - 1.65, "#3a2f28")
				C(m, 0.3, 0.3, 0.1, 0.35, 0.6, -L / 2 - 1.65, "#3a2f28")
				D.poutre(m, v3(0.6, 1, -L / 2 - 0.9), v3(1.6, 1.8, -L / 2 - 1.2), 0.3, nil, os)
				D.poutre(m, v3(-0.6, 1, -L / 2 - 0.9), v3(-1.6, 1.8, -L / 2 - 1.2), 0.3, nil, os)
				C(m, 1.6, 0.3, 0.3, E(r, 1.5, 2.5), 0, E(r, -1, 1), os, { rot = { 0, E(r, 0, 90), 0 } })
				return D.finir(m)
			end,
		},
		-- Éclats d'obsidienne noire et violette, brillants, sur une base de roche
		{
			nom = "Obsidienne",
			petit = true,
			f = function(r)
				local m = D.modele("Obsidienne")
				D.masseEn(m, r, 3.2, 0.6, 2.8, 0, 0, 0, ROCHE, E(r, 0, 45), { bosses = 2, dessous = false })
				for i = 1, r:NextInteger(4, 6) do
					local a = D.dir(i * 70 + E(r, -20, 20), 0) * ((i == 1) and 0 or E(r, 0.8, 1.6))
					local h = (i == 1) and E(r, 3, 4) or E(r, 1.4, 2.6)
					local rot = { E(r, -15, 15), E(r, 0, 90), E(r, -15, 15) }
					local c = D.choix(r, { "#1a1424", "#1a1424", "#3a2a5a" })
					C(
						m,
						E(r, 0.8, 1.2),
						h,
						E(r, 0.6, 1),
						a.X,
						0.4,
						a.Z,
						c,
						{ mat = Enum.Material.Glass, reflet = 0.3, rot = rot }
					)
					C(
						m,
						0.4,
						h * 0.4,
						0.4,
						a.X,
						0.4 + h,
						a.Z,
						D.nuance(c, 0.15),
						{ mat = Enum.Material.Glass, reflet = 0.3, rot = rot }
					)
				end
				return D.finir(m)
			end,
		},
	},
})

return "Volcan chargé"
