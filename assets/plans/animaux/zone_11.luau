--!nocheck
-- Animaux de la zone 11 (Nuages), anatomie naturelle, même style que zone_10.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 11 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49), détails lisses (D-51), rien autour (D-52). Rangs 8 et 0 :
-- nouvelles créatures choisies par KHALDI (Dragon cerf-volant, Colosse de nuage) à la place du Griffon et de la
-- Baleine des nuages. Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }
local F = (v(0, 0, 1) - v(0, 0, 0)).Unit -- l'avant, en direction du monde

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Plaque de a à b (monde) dans le plan de normale nrm (ailes, nageoires) ; largeur dans ce plan
local function plat(an, nom, a, b, larg, ep, couleur, nrm)
	A.segment(an, nom, a, b, larg, ep, couleur, { cote = (b - a).Unit:Cross(nrm) })
end

-- Plumes d'une aile plate (a -> b, largeur larg, plan de normale nrm) : n plumes qui partent du bord bas, un peu
-- penchées vers le bout de l'aile (incl) ; retrait = distance du bord où elles s'accrochent (grand = couvertures)
local function plumesAile(an, nom, a, b, larg, nrm, n, long, ep, couleurs, retrait, incl)
	local dir = (b - a).Unit
	local bas = dir:Cross(nrm).Unit
	if bas.Y > 0 then
		bas = -bas
	end
	local pas = (b - a).Magnitude / n
	for i = 1, n do
		local base = a + (b - a) * ((i - 0.5) / n) + bas * (larg / 2 - retrait)
		local bout = base + (bas + dir * incl).Unit * long
		plat(an, nom .. i, base, bout, pas * 1.15, ep * (i % 2 == 0 and 1.1 or 1), couleurs[(i - 1) % #couleurs + 1], nrm)
	end
end

-- 1. Colombe (Commun) : un brin d'olivier dans le bec, ailes repliées en rangées de plumes
ajouter("Colombe", 1, "Commun", function(an)
	local blanc, gris, gris2, bec, patte, vert = c("#F6F6F2"), c("#D8DCE4"), c("#B8C0CC"), c("#E8A08A"), c("#E07A7A"), c("#7A9A4A")
	bloc(an, "Corps", v(0, 3.0, -0.2), 3.0, 2.8, 4.0, blanc)
	bloc(an, "Poitrine", v(0, 3.4, 1.6), 2.6, 2.4, 1.2, blanc)
	chaine(an, "Queue", { v(0, 3.0, -2.0), v(0, 2.4, -3.8) }, { 1.8, 1.6 }, { 0.4, 0.3 }, blanc, { cote = Vector3.xAxis })
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 1.6, 3.2, -0.6), 0.4, 2.0, 3.2, gris)
		for k = 1, 3 do
			bloc(an, "PlumeHaut" .. s[1] .. k, v(s[2] * (1.83 + (k % 2) * 0.03), 3.55 - (k % 2) * 0.08, 0.5 - k * 0.8), 0.1, 0.9, 0.85, blanc, { cube = true })
			bloc(an, "PlumeBas" .. s[1] .. k, v(s[2] * (1.9 + (k % 2) * 0.03), 2.75 - (k % 2) * 0.08, 0.2 - k * 0.8), 0.2, 0.9, 0.85, gris2, { cube = true })
			plat(an, "PlumeRemige" .. s[1] .. k, v(s[2] * (1.55 + 0.03 * k), 2.9 - k * 0.15, -1.6), v(s[2] * (1.35 + 0.03 * k), 2.3 - k * 0.2, -3.2 - k * 0.25), 0.7, 0.18 + 0.04 * k, gris2, Vector3.xAxis)
		end
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.6, 1.8, 0.2), v(s[2] * 0.6, 0.3, 0.4) }, { 0.35, 0.35 }, { 0.35, 0.35 }, patte)
		bloc(an, "Doigts" .. s[1], v(s[2] * 0.6, 0.15, 0.8), 0.6, 0.3, 1.0, patte, { cube = true })
	end
	local T = A.repere(v(0, 5.0, 1.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.8, 1.8, 2.0, blanc)
	dans(an, "Bec", T, 0, -0.2, 1.25, 0.5, 0.4, 0.6, bec)
	A.yeux(an, T, 0.95, 0.2, 0.6, 0.4)
	A.segment(an, "OlivierTige", p(T, -1.0, -0.3, 1.45), p(T, 1.0, -0.4, 1.6), 0.2, 0.2, c("#5A6A3A"))
	for _, s in COTES do
		dans(an, "OlivierFeuille" .. s[1], T, s[2] * 0.95, -0.35, 1.5, 0.5, 0.15, 0.3, vert, { cube = true })
	end
end)

