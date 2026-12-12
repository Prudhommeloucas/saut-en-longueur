--!nocheck
-- Animaux de la zone 9 (Canyon), anatomie naturelle, même style que zone_08.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 9 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49). Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- 1. Chien de prairie (Commun) : debout en sentinelle, une graine de tournesol entre les pattes
ajouter("ChienDePrairie", 1, "Commun", function(an)
	local fauve, clair, sombre = c("#C8A070"), c("#ECD8B4"), c("#6A4A2A")
	bloc(an, "Corps", v(0, 4.0, 0), 4.0, 4.8, 3.6, fauve)
	bloc(an, "Poitrine", v(0, 6.6, 0.2), 3.2, 2.0, 3.0, fauve)
	bloc(an, "Ventre", v(0, 3.8, 1.7), 2.8, 3.2, 0.4, clair)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.7, 1.6, 0.2), 1.2, 2.6, 2.6, fauve)
		bloc(an, "Pied" .. s[1], v(s[2] * 1.5, 0.3, 1.2), 1.2, 0.6, 2.2, sombre)
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.4, 6.6, 1.2), v(s[2] * 0.6, 5.3, 2.4) }, { 0.8, 0.7 }, { 0.8, 0.7 }, fauve, { rab = 0.1 })
	end
	bloc(an, "Graine", v(0, 5.1, 2.65), 0.9, 1.4, 0.6, c("#3A3A3A"))
	bloc(an, "GraineRaie", v(0, 5.1, 2.65), 0.3, 1.2, 0.7, c("#EEEAE0"), { cube = true })
	bloc(an, "Queue", v(0, 2.4, -2.1), 0.8, 1.2, 1.0, sombre)
	local T = A.repere(v(0, 8.4, 0.6), 0)
	dans(an, "Tete", T, 0, 0, 0, 3.0, 2.6, 2.8, fauve)
	dans(an, "Museau", T, 0, -0.5, 1.5, 1.8, 1.2, 1.0, clair)
	dans(an, "Nez", T, 0, -0.2, 2.05, 0.6, 0.4, 0.2, sombre, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.1, 1.4, -0.4, 0.7, 0.6, 0.5, fauve)
	end
	A.yeux(an, T, 1.0, 0.4, 1.5, 0.55)
end)

-- 2. Lapin à queue blanche (Commun) : assis, un brin de sauge du désert dans la bouche
ajouter("LapinQueueBlanche", 2, "Commun", function(an)
	local brun, clair, rose, sauge = c("#9A8268"), c("#E8DCC8"), c("#E8A0A8"), c("#8AA07A")
	bloc(an, "Corps", v(0, 3.0, -0.6), 4.0, 4.2, 5.0, brun)
	bloc(an, "Poitrine", v(0, 4.0, 1.6), 3.4, 3.4, 2.0, clair)
	for _, s in COTES do
		bloc(an, "Hanche" .. s[1], v(s[2] * 1.9, 2.0, -1.4), 1.0, 3.0, 3.6, brun)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 1.7, 0.3, 0.2), 1.2, 0.6, 3.6, clair)
		chaine(an, "PatteAv" .. s[1], { v(s[2] * 1.0, 3.0, 2.0), v(s[2] * 1.0, 0.4, 2.4) }, { 0.9, 0.8 }, { 0.9, 0.8 }, brun)
		bloc(an, "PiedAv" .. s[1], v(s[2] * 1.0, 0.3, 2.8), 1.0, 0.6, 1.4, clair)
	end
	bloc(an, "Queue", v(0, 2.6, -3.4), 1.6, 1.6, 1.2, c("#FFFFFF"))
	local T = A.repere(v(0, 6.2, 2.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 3.0, 2.8, 3.0, brun)
	dans(an, "Museau", T, 0, -0.6, 1.6, 1.8, 1.2, 0.8, clair)
	dans(an, "Nez", T, 0, -0.2, 2.05, 0.5, 0.3, 0.2, rose, { cube = true })
	for _, s in COTES do
		local E = A.repere(p(T, s[2] * 0.75, 1.1, -0.6), -12)
		dans(an, "Oreille" .. s[1], E, 0, 1.8, 0, 0.9, 3.6, 0.5, brun)
		dans(an, "OreilleInt" .. s[1], E, 0, 1.9, 0.28, 0.5, 2.8, 0.1, rose, { cube = true })
		dans(an, "Sauge" .. s[1], T, s[2] * 1.8, -0.5, 2.0, 0.8, 0.3, 0.6, sauge)
	end
	A.segment(an, "SaugeTige", p(T, -1.6, -0.8, 1.9), p(T, 1.6, -0.6, 2.1), 0.25, 0.25, c("#6A7A4A"))
	A.yeux(an, T, 1.0, 0.4, 1.6, 0.6)
end)

