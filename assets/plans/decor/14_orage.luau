--!nocheck
-- Décor : Orage (zone 14, D-39). Après 00_outils.luau.
-- Arbres foudroyés, nuages d'orage, paratonnerres, éclairs en Neon, flaques, girouettes ; l'eau ruisselle
-- sur la face du mur (mur = true) : construite contre z = 0, sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local ECLAIR = "#ffe83a"
local NUAGE = "#4a5266"
local ARDOISE = "#3a404c"
local EAU = "#7ab8e8"
local METAL = "#9aa4b0"
local NEON = Enum.Material.Neon

-- Éclair en zigzag de haut en bas : branches jaunes en Neon, cœur blanc, trace brûlée au sol
local function eclair(m, r, haut, bas, largeur)
	local n = 5
	local prec = haut
	for k = 1, n do
		local t = k / n
		local p = haut:Lerp(bas, t)
		if k < n then
			p += v3(E(r, -1.4, 1.4), 0, E(r, -1.4, 1.4))
		end
		D.poutre(m, prec, p, largeur, largeur, ECLAIR, { mat = NEON, ombre = false })
		D.poutre(m, prec, p, largeur * 0.4, largeur * 0.4, "#ffffff", { mat = NEON, ombre = false })
		if k == 2 then
			D.poutre(m, p, p + v3(E(r, 1.5, 2.5), -E(r, 1.5, 2.5), E(r, -1, 1)), largeur * 0.6, nil, ECLAIR, {
				mat = NEON,
				ombre = false,
			})
		end
		prec = p
	end
	C(m, 2.4, 0.15, 2.4, bas.X, bas.Y, bas.Z, "#1a1a1e", { rot = { 0, E(r, 0, 90), 0 } })
	for _ = 1, 3 do
		local d = D.dir(E(r, 0, 360), 0) * E(r, 0.8, 1.6)
		C(m, 0.3, 0.3, 0.3, bas.X + d.X, bas.Y + E(r, 0.2, 0.8), bas.Z + d.Z, ECLAIR, { mat = NEON, ombre = false })
	end
end

-- Flaque au sol, ronds plus clairs
local function flaque(m, r, l, x, z)
	C(m, l, 0.12, l * 0.75, x, 0, z, EAU, { transp = 0.25, reflet = 0.3, rot = { 0, E(r, 0, 90), 0 } })
	C(m, l * 0.5, 0.14, l * 0.4, x + E(r, -0.4, 0.4), 0, z, D.nuance(EAU, 0.3), { transp = 0.3, reflet = 0.3 })
end

-- Nuage d'orage sombre, posé par le centre de son dessous
local function nuageNoir(m, r, l, x, y, z)
	D.masseEn(m, r, l, l * 0.4, l * 0.75, x, y, z, V(r, NUAGE, 0.04), E(r, 0, 90), { bosses = 4 })
	C(m, l * 0.55, l * 0.3, l * 0.45, x + E(r, -l * 0.2, l * 0.2), y + l * 0.38, z, D.nuance(NUAGE, 0.12))
end