-- 2. Agneau nuage (Commun) : sa laine est un vrai nuage
ajouter("AgneauNuage", 2, "Commun", function(an)
	local laine, creme, sabot, rose = c("#FFFFFF"), c("#F4E8D8"), c("#8A7A7A"), c("#E8A0A8")
	bloc(an, "Corps", v(0, 4.2, -0.2), 4.0, 3.0, 5.0, laine)
	for i, n in { { 0, 5.8, 1.0, 3.0, 1.4, 2.4 }, { 0, 5.9, -1.4, 3.2, 1.6, 2.4 }, { 0, 4.4, -2.9, 2.8, 2.2, 1.0 } } do
		bloc(an, "Nuage" .. i, v(n[1], n[2], n[3]), n[4], n[5], n[6], laine)
	end
	for _, s in COTES do
		bloc(an, "NuageFlanc" .. s[1], v(s[2] * 2.1, 4.6, 0.4), 1.0, 2.0, 2.6, laine)
		bloc(an, "NuageFlancAr" .. s[1], v(s[2] * 2.0, 4.4, -1.8), 1.0, 1.8, 2.2, laine)
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.1, 3.0, 1.6, creme, { ep = 0.8, sabot = true, couleurPied = sabot })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.1, 3.2, -1.6, creme, { ep = 0.85, sabot = true, couleurPied = sabot })
	end
	local T = A.repere(v(0, 5.4, 2.8), -5)
	dans(an, "Tete", T, 0, 0, 0, 2.0, 2.2, 2.4, creme)
	dans(an, "Museau", T, 0, -0.5, 1.4, 1.4, 1.0, 0.8, creme)
	dans(an, "Nez", T, 0, -0.2, 1.82, 0.5, 0.3, 0.1, rose, { cube = true })
	dans(an, "Toupet", T, 0, 1.3, 0, 1.6, 0.6, 1.6, laine)
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.3, 0.3, -0.2, 1.0, 0.4, 0.6, creme)
	end
	A.yeux(an, T, 1.0, 0.3, 1.0, 0.45)
end)

-- 3. Papillon céleste (Peu commun) : grandes ailes couleur de ciel, tachées de petits nuages
ajouter("PapillonCeleste", 3, "PeuCommun", function(an)
	local corps, avant, arriere, blanc, bord = c("#2A3A6A"), c("#7EC8F8"), c("#A8DCFF"), c("#FFFFFF"), c("#3A6AB8")
	bloc(an, "Corps", v(0, 3.0, 0.4), 1.0, 1.0, 1.6, corps)
	chaine(an, "Abdomen", { v(0, 3.0, -0.4), v(0, 2.8, -3.2) }, { 0.9, 0.5 }, { 0.9, 0.5 }, corps)
	local T = A.repere(v(0, 3.2, 1.5), 0)
	dans(an, "Tete", T, 0, 0, 0, 1.0, 1.0, 1.0, corps)
	A.yeux(an, T, 0.45, 0.1, 0.55, 0.4)
	for _, s in COTES do
		chaine(an, "Antenne" .. s[1], { p(T, s[2] * 0.2, 0.4, 0.2), p(T, s[2] * 0.8, 2.0, 0.8) }, { 0.12, 0.12 }, { 0.12, 0.12 }, corps)
		dans(an, "AntenneBout" .. s[1], T, s[2] * 0.8, 2.05, 0.8, 0.3, 0.3, 0.3, corps, { cube = true })
		for i, f in { 0.9, 0.4, -0.1 } do
			chaine(an, "Patte" .. s[1] .. i, { v(s[2] * 0.4, 2.6, f), v(s[2] * 1.2, 1.4, f + 0.3), v(s[2] * 1.5, 0, f + 0.5) }, { 0.15, 0.15, 0.15 }, { 0.15, 0.15, 0.15 }, corps)
		end
		-- ailes relevées en V : la largeur suit l'axe avant-arrière
		for k, w in { { "Av", 0.6, 40, 5.0, 3.0, 0.15, avant }, { "Ar", -0.8, 20, 3.6, 2.4, 0.2, arriere } } do
			local a = v(s[2] * 0.4, 3.2, w[2])
			local dir = v(s[2] * math.cos(math.rad(w[3])), math.sin(math.rad(w[3])), 0)
			local b = a + dir * w[4]
			A.segment(an, "Aile" .. w[1] .. s[1], a, b, w[5], w[6], w[7], { cote = F })
			A.segment(an, "AileBord" .. w[1] .. s[1], a + dir * (w[4] - 0.5), b, w[5], w[6] + 0.06, bord, { cote = F })
			for j, t in { 0.45, 0.7 } do
				A.segment(an, "TacheAile" .. w[1] .. s[1] .. j, a + dir * (w[4] * t - 0.4), a + dir * (w[4] * t + 0.4), 0.8, w[6] + 0.12, blanc, { cote = F })
			end
		end
	end
end)