-- 3. Monstre de Gila (Peu commun) : perlé noir et orange, tête levée, langue sortie
ajouter("MonstreDeGila", 3, "PeuCommun", function(an)
	local noir, orange, rose = c("#2A2220"), c("#E8864A"), c("#E87A8A")
	bloc(an, "Corps", v(0, 2.0, 0), 4.0, 1.8, 7.0, noir)
	for i = 0, 3 do
		bloc(an, "Bande" .. i, v(0, 2.95, 2.6 - i * 1.7), 3.0, 0.2, 0.8, orange, { cube = true })
		for _, s in COTES do
			bloc(an, "Tache" .. s[1] .. i, v(s[2] * 2.05, 2.2, 1.8 - i * 1.7), 0.2, 0.6, 0.6, orange, { cube = true })
		end
	end
	for _, s in COTES do
		for k, f in { { "Av", 2.4 }, { "Ar", -2.4 } } do
			chaine(an, "Patte" .. f[1] .. s[1], { v(s[2] * 1.8, 2.0, f[2]), v(s[2] * 3.0, 1.6, f[2] + 0.2), v(s[2] * 3.0, 0.3, f[2] + 0.4) }, { 0.9, 0.8, 0.7 }, { 0.9, 0.8, 0.7 }, noir)
			bloc(an, "Pied" .. f[1] .. s[1], v(s[2] * 3.1, 0.2, f[2] + 0.8), 1.2, 0.4, 1.2, noir)
		end
	end
	-- queue épaisse (réserve de graisse) repliée sur le côté, bandes orange
	local q = A.courbe(v(0, 2.0, -3.4), v(0, 1.6, -6.4), v(3.0, 0.8, -7.6), v(4.6, 0.6, -5.0), 5)
	local w, e = A.degrade(2.6, 0.8, 5), A.degrade(1.4, 0.6, 5)
	chaine(an, "Queue", q, w, e, noir)
	for _, i in { 2, 4 } do
		bloc(an, "QueueBande" .. i, q[i] + v(0, e[i] * 0.5, 0), w[i] * 0.7, 0.3, 0.6, orange, { cube = true })
	end
	chaine(an, "Cou", { v(0, 2.2, 3.0), v(0, 3.0, 4.2) }, { 3.0, 2.6 }, { 1.6, 1.6 }, noir)
	local T = A.repere(v(0, 3.4, 4.4), 25)
	dans(an, "Tete", T, 0, 0, 0.6, 2.6, 1.6, 3.0, noir)
	dans(an, "Museau", T, 0, -0.15, 2.3, 2.0, 1.1, 1.0, noir)
	dans(an, "TeteTache", T, 0, 0.85, 0.4, 1.6, 0.2, 1.2, orange, { cube = true })
	dans(an, "Langue", T, 0, -0.4, 3.1, 0.3, 0.15, 0.8, rose, { cube = true })
	A.yeux(an, T, 1.35, 0.4, 1.9, 0.45)
end)

