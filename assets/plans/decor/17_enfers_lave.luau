--!nocheck
-- Décor : Enfers de lave (zone 17, D-39). Après 00_outils.luau.
-- Plus sombre et plus fantastique que le volcan de la zone 4 : colonnes d'obsidienne fendues de lave,
-- arbres de feu, crânes et côtes de dragon, cristaux de feu, braseros ; la lave coule de la face du mur
-- (mur = true) : construite contre z = 0, sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local OBSIDIENNE = "#1c1a22"
local LAVE = "#ff6a1a"
local BRAISE = "#ffb02a"
local SANG = "#c81a1a"
local OS = "#e8dcc4"
local NEON = Enum.Material.Neon

-- Flamme en cubes Neon qui rétrécissent en montant (rouge, orange, jaune)
local function flamme(m, r, x, y, z, l)
	local couleurs = { SANG, LAVE, BRAISE, "#fff0a0" }
	for k = 1, 4 do
		local s = l * (1.15 - k * 0.25)
		C(m, s, l * 0.5, s, x + E(r, -0.15, 0.15) * l, y + (k - 1) * l * 0.42, z + E(r, -0.15, 0.15) * l, couleurs[k], {
			mat = NEON,
			rot = { 0, E(r, 0, 90), 0 },
			ombre = false,
		})
	end
end

-- Fissure de lave sur une face verticale (x fixe ou z fixe)
local function fissure(m, r, x, y, z, h, surX)
	local prec = v3(x, y, z)
	for _ = 1, 3 do
		local p = prec + v3(surX and 0 or E(r, -0.5, 0.5), h / 3, surX and E(r, -0.5, 0.5) or 0)
		D.poutre(m, prec, p, 0.25, 0.25, LAVE, { mat = NEON, ombre = false })
		prec = p
	end
end