-- 4. Hibou du ciel (Peu commun) : plumage bleu lavande, une étoile dorée dans les plumes, ailes en trois rangées
ajouter("HibouDuCiel", 4, "PeuCommun", function(an)
	local plume, ventre, aile, visage, gris, or_, ambre = c("#9AA8D8"), c("#C8D0F0"), c("#7A88C0"), c("#EEF0FA"), c("#4A4A4E"), c("#FFD23A"), c("#F0A830")
	local rangs = { plume, aile, c("#5A68A0") }
	bloc(an, "Corps", v(0, 4.0, 0), 4.4, 5.2, 3.8, plume)
	bloc(an, "Ventre", v(0, 3.6, 1.95), 3.2, 3.6, 0.2, ventre)
	chaine(an, "Queue", { v(0, 2.6, -1.8), v(0, 1.4, -2.6) }, { 1.6, 1.4 }, { 0.4, 0.3 }, aile, { cote = Vector3.xAxis })
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 2.3, 4.0, -0.3), 0.4, 4.2, 3.2, aile)
		-- trois rangées qui se chevauchent : les plus hautes, plus épaisses, recouvrent celles du dessous
		for r = 1, 3 do
			for k = 1, 3 do
				local e = 0.4 - r * 0.1 + (k % 2) * 0.04
				bloc(an, "Plume" .. s[1] .. r .. k, v(s[2] * (2.48 + e / 2), 5.4 - r * 1.0 - (k % 2) * 0.1, 1.3 - k * 1.0), e, 1.2, 1.1, rangs[r], { cube = true })
			end
		end
		for k = 1, 3 do
			plat(an, "PlumeRemige" .. s[1] .. k, v(s[2] * (2.3 + 0.03 * k), 2.6, -0.9 - 0.3 * k), v(s[2] * (2.3 + 0.03 * k), 1.6, -2.0 - 0.35 * k), 0.7, 0.3 + 0.04 * k, rangs[3], Vector3.xAxis)
		end
		bloc(an, "Patte" .. s[1], v(s[2] * 0.9, 0.9, 0.6), 1.0, 1.4, 1.0, plume)
		for i = -1, 1 do
			bloc(an, "Griffe" .. s[1] .. (i + 2), v(s[2] * 0.9 + i * 0.32, 0.15, 1.3), 0.25, 0.3, 0.6, gris, { cube = true })
		end
	end
	bloc(an, "Etoile", v(0, 4.6, 2.1), 1.0, 1.0, 0.2, or_, { cube = true, rot = rot(0, 0, 45) })
	bloc(an, "EtoileB", v(0, 4.6, 2.12), 1.0, 1.0, 0.24, or_, { cube = true })
	local T = A.repere(v(0, 7.6, 0.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 4.0, 3.0, 3.4, plume)
	dans(an, "TacheVisage", T, 0, -0.1, 1.72, 3.4, 2.4, 0.1, visage, { cube = true })
	dans(an, "Bec", T, 0, -0.4, 1.85, 0.4, 0.8, 0.4, c("#C8B070"), { cube = true })
	for _, s in COTES do
		dans(an, "Aigrette" .. s[1], T, s[2] * 1.4, 1.8, -0.2, 0.6, 1.0, 0.5, aile)
		dans(an, "Iris" .. s[1], T, s[2] * 0.85, 0.2, 1.8, 1.0, 1.0, 0.1, ambre, { cube = true })
	end
	A.yeux(an, T, 0.85, 0.2, 1.92, 0.55)
end)

-- 5. Raie volante (Rare) : elle vire sur l'aile, le bout de l'aile basse et la queue frôlent le sol
ajouter("RaieVolante", 5, "Rare", function(an)
	local dos, ventre, tache = c("#3A4A7A"), c("#F0F4FF"), c("#8AC8F0")
	local R = A.repere(v(0, 4.0, 0), 10, 0, 35) -- penchée de 35° sur son aile gauche, le nez un peu levé
	local Fr = R:VectorToWorldSpace(F)
	dans(an, "Corps", R, 0, 0, 0, 4.0, 1.4, 5.0, dos)
	dans(an, "Ventre", R, 0, -0.75, 0, 3.4, 0.2, 4.2, ventre)
	dans(an, "Tete", R, 0, 0, 2.9, 3.2, 1.0, 1.0, dos)
	dans(an, "Bouche", R, 0, -0.3, 3.42, 2.0, 0.25, 0.1, c("#1E2440"), { cube = true })
	A.yeux(an, R * CFrame.new(v(0, 0, 2.9)), 1.62, 0.15, 0.4, 0.45)
	for _, s in COTES do
		A.segment(an, "Aile" .. s[1], p(R, s[2] * 1.8, 0.1, 0.4), p(R, s[2] * 5.0, -0.4, 0), 4.6, 0.6, dos, { cote = Fr })
		A.segment(an, "AileBout" .. s[1], p(R, s[2] * 4.8, -0.4, 0), p(R, s[2] * 7.2, 0.6, -0.6), 2.6, 0.45, dos, { cote = Fr })
		chaine(an, "Corne" .. s[1], { p(R, s[2] * 1.3, 0, 3.3), p(R, s[2] * 1.5, -0.8, 4.2) }, { 0.6, 0.5 }, { 0.8, 0.6 }, dos)
		for k, f in { 1.0, -1.2 } do
			dans(an, "Tache" .. s[1] .. k, R, s[2] * 1.0, 0.73, f, 0.8, 0.1, 0.8, tache, { cube = true })
		end
	end
	chaine(an, "Queue", { p(R, 0, 0, -2.4), p(R, 0, -0.2, -5.0), v(-1.6, 0.25, -7.4) }, { 0.5, 0.35, 0.25 }, { 0.5, 0.35, 0.25 }, dos)
end)

