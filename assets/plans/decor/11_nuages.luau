--!nocheck
-- Décor : Nuages (zone 11, D-39). Après 00_outils.luau.
-- Îles flottantes, arcs-en-ciel, montgolfières, plumes ; la cascade de nuage s'accroche à la face du mur
-- (mur = true) : construite contre z = 0, sous y = 0.
local D = _G.Decor
local C, V, E = D.cube, D.varie, D.entre
local v3 = Vector3.new
local BLANC = "#ffffff"
local NUAGE = "#eef6ff"
local OMBRE = "#c4dcf4"
local OR = "#ffd23a"
local HERBE = "#6fdc4a"
local TERRE = "#a0704a"
local ARC = { "#ff4a4a", "#ff9a2a", "#ffe03a", "#5fd14a", "#3aa0ff", "#8a5aff" }

-- Petit nuage en cubes, posé par le centre de son dessous
local function nuage(m, r, l, x, y, z)
	D.masseEn(m, r, l, l * 0.4, l * 0.75, x, y, z, V(r, NUAGE, 0.03), E(r, 0, 90), { bosses = 3 })
	C(m, l * 0.5, l * 0.3, l * 0.4, x + E(r, -l * 0.2, l * 0.2), y + l * 0.4, z, BLANC)
end

-- Paillettes dorées qui brillent
local function paillettes(m, r, n, rayon, y0, y1)
	for _ = 1, n do
		local d = D.dir(E(r, 0, 360), 0) * E(r, rayon * 0.4, rayon)
		C(
			m,
			0.3,
			0.3,
			0.3,
			d.X,
			E(r, y0, y1),
			d.Z,
			OR,
			{ mat = Enum.Material.Neon, rot = { 45, 45, 0 }, ombre = false }
		)
	end
end

