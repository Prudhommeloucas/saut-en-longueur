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

-- 1. Colombe (Commun) : un brin d'olivier dans le bec
ajouter("Colombe", 1, "Commun", function(an)
	local blanc, gris, bec, patte, vert = c("#F6F6F2"), c("#D8DCE4"), c("#E8A08A"), c("#E07A7A"), c("#7A9A4A")
	bloc(an, "Corps", v(0, 3.0, -0.2), 3.0, 2.8, 4.0, blanc)
	bloc(an, "Poitrine", v(0, 3.4, 1.6), 2.6, 2.4, 1.2, blanc)
	chaine(an, "Queue", { v(0, 3.0, -2.0), v(0, 2.4, -3.8) }, { 1.8, 1.6 }, { 0.4, 0.3 }, blanc, { cote = Vector3.xAxis })
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 1.6, 3.2, -0.6), 0.4, 2.0, 3.2, gris)
		chaine(an, "AileBout" .. s[1], { v(s[2] * 1.5, 2.6, -2.0), v(s[2] * 1.2, 2.0, -3.4) }, { 0.3, 0.3 }, { 1.2, 0.8 }, gris)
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

-- 4. Hibou du ciel (Peu commun) : plumage bleu lavande, une étoile dorée dans les plumes
ajouter("HibouDuCiel", 4, "PeuCommun", function(an)
	local plume, ventre, aile, visage, gris, or_, ambre = c("#9AA8D8"), c("#C8D0F0"), c("#7A88C0"), c("#EEF0FA"), c("#4A4A4E"), c("#FFD23A"), c("#F0A830")
	bloc(an, "Corps", v(0, 4.0, 0), 4.4, 5.2, 3.8, plume)
	bloc(an, "Ventre", v(0, 3.6, 1.95), 3.2, 3.6, 0.2, ventre)
	chaine(an, "Queue", { v(0, 2.6, -1.8), v(0, 1.4, -2.6) }, { 1.6, 1.4 }, { 0.4, 0.3 }, aile, { cote = Vector3.xAxis })
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 2.3, 4.0, -0.3), 0.4, 4.2, 3.2, aile)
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

-- 6. Aigle tempête (Rare) : plumage d'orage, ailes levées marquées d'éclairs dorés, yeux électriques
ajouter("AigleTempete", 6, "Rare", function(an)
	local orage, clair, tete, jaune, gris, or_ = c("#4A5468"), c("#8A94A8"), c("#E8ECF4"), c("#F2C23A"), c("#3A3A40"), c("#FFD23A")
	bloc(an, "Corps", v(0, 7.0, -0.2), 4.2, 6.0, 3.8, orage, { rot = rot(-10) })
	bloc(an, "Poitrine", v(0, 7.6, 1.3), 3.6, 3.6, 1.4, clair)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.2, 3.6, 0.2), 1.6, 2.4, 2.0, orage)
		chaine(an, "Patte" .. s[1], { v(s[2] * 1.2, 2.8, 0.4), v(s[2] * 1.2, 0.4, 0.6) }, { 0.6, 0.6 }, { 0.6, 0.6 }, jaune)
		bloc(an, "Serres" .. s[1], v(s[2] * 1.2, 0.25, 1.1), 1.2, 0.5, 1.6, jaune)
		bloc(an, "Griffes" .. s[1], v(s[2] * 1.2, 0.2, 2.0), 1.0, 0.3, 0.3, gris, { cube = true })
		-- aile levée, les rémiges en éventail vers le haut
		local a, b, cc = v(s[2] * 1.8, 9.0, -0.6), v(s[2] * 4.6, 11.0, -0.7), v(s[2] * 6.4, 13.0, -0.8)
		plat(an, "Aile" .. s[1], a, b, 3.6, 0.5, orage, F)
		plat(an, "AileMain" .. s[1], b, cc, 2.8, 0.5, orage, F)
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
			plat(an, "Eclair" .. s[1] .. i, z[i], z[i + 1], 0.35, 0.7, or_, F)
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