-- 6. Aigle tempête (Rare) : plumage d'orage, ailes levées couvertes de plumes et marquées d'éclairs dorés,
-- yeux électriques
ajouter("AigleTempete", 6, "Rare", function(an)
	local orage, clair, tete, jaune, gris, or_ = c("#4A5468"), c("#8A94A8"), c("#E8ECF4"), c("#F2C23A"), c("#3A3A40"), c("#FFD23A")
	bloc(an, "Corps", v(0, 7.0, -0.2), 4.2, 6.0, 3.8, orage, { rot = rot(-10) })
	bloc(an, "Poitrine", v(0, 7.6, 1.3), 3.6, 3.6, 1.4, clair)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.2, 3.6, 0.2), 1.6, 2.4, 2.0, orage)
		chaine(an, "Patte" .. s[1], { v(s[2] * 1.2, 2.8, 0.4), v(s[2] * 1.2, 0.4, 0.6) }, { 0.6, 0.6 }, { 0.6, 0.6 }, jaune)
		bloc(an, "Serres" .. s[1], v(s[2] * 1.2, 0.25, 1.1), 1.2, 0.5, 1.6, jaune)
		bloc(an, "Griffes" .. s[1], v(s[2] * 1.2, 0.2, 2.0), 1.0, 0.3, 0.3, gris, { cube = true })
		-- aile levée : couvertures claires, pennes sombres au bord, rémiges en éventail au bout
		local a, b, cc = v(s[2] * 1.8, 9.0, -0.6), v(s[2] * 4.6, 11.0, -0.7), v(s[2] * 6.4, 13.0, -0.8)
		plat(an, "Aile" .. s[1], a, b, 3.6, 0.5, orage, F)
		plat(an, "AileMain" .. s[1], b, cc, 2.8, 0.5, orage, F)
		plumesAile(an, "PlumeBras" .. s[1], a, b, 3.6, F, 4, 1.8, 0.62, { orage, c("#3E4658") }, 0.3, 0.35)
		plumesAile(an, "PlumeMain" .. s[1], b, cc, 2.8, F, 3, 2.0, 0.62, { c("#363E50"), c("#2E3444") }, 0.3, 0.5)
		plumesAile(an, "PlumeCouv" .. s[1], a, b, 3.6, F, 4, 1.2, 0.78, { clair, c("#7A849A") }, 1.6, 0.3)
		for i, r in { { 75, 0.38 }, { 50, 0.62 }, { 25, 0.44 }, { 0, 0.56 } } do
			local t = math.rad(r[1])
			plat(an, "Remige" .. s[1] .. i, cc, cc + v(s[2] * math.cos(t) * 2.4, math.sin(t) * 2.4, 0), 0.9, r[2], c("#363E50"), F)
		end
		-- éclair doré en zigzag sur l'aile
		local function sur(t, dy)
			return a + (b - a) * t + v(0, dy, 0)
		end
		local z = { sur(0.25, 1.0), sur(0.5, -0.2), sur(0.62, 0.5), sur(0.95, -0.9) }
		for i = 1, 3 do
			plat(an, "Eclair" .. s[1] .. i, z[i], z[i + 1], 0.35, 0.9, or_, F)
		end
	end
	chaine(an, "Queue", { v(0, 4.4, -1.8), v(0, 1.2, -3.4) }, { 2.6, 2.2 }, { 0.5, 0.4 }, orage, { cote = Vector3.xAxis })
	chaine(an, "Cou", { v(0, 9.6, 0.4), v(0, 10.8, 0.8) }, { 2.6, 2.2 }, { 2.6, 2.2 }, tete)
	local T = A.repere(v(0, 11.8, 1.0), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.4, 2.2, 2.6, tete)
	chaine(an, "Bec", { p(T, 0, 0, 1.1), p(T, 0, -0.1, 2.2), p(T, 0, -0.9, 2.8) }, { 1.0, 0.8, 0.4 }, { 1.0, 0.8, 0.4 }, jaune)
	dans(an, "Sourcil", T, 0, 0.75, 1.25, 2.0, 0.3, 0.3, gris, { cube = true })
	chaine(an, "Huppe", { p(T, 0, 1.0, -0.6), p(T, 0, 1.8, -2.0) }, { 0.6, 0.3 }, { 0.5, 0.3 }, orage)
	A.yeux(an, T, 1.2, 0.3, 1.0, 0.5, c("#7AD8FF"))
