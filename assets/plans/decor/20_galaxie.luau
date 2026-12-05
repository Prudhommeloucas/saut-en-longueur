--!nocheck
-- Décor : Galaxie (zone 20, D-39). Après 00_outils.luau.
-- Arbres à étoiles, nébuleuses, galaxies spirales, trous noirs, étoiles filantes, amas d'étoiles ; des
-- constellations brillent sur la face du mur (mur = true) : construites contre z = 0, sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local NUIT = "#1a1440"
local ETOILE = "#fff8e0"
local NEBULEUSES = { "#ff6ad8", "#8a5aff", "#4ab8ff", "#6affd8" }
local NEON = Enum.Material.Neon

-- Étoile à huit pointes en Neon, centrée en p
local function etoile(m, p, l, couleur)
	C(m, l, l, l * 0.4, p.X, p.Y - l / 2, p.Z, couleur, { mat = NEON, ombre = false })
	C(m, l, l, l * 0.4, p.X, p.Y - l / 2, p.Z, couleur, { mat = NEON, rot = { 0, 0, 45 }, ombre = false })
	C(m, l * 0.4, l * 1.6, l * 0.4, p.X, p.Y - l * 0.8, p.Z, couleur, { mat = NEON, ombre = false })
	C(m, l * 1.6, l * 0.4, l * 0.4, p.X, p.Y - l * 0.2, p.Z, couleur, { mat = NEON, ombre = false })
end

-- Boule en tranches carrées tournées, de rayon R, centrée en c
local function boule(m, c, R, couleur, o)
	local n = math.max(3, math.floor(R / 0.6))
	for k = -n + 1, n - 1 do
		local y = k * R / n
		local s = 2 * math.sqrt(math.max(R * R - y * y, 0.01))
		D.bloc(
			m,
			v3(s, R / n + 0.02, s),
			CFrame.new(c + v3(0, y, 0)) * CFrame.Angles(0, math.rad(k * 15), 0),
			couleur,
			o
		)
	end
end