-- 4. Coyote (Peu commun) : un virevoltant roule contre sa patte
ajouter("Coyote", 4, "PeuCommun", function(an)
	local fauve, clair, sombre, paille = c("#B89A72"), c("#E8DCC4"), c("#5A4A3A"), c("#B89060")
	bloc(an, "Corps", v(0, 7.0, -0.4), 3.6, 3.4, 8.0, fauve)
	bloc(an, "Poitrine", v(0, 6.8, 3.2), 3.4, 4.0, 2.4, fauve)
	bloc(an, "Plastron", v(0, 6.4, 4.5), 2.4, 2.8, 0.4, clair)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.2, 6.0, 3.4, fauve, { ep = 1.5, couleurPied = sombre })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.2, 6.4, -3.4, fauve, { ep = 1.6, cuisse = 1.5, couleurPied = sombre })
	end
	chaine(an, "Queue", { v(0, 7.8, -4.2), v(0, 5.6, -5.6), v(0, 3.6, -5.8) }, { 1.2, 1.6, 1.2 }, { 1.2, 1.6, 1.2 }, fauve)
	bloc(an, "QueueBout", v(0, 3.2, -5.8), 1.0, 0.8, 1.0, sombre)
	chaine(an, "Cou", { v(0, 7.8, 3.6), v(0, 9.4, 4.6) }, { 2.6, 2.2 }, { 2.8, 2.4 }, fauve)
	local T = A.repere(v(0, 10.2, 5.0), -6)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 2.4, 2.6, fauve)
	dans(an, "Museau", T, 0, -0.5, 2.1, 1.4, 1.1, 1.8, clair)
	dans(an, "Nez", T, 0, -0.1, 3.05, 0.5, 0.4, 0.25, sombre, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 0.9, 1.9, -0.4, 0.9, 1.8, 0.4, fauve)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 0.9, 1.8, -0.18, 0.5, 1.2, 0.1, clair, { cube = true })
	end
	A.yeux(an, T, 0.9, 0.5, 1.4, 0.5)
	-- virevoltant : une boule de brindilles sèches
	local o = v(-2.85, 1.3, 3.5)
	bloc(an, "Virevoltant", o, 2.6, 2.6, 2.6, paille)
	for i, r in { { 0, 30, 45 }, { 45, 0, -30 }, { -30, 60, 0 }, { 60, -45, 20 } } do
		bloc(an, "Brindille" .. i, o, 3.6, 0.3, 0.3, c("#8A6A40"), { cube = true, rot = rot(r[1], r[2], r[3]) })
	end
end)

-- 5. Mouflon canadien (Rare) : grandes cornes enroulées, un brin d'herbe à la bouche
ajouter("MouflonCanadien", 5, "Rare", function(an)
	local brun, blanc, corne, sombre = c("#8A6A4A"), c("#ECE4D4"), c("#C8B494"), c("#3A2E26")
	bloc(an, "Corps", v(0, 8.0, -0.4), 4.4, 4.0, 8.0, brun)
	bloc(an, "Poitrine", v(0, 7.8, 3.4), 4.0, 4.4, 2.4, brun)
	bloc(an, "Croupe", v(0, 7.6, -4.5), 3.0, 3.0, 0.4, blanc)
	bloc(an, "Ventre", v(0, 5.95, 0), 3.4, 0.3, 6.0, blanc)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.4, 6.4, 3.4, brun, { ep = 1.3, sabot = true, couleurPied = sombre })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.5, 6.8, -3.4, brun, { ep = 1.4, cuisse = 1.4, sabot = true, couleurPied = sombre })
	end
	bloc(an, "Queue", v(0, 8.6, -4.7), 0.8, 1.0, 0.6, sombre)
	chaine(an, "Cou", { v(0, 8.6, 3.6), v(0, 10.2, 4.8) }, { 3.0, 2.6 }, { 3.2, 2.6 }, brun)
	local T = A.repere(v(0, 11.0, 5.2), -10)
	dans(an, "Tete", T, 0, 0, 0, 2.6, 2.6, 3.0, brun)
	dans(an, "Museau", T, 0, -0.6, 2.0, 1.8, 1.4, 1.4, blanc)
	dans(an, "Nez", T, 0, -0.3, 2.75, 0.6, 0.3, 0.15, sombre, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.5, 0.6, -0.8, 0.8, 0.4, 0.5, brun)
		-- corne : part du haut du crâne, recule, descend et revient vers l'avant le long de la joue
		local cq = A.courbe(p(T, s[2] * 1.0, 1.2, 0.2), p(T, s[2] * 2.2, 2.8, -2.4), p(T, s[2] * 3.2, -1.4, -2.6), p(T, s[2] * 2.4, -1.2, 1.0), 6)
		local cw = A.degrade(1.3, 0.5, 6)
		chaine(an, "Corne" .. s[1], cq, cw, cw, corne)
	end
	A.yeux(an, T, 1.3, 0.4, 0.8, 0.5)
	A.segment(an, "Herbe", p(T, -1.2, -1.0, 2.45), p(T, 1.4, -0.9, 2.5), 0.25, 0.25, c("#8AA05A"))
