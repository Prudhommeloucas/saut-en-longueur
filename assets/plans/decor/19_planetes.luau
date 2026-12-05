--!nocheck
-- Décor : Planètes (zone 19, D-39). Après 00_outils.luau.
-- Planètes à anneaux sur socle, systèmes en orbite, arbres extraterrestres, astéroïdes, comètes, petites
-- planètes ; des demi-planètes à anneau sortent de la face du mur (mur = true) : construites contre z = 0,
-- sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local MARS = "#c4502c"
local OCRE = "#c98a4a"
local VIOLET = "#8a5aff"
local SOLEIL = "#ffb02a"
local PIERRE = "#7a3a2a"
local NEON = Enum.Material.Neon
local PALETTES = {
	{ "#e8a060", "#c87a40", "#f4c890" },
	{ "#5a8aff", "#3a6ad8", "#a8c8ff" },
	{ "#8a5aff", "#6a3ad8", "#c8a8ff" },
	{ "#5ac87a", "#3a9a5a", "#a8e8b8" },
	{ "#e85a5a", "#b83a3a", "#ffa8a8" },
}

-- Boule en tranches carrées tournées, de rayon R, centrée en c, en bandes de couleurs
local function boule(m, c, R, palette, o)
	local n = math.max(3, math.floor(R / 0.6))
	for k = -n + 1, n - 1 do
		local y = k * R / n
		local s = 2 * math.sqrt(math.max(R * R - y * y, 0.01))
		local cf = (o and o.cf or CFrame.new()) * CFrame.new(c + v3(0, y, 0)) * CFrame.Angles(0, math.rad(k * 15), 0)
		D.bloc(m, v3(s, R / n + 0.02, s), cf, palette[(math.abs(k) % #palette) + 1], o)
	end
end

-- Anneau plat de petits cubes autour de c, incliné
local function anneau(m, c, R, couleur, inclinaison)
	local base = CFrame.new(c) * CFrame.Angles(math.rad(inclinaison), 0, math.rad(inclinaison * 0.5))
	for k = 0, 23 do
		local a = math.rad(k * 15)
		D.bloc(
			m,
			v3(R * 0.3, 0.15, 0.6),
			base * CFrame.new(math.cos(a) * R, 0, math.sin(a) * R) * CFrame.Angles(0, -a + math.pi / 2, 0),
			(k % 2 == 0) and couleur or D.nuance(couleur, 0.2)
		)
	end
end

D.biome("Planetes", {
	arbres = {
		-- Planète à anneaux sur un socle de pierre
		{
			nom = "PlaneteAnneaux",
			f = function(r)
				local m = D.modele("PlaneteAnneaux")
				C(m, 2.4, 0.8, 2.4, 0, 0, 0, PIERRE, { nom = "Tronc" })
				local h = E(r, 5, 7)
				C(m, 0.5, h, 0.5, 0, 0.8, 0, "#3a3a40")
				local R = E(r, 2.6, 3.4)
				local c = v3(0, h + R + 0.6, 0)
				boule(m, c, R, D.choix(r, PALETTES))
				anneau(m, c, R + 1.6, D.choix(r, { "#f4e0b0", "#c8a8ff", "#a8e8ff" }), E(r, 15, 30))
				return D.finir(m)
			end,
		},
		-- Système en orbite : soleil lumineux sur un mât, planètes au bout de bras
		{
			nom = "SystemeOrbital",
			f = function(r)
				local m = D.modele("SystemeOrbital")
				C(m, 2.6, 0.6, 2.6, 0, 0, 0, "#3a3a40", { nom = "Tronc" })
				local h = E(r, 8, 10)
				C(m, 0.4, h, 0.4, 0, 0.6, 0, "#c8ccd4")
				local soleil = v3(0, h + 1.8, 0)
				boule(m, soleil, 1.8, { SOLEIL, "#ffd86a", "#ff8a2a" }, { mat = NEON, ombre = false })
				for i = 1, 3 do
					local a = E(r, 0, 360)
					local dist = 2.2 + i * 1.6
					local y = h - i * 1.6
					local p = v3(math.cos(math.rad(a)) * dist, y, math.sin(math.rad(a)) * dist)
					D.poutre(m, v3(0, y, 0), p, 0.15, nil, "#c8ccd4")
					boule(m, p, E(r, 0.6, 1.1), D.choix(r, PALETTES))
				end
				return D.finir(m)
			end,
		},
		-- Arbre extraterrestre : tige violette torse, cosses rondes lumineuses
		{
			nom = "ArbreAlien",
			f = function(r)
				local m = D.modele("ArbreAlien")
				C(m, 1.4, 1, 1.4, 0, 0, 0, D.nuance(VIOLET, -0.3), { nom = "Tronc" })
				local prec = v3(0, 1, 0)
				local h = E(r, 7, 9)
				for k = 1, 4 do
					local p = v3(E(r, -1, 1), 1 + h * k / 4, E(r, -1, 1))
					D.poutre(m, prec, p, 1.2 - k * 0.15, nil, V(r, VIOLET, 0.06))
					prec = p
				end
				local lum = D.choix(r, { "#6ae8ff", "#7aff8a", "#ff8ae0" })
				boule(m, prec + v3(0, 1, 0), 1.6, { lum, D.nuance(lum, 0.2) }, { mat = NEON, ombre = false })
				for i = 1, 4 do
					local a = v3(0, h * E(r, 0.4, 0.85), 0)
					local b = a + D.dir(i * 90 + E(r, -20, 20), E(r, 10, 40)) * E(r, 1.8, 2.8)
					D.poutre(m, a, b, 0.4, nil, D.nuance(VIOLET, -0.1))
					C(m, 0.9, 0.9, 0.9, b.X, b.Y - 0.45, b.Z, lum, { mat = NEON, rot = { 45, 45, 0 }, ombre = false })
				end
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Astéroïde criblé de cratères, en équilibre sur un petit socle
		{
			nom = "Asteroide",
			f = function(r)
				local m = D.modele("Asteroide")
				C(m, 1.2, 1.2, 1.2, 0, 0, 0, PIERRE)
				local c = v3(0, E(r, 3, 4), 0)
				local l = E(r, 3.5, 4.5)
				D.masse(
					m,
					r,
					l,
					l * 0.8,
					l * 0.9,
					CFrame.new(c - v3(0, l * 0.4, 0)) * CFrame.Angles(0, math.rad(E(r, 0, 90)), math.rad(E(r, -15, 15))),
					V(r, "#6a5a50", 0.05),
					{ bosses = 4 }
				)
				for _ = 1, 4 do
					local d = D.dir(E(r, 0, 360), E(r, -30, 40)) * l * 0.48
					C(m, 0.7, 0.7, 0.7, c.X + d.X, c.Y + d.Y - 0.35, c.Z + d.Z, "#3a302a")
				end
				return D.finir(m)
			end,
		},
		-- Comète : tête lumineuse en haut, queue qui s'efface jusqu'au petit cratère d'impact
		{
			nom = "Comete",
			f = function(r)
				local m = D.modele("Comete")
				local tete = v3(E(r, -1, 1), E(r, 8, 10), E(r, -1, 1))
				local dir = (v3(E(r, -1, 1), -1, E(r, -1, 1))).Unit
				C(m, 2.4, 0.4, 2.4, 0, 0, 0, D.nuance(MARS, -0.2))
				C(m, 1.6, 0.42, 1.6, 0, 0, 0, "#3a302a")
				boule(m, tete, 0.9, { "#ffffff", "#c8e8ff" }, { mat = NEON, ombre = false })
				for k = 1, 8 do
					local p = tete - dir * k * 0.9
					local s = 1.4 - k * 0.12
					C(m, s, s, s, p.X, p.Y - s / 2, p.Z, (k % 2 == 0) and "#6ac8ff" or "#a8e8ff", {
						mat = NEON,
						transp = math.min(0.1 + k * 0.08, 0.8),
						ombre = false,
					})
				end
				return D.finir(m)
			end,
		},
		-- Petite planète posée au sol
		{
			nom = "PetitePlanete",
			petit = true,
			f = function(r)
				local m = D.modele("PetitePlanete")
				local R = E(r, 1, 1.5)
				boule(m, v3(0, R, 0), R, D.choix(r, PALETTES))
				if r:NextNumber() < 0.5 then
					anneau(m, v3(0, R, 0), R + 0.8, "#f4e0b0", E(r, 10, 25))
				end
				return D.finir(m)
			end,
		},
		-- Galets rouges de Mars
		{
			nom = "GaletsMars",
			petit = true,
			f = function(r)
				local m = D.modele("GaletsMars")
				for i = 1, r:NextInteger(3, 5) do
					local d = D.dir(i * 80 + E(r, -20, 20), 0) * E(r, 0.4, 1.6)
					local l = E(r, 0.8, 1.6)
					C(m, l, l * 0.6, l * 0.8, d.X, 0, d.Z, V(r, D.choix(r, { MARS, OCRE, PIERRE }), 0.06), {
						rot = { 0, E(r, 0, 90), 0 },
					})
				end
				return D.finir(m)
			end,
		},
		-- Demi-planètes à anneau qui sortent du mur, à deux hauteurs
		{
			nom = "PlanetesMur",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("PlanetesMur")
				local H = (ctx and ctx.hauteur or 30)
				C(m, 3, 0.5, 0.6, 0, -0.5, -0.3, PIERRE, { nom = "Accroche" })
				for _, t in { E(r, 0.25, 0.35), E(r, 0.6, 0.75) } do
					local R = E(r, 2, 2.8)
					local c = v3(E(r, -1, 1), -H * t, 0)
					local palette = D.choix(r, PALETTES)
					local n = math.max(3, math.floor(R / 0.6))
					for k = -n + 1, n - 1 do
						local y = k * R / n
						local s = 2 * math.sqrt(math.max(R * R - y * y, 0.01))
						C(
							m,
							s,
							R / n + 0.02,
							s / 2,
							c.X,
							c.Y + y - R / (2 * n),
							-s / 4,
							palette[(math.abs(k) % #palette) + 1]
						)
					end
					for k = 0, 12 do
						local a = math.rad(k * 15)
						D.bloc(
							m,
							v3(R * 0.3, 0.15, 0.5),
							CFrame.new(c.X + math.cos(a) * (R + 1.2), c.Y, -math.sin(a) * (R + 1.2))
								* CFrame.Angles(0, a + math.pi / 2, 0),
							(k % 2 == 0) and "#f4e0b0" or "#c8a8ff"
						)
					end
				end
				return D.finir(m)
			end,
		},
	},
})

return "Planètes chargées"