end)

-- 7. Pégase (Épique) : cheval blanc aux ailes bordées d'or et couvertes de plumes, sabots dorés
ajouter("Pegase", 7, "Epique", function(an)
	local blanc, criniere, or_, gris, perle = c("#F8F8FA"), c("#D8E8FF"), c("#FFD23A"), c("#A8A8B0"), c("#E4EAF4")
	bloc(an, "Corps", v(0, 8.6, -0.4), 4.0, 4.0, 9.0, blanc)
	bloc(an, "Poitrine", v(0, 8.4, 4.4), 3.6, 4.4, 2.0, blanc)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.3, 7.0, 4.2, blanc, { ep = 1.3, sabot = true, couleurPied = or_ })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.4, 7.4, -4.0, blanc, { ep = 1.5, cuisse = 1.4, sabot = true, couleurPied = or_ })
		-- aile levée vers le haut et l'arrière, bord d'attaque doré, plumes au bord de fuite
		local a, b, cc = v(s[2] * 1.9, 9.8, 1.6), v(s[2] * 4.6, 12.8, 0.4), v(s[2] * 6.2, 15.0, -1.0)
		plat(an, "Aile" .. s[1], a, b, 3.4, 0.5, blanc, F)
		plat(an, "AileMain" .. s[1], b, cc, 2.8, 0.5, blanc, F)
		local cote = (b - a).Unit:Cross(F)
		plat(an, "AileBord" .. s[1], a + cote * s[2] * 1.55, b + cote * s[2] * 1.25, 0.4, 0.6, or_, F) -- côté haut des deux ailes
		plumesAile(an, "PlumeBras" .. s[1], a, b, 3.4, F, 4, 1.8, 0.6, { blanc, perle }, 0.3, 0.35)
		plumesAile(an, "PlumeMain" .. s[1], b, cc, 2.8, F, 3, 2.0, 0.6, { perle, blanc }, 0.3, 0.5)
		plumesAile(an, "PlumeCouv" .. s[1], a, b, 3.4, F, 4, 1.2, 0.75, { c("#FFFFFF"), c("#EEF2FA") }, 1.5, 0.3)
		for i, r in { { 80, 0.38 }, { 60, 0.62 }, { 40, 0.44 }, { 20, 0.56 } } do
			local t = math.rad(r[1])
			plat(an, "Remige" .. s[1] .. i, cc, cc + v(s[2] * math.cos(t) * 2.4, math.sin(t) * 2.4, 0), 0.9, r[2], blanc, F)
		end
	end
	chaine(an, "Queue", { v(0, 9.6, -4.8), v(0, 7.6, -6.2), v(0, 4.6, -6.6) }, { 1.0, 1.3, 1.0 }, { 1.0, 1.3, 1.0 }, criniere)
	chaine(an, "Cou", { v(0, 9.4, 4.6), v(0, 12.4, 6.4) }, { 3.0, 2.2 }, { 3.4, 2.4 }, blanc)
	chaine(an, "Criniere", { v(0, 10.9, 3.6), v(0, 13.6, 5.6) }, { 0.7, 0.6 }, { 1.0, 0.8 }, criniere)
	local T = A.repere(v(0, 13.0, 7.0), -40)
	dans(an, "Tete", T, 0, 0, 0.6, 2.2, 2.2, 2.8, blanc)
	dans(an, "Museau", T, 0, -0.2, 2.6, 1.8, 1.8, 1.6, blanc)
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.5, -0.1, 3.42, 0.3, 0.4, 0.1, gris, { cube = true })
		dans(an, "Oreille" .. s[1], T, s[2] * 0.6, 1.4, -0.4, 0.5, 1.0, 0.4, blanc)
	end
	A.yeux(an, T, 1.1, 0.4, 1.2, 0.5)
end)