D.biome("Galaxie", {
	arbres = {
		-- Arbre à étoiles : tronc bleu nuit, branches qui portent des étoiles lumineuses
		{
			nom = "ArbreEtoiles",
			f = function(r)
				local m = D.modele("ArbreEtoiles")
				local bois = V(r, "#2a2460", 0.05)
				local h = E(r, 6, 8)
				D.tronc(m, r, 1.4, h, bois, { traits = 2 })
				for i = 1, r:NextInteger(5, 7) do
					local a = v3(0, h * E(r, 0.5, 1), 0)
					local b = a + D.dir(i * 60 + E(r, -20, 20), E(r, 20, 60)) * E(r, 2.5, 4)
					D.poutre(m, a, b, 0.4, nil, bois)
					etoile(m, b + v3(0, 0.5, 0), E(r, 0.8, 1.2), D.choix(r, { ETOILE, "#ffe06a", "#a8e8ff" }))
				end
				etoile(m, v3(0, h + 1.8, 0), 1.6, ETOILE)
				return D.finir(m)
			end,
		},
		-- Nébuleuse : colonne de nuages colorés translucides qui tourne en montant, étoiles dedans
		{
			nom = "Nebuleuse",
			f = function(r)
				local m = D.modele("Nebuleuse")
				C(m, 2.4, 0.4, 2.4, 0, 0, 0, NUIT, { nom = "Tronc" })
				local c1, c2 = D.choix(r, NEBULEUSES), D.choix(r, NEBULEUSES)
				local h = E(r, 9, 12)
				for k = 0, 9 do
					local t = k / 9
					local a = t * 300 + E(r, -20, 20)
					local d = D.dir(a, 0) * (0.6 + t * 1.8)
					local s = 2.2 + math.sin(math.pi * t) * 2
					C(m, s, 1.6, s, d.X, 0.4 + t * h, d.Z, (k % 2 == 0) and c1 or c2, {
						mat = NEON,
						transp = 0.55,
						rot = { 0, a, 0 },
						ombre = false,
					})
				end
				for _ = 1, 6 do
					local d = D.dir(E(r, 0, 360), 0) * E(r, 0.5, 2.5)
					C(m, 0.3, 0.3, 0.3, d.X, E(r, 1, h), d.Z, ETOILE, { mat = NEON, ombre = false })
				end
				return D.finir(m)
			end,
		},
		-- Galaxie spirale sur un mât : cœur lumineux, deux bras d'étoiles, disque incliné
		{
			nom = "GalaxieSpirale",
			f = function(r)
				local m = D.modele("GalaxieSpirale")
				C(m, 2, 0.5, 2, 0, 0, 0, NUIT, { nom = "Tronc" })
				local h = E(r, 7, 9)
				C(m, 0.3, h, 0.3, 0, 0.5, 0, "#4a4a70")
				local centre = CFrame.new(0, h + 1.5, 0)
					* CFrame.Angles(math.rad(E(r, 20, 45)), math.rad(E(r, 0, 360)), 0)
				D.bloc(m, v3(1.6, 0.6, 1.6), centre, "#fff0c0", { mat = NEON, ombre = false })
				local c = D.choix(r, NEBULEUSES)
				for bras = 0, 1 do
					for k = 1, 12 do
						local a = math.rad(bras * 180 + k * 28)
						local rayon = 0.6 + k * 0.38
						local s = 0.7 - k * 0.035
						D.bloc(
							m,
							v3(s, s * 0.5, s),
							centre * CFrame.new(math.cos(a) * rayon, 0, math.sin(a) * rayon),
							(k % 3 == 0) and ETOILE or c,
							{ mat = NEON, transp = math.min(k * 0.04, 0.4), ombre = false }
						)
					end
				end
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Trou noir : boule noire, disque lumineux orange et violet tout autour
		{
			nom = "TrouNoir",
			f = function(r)
				local m = D.modele("TrouNoir")
				C(m, 2, 0.6, 2, 0, 0, 0, NUIT)
				local R = E(r, 1.8, 2.4)
				local c = v3(0, R + 2.4, 0)
				C(m, 0.4, 2, 0.4, 0, 0.6, 0, "#4a4a70")
				boule(m, c, R, "#050508")
				local base = CFrame.new(c) * CFrame.Angles(math.rad(E(r, 10, 25)), math.rad(E(r, 0, 360)), 0)
				for k = 0, 23 do
					local a = math.rad(k * 15)
					local rayon = R + 1.2 + (k % 2) * 0.3
					D.bloc(
						m,
						v3(1.1, 0.2, 0.8),
						base * CFrame.new(math.cos(a) * rayon, 0, math.sin(a) * rayon) * CFrame.Angles(0, -a, 0),
						(k % 3 == 0) and "#8a5aff" or ((k % 3 == 1) and "#ff8a2a" or "#ffd06a"),
						{ mat = NEON, ombre = false }
					)
				end
				return D.finir(m)
			end,
		},
		-- Étoile filante : étoile en tête, traînée qui pâlit en descendant
		{
			nom = "EtoileFilante",
			f = function(r)
				local m = D.modele("EtoileFilante")
				C(m, 1.4, 0.3, 1.4, 0, 0, 0, NUIT)
				local tete = v3(E(r, -1, 1), E(r, 7, 9), E(r, -1, 1))
				local dir = (v3(E(r, -1, 1), -0.8, E(r, -1, 1))).Unit
				etoile(m, tete, 1.2, "#ffe06a")
				for k = 1, 9 do
					local p = tete - dir * k * 0.8
					local s = 0.8 - k * 0.06
					C(m, s, s, s, p.X, p.Y - s / 2, p.Z, (k % 2 == 0) and ETOILE or "#ffb0e0", {
						mat = NEON,
						transp = math.min(0.1 + k * 0.08, 0.8),
						ombre = false,
					})
				end
				return D.finir(m)
			end,
		},
		-- Amas d'étoiles posées sur des pierres sombres
		{
			nom = "AmasEtoiles",
			petit = true,
			f = function(r)
				local m = D.modele("AmasEtoiles")
				D.masseEn(m, r, 2.4, 0.6, 2, 0, 0, 0, V(r, "#2a2460", 0.06), E(r, 0, 45), { bosses = 2 })
				for _ = 1, r:NextInteger(4, 6) do
					local d = D.dir(E(r, 0, 360), 0) * E(r, 0.2, 1.2)
					etoile(
						m,
						v3(d.X, E(r, 1, 2.2), d.Z),
						E(r, 0.3, 0.5),
						D.choix(r, { ETOILE, "#ffe06a", "#a8e8ff", "#ffb0e0" })
					)
				end
				return D.finir(m)
			end,
		},
		-- Cristal cosmique : prisme sombre semé de points lumineux
		{
			nom = "CristalCosmique",
			petit = true,
			f = function(r)
				local m = D.modele("CristalCosmique")
				C(m, 1.6, 0.4, 1.6, 0, 0, 0, NUIT)
				local h = E(r, 2.5, 3.5)
				local penche = { E(r, -10, 10), 45, E(r, -10, 10) }
				C(m, 1.2, h, 1.2, 0, 0.3, 0, "#3a2a8a", { mat = Enum.Material.Glass, transp = 0.15, rot = penche })
				C(m, 0.7, 0.8, 0.7, 0, 0.3 + h, 0, "#6a4ad8", { mat = Enum.Material.Glass, rot = penche })
				for _ = 1, 5 do
					C(
						m,
						0.2,
						0.2,
						0.2,
						E(r, -0.5, 0.5),
						E(r, 0.6, h),
						E(r, -0.5, 0.5),
						ETOILE,
						{ mat = NEON, ombre = false }
					)
				end
				return D.finir(m)
			end,
		},
		-- Constellations sur le mur : étoiles reliées par des traits fins
		{
			nom = "ConstellationMur",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("ConstellationMur")
				local H = (ctx and ctx.hauteur or 30)
				C(m, 1, 0.4, 0.4, 0, -0.4, -0.2, "#2a2460", { nom = "Accroche" })
				local prec = nil
				local y = -2
				while y > -H + 2 do
					local p = v3(E(r, -3, 3), y, -0.3)
					etoile(m, p, E(r, 0.6, 1), D.choix(r, { ETOILE, "#ffe06a", "#a8e8ff" }))
					if prec then
						D.poutre(m, prec, p, 0.12, 0.05, "#c8c8ff", { mat = NEON, transp = 0.4, ombre = false })
					end
					prec = p
					y -= E(r, 3, 5.5)
				end
				return D.finir(m)
			end,
		},
	},
})

return "Galaxie chargée"