D.biome("EnfersLave", {
	arbres = {
		-- Colonne d'obsidienne fendue de lave, coupe de lave au sommet qui déborde
		{
			nom = "ColonneLave",
			f = function(r)
				local m = D.modele("ColonneLave")
				local l = E(r, 2.6, 3.4)
				local h = E(r, 9, 12)
				local obs = V(r, OBSIDIENNE, 0.05)
				C(m, l + 1.2, 1, l + 1.2, 0, 0, 0, obs, { nom = "Tronc" })
				C(m, l, h, l, 0, 1, 0, obs, { reflet = 0.15, rot = { 0, 45, 0 } })
				for i = 0, 3 do
					local d = D.dir(i * 90, 0) * (l * 0.7 + 0.02)
					fissure(m, r, d.X, 1.5, d.Z, h - 1.5, i % 2 == 0)
				end
				C(m, l + 1.4, 0.8, l + 1.4, 0, h + 1, 0, D.nuance(obs, 0.1), { reflet = 0.15 })
				C(m, l + 0.8, 0.3, l + 0.8, 0, h + 1.6, 0, LAVE, { mat = NEON, ombre = false })
				for _ = 1, 2 do
					local d = D.dir(E(r, 0, 360), 0) * (l * 0.75 + 0.4)
					C(m, 0.4, E(r, 1, 2.5), 0.4, d.X, h - 0.8, d.Z, LAVE, { mat = NEON, ombre = false })
				end
				return D.finir(m)
			end,
		},
		-- Arbre de feu : tronc d'obsidienne, branches tordues, flammes au bout
		{
			nom = "ArbreDeFeu",
			f = function(r)
				local m = D.modele("ArbreDeFeu")
				local obs = V(r, "#2a2228", 0.05)
				local h = E(r, 5.5, 7)
				D.tronc(m, r, 1.6, h, obs, { traits = 0 })
				fissure(m, r, 0, 0.5, -0.82, h - 1, false)
				flamme(m, r, 0, h, 0, E(r, 3.2, 4))
				for i = 1, r:NextInteger(3, 4) do
					local a = v3(0, h * E(r, 0.6, 0.9), 0)
					local b = a + D.dir(i * 100 + E(r, -20, 20), E(r, 25, 50)) * E(r, 2.5, 3.5)
					D.poutre(m, a, b, 0.6, nil, obs)
					flamme(m, r, b.X, b.Y, b.Z, E(r, 1.4, 2))
				end
				return D.finir(m)
			end,
		},
		-- Crâne de dragon : os, orbites rougeoyantes, cornes recourbées, crocs
		{
			nom = "CraneDragon",
			f = function(r)
				local m = D.modele("CraneDragon")
				local ivoire = V(r, OS, 0.04)
				C(m, 5, 3.6, 4.4, 0, 0, 0, ivoire, { nom = "Tronc" })
				C(m, 5.4, 2, 3, 4.6, 0, 0, ivoire)
				C(m, 4.6, 0.8, 3.2, 4.8, 2, 0, D.nuance(ivoire, -0.05))
				C(m, 1, 0.8, 1, 7, 2.2, 0.8, "#2a1a1a")
				C(m, 1, 0.8, 1, 7, 2.2, -0.8, "#2a1a1a")
				for _, s in { 1, -1 } do
					C(m, 1.4, 1.2, 0.3, 1.3, 2, s * 2.25, "#1a0a0a")
					C(m, 0.8, 0.7, 0.32, 1.3, 2.2, s * 2.26, SANG, { mat = NEON, ombre = false })
					local base = v3(-1.6, 3.6, s * 1.5)
					local p1 = base + v3(-1.5, 2, s * 0.8)
					local p2 = p1 + v3(-2, 0.6, s * 0.2)
					D.poutre(m, base, p1, 0.9, nil, "#3a2a2a")
					D.poutre(m, p1, p2, 0.6, nil, "#2a1a1a")
				end
				for k = 0, 4 do
					C(m, 0.4, 0.9, 0.4, 2.8 + k * 1.1, -0.5, 1.35, "#ffffff")
					C(m, 0.4, 0.9, 0.4, 2.8 + k * 1.1, -0.5, -1.35, "#ffffff")
				end
				C(m, 6, 0.5, 5, 1.5, -0.6, 0, OBSIDIENNE)
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Côtes de dragon : colonne vertébrale à moitié enterrée, arcs de côtes
		{
			nom = "CotesDragon",
			f = function(r)
				local m = D.modele("CotesDragon")
				local ivoire = V(r, OS, 0.04)
				local n = r:NextInteger(4, 6)
				for k = 0, n - 1 do
					local x = (k - (n - 1) / 2) * 1.6
					C(m, 1.2, 0.8, 1, x, 0, 0, ivoire)
					local h = 4 - math.abs(k - (n - 1) / 2) * 0.7
					for _, s in { 1, -1 } do
						local a = v3(x, 0.6, 0)
						local b = v3(x, h * 0.7, s * 2)
						local c = v3(x + 0.3, h, s * 1.2)
						D.poutre(m, a, b, 0.45, nil, ivoire)
						D.poutre(m, b, c, 0.4, nil, D.nuance(ivoire, -0.06))
					end
				end
				return D.finir(m)
			end,
		},
		-- Cristaux de feu : éclats rouges et orange qui brillent
		{
			nom = "CristauxFeu",
			petit = true,
			f = function(r)
				local m = D.modele("CristauxFeu")
				D.masseEn(m, r, 2.2, 0.7, 1.8, 0, 0, 0, V(r, OBSIDIENNE, 0.05), E(r, 0, 45), { bosses = 2 })
				for i = 1, r:NextInteger(3, 5) do
					local d = D.dir(i * 85 + E(r, -20, 20), E(r, 60, 85))
					local a = v3(d.X * 0.3, 0.5, d.Z * 0.3)
					local l = E(r, 1.2, 2.6)
					local c = D.choix(r, { SANG, LAVE, BRAISE })
					D.poutre(m, a, a + d * l, E(r, 0.45, 0.7), nil, c, { mat = NEON, transp = 0.1, ombre = false })
				end
				return D.finir(m)
			end,
		},
		-- Bassin de lave : rebord d'obsidienne, lave lumineuse, bulles
		{
			nom = "BassinLave",
			petit = true,
			f = function(r)
				local m = D.modele("BassinLave")
				local l = E(r, 2.8, 3.6)
				C(m, l + 1, 0.6, l + 1, 0, 0, 0, V(r, OBSIDIENNE, 0.05), { rot = { 0, E(r, 0, 45), 0 } })
				C(m, l, 0.2, l, 0, 0.5, 0, LAVE, { mat = NEON, ombre = false })
				for _ = 1, 3 do
					local d = D.dir(E(r, 0, 360), 0) * E(r, 0.2, l * 0.35)
					C(m, 0.4, 0.3, 0.4, d.X, 0.6, d.Z, BRAISE, { mat = NEON, ombre = false })
				end
				return D.finir(m)
			end,
		},
		-- Brasero : pied d'obsidienne à trois griffes, coupe, grande flamme
		{
			nom = "Brasero",
			f = function(r)
				local m = D.modele("Brasero")
				local obs = V(r, OBSIDIENNE, 0.05)
				local h = E(r, 3.5, 4.5)
				C(m, 1, h, 1, 0, 0, 0, obs, { reflet = 0.15 })
				for i = 0, 2 do
					local d = D.dir(i * 120, 0)
					D.poutre(m, v3(0, 1, 0), v3(d.X * 1.6, 0, d.Z * 1.6), 0.5, nil, obs)
				end
				C(m, 3, 0.8, 3, 0, h, 0, D.nuance(obs, 0.1), { reflet = 0.15 })
				C(m, 3.4, 0.3, 3.4, 0, h + 0.8, 0, "#8a2a1a")
				flamme(m, r, 0, h + 0.8, 0, E(r, 2.4, 3))
				return D.finir(m)
			end,
		},
		-- Cascade de lave qui coule de la corniche, flaque lumineuse au pied
		{
			nom = "CascadeLave",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("CascadeLave")
				local H = (ctx and ctx.hauteur or 30)
				C(m, 6, 1, 1.6, 0, -1, -0.8, OBSIDIENNE, { nom = "Accroche" })
				local y = -0.8
				local k = 0
				while y > -H + 1.5 do
					k += 1
					local l = E(r, 2.4, 3.2)
					D.bloc(
						m,
						v3(l, E(r, 2.2, 2.8), E(r, 0.6, 0.9)),
						CFrame.new(E(r, -0.3, 0.3), y - 1.2, -E(r, 0.4, 0.7)),
						(k % 3 == 0) and BRAISE or LAVE,
						{ mat = NEON, ombre = false }
					)
					y -= E(r, 2, 2.6)
				end
				C(m, 6, 0.3, 4, 0, -H, -2.2, LAVE, { mat = NEON, ombre = false })
				C(m, 7, 0.5, 5, 0, -H - 0.2, -2.2, OBSIDIENNE)
				return D.finir(m)
			end,
		},
	},
})

return "Enfers de lave chargés"