D.biome("Nuages", {
	arbres = {
		-- Arbre cotonneux : tronc nacré, houppier en nuages blancs, paillettes dorées
		{
			nom = "ArbreCotonneux",
			f = function(r)
				local m = D.modele("ArbreCotonneux")
				local h = E(r, 6, 8)
				D.tronc(m, r, 1.4, h, V(r, "#f2ecfa", 0.03), { traits = 2 })
				D.poutre(m, v3(0, h - 1.5, 0), v3(2.4, h + 1, 0.4), 0.7, nil, "#f2ecfa")
				D.poutre(m, v3(0, h - 1, 0), v3(-2, h + 1.4, -0.8), 0.7, nil, "#f2ecfa")
				local w = E(r, 7.5, 9)
				D.masseEn(m, r, w, 3.4, w * 0.9, 0, h, 0, V(r, NUAGE, 0.02), E(r, -10, 10), { bosses = 4 })
				for i = 1, 3 do
					local d = D.dir(i * 120 + E(r, -20, 20), 0) * w * 0.33
					local b = w * E(r, 0.45, 0.58)
					D.masseEn(
						m,
						r,
						b,
						2.8,
						b,
						d.X,
						h + E(r, 2, 3.2),
						d.Z,
						BLANC,
						E(r, 0, 45),
						{ bosses = 2, dessous = false }
					)
				end
				D.masseEn(m, r, w * 0.5, 2.4, w * 0.45, 0, h + 4.8, 0, BLANC, 0, { bosses = 2, dessous = false })
				paillettes(m, r, r:NextInteger(3, 5), w * 0.6, h + 1, h + 6)
				nuage(m, r, 3, E(r, -1, 1), 0, E(r, 1.5, 2.5))
				return D.finir(m)
			end,
		},
		-- Montgolfière amarrée : piquet, corde, nacelle en osier, ballon à rayures
		{
			nom = "Montgolfiere",
			f = function(r)
				local m = D.modele("Montgolfiere")
				local paire = D.choix(r, {
					{ "#ff5a5a", "#fff2e0" },
					{ "#3aa0ff", "#fff8d0" },
					{ "#ffb02a", "#ff5aa8" },
					{ "#8a5aff", "#ffe03a" },
				})
				C(m, 0.6, 1.2, 0.6, 0, 0, 0, "#7a5230", { nom = "Piquet" })
				nuage(m, r, 2.6, 0, 0, 0)
				local hb = E(r, 5, 7)
				local nx, nz = E(r, 1, 2), E(r, -0.6, 0.6)
				D.poutre(m, v3(0, 1.2, 0), v3(nx, hb, nz), 0.15, nil, "#d8c8a0")
				C(m, 2.4, 1.6, 2.4, nx, hb, nz, "#b07a3a", { nom = "Nacelle" })
				C(m, 2.7, 0.3, 2.7, nx, hb + 1.6, nz, "#8a5a2a")
				for k = 0, 2 do
					C(m, 2.45, 0.15, 2.45, nx, hb + 0.35 + k * 0.45, nz, "#d09a50")
				end
				local yb = hb + 3.6
				for _, c in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
					D.poutre(
						m,
						v3(nx + c[1], hb + 1.8, nz + c[2]),
						v3(nx + c[1] * 1.4, yb, nz + c[2] * 1.4),
						0.12,
						nil,
						"#d8c8a0"
					)
				end
				local largeurs = { 3.2, 5, 6.2, 6.6, 6.2, 5, 3.2 }
				local y = yb
				for i, l in largeurs do
					C(m, l, 1.2, l, nx, y, nz, paire[(i % 2) + 1], { rot = { 0, (i % 2) * 45, 0 } })
					y += 1.2
				end
				C(m, 1.4, 0.6, 1.4, nx, y, nz, paire[1])
				C(m, 0.9, 0.5, 0.9, nx, yb - 0.5, nz, "#ff8a2a", { mat = Enum.Material.Neon, ombre = false })
				return D.finir(m)
			end,
		},
		-- Île flottante : rocher en pyramide renversée, herbe, petit arbre, cascade de nuage dessous
		{
			nom = "IleFlottante",
			f = function(r)
				local m = D.modele("IleFlottante")
				nuage(m, r, 3.4, 0, 0, 0)
				local y0 = E(r, 7, 9)
				local L = E(r, 5.5, 6.5)
				local terre = V(r, TERRE, 0.05)
				C(m, L, 1.2, L, 0, y0, 0, terre)
				C(m, L + 0.4, 0.8, L + 0.4, 0, y0 + 1.2, 0, V(r, HERBE, 0.05))
				C(m, L * 0.7, 1.2, L * 0.7, 0, y0 - 1.2, 0, D.nuance(terre, -0.1), { rot = { 0, 20, 0 } })
				C(m, L * 0.42, 1.2, L * 0.42, 0, y0 - 2.4, 0, D.nuance(terre, -0.18), { rot = { 0, 40, 0 } })
				C(m, L * 0.18, 1, L * 0.18, 0, y0 - 3.4, 0, D.nuance(terre, -0.24))
				C(m, 0.6, 1.4, 0.15, L / 2 + 0.05, y0 + 0.4, 0, "#7a5a3a")
				local tx, tz = E(r, -1, 1), E(r, -1, 1)
				C(m, 0.7, 2.2, 0.7, tx, y0 + 2, tz, "#8a5a2a")
				D.masseEn(m, r, 2.8, 1.8, 2.6, tx, y0 + 3.8, tz, V(r, "#ff9ad0", 0.05), E(r, 0, 45), { bosses = 2 })
				for _ = 1, 3 do
					local d = D.dir(E(r, 0, 360), 0) * E(r, 1.5, L * 0.4)
					C(m, 0.5, 0.5, 0.5, d.X, y0 + 2, d.Z, D.choix(r, { "#ffe03a", "#ffffff", "#ff7ab0" }))
				end
				nuage(m, r, 2.4, E(r, -1, 1), y0 - 6, E(r, -1, 1))
				return D.finir(m)
			end,
		},
	},
	decors = {
		-- Arc-en-ciel : six bandes en arc, un nuage à chaque pied
		{
			nom = "ArcEnCiel",
			f = function(r)
				local m = D.modele("ArcEnCiel")
				local R0 = E(r, 5.5, 6.5)
				for i, couleur in ARC do
					local R = R0 - (i - 1) * 0.65
					for a = 0, 180, 12 do
						local x, y = R * math.cos(math.rad(a)), R * math.sin(math.rad(a))
						C(m, 0.32 * R, 0.66, 1.2, x, y + 0.7, 0, couleur, { rot = { 0, 0, a + 90 } })
					end
				end
				nuage(m, r, 3.2, R0 - 1.6, 0, 0)
				nuage(m, r, 3.2, -R0 + 1.6, 0, 0)
				return D.finir(m)
			end,
		},
		-- Petit nuage posé au sol
		{
			nom = "NuagePouf",
			petit = true,
			f = function(r)
				local m = D.modele("NuagePouf")
				local l = E(r, 2.8, 4)
				nuage(m, r, l, 0, 0, 0)
				if r:NextNumber() < 0.5 then
					nuage(m, r, l * 0.6, l * 0.6, 0, E(r, -0.5, 0.5))
				end
				return D.finir(m)
			end,
		},
		-- Grande plume plantée de biais : tige, barbes qui raccourcissent, pointe colorée
		{
			nom = "Plume",
			petit = true,
			f = function(r)
				local m = D.modele("Plume")
				local teinte = D.choix(r, { BLANC, "#ffe0f0", "#dcefff", "#fff4c8" })
				local pointe = D.choix(r, { "#ff7ab0", "#3aa0ff", OR, "#8a5aff" })
				local lac = E(r, 0, 360)
				local bas = v3(0, 0, 0)
				local haut = bas + D.dir(lac, E(r, 62, 75)) * E(r, 4.5, 5.5)
				D.poutre(m, bas, haut, 0.22, nil, "#f4f0e8")
				local cote = D.dir(lac + 90, 0)
				local n = 7
				for k = 2, n do
					local t = k / (n + 1)
					local p = bas:Lerp(haut, t)
					local l = 1.5 * math.sin(math.pi * t) + 0.3
					local c = (k >= n - 1) and pointe or V(r, teinte, 0.04)
					for _, s in { 1, -1 } do
						D.poutre(m, p, p + cote * s * l + v3(0, 0.25, 0), 0.5, 0.12, c)
					end
				end
				C(m, 1.2, 0.3, 1.2, 0, 0, 0, NUAGE)
				return D.finir(m)
			end,
		},
		-- Colonne céleste en marbre blanc, bague dorée, sur un nuage
		{
			nom = "ColonneCeleste",
			f = function(r)
				local m = D.modele("ColonneCeleste")
				local marbre = "#f6f3ea"
				nuage(m, r, 4.4, 0, 0, 0)
				local y = 1.2
				C(m, 2.8, 0.6, 2.8, 0, y, 0, marbre)
				local h = E(r, 5, 7.5)
				C(m, 1.8, h, 1.8, 0, y + 0.6, 0, marbre, { nom = "Tronc" })
				for _, f in { { 0.95, 0 }, { -0.95, 0 }, { 0, 0.95 }, { 0, -0.95 } } do
					C(
						m,
						f[1] == 0 and 0.3 or 0.1,
						h - 0.4,
						f[2] == 0 and 0.3 or 0.1,
						f[1],
						y + 0.8,
						f[2],
						D.nuance(marbre, -0.08)
					)
				end
				C(m, 2, 0.3, 2, 0, y + 0.6 + h * 0.55, 0, OR, { mat = Enum.Material.Neon, ombre = false })
				if r:NextNumber() < 0.6 then
					C(m, 2.8, 0.6, 2.8, 0, y + 0.6 + h, 0, marbre)
					C(m, 2.2, 0.4, 2.2, 0, y + 1.2 + h, 0, OR)
				else
					C(m, 1.8, 0.8, 1.2, 0.2, y + 0.6 + h, 0, marbre, { rot = { 0, 0, 14 } })
				end
				paillettes(m, r, 3, 2.5, y + 1, y + h)
				return D.finir(m)
			end,
		},
		-- Cascade de nuage qui coule le long du mur et s'étale en flaque au pied
		{
			nom = "CascadeNuage",
			mur = true,
			f = function(r, ctx)
				local m = D.modele("CascadeNuage")
				local H = (ctx and ctx.hauteur or 30)
				C(m, 6, 0.8, 1.6, 0, -0.8, -0.8, BLANC, { nom = "Accroche" })
				local y = -0.8
				local k = 0
				while y > -H + 1.5 do
					k += 1
					local l = E(r, 3.2, 4.4)
					local t = math.clamp(k * 0.02, 0, 0.35)
					D.bloc(
						m,
						v3(l, E(r, 2, 2.8), E(r, 0.9, 1.4)),
						CFrame.new(E(r, -0.5, 0.5), y - 1.2, -E(r, 0.6, 1)),
						V(r, (k % 3 == 0) and OMBRE or NUAGE, 0.03),
						{ transp = t, ombre = false }
					)
					y -= E(r, 2, 2.6)
				end
				D.masseEn(m, r, 7, 1.4, 4.5, 0, -H, -2.6, NUAGE, 0, { bosses = 3, ombre = false })
				C(m, 4, 0.6, 2.6, E(r, -1, 1), -H + 1.4, -2.6, BLANC, { ombre = false })
				return D.finir(m)
			end,
		},
	},
})

return "Nuages chargés"