D.biome("Orage", {
	arbres = {
		-- Arbre foudroyé : tronc noirci fendu d'une veine brillante, branches nues en zigzag
		{
			nom = "ArbreFoudroye",
			f = function(r)
				local m = D.modele("ArbreFoudroye")
				local bois = V(r, "#3a3238", 0.05)
				local h = E(r, 7, 9)
				D.tronc(m, r, 1.6, h, bois, { traits = 3 })
				C(m, 0.25, h * 0.6, 0.2, 0.2, h * 0.25, -0.82, ECLAIR, { mat = NEON, ombre = false })
				for i = 1, r:NextInteger(4, 6) do
					local a = v3(0, h * E(r, 0.55, 0.95), 0)
					local d1 = D.dir(i * 70 + E(r, -20, 20), E(r, 20, 50))
					local b = a + d1 * E(r, 2, 3.2)
					D.poutre(m, a, b, 0.6, nil, bois)
					local c = b + D.dir(i * 70 + E(r, -60, 60), E(r, 30, 70)) * E(r, 1.2, 2)
					D.poutre(m, b, c, 0.4, nil, D.nuance(bois, -0.1))
					C(m, 0.35, 0.35, 0.35, c.X, c.Y - 0.2, c.Z, "#ff7a2a", { mat = NEON, ombre = false })
				end
				flaque(m, r, 3, E(r, 1.5, 2.5), E(r, -1, 1))
				return D.finir(m)
			end,
		},
		-- Nuage d'orage bas : rideau de pluie et éclair qui tombe jusqu'au sol
		{
			nom = "NuageOrage",
			f = function(r)
				local m = D.modele("NuageOrage")
				C(m, 1, 0.2, 1, 0, 0, 0, "#1a1a1e", { nom = "Tronc" })
				local y = E(r, 10, 12)
				local l = E(r, 7, 9)
				nuageNoir(m, r, l, 0, y, 0)
				for _ = 1, 10 do
					local x, z = E(r, -l * 0.4, l * 0.4), E(r, -l * 0.3, l * 0.3)
					local h = E(r, 3, y - 1)
					D.poutre(m, v3(x, y, z), v3(x + 0.3, y - h, z), 0.12, nil, EAU, { transp = 0.3, ombre = false })
				end
				eclair(m, r, v3(E(r, -1, 1), y, E(r, -1, 1)), v3(0, 0.1, 0), 0.45)
				flaque(m, r, 4, E(r, -1.5, 1.5), E(r, -1, 1))
				return D.finir(m)
			end,
		},
		-- Paratonnerre : mât en treillis, pointe de cuivre, éclair qui le frappe, socle de béton
		{
			nom = "Paratonnerre",
			f = function(r)
				local m = D.modele("Paratonnerre")
				C(m, 2.6, 0.8, 2.6, 0, 0, 0, "#7a7e86", { nom = "Tronc" })
				local h = E(r, 10, 13)
				for _, c in { { 0.5, 0.5 }, { 0.5, -0.5 }, { -0.5, 0.5 }, { -0.5, -0.5 } } do
					D.poutre(m, v3(c[1] * 2, 0.8, c[2] * 2), v3(c[1] * 0.4, h, c[2] * 0.4), 0.25, nil, METAL)
				end
				for k = 1, math.floor(h / 2.5) do
					local y = 0.8 + k * 2.2
					local s = 2 - (y / h) * 1.6
					C(m, s, 0.2, 0.2, 0, y, s / 2, METAL)
					C(m, s, 0.2, 0.2, 0, y, -s / 2, METAL)
					C(m, 0.2, 0.2, s, s / 2, y, 0, METAL)
					C(m, 0.2, 0.2, s, -s / 2, y, 0, METAL)
				end
				C(m, 0.4, 3, 0.4, 0, h, 0, "#d08040", { reflet = 0.2 })
				C(m, 0.8, 0.4, 0.8, 0, h + 3, 0, ECLAIR, { mat = NEON, ombre = false })
				local haut = v3(E(r, -3, 3), h + 9, E(r, -3, 3))
				eclair(m, r, haut, v3(0, h + 3.2, 0), 0.4)
				nuageNoir(m, r, 5, haut.X, haut.Y, haut.Z)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Éclair planté dans le sol, sous un petit nuage noir
		{
			nom = "Eclair",
			f = function(r)
				local m = D.modele("Eclair")
				local y = E(r, 9, 12)
				eclair(m, r, v3(0, y, 0), v3(0, 0.1, 0), 0.55)
				nuageNoir(m, r, E(r, 4, 5), 0, y, 0)
				return D.finir(m)
			end,
		},
		-- Flaque d'eau
		{
			nom = "Flaque",
			petit = true,
			f = function(r)
				local m = D.modele("Flaque")
				flaque(m, r, E(r, 3, 4.5), 0, 0)
				if r:NextNumber() < 0.5 then
					flaque(m, r, E(r, 1.5, 2.5), E(r, 2, 2.8), E(r, -1, 1))
				end
				return D.finir(m)
			end,
		},
		-- Girouette : poteau, flèche qui tourne, coq en cubes, points cardinaux
		{
			nom = "Girouette",
			f = function(r)
				local m = D.modele("Girouette")
				local h = E(r, 6, 8)
				C(m, 1.6, 0.5, 1.6, 0, 0, 0, ARDOISE)
				C(m, 0.4, h, 0.4, 0, 0.5, 0, "#2a2a30", { nom = "Tronc" })
				local y = h - 0.5
				for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					C(
						m,
						(d[1] ~= 0) and 2.2 or 0.15,
						0.15,
						(d[2] ~= 0) and 2.2 or 0.15,
						d[1] * 1.1,
						y,
						d[2] * 1.1,
						"#2a2a30"
					)
					C(
						m,
						0.5,
						0.5,
						0.15,
						d[1] * 2.3,
						y - 0.15,
						d[2] * 2.3,
						ECLAIR,
						{ rot = { 0, (d[1] ~= 0) and 90 or 0, 0 } }
					)
				end
				local lac = E(r, 0, 360)
				local cf = CFrame.new(0, y + 1.2, 0) * CFrame.Angles(0, math.rad(lac), 0)
				D.bloc(m, v3(4, 0.2, 0.2), cf, "#2a2a30")
				D.bloc(m, v3(0.8, 0.8, 0.15), cf * CFrame.new(2, 0, 0) * CFrame.Angles(0, 0, math.rad(45)), "#2a2a30")
				D.bloc(m, v3(0.3, 1, 1), cf * CFrame.new(-1.9, 0.2, 0), "#2a2a30")
				D.bloc(m, v3(1.6, 1, 0.3), cf * CFrame.new(-0.2, 0.9, 0), "#c83a2a")
				D.bloc(m, v3(0.6, 0.8, 0.3), cf * CFrame.new(0.8, 1.5, 0), "#c83a2a")
				D.bloc(m, v3(0.3, 0.3, 0.32), cf * CFrame.new(1.1, 2, 0), ECLAIR)
				flaque(m, r, 2.5, E(r, 1, 2), E(r, 1, 2))
				return D.finir(m)
			end,
		},
		-- Rocher mouillé et brillant
		{
			nom = "RocherMouille",
			petit = true,
			f = function(r)
				local m = D.modele("RocherMouille")
				local l = E(r, 2.2, 3)
				D.masseEn(m, r, l, l * 0.6, l * 0.8, 0, 0, 0, V(r, ARDOISE, 0.06), E(r, 0, 90), {
					bosses = 3,
					reflet = 0.2,
				})
				flaque(m, r, l * 1.3, E(r, 0.5, 1), E(r, 0.5, 1))
				return D.finir(m)
			end,
		},
		-- Eau qui ruisselle du haut du mur : gouttière, filets d'eau, éclaboussures au pied
		{
			nom = "RuissellementMur",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("RuissellementMur")
				local H = (ctx and ctx.hauteur or 30)
				C(m, 6, 0.6, 1.2, 0, -0.6, -0.6, METAL, { nom = "Accroche" })
				C(m, 5.6, 0.2, 1, 0, -0.1, -0.6, D.nuance(EAU, -0.2), { transp = 0.2 })
				for _ = 1, r:NextInteger(3, 5) do
					local x = E(r, -2.4, 2.4)
					local fin = -H * E(r, 0.85, 1)
					D.poutre(m, v3(x, -0.6, -0.5), v3(x + E(r, -0.3, 0.3), fin, -0.4), E(r, 0.15, 0.3), nil, EAU, {
						transp = 0.25,
						reflet = 0.2,
						ombre = false,
					})
				end
				C(m, 6, 0.12, 3.5, 0, -H, -2, EAU, { transp = 0.25, reflet = 0.3 })
				for _ = 1, 4 do
					C(m, 0.3, 0.5, 0.3, E(r, -2.5, 2.5), -H + 0.1, -E(r, 0.8, 2.8), D.nuance(EAU, 0.3), {
						transp = 0.3,
						ombre = false,
					})
				end
				return D.finir(m)
			end,
		},
	},
})

return "Orage chargé"
