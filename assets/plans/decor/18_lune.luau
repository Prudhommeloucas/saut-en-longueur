--!nocheck
-- Décor : Lune (zone 18, D-39). Après 00_outils.luau.
-- Fusées posées, antennes paraboliques, dômes de base lunaire, cratères, drapeaux, rochers, rovers ; des
-- panneaux solaires sont fixés à la face du mur (mur = true) : construits contre z = 0, sous y = 0.
-- Les drapeaux portent les couleurs du jeu, pas celles d'un pays.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local REGOLITHE = "#b8b8bc"
local GRIS = "#8c8c92"
local BLANC = "#f4f4f6"
local ROUGE = "#e8323a"
local BLEU_PALE = "#a8d8ff"
local CELLULE = "#2a4ac8"
local METAL = "#c8ccd4"
local NEON = Enum.Material.Neon

-- Panneau solaire : cadre et cellules bleues
local function panneau(m, cf, l, h)
	D.bloc(m, v3(l, h, 0.15), cf, METAL)
	local n = math.max(2, math.floor(l / 1.2))
	for k = 0, n - 1 do
		local x = -l / 2 + (k + 0.5) * l / n
		D.bloc(m, v3(l / n - 0.15, h - 0.25, 0.18), cf * CFrame.new(x, 0, 0), CELLULE, { reflet = 0.25 })
	end
end

