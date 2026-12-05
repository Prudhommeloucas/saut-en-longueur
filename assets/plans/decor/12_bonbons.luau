--!nocheck
-- Décor : Bonbons (zone 12, D-39). Après 00_outils.luau.
-- Sucettes, cornets de glace, beignets, sucres d'orge ; la cascade de chocolat s'accroche à la face du mur
-- (mur = true) : construite contre z = 0, sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local ROSE = "#ff9ccf"
local MENTHE = "#8fe8c8"
local CHOCO = "#6b3a1e"
local CREME = "#fff4e0"
local ROUGE = "#ff3a4a"
local VIVES = { "#ff3a4a", "#ffe03a", "#3aa0ff", "#5fd14a", "#b88aff", "#ff9a2a", "#ffffff" }
local PASTELS = { ROSE, MENTHE, "#ffe08a", "#a8d8ff", "#d8b8ff" }

-- Vermicelles de couleur posés sur une surface (centre x, z ; hauteur y ; demi-largeur w)
local function vermicelles(m, r, n, x, y, z, w)
	for _ = 1, n do
		C(
			m,
			0.5,
			0.18,
			0.18,
			x + E(r, -w, w),
			y,
			z + E(r, -w, w),
			D.choix(r, VIVES),
			{ rot = { 0, E(r, 0, 180), 0 }, ombre = false }
		)
	end
end

