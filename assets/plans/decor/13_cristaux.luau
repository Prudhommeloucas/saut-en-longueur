--!nocheck
-- Décor : Cristaux (zone 13, D-39). Après 00_outils.luau.
-- Grands cristaux, arbres de cristal, obélisques, géodes, quartz ; des cristaux sortent de la face du mur
-- (mur = true) : construits contre z = 0, sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local AMETHYSTE = "#9b5de5"
local LILAS = "#c3a6f0"
local CYAN = "#4ae8ff"
local QUARTZ = "#ffd8ee"
local ROCHE = "#4a3a5a"
local VERRE = Enum.Material.Glass
local NEON = Enum.Material.Neon

-- Pointe de cristal de a vers a + dir * longueur : prisme en verre, bout plus clair, cœur lumineux
local function pointe(m, a, dir, longueur, largeur, couleur)
	local b = a + dir * longueur
	D.poutre(m, a, b, largeur, largeur, couleur, { mat = VERRE, transp = 0.15 })
	D.poutre(m, b - dir * 0.1, b + dir * largeur * 0.9, largeur * 0.55, largeur * 0.55, D.nuance(couleur, 0.35), {
		mat = VERRE,
		transp = 0.1,
	})
	D.poutre(m, a, a + dir * longueur * 0.7, largeur * 0.3, largeur * 0.3, D.nuance(couleur, 0.5), {
		mat = NEON,
		ombre = false,
	})
	return b
end

-- Socle de roche sombre
local function socle(m, r, l)
	D.masseEn(m, r, l, 0.9, l * 0.85, 0, 0, 0, V(r, ROCHE, 0.06), E(r, 0, 45), { bosses = 3 })
end