D.biome("Lune", {
	arbres = {
		-- Fusée posée sur ses pieds : fuselage blanc, bandes rouges, hublot, ailerons, nez rouge
		{
			nom = "Fusee",
			f = function(r)
				local m = D.modele("Fusee")
				local h = E(r, 9, 11)
				C(m, 1.6, 1, 1.6, 0, 0, 0, GRIS, { nom = "Tronc" })
				C(m, 2.8, h, 2.8, 0, 1.4, 0, BLANC)
				C(m, 2.9, 0.6, 2.9, 0, 1.4 + h * 0.3, 0, ROUGE)
				C(m, 2.9, 0.6, 2.9, 0, 1.4 + h * 0.8, 0, ROUGE)
				C(m, 1.2, 1.2, 0.2, 0, 1.4 + h * 0.55, -1.45, METAL)
				C(m, 0.8, 0.8, 0.22, 0, 1.6 + h * 0.55, -1.45, BLEU_PALE, { mat = NEON, ombre = false })
				local y = 1.4 + h
				for k = 0, 3 do
					local s = 2.6 - k * 0.6
					C(m, s, 0.9, s, 0, y, 0, (k == 3) and ROUGE or D.nuance(ROUGE, -k * 0.05))
					y += 0.9
				end
				for i = 0, 3 do
					local d = D.dir(i * 90 + 45, 0)
					D.poutre(m, v3(d.X * 1.3, 3, d.Z * 1.3), v3(d.X * 2.6, 0.2, d.Z * 2.6), 0.35, nil, GRIS)
					C(m, 0.9, 0.2, 0.9, d.X * 2.6, 0, d.Z * 2.6, GRIS)
					D.bloc(
						m,
						v3(0.2, 2.6, 1.6),
						CFrame.new(d.X * 1.9, 2.8, d.Z * 1.9) * CFrame.Angles(0, -math.rad(i * 90 + 45), 0),
						ROUGE
					)
				end
				C(m, 1.8, 0.4, 1.8, 0, 1, 0, "#3a3a40")
				return D.finir(m)
			end,
		},
		-- Antenne parabolique sur trépied, avec un panneau solaire
		{
			nom = "Antenne",
			f = function(r)
				local m = D.modele("Antenne")
				local h = E(r, 6, 8)
				C(m, 0.6, h, 0.6, 0, 0, 0, METAL, { nom = "Tronc" })
				for i = 0, 2 do
					local d = D.dir(i * 120, 0)
					D.poutre(m, v3(0, h * 0.4, 0), v3(d.X * 2, 0, d.Z * 2), 0.25, nil, METAL)
				end
				local tilt = CFrame.new(0, h + 1.5, 0)
					* CFrame.Angles(math.rad(E(r, -40, -25)), math.rad(E(r, 0, 360)), 0)
				for k = 0, 3 do
					local s = 5 - k * 1.1
					D.bloc(
						m,
						v3(s, 0.3, s),
						tilt * CFrame.new(0, k * 0.3, 0),
						(k % 2 == 0) and BLANC or D.nuance(BLANC, -0.06)
					)
				end
				D.bloc(m, v3(0.2, 2.4, 0.2), tilt * CFrame.new(0, 1.6, 0), METAL)
				D.bloc(m, v3(0.5, 0.5, 0.5), tilt * CFrame.new(0, 2.9, 0), ROUGE, { mat = NEON, ombre = false })
				panneau(m, CFrame.new(1.6, h * 0.55, 0) * CFrame.Angles(math.rad(-30), math.rad(90), 0), 3, 1.6)
				return D.finir(m)
			end,
		},
		-- Dôme de base lunaire : coupole en étages, hublots éclairés, sas, antenne
		{
			nom = "DomeLunaire",
			f = function(r)
				local m = D.modele("DomeLunaire")
				local l = E(r, 7, 8.5)
				C(m, l + 1, 0.6, l + 1, 0, 0, 0, GRIS, { nom = "Tronc" })
				local y = 0.6
				for k = 0, 4 do
					local s = l * (1 - k * 0.18)
					C(
						m,
						s,
						1.2,
						s,
						0,
						y,
						0,
						(k % 2 == 0) and BLANC or D.nuance(BLANC, -0.05),
						{ rot = { 0, k * 10, 0 } }
					)
					y += 1.2
				end
				for i = 0, 3 do
					local d = D.dir(i * 90, 0) * (l / 2 + 0.05)
					C(m, 0.9, 0.7, 0.9, d.X, 1.4, d.Z, BLEU_PALE, { mat = NEON, ombre = false })
				end
				C(m, 2, 2.4, 2.4, l / 2 + 0.8, 0.6, 0, D.nuance(BLANC, -0.08))
				C(m, 0.2, 1.8, 1.4, l / 2 + 1.85, 0.6, 0, GRIS)
				C(m, 0.3, 3, 0.3, 0, y, 0, METAL)
				C(m, 0.5, 0.5, 0.5, 0, y + 3, 0, ROUGE, { mat = NEON, ombre = false })
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Cratère : bourrelet de régolithe, fond plus sombre, cailloux
		{
			nom = "Cratere",
			f = function(r)
				local m = D.modele("Cratere")
				local R = E(r, 3, 4.2)
				for k = 0, 9 do
					local a = k * 36
					local d = D.dir(a, 0) * R
					C(m, R * 0.75, E(r, 0.8, 1.3), 1.4, d.X, 0, d.Z, V(r, REGOLITHE, 0.05), { rot = { 0, -a + 90, 0 } })
				end
				C(m, R * 1.6, 0.15, R * 1.6, 0, 0, 0, D.nuance(GRIS, -0.25))
				for _ = 1, 3 do
					local d = D.dir(E(r, 0, 360), 0) * E(r, 0.4, R * 0.6)
					C(m, 0.5, 0.4, 0.5, d.X, 0.1, d.Z, GRIS)
				end
				return D.finir(m)
			end,
		},
		-- Drapeau aux couleurs du jeu, planté dans un petit tas
		{
			nom = "Drapeau",
			petit = true,
			f = function(r)
				local m = D.modele("Drapeau")
				local fond = D.choix(r, { "#ffb02a", "#2ab0ff", "#ff5aa8" })
				C(m, 1.4, 0.4, 1.4, 0, 0, 0, REGOLITHE)
				C(m, 0.2, 5, 0.2, 0, 0.4, 0, METAL)
				C(m, 2.2, 0.15, 0.15, 1.1, 5.2, 0, METAL)
				C(m, 2.2, 1.4, 0.1, 1.1, 3.8, 0, fond)
				C(m, 0.7, 0.7, 0.12, 1.1, 4.15, 0, "#ffffff", { rot = { 0, 0, 45 } })
				return D.finir(m)
			end,
		},
		-- Rochers lunaires criblés de petits trous
		{
			nom = "RocherLunaire",
			petit = true,
			f = function(r)
				local m = D.modele("RocherLunaire")
				local l = E(r, 1.8, 2.8)
				D.masseEn(m, r, l, l * 0.6, l * 0.8, 0, 0, 0, V(r, GRIS, 0.06), E(r, 0, 90), { bosses = 3 })
				for _ = 1, 3 do
					local d = D.dir(E(r, 0, 360), 0) * l * 0.42
					C(m, 0.35, 0.35, 0.1, d.X, E(r, 0.3, l * 0.45), d.Z, D.nuance(GRIS, -0.3))
				end
				if r:NextNumber() < 0.5 then
					C(m, 1, 0.7, 0.9, l * 0.8, 0, E(r, -0.5, 0.5), V(r, REGOLITHE, 0.06), { rot = { 0, 30, 0 } })
				end
				return D.finir(m)
			end,
		},
		-- Rover : caisse, six roues, panneau solaire, antenne, phares
		{
			nom = "Rover",
			f = function(r)
				local m = D.modele("Rover")
				local caisse = D.choix(r, { BLANC, "#ffd23a" })
				C(m, 4.4, 1.2, 2.6, 0, 1, 0, caisse)
				for _, x in { -1.6, 0, 1.6 } do
					for _, s in { 1, -1 } do
						C(m, 1, 1, 0.6, x, 0, s * 1.6, "#3a3a40")
						C(m, 0.4, 0.4, 0.62, x, 0.3, s * 1.6, METAL)
					end
				end
				panneau(m, CFrame.new(-0.4, 2.5, 0) * CFrame.Angles(math.rad(90), 0, 0), 3.2, 2.2)
				C(m, 0.2, 2, 0.2, 1.8, 2.2, 0.8, METAL)
				C(m, 0.8, 0.15, 0.8, 1.8, 4.2, 0.8, BLANC)
				C(m, 0.3, 0.3, 0.2, 2.25, 1.5, 0.7, BLEU_PALE, { mat = NEON, ombre = false })
				C(m, 0.3, 0.3, 0.2, 2.25, 1.5, -0.7, BLEU_PALE, { mat = NEON, ombre = false })
				return D.finir(m)
			end,
		},
		-- Panneaux solaires fixés au mur à plusieurs hauteurs, reliés par un câble, voyant au pied
		{
			nom = "PanneauxMur",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("PanneauxMur")
				local H = (ctx and ctx.hauteur or 30)
				C(m, 4, 0.6, 1, 0, -0.6, -0.5, METAL, { nom = "Accroche" })
				local y = -3
				while y > -H + 4 do
					panneau(m, CFrame.new(0, y, -1) * CFrame.Angles(math.rad(-25), 0, 0), 4.5, 2.4)
					C(m, 0.3, 0.3, 1, 0, y - 1, -0.5, METAL)
					y -= E(r, 6, 8)
				end
				C(m, 0.25, H - 1, 0.25, 1.8, -H, -0.3, "#3a3a40")
				C(m, 1.4, 1.6, 1, 1.8, -H, -0.6, GRIS)
				C(m, 0.4, 0.4, 0.12, 1.8, -H + 1, -1.15, "#5aff7a", { mat = NEON, ombre = false })
				return D.finir(m)
			end,
		},
	},
})

return "Lune chargée"