D.biome("Bonbons", {
	arbres = {
		-- Sucette géante : bâton blanc, disque en carrés tournés de deux couleurs, nœud de ruban
		{
			nom = "SucetteGeante",
			f = function(r)
				local m = D.modele("SucetteGeante")
				local h = E(r, 7, 9)
				C(m, 0.6, h, 0.6, 0, 0, 0, "#fffaf2", { nom = "Tronc" })
				local a = D.choix(r, VIVES)
				local b = D.choix(r, { "#ffffff", "#fff2a8", ROSE })
				local R0 = E(r, 5, 6)
				local yc = h + R0 / 2 - 0.4
				local tour = E(r, 0, 45)
				for i = 0, 4 do
					local l = R0 * (1 - i * 0.19)
					local c = (i % 2 == 0) and a or b
					D.bloc(
						m,
						v3(l, l, 0.8 + i * 0.12),
						CFrame.new(0, yc, 0) * CFrame.Angles(0, 0, math.rad(tour + i * 22)),
						c
					)
				end
				local ruban = D.choix(r, { ROUGE, "#3aa0ff", "#ffe03a" })
				C(m, 1.6, 0.8, 0.9, -0.9, h - 1.4, 0, ruban, { rot = { 0, 0, 25 } })
				C(m, 1.6, 0.8, 0.9, 0.9, h - 1.4, 0, ruban, { rot = { 0, 0, -25 } })
				C(m, 0.8, 0.8, 1, 0, h - 1.4, 0, D.nuance(ruban, -0.15))
				C(m, 2.2, 0.5, 2.2, 0, 0, 0, CREME)
				return D.finir(m)
			end,
		},
		-- Arbre à barbe à papa : tronc en bâton rayé, houppier pastel en grosses touffes
		{
			nom = "ArbreBarbeAPapa",
			f = function(r)
				local m = D.modele("ArbreBarbeAPapa")
				local h = E(r, 6, 7.5)
				local raie = D.choix(r, { ROUGE, "#3aa0ff", "#b88aff" })
				C(m, 1.2, h, 1.2, 0, 0, 0, "#ffffff", { nom = "Tronc" })
				for k = 0, math.floor(h / 1.2) - 1 do
					C(m, 1.3, 0.4, 1.3, 0, 0.4 + k * 1.2, 0, raie)
				end
				local p1, p2 = D.choix(r, PASTELS), D.choix(r, PASTELS)
				local w = E(r, 7, 8.5)
				D.masseEn(m, r, w, 3.4, w * 0.9, 0, h, 0, V(r, p1, 0.03), E(r, 0, 30), { bosses = 4 })
				for i = 1, 3 do
					local d = D.dir(i * 120 + E(r, -20, 20), 0) * w * 0.32
					local s = w * E(r, 0.45, 0.58)
					D.masseEn(
						m,
						r,
						s,
						2.6,
						s,
						d.X,
						h + E(r, 2, 3),
						d.Z,
						V(r, (i % 2 == 0) and p1 or p2, 0.04),
						E(r, 0, 45),
						{ bosses = 2, dessous = false }
					)
				end
				D.masseEn(m, r, w * 0.45, 2.2, w * 0.45, 0, h + 4.6, 0, p2, 0, { bosses = 2, dessous = false })
				for _ = 1, r:NextInteger(3, 5) do
					local d = D.dir(E(r, 0, 360), 0) * (w / 2 + 0.2)
					C(m, 0.7, 0.7, 0.7, d.X, h + E(r, 1, 3), d.Z, D.choix(r, VIVES), { rot = { 45, 0, 45 } })
				end
				return D.finir(m)
			end,
		},
		-- Cornet de glace géant : gaufrette quadrillée, trois boules, cerise et vermicelles
		{
			nom = "CornetGlace",
			f = function(r)
				local m = D.modele("CornetGlace")
				local gaufre = "#e0a050"
				local y = 0
				for i = 1, 7 do
					local l = 0.8 + i * 0.55
					C(m, l, 1, l, 0, y, 0, (i % 2 == 0) and gaufre or D.nuance(gaufre, -0.12), {
						nom = (i == 1) and "Tronc" or "Bloc",
						rot = { 0, (i % 2) * 45, 0 },
					})
					y += 1
				end
				C(m, 5.2, 0.6, 5.2, 0, y, 0, D.nuance(gaufre, 0.1))
				y += 0.4
				local parfums = { ROSE, MENTHE, CHOCO, "#fff0c8", "#ffb0a0" }
				for k = 1, 3 do
					local l = 4.6 - k * 0.5
					local c = D.choix(r, parfums)
					D.masseEn(m, r, l, 2.4, l, E(r, -0.3, 0.3), y, E(r, -0.3, 0.3), c, E(r, 0, 45), { bosses = 3 })
					C(m, l + 0.3, 0.5, l + 0.3, 0, y - 0.2, 0, D.nuance(c, 0.1))
					y += 2.2
				end
				vermicelles(m, r, 8, 0, y - 0.3, 0, 1.2)
				C(m, 1, 1, 1, 0, y, 0, ROUGE, { nom = "Cerise" })
				D.poutre(m, v3(0, y + 1, 0), v3(0.4, y + 2.2, 0.3), 0.15, nil, "#3a7a2a")
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Beignet géant posé à plat : anneau de pâte, glaçage, vermicelles
		{
			nom = "Beignet",
			f = function(r)
				local m = D.modele("Beignet")
				local pate = V(r, "#e0a060", 0.04)
				local glacage = D.choix(r, { ROSE, CHOCO, "#ffffff", "#ffe03a", MENTHE })
				local R = E(r, 2.6, 3.2)
				for k = 0, 7 do
					local a = k * 45
					local d = D.dir(a, 0) * R
					C(m, 2.6, 1.8, 2.2, d.X, 0, d.Z, pate, { rot = { 0, -a, 0 } })
					C(m, 2.4, 0.5, 2.3, d.X, 1.8, d.Z, glacage, { rot = { 0, -a, 0 } })
					if k % 3 == 0 then
						C(m, 0.7, 0.9, 0.7, d.X * 1.25, 1, d.Z * 1.25, glacage)
					end
				end
				for _ = 1, 12 do
					local d = D.dir(E(r, 0, 360), 0) * E(r, R - 0.8, R + 0.8)
					C(
						m,
						0.5,
						0.18,
						0.18,
						d.X,
						2.3,
						d.Z,
						D.choix(r, VIVES),
						{ rot = { 0, E(r, 0, 180), 0 }, ombre = false }
					)
				end
				return D.finir(m)
			end,
		},
		-- Sucre d'orge : tige rayée rouge et blanc, crosse en haut
		{
			nom = "SucreDOrge",
			f = function(r)
				local m = D.modele("SucreDOrge")
				local raie = D.choix(r, { ROUGE, ROUGE, "#3aa05a" })
				local h = E(r, 6, 8)
				for k = 0, math.floor(h / 0.8) - 1 do
					C(m, 1, 0.8, 1, 0, k * 0.8, 0, (k % 2 == 0) and raie or "#ffffff", {
						nom = (k == 0) and "Tronc" or "Bloc",
						rot = { 0, k * 15, 0 },
					})
				end
				local centre = v3(1.2, h, 0)
				local prec = v3(0, h, 0)
				for i = 1, 6 do
					local a = math.rad(180 - i * 36)
					local p = centre + v3(math.cos(a) * 1.2, math.sin(a) * 1.2, 0)
					D.poutre(m, prec, p, 1, nil, (i % 2 == 0) and raie or "#ffffff")
					prec = p
				end
				C(m, 1.8, 0.4, 1.8, 0, 0, 0, CREME)
				return D.finir(m)
			end,
		},
		-- Bonbon emballé : papier brillant, deux bouts tortillés
		{
			nom = "BonbonEmballe",
			petit = true,
			f = function(r)
				local m = D.modele("BonbonEmballe")
				local c = D.choix(r, VIVES)
				local l = E(r, 1.6, 2.2)
				C(m, l * 1.3, l, l, 0, 0, 0, c, { reflet = 0.15 })
				C(m, l * 1.3 + 0.1, 0.25, l + 0.1, 0, l * 0.45, 0, D.nuance(c, 0.3))
				for _, s in { 1, -1 } do
					local x = s * (l * 0.65 + 0.3)
					C(m, 0.6, l * 0.4, l * 0.4, x, l * 0.3, 0, D.nuance(c, -0.1))
					C(m, 0.6, l * 0.9, l * 0.9, x + s * 0.6, l * 0.05, 0, D.nuance(c, 0.1), { rot = { 45, 0, 0 } })
				end
				return D.finir(m)
			end,
		},
		-- Tas de guimauves pastel
		{
			nom = "Guimauves",
			petit = true,
			f = function(r)
				local m = D.modele("Guimauves")
				for i = 1, r:NextInteger(3, 5) do
					local d = D.dir(i * 75 + E(r, -15, 15), 0) * E(r, 0.4, 1.4)
					local c = D.choix(r, PASTELS)
					C(m, 1.4, 1.2, 1.4, d.X, 0, d.Z, c, { rot = { 0, E(r, 0, 90), 0 } })
					C(m, 1.2, 0.2, 1.2, d.X, 1.2, d.Z, D.nuance(c, 0.25), { rot = { 0, E(r, 0, 90), 0 } })
				end
				C(m, 1.4, 1.2, 1.4, E(r, -0.3, 0.3), 1.3, E(r, -0.3, 0.3), D.choix(r, PASTELS), { rot = { 0, 45, 0 } })
				return D.finir(m)
			end,
		},
		-- Cascade de chocolat le long du mur, crème fouettée en haut, flaque au pied
		{
			nom = "CascadeChocolat",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("CascadeChocolat")
				local H = (ctx and ctx.hauteur or 30)
				local choco = V(r, CHOCO, 0.04)
				C(m, 6, 0.9, 1.8, 0, -0.9, -0.9, "#fffaf0", { nom = "Accroche" })
				for k = -2, 2 do
					C(m, 1, 0.8, 1, k * 1.2, 0, -1, "#ffffff", { rot = { 0, 45, 0 } })
				end
				local y = -0.9
				local k = 0
				while y > -H + 1.5 do
					k += 1
					local l = E(r, 3.4, 4.2)
					D.bloc(
						m,
						v3(l, E(r, 2.2, 2.8), E(r, 0.8, 1.1)),
						CFrame.new(E(r, -0.3, 0.3), y - 1.2, -E(r, 0.5, 0.8)),
						V(r, (k % 3 == 0) and D.nuance(CHOCO, 0.12) or choco, 0.03),
						{ reflet = 0.1, ombre = false }
					)
					y -= E(r, 2, 2.6)
				end
				D.masseEn(m, r, 7, 1, 4.5, 0, -H, -2.6, choco, 0, { bosses = 3, ombre = false })
				for _ = 1, 3 do
					C(m, 1, 1, 1, E(r, -2.5, 2.5), -H + 1, -E(r, 1.5, 4), D.choix(r, { "#ffffff", ROSE, "#ffe03a" }))
				end
				return D.finir(m)
			end,
		},
	},
})

return "Bonbons chargés"