D.biome("Cristaux", {
	arbres = {
		-- Grand cristal : gerbe de prismes inclinés sur un socle de roche
		{
			nom = "GrandCristal",
			f = function(r)
				local m = D.modele("GrandCristal")
				local c = D.choix(r, { AMETHYSTE, AMETHYSTE, CYAN, LILAS })
				C(m, 1.6, 1, 1.6, 0, 0, 0, ROCHE, { nom = "Tronc" })
				socle(m, r, 5)
				pointe(m, v3(0, 0.6, 0), Vector3.yAxis, E(r, 8, 11), 2, c)
				for i = 1, r:NextInteger(3, 5) do
					local d = D.dir(i * 75 + E(r, -20, 20), E(r, 55, 72))
					local base = v3(d.X, 0, d.Z).Unit * E(r, 0.8, 1.4) + v3(0, 0.6, 0)
					pointe(m, base, d, E(r, 3.5, 6.5), E(r, 1, 1.5), V(r, c, 0.08))
				end
				return D.finir(m)
			end,
		},
		-- Arbre de cristal : tronc de pierre, couronne d'éclats qui rayonnent
		{
			nom = "ArbreCristal",
			f = function(r)
				local m = D.modele("ArbreCristal")
				local h = E(r, 5.5, 7)
				D.tronc(m, r, 1.4, h, V(r, "#5a4a6a", 0.05), { traits = 3 })
				local c1, c2 = D.choix(r, { AMETHYSTE, CYAN }), D.choix(r, { LILAS, QUARTZ, CYAN })
				local centre = v3(0, h + 1.2, 0)
				C(m, 2.4, 2.4, 2.4, 0, h, 0, D.nuance(c1, -0.2), { mat = VERRE, rot = { 0, 45, 0 } })
				for i = 1, 9 do
					local d = D.dir(i * 40 + E(r, -15, 15), E(r, 10, 70))
					pointe(m, centre, d, E(r, 2.5, 4.2), E(r, 0.7, 1.1), (i % 2 == 0) and c1 or c2)
				end
				pointe(m, centre, Vector3.yAxis, E(r, 3.5, 5), 1.2, c2)
				return D.finir(m)
			end,
		},
		-- Obélisque : haute aiguille de cristal tournée de 45°, veine lumineuse, anneau d'éclats flottants
		{
			nom = "Obelisque",
			f = function(r)
				local m = D.modele("Obelisque")
				local c = D.choix(r, { CYAN, AMETHYSTE })
				C(m, 3, 0.8, 3, 0, 0, 0, ROCHE, { nom = "Tronc" })
				C(m, 2.2, 0.6, 2.2, 0, 0.8, 0, D.nuance(ROCHE, 0.12))
				local h = E(r, 9, 12)
				C(m, 1.6, h, 1.6, 0, 1.4, 0, c, { mat = VERRE, transp = 0.15, rot = { 0, 45, 0 } })
				C(m, 0.4, h - 1, 1.7, 0, 1.9, 0, D.nuance(c, 0.5), { mat = NEON, rot = { 0, 45, 0 }, ombre = false })
				local y = 1.4 + h
				for k = 1, 3 do
					local l = 1.6 - k * 0.45
					C(m, l, 0.6, l, 0, y, 0, D.nuance(c, k * 0.12), { mat = VERRE, rot = { 0, 45, 0 } })
					y += 0.6
				end
				local ya = 1.4 + h * 0.65
				for i = 0, 5 do
					local d = D.dir(i * 60, 0) * 2.2
					C(
						m,
						0.5,
						0.5,
						0.5,
						d.X,
						ya,
						d.Z,
						D.nuance(c, 0.4),
						{ mat = NEON, rot = { 45, i * 60, 0 }, ombre = false }
					)
				end
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Géode ouverte : coque de roche, cristaux violets qui pointent vers l'intérieur et le haut
		{
			nom = "Geode",
			f = function(r)
				local m = D.modele("Geode")
				local R = E(r, 2.6, 3.2)
				for k = 0, 7 do
					local a = k * 45
					local d = D.dir(a, 0) * R
					local h = (k % 2 == 0) and E(r, 2.4, 3.2) or E(r, 1.8, 2.6)
					C(m, 2.2, h, 1.1, d.X, 0, d.Z, V(r, ROCHE, 0.06), { rot = { 0, -a + 90, 0 } })
					C(m, 2, 0.3, 1.2, d.X, h, d.Z, "#8a7a9a", { rot = { 0, -a + 90, 0 } })
				end
				C(m, R * 1.6, 0.6, R * 1.6, 0, 0, 0, D.nuance(AMETHYSTE, -0.3), { mat = VERRE })
				for _ = 1, 10 do
					local a = E(r, 0, 360)
					local p = D.dir(a, 0) * E(r, 0.5, R - 0.8) + v3(0, 0.5, 0)
					local d = (D.dir(a + 180, 0) * 0.5 + v3(0, 1, 0)).Unit
					pointe(m, p, d, E(r, 1, 2.2), E(r, 0.5, 0.8), V(r, AMETHYSTE, 0.1))
				end
				return D.finir(m)
			end,
		},
		-- Petite grappe d'améthyste
		{
			nom = "GrappeAmethyste",
			petit = true,
			f = function(r)
				local m = D.modele("GrappeAmethyste")
				socle(m, r, 2.2)
				local c = D.choix(r, { AMETHYSTE, LILAS, CYAN })
				for i = 1, r:NextInteger(3, 5) do
					local d = D.dir(i * 90 + E(r, -25, 25), E(r, 60, 85))
					pointe(m, v3(d.X * 0.4, 0.4, d.Z * 0.4), d, E(r, 1.2, 2.4), E(r, 0.5, 0.8), V(r, c, 0.08))
				end
				return D.finir(m)
			end,
		},
		-- Prisme lumineux posé au sol, de biais
		{
			nom = "PrismeLumineux",
			petit = true,
			f = function(r)
				local m = D.modele("PrismeLumineux")
				local c = D.choix(r, { CYAN, "#ff8ae0", "#b8a0ff" })
				C(m, 1.6, 0.4, 1.6, 0, 0, 0, ROCHE)
				C(m, 1, E(r, 2.5, 3.5), 1, 0, 0.3, 0, c, {
					mat = NEON,
					transp = 0.25,
					rot = { E(r, -12, 12), 45, E(r, -12, 12) },
					ombre = false,
				})
				return D.finir(m)
			end,
		},
		-- Stalagmites de quartz rose et blanc, en étages qui rétrécissent
		{
			nom = "StalagmitesQuartz",
			f = function(r)
				local m = D.modele("StalagmitesQuartz")
				socle(m, r, 4.5)
				for i = 1, r:NextInteger(3, 5) do
					local d = D.dir(i * 80 + E(r, -20, 20), 0) * ((i == 1) and 0 or E(r, 1, 1.8))
					local c = D.choix(r, { QUARTZ, "#ffffff", LILAS })
					local l = E(r, 1.2, 1.8)
					local y = 0.6
					local n = r:NextInteger(3, 6)
					for k = 1, n do
						local s = l * (1 - (k - 1) / (n + 0.5))
						C(
							m,
							s,
							1,
							s,
							d.X,
							y,
							d.Z,
							D.nuance(c, k * 0.04),
							{ mat = VERRE, transp = 0.1, rot = { 0, k * 20, 0 } }
						)
						y += 1
					end
				end
				return D.finir(m)
			end,
		},
		-- Cristaux qui sortent de la face du mur à plusieurs hauteurs, grappe au pied
		{
			nom = "CristauxMur",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("CristauxMur")
				local H = (ctx and ctx.hauteur or 30)
				local c = D.choix(r, { AMETHYSTE, CYAN })
				C(m, 4, 1, 1.2, 0, -1, -0.6, ROCHE, { nom = "Accroche" })
				local y = -2
				while y > -H + 3 do
					local x = E(r, -2, 2)
					for _ = 1, r:NextInteger(1, 3) do
						local d = (v3(E(r, -0.6, 0.6), E(r, -0.2, 0.5), -1)).Unit
						pointe(m, v3(x, y, -0.2), d, E(r, 1.5, 3), E(r, 0.6, 1), V(r, c, 0.08))
					end
					y -= E(r, 4, 7)
				end
				for i = 1, 4 do
					local d = D.dir(200 + i * 35, E(r, 55, 80))
					pointe(m, v3(E(r, -1.5, 1.5), -H, -1.5), d, E(r, 1.5, 3.2), E(r, 0.7, 1.1), V(r, c, 0.08))
				end
				return D.finir(m)
			end,
		},
	},
})

return "Cristaux chargés"