end)

-- 6. Vautour (Rare) : voûté, collerette blanche, un vieil os sous la patte
ajouter("Vautour", 6, "Rare", function(an)
	local plume, col, tete, bec, patte, os = c("#3A3230"), c("#E8E0D4"), c("#D07A6A"), c("#E8D8B0"), c("#B8AEA4"), c("#EEE6D2")
	bloc(an, "Corps", v(0, 5.6, -0.4), 4.4, 5.6, 4.4, plume, { rot = rot(-20) })
	for _, s in COTES do
		bloc(an, "Aile" .. s[1], v(s[2] * 2.35, 5.4, -0.8), 0.5, 5.0, 4.2, plume, { rot = rot(-20) })
		chaine(an, "Remiges" .. s[1], { v(s[2] * 2.3, 3.6, -2.2), v(s[2] * 1.7, 1.2, -3.8) }, { 0.4, 0.4 }, { 1.6, 1.0 }, c("#24201E"))
		chaine(an, "Patte" .. s[1], { v(s[2] * 0.9, 3.4, 0.4), v(s[2] * 0.9, 0.3, 0.6) }, { 0.5, 0.5 }, { 0.5, 0.5 }, patte)
		bloc(an, "Doigts" .. s[1], v(s[2] * 0.9, 0.2, 0.9), 0.8, 0.4, 1.4, patte, { cube = true })
	end
	chaine(an, "Queue", { v(0, 3.2, -2.2), v(0, 1.2, -3.8) }, { 2.2, 1.6 }, { 0.5, 0.4 }, plume, { cote = Vector3.xAxis })
	bloc(an, "Collerette", v(0, 8.2, 0.8), 3.6, 1.4, 3.4, col)
	chaine(an, "Cou", { v(0, 8.4, 1.2), v(0, 9.6, 2.4) }, { 1.0, 0.9 }, { 1.0, 0.9 }, tete)
	local T = A.repere(v(0, 9.8, 3.0), -10)
	dans(an, "Tete", T, 0, 0, 0, 2.0, 1.8, 2.2, tete)
	chaine(an, "Bec", { p(T, 0, 0, 1.0), p(T, 0, -0.1, 1.8), p(T, 0, -0.7, 2.2) }, { 0.8, 0.6, 0.4 }, { 1.0, 0.8, 0.4 }, bec)
	A.yeux(an, T, 1.0, 0.3, 0.6, 0.45)
	bloc(an, "Os", v(2.2, 0.25, 0.9), 2.0, 0.5, 0.5, os)
	for i, f in { 0.72, 1.08 } do
		bloc(an, "OsBout" .. i, v(3.25, 0.3, f), 0.5, 0.6, 0.4, os, { cube = true })
	end
end)