-- Cerf-volant en losange dans le plan (x, y) du repère R : demi-largeur w, haut h1, bas h2 ; lés en escalier, deux couleurs
-- croisées, deux baguettes
local function cerfVolant(an, nom, R, w, h1, h2, ep, c1, c2, bois)
	local n = 4
	local l = w / n
	for _, s in { -1, 1 } do
		for i = 1, n do
			local u = 1 - (i - 0.5) / (n + 0.2)
			local x = s * (i - 0.5) * l
			dans(an, nom .. "ToileH" .. (s > 0 and "a" or "b") .. i, R, x, h1 * u / 2, 0, l * 1.01, h1 * u, ep, s > 0 and c1 or c2, A.CUBE)
			dans(an, nom .. "ToileB" .. (s > 0 and "a" or "b") .. i, R, x, -h2 * u / 2, 0, l * 1.01, h2 * u, ep, s > 0 and c2 or c1, A.CUBE)
		end
	end
	dans(an, nom .. "BaguetteV", R, 0, (h1 - h2) / 2, 0, 0.6, h1 + h2 + 0.5, ep * 1.7, bois, A.CUBE)
	dans(an, nom .. "BaguetteH", R, 0, 0, 0, 2 * w + 0.5, 0.6, ep * 1.5, bois, A.CUBE)
end

