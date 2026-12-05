--!nocheck
-- Décor : Royaume des géants (zone 16, D-39). Après 00_outils.luau.
-- Tours de château, chênes à bannière, épées, bottes et casques géants, tonneaux, boucliers ; une grande
-- bannière pend de la face du mur (mur = true) : construite contre z = 0, sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local PIERRE = "#a9a9a0"
local ROUGE = "#c8283a"
local OR = "#ffc83a"
local CUIR = "#7a4a2a"
local ACIER = "#c8ccd4"
local HERBE = "#4caf3d"

-- Fanion rouge à liseré doré sur une hampe, de base vers le haut
local function fanion(m, x, y, z, h)
	C(m, 0.25, h, 0.25, x, y, z, "#5a3a22")
	C(m, 2, 1.2, 0.15, x + 1.1, y + h - 1.3, z, ROUGE)
	C(m, 2, 0.2, 0.17, x + 1.1, y + h - 1.4, z, OR)
	C(m, 0.4, 0.4, 0.4, x, y + h, z, OR)
end

-- Créneaux autour d'un carré de côté l, à la hauteur y
local function creneaux(m, l, y, couleur)
	local n = math.max(2, math.floor(l / 1.6))
	for k = 0, n - 1 do
		local t = -l / 2 + (k + 0.5) * l / n
		if k % 2 == 0 then
			C(m, l / n, 0.9, 0.6, t, y, -l / 2 + 0.3, couleur)
			C(m, l / n, 0.9, 0.6, t, y, l / 2 - 0.3, couleur)
			C(m, 0.6, 0.9, l / n, -l / 2 + 0.3, y, t, couleur)
			C(m, 0.6, 0.9, l / n, l / 2 - 0.3, y, t, couleur)
		end
	end
end