-- 7. Bison (Épique) : la tête basse, la bosse et la crinière, un nuage de poussière aux sabots
ajouter("Bison", 7, "Epique", function(an)
	local robe, criniere, corne, sombre, poussiere = c("#6A4A32"), c("#3E2A1E"), c("#2A2422"), c("#2A2020"), c("#D8C4A0")
	bloc(an, "Corps", v(0, 9.4, 1.0), 6.4, 6.2, 6.0, criniere)
	bloc(an, "Croupe", v(0, 8.0, -3.0), 5.4, 5.0, 6.0, robe)
	bloc(an, "Bosse", v(0, 12.2, 1.0), 5.0, 2.4, 4.6, criniere, { rot = rot(12) })
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.8, 6.4, 2.6, criniere, { ep = 1.8, sabot = true, couleurPied = sombre })
		bloc(an, "Manchon" .. s[1], v(s[2] * 1.8, 5.0, 2.5), 2.2, 2.4, 2.4, criniere)
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.8, 6.6, -4.6, robe, { ep = 1.7, cuisse = 1.4, sabot = true, couleurPied = sombre })
		bloc(an, "Poussiere" .. s[1], v(s[2] * 2.8, 0.6, -5.4), 1.4, 1.4, 1.4, poussiere)
		bloc(an, "PoussiereHaut" .. s[1], v(s[2] * 3.4, 1.3, -6.0), 1.0, 1.0, 1.0, poussiere)
	end
	chaine(an, "Queue", { v(0, 9.6, -6.0), v(0, 7.0, -6.4) }, { 0.5, 0.5 }, { 0.5, 0.5 }, robe)
	bloc(an, "QueueTouffe", v(0, 6.6, -6.4), 0.8, 1.2, 0.8, criniere)
	local T = A.repere(v(0, 7.6, 5.2), -20)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 3.6, 3.0, criniere)
	dans(an, "Museau", T, 0, -1.0, 1.9, 2.6, 1.8, 1.2, sombre)
	dans(an, "Barbe", T, 0, -2.4, 0.6, 1.8, 1.6, 1.6, criniere)
	for _, s in COTES do
		chaine(an, "Corne" .. s[1], { p(T, s[2] * 1.4, 0.9, 0.2), p(T, s[2] * 2.6, 1.3, 0.2), p(T, s[2] * 2.8, 2.3, 0.6) }, { 0.8, 0.6, 0.4 }, { 0.8, 0.6, 0.4 }, corne)
	end
	A.yeux(an, T, 1.7, 0.2, 1.2, 0.5)
end)

-- 8. Puma (Mythique) : à côté d'un cactus en fleur
ajouter("Puma", 8, "Mythique", function(an)
	local fauve, clair, sombre, nez = c("#C49A64"), c("#F0E2C8"), c("#3A2A1E"), c("#C88A7A")
	local cactus, fleur, coeur = c("#5A9A4A"), c("#F07AA8"), c("#FFD23A")
	bloc(an, "Corps", v(0, 8.6, -0.4), 4.6, 4.2, 11.0, fauve)
	bloc(an, "Poitrine", v(0, 8.4, 4.8), 4.2, 4.6, 2.4, fauve)
	bloc(an, "Ventre", v(0, 6.45, 0), 3.6, 0.4, 9.0, clair)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.6, 7.0, 4.6, fauve, { ep = 2.0 })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.7, 7.6, -4.6, fauve, { ep = 2.2, cuisse = 1.4 })
	end
	local q = A.courbe(v(0, 9.6, -5.8), v(0, 7.0, -9.0), v(0, 4.0, -10.0), v(0, 5.4, -12.4), 5)
	local w = A.degrade(1.2, 0.9, 5)
	chaine(an, "Queue", q, w, w, fauve)
	bloc(an, "QueueBout", q[6], 1.1, 1.2, 1.2, sombre)
	chaine(an, "Cou", { v(0, 9.4, 5.0), v(0, 11.0, 6.2) }, { 3.0, 2.6 }, { 3.0, 2.6 }, fauve)
	local T = A.repere(v(0, 11.6, 6.8), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.0, 3.4, 3.6, fauve)
	dans(an, "Museau", T, 0, -0.9, 2.1, 2.2, 1.5, 1.0, clair)
	dans(an, "Nez", T, 0, -0.3, 2.65, 0.8, 0.5, 0.2, nez, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.4, 1.9, -0.6, 1.0, 0.9, 0.4, fauve)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 1.4, 1.85, -0.35, 0.6, 0.5, 0.1, clair, { cube = true })
	end
	A.yeux(an, T, 1.1, 0.55, 1.9, 0.65)
	-- cactus en fleur contre la patte avant droite
	bloc(an, "Cactus", v(3.05, 2.2, 5.0), 1.6, 4.4, 1.6, cactus)
	bloc(an, "CactusBras", v(4.2, 2.2, 5.0), 1.0, 0.8, 0.8, cactus)
	bloc(an, "CactusBrasHaut", v(4.4, 3.2, 5.0), 0.8, 1.6, 0.8, cactus)
	bloc(an, "Fleur", v(3.05, 4.55, 5.0), 1.2, 0.4, 1.2, fleur)
	bloc(an, "FleurCoeur", v(3.05, 4.8, 5.0), 0.5, 0.2, 0.5, coeur, { cube = true })
	bloc(an, "FleurBras", v(4.4, 4.15, 5.0), 0.9, 0.3, 0.9, fleur)