-- 8. Dragon cerf-volant (Mythique, choix de KHALDI ; nouveau modèle le 2026-12-17) : dragon rouge et or, deux grands
-- cerfs-volants pour ailes, une queue de cerf-volant à nœuds de ruban
ajouter("DragonCerfVolant", 8, "Mythique", function(an)
	local rouge, or_, creme, bois = c("#E2403A"), c("#FFC832"), c("#FFEBC0"), c("#A8683A")
	local bleu, jaune, vert = c("#2F9CEB"), c("#FFD84A"), c("#46C76A")
	A.tronc(an, "Corps", 8.6, -0.8, 5.6, 5.5, 7.4, rouge, 8)
	A.tronc(an, "Epaules", 9.5, 2.9, 6.0, 6.2, 4.4, rouge, 10)
	A.tronc(an, "Croupe", 8.0, -4.4, 5.6, 5.4, 4.0, rouge, 4)
	bloc(an, "Ventre", v(0, 6.0, -0.8), 4.0, 1.2, 8.4, creme, { rot = rot(8) })
	bloc(an, "Poitrail", v(0, 9.2, 5.1), 3.8, 5.0, 1.2, creme, { rot = rot(-10) })
	for _, s in COTES do
		local x, av, ar = s[2] * 2.2, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 8.0, 3.4, 2.3, 2.8 }, { 4.4, 3.0, 1.9, 2.0 }, { 1.0, 3.6 } }, rouge)
		A.jambe(an, ar, x * 1.05, { { 7.8, -4.4, 2.6, 3.8 }, { 4.4, -3.2, 2.0, 2.3 }, { 2.6, -5.2, 1.7, 1.8 }, { 0.8, -4.8 } }, rouge)
		for _, l in { { av, x, 4.1 }, { ar, x * 1.05, -4.3 } } do
			bloc(an, l[1] .. "Pied", v(l[2], 0.7, l[3]), 2.4, 1.4, 2.9, rouge)
			for i = -1, 1 do
				bloc(an, l[1] .. "Griffe" .. (i + 2), v(l[2] + i * 0.76, 0.42, l[3] + 1.6), 0.5, 0.7, 0.7, or_, A.CUBE)
			end
		end
	end
	-- queue : courte et épaisse, puis la ficelle qui remonte avec ses trois nœuds
	chaine(an, "Queue", { v(0, 8.4, -5.8), v(0, 6.6, -8.6), v(0, 6.2, -11.2) }, { 3.2, 2.2, 1.2 }, { 3.2, 2.2, 1.2 }, rouge)
	local q = A.courbe(v(0, 6.2, -10.8), v(0, 6.2, -15.4), v(0, 12.6, -11.6), v(0, 15.8, -15.6), 6)
	chaine(an, "QueueFicelle", q, { 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6 }, { 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6 }, creme, A.CUBE)
	for i, t in { { 3, bleu }, { 5, jaune }, { 7, vert } } do
		local N = CFrame.new(q[t[1]])
		dans(an, "QueueNoeud" .. i, N, 0, 0, 0, 0.95, 0.95, 0.95, or_, A.CUBE)
		for _, s in COTES do
			-- deux ailes de ruban qui s'élargissent
			dans(an, "QueueNoeud" .. i .. s[1] .. "a", N, s[2] * 0.95, 0, 0, 1.1, 1.2, 0.6, t[2], A.CUBE)
			dans(an, "QueueNoeud" .. i .. s[1] .. "b", N, s[2] * 1.75, 0, 0, 0.8, 2.1, 0.64, t[2], A.CUBE)
		end
	end
	-- ailes : le losange part de l'épaule et s'ouvre vers le haut et l'extérieur
	for _, s in COTES do
		local x, n = s[2], s[1]
		local d = v(x * 0.82, 0.78, -0.22).Unit
		local lat = v(0, 0.25, 1)
		lat = (lat - d * lat:Dot(d)).Unit
		local attache = v(x * 2.7, 11.0, 0.6)
		local R = CFrame.fromMatrix(attache + d * 7.4, lat, d, lat:Cross(d))
		cerfVolant(an, "Aile" .. n, R, 5.0, 4.4, 7.4, 0.55, n == "G" and bleu or jaune, n == "G" and jaune or bleu, bois)
		-- petit ruban au bout de chaque aile
		local b = attache + d * 11.9
		A.segment(an, "Aile" .. n .. "Ruban1", b, b + v(x * 0.6, -0.8, -1.8), 0.9, 0.5, vert, A.CUBE)
		A.segment(an, "Aile" .. n .. "Ruban2", b + v(x * 0.5, -0.7, -1.5), b + v(x * 1.2, -0.3, -3.4), 0.7, 0.45, vert, A.CUBE)
	end
	for i, t in { { 12.6, 1.6, 1.9 }, { 11.6, -0.8, 1.8 }, { 10.8, -3.2, 1.6 }, { 10.0, -5.6, 1.3 } } do
		A.segment(an, "Crete" .. i, v(0, t[1] - 0.6, t[2]), v(0, t[1] + t[3], t[2] - 1.0), 0.8, 1.4, or_)
	end
	A.os(an, "Cou", v(0, 10.6, 3.6), v(0, 14.6, 6.0), 3.7, 4.2, rouge)
	-- tête de dragon de fête : gros mufle, moustaches et bois d'or, crinière en pointes
	local T = A.repere(v(0, 15.8, 7.2), -4)
	for i, t in { { -2.2, 0.2 }, { -1.5, 1.8 }, { 0, 2.4 }, { 1.5, 1.8 }, { 2.2, 0.2 } } do
		A.segment(an, "TeteCriniere" .. i, p(T, t[1] * 0.7, t[2] * 0.7, -1.2), p(T, t[1] * 1.5, t[2] * 1.45, -3.9), 1.5, 1.2 + 0.1 * (i % 2), i % 2 == 1 and or_ or c("#FF8A2A"))
	end
	dans(an, "Tete", T, 0, 0, 0, 5.0, 4.4, 4.4, rouge)
	dans(an, "Museau", T, 0, -0.6, 3.1, 3.8, 2.5, 2.8, rouge)
	dans(an, "MuseauBout", T, 0, 0.5, 4.0, 3.0, 1.1, 1.3, or_)
	dans(an, "Machoire", T, 0, -2.1, 2.6, 3.2, 1.0, 3.6, creme)
	dans(an, "Barbe", T, 0, -3.1, 2.4, 1.3, 1.6, 1.1, or_)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "OeilContour" .. n, T, x * 1.5, 0.95, 2.18, 1.7, 1.7, 0.4, A.BLANC, A.CUBE)
		dans(an, "Pupille" .. n, T, x * 1.35, 0.85, 2.36, 0.95, 1.2, 0.3, A.NOIR, A.CUBE)
		dans(an, "Reflet" .. n, T, x * 1.35 + 0.18, 1.18, 2.48, 0.38, 0.38, 0.2, A.BLANC, A.CUBE)
		dans(an, "Sourcil" .. n, T, x * 1.55, 2.0, 2.0, 2.0, 0.7, 1.0, or_, { cube = true, rot = rot(0, 0, x * 12) })
		dans(an, "Narine" .. n, T, x * 0.75, 0.5, 4.68, 0.6, 0.45, 0.2, c("#8A2422"), A.CUBE)
		dans(an, "Croc" .. n, T, x * 1.25, -1.9, 4.15, 0.55, 1.1, 0.55, A.BLANC, A.CUBE)
		chaine(an, "Moustache" .. n, { p(T, x * 1.6, -0.2, 4.0), p(T, x * 3.2, 0.4, 4.8), p(T, x * 4.2, -1.2, 4.2) }, { 0.6, 0.5, 0.35 }, { 0.6, 0.5, 0.35 }, or_, A.CUBE)
		chaine(an, "Bois" .. n, { p(T, x * 1.4, 1.8, -0.4), p(T, x * 2.4, 4.0, -1.4), p(T, x * 2.6, 6.2, -1.0) }, { 1.1, 0.95, 0.5 }, { 1.1, 0.95, 0.5 }, creme)
		chaine(an, "Bois" .. n .. "Fourche", { p(T, x * 2.2, 3.5, -1.1), p(T, x * 3.8, 5.0, -0.6) }, { 0.85, 0.5 }, { 0.85, 0.5 }, creme)
	end
end)