D.biome("RoyaumeGeants", {
	arbres = {
		-- Tour de château : pierre en assises, fenêtres, toit pointu rouge, fanion au sommet
		{
			nom = "TourChateau",
			f = function(r)
				local m = D.modele("TourChateau")
				local l = E(r, 4, 5)
				local h = E(r, 9, 12)
				local pierre = V(r, PIERRE, 0.04)
				C(m, l, h, l, 0, 0, 0, pierre, { nom = "Tronc" })
				for k = 1, math.floor(h / 2) do
					C(m, l + 0.1, 0.15, l + 0.1, 0, k * 2, 0, D.nuance(pierre, -0.12))
				end
				C(m, 1.2, 1.8, 0.2, 0, 0, -l / 2 - 0.05, "#5a3a22")
				for _, y in { h * 0.45, h * 0.75 } do
					C(m, 0.6, 1.2, 0.15, 0, y, -l / 2 - 0.05, "#2a2a30")
					C(m, 0.15, 1.2, 0.6, l / 2 + 0.05, y, 0, "#2a2a30")
				end
				C(m, l + 0.8, 0.6, l + 0.8, 0, h, 0, D.nuance(pierre, 0.08))
				creneaux(m, l + 0.8, h + 0.6, pierre)
				local y = h + 0.6
				local toit = D.choix(r, { ROUGE, "#3a5ac8", ROUGE })
				for k = 0, 4 do
					local s = (l + 0.2) * (1 - k * 0.19)
					C(m, s, 1.1, s, 0, y, 0, (k % 2 == 0) and toit or D.nuance(toit, -0.12))
					y += 1.1
				end
				fanion(m, 0, y, 0, 2.5)
				return D.finir(m)
			end,
		},
		-- Grand chêne du royaume, un écu et une bannière accrochés à une branche
		{
			nom = "CheneRoyal",
			f = function(r)
				local m = D.modele("CheneRoyal")
				local bois = V(r, "#6b4423", 0.05)
				local h = E(r, 6, 7.5)
				D.tronc(m, r, 2.4, h, bois, { traits = 4 })
				local bout = v3(3.4, h + 0.4, 0)
				D.poutre(m, v3(0, h - 1.2, 0), bout, 0.9, nil, bois)
				C(m, 0.15, 2.2, 1.6, bout.X, bout.Y - 2.6, 0, ROUGE)
				C(m, 0.17, 0.6, 0.6, bout.X, bout.Y - 1.8, 0, OR)
				local w = E(r, 9, 10.5)
				local verts = { "#3f9a2e", "#4caf3d", "#2f8a24" }
				D.masseEn(m, r, w, 4.4, w * 0.9, 0, h + 1, 0, V(r, verts[1], 0.05), E(r, -10, 10), { bosses = 4 })
				for i = 1, 3 do
					local d = D.dir(i * 120 + E(r, -20, 20), 0) * w * 0.3
					local b = w * E(r, 0.48, 0.58)
					D.masseEn(
						m,
						r,
						b,
						3.4,
						b,
						d.X,
						h + E(r, 2.5, 3.8),
						d.Z,
						V(r, verts[(i % 3) + 1], 0.06),
						E(r, 0, 45),
						{ bosses = 2, dessous = false }
					)
				end
				D.cube(m, 1.6, 1.8, 0.3, 0, 1.2, -1.35, ACIER, { reflet = 0.2 })
				D.cube(m, 1.2, 0.3, 0.32, 0, 2, -1.35, ROUGE)
				return D.finir(m)
			end,
		},
		-- Épée géante plantée dans le sol, de biais, gravats autour
		{
			nom = "EpeeGeante",
			f = function(r)
				local m = D.modele("EpeeGeante")
				C(m, 2.4, 0.6, 2.4, 0, 0, 0, D.nuance(PIERRE, -0.1), { nom = "Tronc" })
				local penche = CFrame.Angles(math.rad(E(r, -12, 12)), math.rad(E(r, 0, 90)), math.rad(E(r, -12, 12)))
				local base = CFrame.new(0, 0, 0) * penche
				local L = E(r, 9, 11)
				D.bloc(m, v3(1.4, L, 0.35), base * CFrame.new(0, L / 2, 0), ACIER, { reflet = 0.25 })
				D.bloc(
					m,
					v3(0.3, L - 0.5, 0.4),
					base * CFrame.new(0, L / 2, 0),
					D.nuance(ACIER, -0.15),
					{ reflet = 0.25 }
				)
				D.bloc(m, v3(4.2, 0.6, 0.8), base * CFrame.new(0, L + 0.3, 0), OR)
				D.bloc(m, v3(0.7, 2.4, 0.7), base * CFrame.new(0, L + 1.8, 0), CUIR)
				D.bloc(m, v3(1, 1, 1), base * CFrame.new(0, L + 3.4, 0), ROUGE, { reflet = 0.2 })
				for _ = 1, r:NextInteger(3, 5) do
					local d = D.dir(E(r, 0, 360), 0) * E(r, 1.4, 2.4)
					local t = E(r, 0.6, 1.2)
					C(m, t, t * 0.7, t, d.X, 0, d.Z, V(r, PIERRE, 0.1), { rot = { 0, E(r, 0, 90), 0 } })
				end
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Botte géante : semelle, pied, tige, revers, lacets
		{
			nom = "BotteGeante",
			f = function(r)
				local m = D.modele("BotteGeante")
				local cuir = V(r, CUIR, 0.05)
				C(m, 6, 0.8, 3, 1, 0, 0, "#3a2a20")
				C(m, 5.6, 2, 2.8, 1, 0.8, 0, cuir)
				C(m, 2.2, 1.6, 2.6, 3.3, 0.8, 0, D.nuance(cuir, 0.06))
				local h = E(r, 4, 5.5)
				C(m, 3, h, 2.8, -0.4, 2.8, 0, cuir)
				C(m, 3.4, 1, 3.2, -0.4, 2.8 + h, 0, D.nuance(cuir, -0.15))
				for k = 1, 4 do
					C(
						m,
						0.15,
						0.2,
						1.8,
						1.15,
						1.4 + k * 0.9,
						0,
						"#e8d8b0",
						{ rot = { 0, (k % 2 == 0) and 20 or -20, 0 } }
					)
				end
				C(m, 0.6, 0.6, 0.6, 3.6, 2.4, 1.2, "#c8a060")
				return D.finir(m)
			end,
		},
		-- Tonneaux cerclés, parfois deux
		{
			nom = "Tonneau",
			petit = true,
			f = function(r)
				local m = D.modele("Tonneau")
				local n = (r:NextNumber() < 0.4) and 2 or 1
				for i = 1, n do
					local x = (i - 1) * 2.2
					local bois = V(r, "#9a6a3a", 0.06)
					C(m, 1.8, 2.4, 1.8, x, 0, 0, bois, { rot = { 0, 45, 0 } })
					C(m, 2, 2, 2, x, 0.2, 0, D.nuance(bois, 0.05))
					for _, y in { 0.3, 1.9 } do
						C(m, 2.1, 0.2, 2.1, x, y, 0, "#4a4a50")
					end
					C(m, 1.7, 0.1, 1.7, x, 2.4, 0, D.nuance(bois, -0.15))
				end
				return D.finir(m)
			end,
		},
		-- Bouclier à blason posé contre un rocher
		{
			nom = "BouclierBlason",
			petit = true,
			f = function(r)
				local m = D.modele("BouclierBlason")
				D.masseEn(m, r, 2.4, 1.2, 1.8, 0, 0, 0.8, V(r, PIERRE, 0.08), 0, { bosses = 2 })
				local couleur = D.choix(r, { ROUGE, "#3a5ac8", "#2a8a3a" })
				local cf = CFrame.new(0, 1.4, 0) * CFrame.Angles(math.rad(-15), 0, 0)
				D.bloc(m, v3(2.4, 2.4, 0.3), cf, couleur)
				D.bloc(m, v3(1.6, 0.8, 0.3), cf * CFrame.new(0, -1.5, 0), couleur)
				D.bloc(m, v3(0.4, 2.6, 0.34), cf * CFrame.new(0, -0.3, 0), OR)
				D.bloc(m, v3(2.2, 0.4, 0.34), cf * CFrame.new(0, 0.4, 0), OR)
				D.bloc(m, v3(2.6, 0.2, 0.32), cf * CFrame.new(0, 1.2, 0), ACIER, { reflet = 0.2 })
				return D.finir(m)
			end,
		},
		-- Casque de géant à moitié enterré : dôme, visière à fentes, panache rouge
		{
			nom = "CasqueGeant",
			f = function(r)
				local m = D.modele("CasqueGeant")
				local acier = V(r, ACIER, 0.04)
				C(m, 5, 3, 5, 0, 0, 0, acier, { reflet = 0.2 })
				C(m, 4, 1.2, 4, 0, 3, 0, D.nuance(acier, 0.06), { reflet = 0.2 })
				C(m, 2.6, 0.8, 2.6, 0, 4.2, 0, D.nuance(acier, 0.1), { reflet = 0.2 })
				for k = 0, 2 do
					C(m, 3.2, 0.25, 0.1, 0, 1.2 + k * 0.6, -2.55, "#2a2a30")
				end
				C(m, 0.3, 3.4, 0.15, 0, 0.6, -2.56, "#2a2a30")
				for k = 0, 4 do
					C(m, 0.8, 1.6 - k * 0.2, 0.8, 0, 5 + k * 0.1, -1 + k * 0.6, ROUGE, { rot = { 25, 0, 0 } })
				end
				C(m, 5.6, 0.6, 5.6, 0, 0, 0, HERBE)
				return D.finir(m)
			end,
		},
		-- Grande bannière qui pend du haut du mur : tringle, tissu rouge, blason doré, franges
		{
			nom = "BanniereMur",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("BanniereMur")
				local H = (ctx and ctx.hauteur or 30)
				local l = E(r, 4.5, 5.5)
				local h = H * E(r, 0.45, 0.6)
				local tissu = D.choix(r, { ROUGE, ROUGE, "#3a5ac8" })
				C(m, l + 1.2, 0.5, 0.5, 0, -0.8, -0.5, OR, { nom = "Accroche" })
				C(m, l, h, 0.2, 0, -0.8 - h, -0.4, tissu)
				C(m, 0.3, h, 0.22, -l / 2 + 0.15, -0.8 - h, -0.4, OR)
				C(m, 0.3, h, 0.22, l / 2 - 0.15, -0.8 - h, -0.4, OR)
				local y = -0.8 - h * 0.4
				C(m, 2.2, 2.6, 0.24, 0, y - 1.3, -0.4, OR)
				C(m, 1.4, 1.6, 0.26, 0, y - 0.8, -0.4, tissu)
				C(m, 0.6, 0.6, 0.27, 0, y + 0.3, -0.4, OR, { rot = { 0, 0, 45 } })
				for k = 0, 4 do
					local x = -l / 2 + (k + 0.5) * l / 5
					C(m, l / 5 - 0.1, 0.8, 0.2, x, -0.8 - h - 0.8, -0.4, (k % 2 == 0) and tissu or OR)
				end
				return D.finir(m)
			end,
		},
	},
})

return "Royaume des géants chargé"