end)

-- 9. Aigle royal doré (Secret) : la légende dorée des falaises, ailes grandes ouvertes, couronne d'or
ajouter("AigleRoyalDore", 0, "Secret", function(an)
	local brun, dore, nuque, jaune, gris, or_ = c("#9A6A2A"), c("#C8902A"), c("#F2C84A"), c("#F2C23A"), c("#4A4A4E"), c("#FFD23A")
	local F = (v(0, 0, 1) - v(0, 0, 0)).Unit
	local function plat(nom, a, b, larg, ep, couleur)
		A.segment(an, nom, a, b, larg, ep, couleur, { cote = (b - a).Unit:Cross(F) })
	end
	bloc(an, "Corps", v(0, 7.4, -0.2), 4.4, 6.4, 4.0, brun, { rot = rot(-10) })
	bloc(an, "Poitrine", v(0, 8.2, 1.4), 3.8, 4.0, 1.6, dore)
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.2, 3.8, 0.2), 1.6, 2.4, 2.0, brun)
		chaine(an, "Patte" .. s[1], { v(s[2] * 1.2, 3.0, 0.4), v(s[2] * 1.2, 0.4, 0.6) }, { 0.6, 0.6 }, { 0.6, 0.6 }, jaune)
		bloc(an, "Serres" .. s[1], v(s[2] * 1.2, 0.25, 1.1), 1.2, 0.5, 1.6, jaune)
		bloc(an, "Griffes" .. s[1], v(s[2] * 1.2, 0.2, 2.0), 1.0, 0.3, 0.3, gris, { cube = true })
		-- aile ouverte vers le haut : bras, main, puis quatre rémiges écartées en doigts
		local a, b, cc = v(s[2] * 1.8, 9.6, -0.6), v(s[2] * 5.6, 12.6, -0.6), v(s[2] * 8.6, 15.4, -0.6)
		plat("Aile" .. s[1], a, b, 3.6, 0.5, brun)
		plat("AileMain" .. s[1], b, cc, 2.8, 0.5, brun)
		plat("AileCouv" .. s[1], a, b, 1.6, 0.6, dore)
		for i, r in { { 70, 0.38 }, { 45, 0.62 }, { 20, 0.44 }, { -5, 0.56 } } do
			local t = math.rad(r[1])
			plat("Remige" .. s[1] .. i, cc, cc + v(s[2] * math.cos(t) * 3.2, math.sin(t) * 3.2, 0), 0.9, r[2], c("#5A3A1A"))
		end
	end
	chaine(an, "Queue", { v(0, 4.6, -1.8), v(0, 1.4, -3.4) }, { 2.6, 2.2 }, { 0.5, 0.4 }, brun, { cote = Vector3.xAxis })
	chaine(an, "Cou", { v(0, 10.0, 0.4), v(0, 11.4, 0.8) }, { 2.6, 2.2 }, { 2.6, 2.2 }, nuque)
	local T = A.repere(v(0, 12.4, 1.0), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.4, 2.2, 2.6, nuque)
	chaine(an, "Bec", { p(T, 0, 0, 1.1), p(T, 0, -0.1, 2.2), p(T, 0, -0.9, 2.8) }, { 1.0, 0.8, 0.4 }, { 1.0, 0.8, 0.4 }, jaune)
	dans(an, "BecBout", T, 0, -1.0, 2.85, 0.35, 0.5, 0.4, gris, { cube = true })
	dans(an, "Sourcil", T, 0, 0.75, 1.25, 2.0, 0.3, 0.3, dore, { cube = true })
	A.yeux(an, T, 1.2, 0.3, 1.0, 0.5)
	dans(an, "Couronne", T, 0, 1.3, 0, 1.6, 0.4, 1.6, or_)
	for _, x in { -0.6, 0.6 } do
		for _, f in { -0.6, 0.6 } do
			dans(an, "CouronnePointe" .. (x > 0 and "D" or "G") .. (f > 0 and "Av" or "Ar"), T, x, 1.7, f, 0.35, 0.5, 0.35, or_, { cube = true })
		end
	end
end)

if _G.AnimVers then
	return A.zone(9, ANIMAUX, _G.AnimVers)
end
return A.zone(9, ANIMAUX)