-- 7. Pégase (Épique) : cheval blanc aux ailes bordées d'or, sabots dorés
ajouter("Pegase", 7, "Epique", function(an)
	local blanc, criniere, or_, gris = c("#F8F8FA"), c("#D8E8FF"), c("#FFD23A"), c("#A8A8B0")
	bloc(an, "Corps", v(0, 8.6, -0.4), 4.0, 4.0, 9.0, blanc)
	bloc(an, "Poitrine", v(0, 8.4, 4.4), 3.6, 4.4, 2.0, blanc)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.3, 7.0, 4.2, blanc, { ep = 1.3, sabot = true, couleurPied = or_ })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.4, 7.4, -4.0, blanc, { ep = 1.5, cuisse = 1.4, sabot = true, couleurPied = or_ })
		-- aile levée vers le haut et l'arrière, bord d'attaque doré
		local a, b, cc = v(s[2] * 1.9, 9.8, 1.6), v(s[2] * 4.6, 12.8, 0.4), v(s[2] * 6.2, 15.0, -1.0)
		plat(an, "Aile" .. s[1], a, b, 3.4, 0.5, blanc, F)
		plat(an, "AileMain" .. s[1], b, cc, 2.8, 0.5, blanc, F)
		local cote = (b - a).Unit:Cross(F)
		plat(an, "AileBord" .. s[1], a + cote * s[2] * 1.55, b + cote * s[2] * 1.25, 0.4, 0.6, or_, F) -- côté haut des deux ailes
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