-- 9. Colosse de nuage (Secret, choix de KHALDI ; nouveau modèle le 2026-12-17) : géant debout tout en cumulus, un arc-en-ciel
-- d'une épaule à l'autre, un petit soleil dans la poitrine
ajouter("ColosseDeNuage", 0, "Secret", function(an)
	local blanc, pale, bleu, or_ = c("#FCFDFF"), c("#DCE9FB"), c("#B4CEF2"), c("#FFD23A")
	-- bouffée : bloc presque cubique, un peu tourné
	local function bouffee(nom, x, y, f, t, couleur, k)
		bloc(an, nom, v(x, y, f), t, t * (k or 0.88), t * 0.94, couleur, { rot = rot(0, (x + f) * 3, 0) })
	end
	A.bloc(an, "Corps", v(0, 9.6, 0), 8.6, 7.4, 6.4, blanc)
	bouffee("VentreBosse", 0, 7.4, 1.0, 7.4, pale, 0.7)
	bouffee("Dos", 0, 11.4, -2.2, 6.6, pale)
	for _, t in { { -2.6, 12.6, 0.8, 5.0 }, { 2.8, 12.9, 0.4, 5.2 } } do
		bouffee("Poitrine" .. (t[1] < 0 and "G" or "D"), t[1], t[2], t[3], t[4], blanc)
	end
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		local g = s[1] == "G"
		-- bras : épaule énorme, avant-bras, gros poing
		bouffee(av, x * 6.4, g and 12.8 or 13.1, 0, g and 5.6 or 5.3, blanc)
		bouffee(av .. "Bosse", x * 5.8, g and 14.9 or 15.1, -0.6, 3.6, blanc)
		bouffee(av .. "2", x * 7.5, 9.0, 0.6, g and 4.4 or 4.6, pale)
		bouffee(av .. "Main", x * 7.6, 5.2, 1.6, g and 5.6 or 5.4, blanc)
		bouffee(av .. "MainBosse", x * 8.8, 4.0, 2.6, 3.2, bleu)
		-- jambes courtes, pieds en nuage
		bouffee(ar, x * 2.7, 4.2, 0, 4.4, pale)
		bouffee(ar .. "Pied", x * 2.9, 1.6, 0.9, 4.6, bleu, 0.68)
		bouffee(ar .. "PiedBosse", x * 4.3, 1.3, 2.0, 2.7, pale, 0.8)
	end
	-- soleil de la poitrine : disque et huit rayons
	local S = CFrame.new(v(0, 10.6, 3.7))
	for i = 0, 7 do
		dans(an, "SoleilRayon" .. i, S * CFrame.Angles(0, 0, math.rad(45 * i)), 0, 2.1, 0, 0.8, 1.5, 0.6, c("#FF9E2A"), A.CUBE)
	end
	A.disque(an, "Soleil", S * CFrame.Angles(math.rad(90), 0, 0), 1.75, 1.0, or_)
	-- arc-en-ciel : cinq bandes derrière la tête, les pieds dans les nuages des épaules
	local couleurs = { c("#FF4E50"), c("#FF9E2A"), c("#FFE04A"), c("#4FCB6A"), c("#3FA2F2") }
	for k, coul in couleurs do
		local r = 8.6 - (k - 1) * 0.82
		local n = 10
		for i = 1, n do
			local a, b = math.pi * (i - 1) / n, math.pi * i / n
			local pa, pb = v(math.cos(a) * r, 14.2 + math.sin(a) * r, -2.0), v(math.cos(b) * r, 14.2 + math.sin(b) * r, -2.0)
			local d = (pb - pa).Unit * 0.12
			A.plat(an, "Rayon" .. k .. "x" .. i, pa - d, pb + d, 0.86, 1.3 + 0.12 * (k % 2), coul, Vector3.zAxis)
		end
	end
	-- tête ronde, houppes de nuage, visage paisible
	local T = A.repere(v(0, 16.8, 1.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 6.6, 5.2, 5.4, blanc)
	for i, t in { { -2.0, 2.4, -0.2, 3.2 }, { 1.0, 2.9, -0.4, 3.6 }, { 2.9, 1.4, -0.6, 2.8 }, { -3.2, 0.2, -0.8, 2.8 } } do
		dans(an, "TeteHouppe" .. i, T, t[1], t[2], t[3], t[4], t[4] * 0.86, t[4] * 0.95, i % 2 == 0 and blanc or pale)
	end
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Oeil" .. n, T, x * 1.45, 0.1, 2.72, 1.1, 1.5, 0.4, c("#2B3A66"), A.CUBE)
		dans(an, "Reflet" .. n, T, x * 1.45 + 0.2, 0.5, 2.9, 0.45, 0.45, 0.26, A.BLANC, A.CUBE)
		dans(an, "Joue" .. n, T, x * 2.4, -0.85, 2.7, 1.1, 0.65, 0.3, c("#FFA9C2"), A.CUBE)
		dans(an, "BoucheCoin" .. n, T, x * 0.75, -0.75, 2.74, 0.36, 0.6, 0.3, c("#2B3A66"), A.CUBE)
	end
	dans(an, "Bouche", T, 0, -1.05, 2.74, 1.5, 0.36, 0.3, c("#2B3A66"), A.CUBE)
end)

if _G.AnimVers then
	return A.zone(11, ANIMAUX, _G.AnimVers)
end
return A.zone(11, ANIMAUX)