-- 8. Dragon cerf-volant (Mythique, nouvelle créature) : un long dragon en losanges de toile colorée, moustaches
-- dorées et rubans au bout de la queue
ajouter("DragonCerfVolant", 8, "Mythique", function(an)
	local rouge, or_, fonce = c("#D83A3A"), c("#FFD23A"), c("#A82A2A")
	local toiles = { c("#E84A3A"), c("#FFB020"), c("#3AA0E8"), c("#4AC86A"), c("#B05AE8") }
	-- corps en S dans le plan vertical : une arête et des losanges de toile
	local P = A.courbe(v(0, 4.0, 2.0), v(0, 6.0, -2.0), v(0, 1.0, -5.0), v(0, 4.0, -10.0), 7)
	chaine(an, "Arete", P, A.degrade(0.9, 0.5, 7), A.degrade(0.9, 0.5, 7), fonce)
	for i = 1, 8 do
		local t = 3.4 - i * 0.2
		bloc(an, i == 3 and "Corps" or "Toile" .. i, P[i], t, t, 1.4, toiles[(i - 1) % #toiles + 1], { cube = true, rot = rot(0, 0, 45) })
		bloc(an, "Crete" .. i, P[i] + v(0, t * 0.72, 0), 0.9, 0.9, 0.3, or_, { cube = true, rot = rot(0, 0, 45) })
	end
	-- quatre petites pattes sous les losanges 2 et 6
	for _, k in { { "Av", 2 }, { "Ar", 6 } } do
		local h = P[k[2]]
		for _, s in COTES do
			local sol = Vector3.new(s[2] * 1.8, 0.3, h.Z)
			chaine(an, "Patte" .. k[1] .. s[1], { h + v(s[2] * 0.6, 0, 0), Vector3.new(s[2] * 1.6, h.Y * 0.5, h.Z), sol }, { 0.6, 0.5, 0.45 }, { 0.6, 0.5, 0.45 }, rouge)
			bloc(an, "Pied" .. k[1] .. s[1], sol + v(0, -0.05, 0.3), 0.9, 0.5, 1.2, rouge)
			for j = -1, 1 do
				bloc(an, "Griffe" .. k[1] .. s[1] .. (j + 2), sol + v(j * 0.28, -0.15, 1.0), 0.2, 0.3, 0.4, or_, { cube = true })
			end
		end
	end
	-- rubans pendus au bout de la queue
	for i, r in { { -0.6, toiles[1] }, { 0, toiles[3] }, { 0.6, toiles[2] } } do
		plat(an, "Ruban" .. i, P[8], P[8] + v(r[1], -3.0, -1.0), 0.6, 0.12 + i * 0.04, r[2], Vector3.xAxis)
	end
	local T = A.repere(P[1] + v(0, 1.0, 1.0), 10)
	dans(an, "Tete", T, 0, 0, 0.8, 3.0, 2.6, 3.0, rouge)
	dans(an, "Museau", T, 0, -0.4, 2.8, 2.4, 1.6, 1.6, rouge)
	dans(an, "Machoire", T, 0, -1.3, 2.4, 2.0, 0.5, 2.0, fonce)
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.6, 0.0, 3.62, 0.4, 0.3, 0.1, fonce, { cube = true })
		dans(an, "Sourcil" .. s[1], T, s[2] * 0.9, 1.0, 2.3, 1.0, 0.3, 0.4, or_, { cube = true })
		chaine(an, "Corne" .. s[1], { p(T, s[2] * 0.8, 1.2, 0.0), p(T, s[2] * 1.4, 3.0, -1.4) }, { 0.4, 0.3 }, { 0.4, 0.3 }, or_)
		chaine(an, "Moustache" .. s[1], { p(T, s[2] * 1.0, -0.4, 3.4), p(T, s[2] * 2.6, -0.8, 3.8), p(T, s[2] * 3.6, -2.6, 3.0) }, { 0.25, 0.2, 0.15 }, { 0.25, 0.2, 0.15 }, or_)
	end
	A.yeux(an, T, 1.0, 0.6, 2.4, 0.7)
end)

-- 9. Colosse de nuage (Secret, nouvelle créature) : un géant de nuage assis, aux yeux de soleil, écharpe arc-en-ciel
ajouter("ColosseDeNuage", 0, "Secret", function(an)
	local nuage, ombre, or_, bouche = c("#F4F6FA"), c("#DCE2EE"), c("#FFC83A"), c("#8A9AB8")
	local arc = { c("#E84A4A"), c("#FF9A2A"), c("#FFD83A"), c("#5AC85A"), c("#3A9AE8"), c("#9A5AE8") }
	bloc(an, "Bassin", v(0, 4.0, -1.0), 6.0, 3.0, 4.0, ombre)
	bloc(an, "Corps", v(0, 8.4, -1.0), 7.0, 6.0, 4.4, nuage)
	bloc(an, "NuageVentre", v(0, 7.2, 1.3), 5.0, 3.6, 0.8, nuage)
	bloc(an, "NuageDos", v(0, 9.0, -3.4), 5.4, 4.0, 1.0, nuage)
	for _, s in COTES do
		bloc(an, "Epaule" .. s[1], v(s[2] * 3.4, 10.6, -1.0), 2.6, 2.4, 3.6, nuage)
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.8, 3.6, 1.6), 2.6, 2.4, 5.4, ombre)
		bloc(an, "Jambe" .. s[1], v(s[2] * 1.8, 1.8, 4.0), 2.4, 3.6, 2.4, ombre)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.8, 0.5, 5.0), 2.6, 1.0, 3.2, nuage)
		chaine(an, "Bras" .. s[1], { v(s[2] * 4.0, 10.6, -0.6), v(s[2] * 4.2, 6.6, 1.6), v(s[2] * 2.6, 5.4, 3.8) }, { 2.2, 2.0, 1.8 }, { 2.2, 2.0, 1.8 }, nuage)
		bloc(an, "Main" .. s[1], v(s[2] * 2.4, 5.2, 4.2), 2.2, 1.4, 2.0, nuage)
	end
	-- écharpe arc-en-ciel : six bandes autour du cou, un pan qui tombe devant
	for i, col in arc do
		bloc(an, "Echarpe" .. i, v(0, 12.15 - i * 0.25, -0.8), 7.4 + (i % 2) * 0.1, 0.25, 5.2 + (i % 2) * 0.1, col, { cube = true })
		bloc(an, "EcharpePan" .. i, v(-2.2 + i * 0.3, 9.6, 1.9), 0.3, 3.0, 0.3, col, { cube = true })
	end
	local T = A.repere(v(0, 13.6, -0.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 5.0, 4.4, 4.4, nuage)
	dans(an, "NuageTete", T, 0, 2.4, -0.4, 3.6, 1.2, 3.0, nuage)
	for _, s in COTES do
		dans(an, "NuageJoue" .. s[1], T, s[2] * 2.4, 0.8, -0.6, 0.8, 2.4, 2.8, nuage)
		for j, d in { { 0.55, 0 }, { -0.55, 0 }, { 0, 0.8 }, { 0, -0.8 } } do
			-- le devant de la tête est arrondi au-delà de 1,4 du centre : les rayons restent en deçà
			dans(an, "Rayon" .. s[1] .. j, T, s[2] * (0.85 + d[1]), 0.3 + d[2], 2.28, 0.3, 0.3, 0.15, or_, { cube = true })
		end
	end
	A.yeux(an, T, 0.85, 0.3, 2.4, 1.1, or_)
	dans(an, "Bouche", T, 0, -1.0, 2.25, 1.6, 0.25, 0.12, bouche, { cube = true })
end)

if _G.AnimVers then
	return A.zone(11, ANIMAUX, _G.AnimVers)
end
return A.zone(11, ANIMAUX)
