--!nocheck
-- Animaux de la zone 5 (Forêt), anatomie naturelle, même style que zone_02.luau (T-410, 2026-12-12). Après
-- 00_outils.luau. Remplace les 9 modèles de la zone 5 dans ReplicatedStorage.Assets.Animaux (ou range-les dans
-- _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49). Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local NOIR, BLANC = A.NOIR, A.BLANC
local c = A.c
local COTES = { { "G", -1 }, { "D", 1 } }

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- Tête de canidé ou de félin dans le repère T : crâne, joues, museau, truffe (long = longueur du museau)
local function tete(an, T, C, long)
	dans(an, "Tete", T, 0, 0, 0, 5.4, 4.6, 5.0, C.poil)
	dans(an, "Joues", T, 0, -1.0, 0.4, 6.2, 2.6, 3.4, C.ventre)
	dans(an, "Museau", T, 0, -1.2, 2.6 + long, 2.6, 2.0, 2.4 + long * 2, C.ventre)
	dans(an, "Nez", T, 0, -0.4, 3.85 + long * 2, 1.1, 0.8, 0.4, C.nez or NOIR, { cube = true })
	dans(an, "Bouche", T, 0, -2.25, 3.0 + long, 0.3, 0.3, 1.6 + long * 2, A.nuance(C.ventre, -0.4), { cube = true })
	A.yeux(an, T, 1.7, 0.7, 2.45, C.oeil or 0.9, C.yeux)
end

-- Plume ou feuille plate de a à b (monde), à plat dans le plan de normale nrm
local function plat(an, nom, a, b, larg, ep, couleur, nrm)
	A.segment(an, nom, a, b, larg, ep, couleur, { cote = (b - a).Unit:Cross(nrm) })
end

-- 1. Écureuil (Commun) : assis, une noisette entre les pattes
ajouter("Ecureuil", 1, "Commun", function(an)
	local roux, creme, fonce = c("#C8662E"), c("#F6DDB8"), c("#8E4520")
	bloc(an, "Corps", v(0, 4.6, -0.2), 4.0, 5.4, 4.0, roux, { rot = rot(-10) })
	bloc(an, "Ventre", v(0, 4.3, 1.5), 2.8, 3.8, 1.6, creme, { rot = rot(-10) })
	for _, s in COTES do
		bloc(an, "Cuisse" .. s[1], v(s[2] * 1.9, 2.2, 0.2), 1.6, 3.2, 3.6, roux)
		bloc(an, "PiedAr" .. s[1], v(s[2] * 1.9, 0.35, 1.6), 1.2, 0.7, 2.8, fonce)
		chaine(an, "Bras" .. s[1], { v(s[2] * 1.6, 6.4, 1.2), v(s[2] * 1.0, 5.0, 2.6) }, { 0.8, 0.7 }, { 0.8, 0.7 }, roux)
	end
	-- la noisette tenue contre le ventre
	bloc(an, "Noisette", v(0, 4.8, 3.0), 1.4, 1.6, 1.4, c("#A86A32"))
	bloc(an, "NoisetteChapeau", v(0, 5.75, 3.0), 1.5, 0.5, 1.5, c("#6A4020"), { cube = true })
	-- grosse queue en panache qui remonte derrière le dos
	local q = A.courbe(v(0, 1.6, -2.0), v(0, 2.0, -6.0), v(0, 9.0, -6.4), v(0, 10.0, -3.0), 6)
	chaine(an, "Queue", q, { 1.6, 2.6, 3.2, 3.4, 3.2, 2.8, 2.0 }, { 1.6, 2.6, 3.2, 3.4, 3.2, 2.8, 2.0 }, roux)
	bloc(an, "QueueBout", q[#q] + v(0, 0.4, 0.6), 2.0, 1.6, 1.4, fonce)
	local T = A.repere(v(0, 8.4, 0.6), 0)
	dans(an, "Tete", T, 0, 0, 0, 3.8, 3.4, 3.6, roux)
	dans(an, "Joues", T, 0, -0.8, 1.0, 3.6, 1.8, 2.0, creme)
	dans(an, "Nez", T, 0, -0.3, 2.05, 0.7, 0.5, 0.2, NOIR, { cube = true })
	for _, s in COTES do
		chaine(an, "Oreille" .. s[1], { p(T, s[2] * 1.2, 1.4, -0.4), p(T, s[2] * 1.5, 3.2, -0.6) }, { 1.0, 0.5 }, { 0.5, 0.4 }, roux)
		bloc(an, "Pinceau" .. s[1], p(T, s[2] * 1.55, 3.5, -0.6), 0.4, 0.8, 0.4, fonce, { cube = true })
	end
	A.yeux(an, T, 1.2, 0.4, 1.85, 0.9)
end)

-- 2. Hérisson (Commun) : une feuille d'automne restée piquée sur le dos
ajouter("Herisson", 2, "Commun", function(an)
	local pique, piqueC, peau, nez = c("#6A4A32"), c("#8E6A4A"), c("#E8C8A0"), c("#2A1E1A")
	bloc(an, "Corps", v(0, 3.4, -0.4), 6.0, 5.0, 7.0, piqueC)
	bloc(an, "Ventre", v(0, 2.2, 0.6), 4.4, 2.4, 5.0, peau)
	-- piquants : rangées de petits cubes pointus sur le dos, couchés vers l'arrière
	for r = 0, 4 do
		local ang = math.rad(-70 + r * 35)
		for i = 0, 3 do
			local f = 2.2 - i * 1.6
			local base = v(math.sin(ang) * 2.8, 3.4 + math.cos(ang) * 2.4, f)
			local dir = (v(math.sin(ang), math.cos(ang), -0.9)).Unit
			plat(an, "Pique" .. r .. i, base, base + dir * 2.0, 0.6, 0.6, (r + i) % 2 == 0 and pique or piqueC, Vector3.xAxis)
		end
	end
	for _, s in COTES do
		for _, l in { { "Av", 1.8 }, { "Ar", -2.0 } } do
			bloc(an, "Patte" .. l[1] .. s[1], v(s[2] * 1.8, 0.6, l[2]), 1.0, 1.2, 1.2, peau)
		end
	end
	local T = A.repere(v(0, 3.2, 3.4), -6)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 3.0, 2.8, peau)
	chaine(an, "Museau", { p(T, 0, -0.4, 1.2), p(T, 0, -0.8, 3.2) }, { 1.8, 0.9 }, { 1.6, 0.8 }, peau)
	dans(an, "Nez", T, 0, -0.8, 3.4, 0.8, 0.7, 0.4, nez, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 1.4, 1.5, -0.4, 0.9, 0.9, 0.4, peau)
	end
	A.yeux(an, T, 1.2, 0.3, 1.45, 0.75)
	-- la feuille d'automne piquée sur le dos
	plat(an, "Feuille", v(0.6, 6.4, -0.6), v(1.4, 7.4, -2.6), 2.4, 0.2, c("#E8822A"), Vector3.yAxis)
	plat(an, "FeuilleNervure", v(0.6, 6.55, -0.6), v(1.4, 7.55, -2.6), 0.3, 0.2, c("#B85A1A"), Vector3.yAxis)
end)

-- 3. Blaireau (Peu commun) : masque rayé, une fraise des bois dans la gueule
ajouter("Blaireau", 3, "PeuCommun", function(an)
	local gris, noir, blanc, fonce = c("#8A8A90"), c("#26262C"), c("#F2F2F2"), c("#5A5A60")
	bloc(an, "Corps", v(0, 4.4, -0.4), 6.4, 4.4, 10.0, gris)
	bloc(an, "Dos", v(0, 6.7, -0.6), 5.0, 0.6, 8.0, fonce)
	bloc(an, "Ventre", v(0, 2.5, 0), 5.0, 0.8, 8.0, noir)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.2, 3.4, 3.4, noir, { ep = 1.5, pied = 0.7 })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 2.2, 3.8, -3.8, noir, { ep = 1.6, cuisse = 1.3, pied = 0.7 })
		for i = 1, 2 do
			bloc(an, "Griffe" .. s[1] .. i, v(s[2] * (1.8 + i * 0.5), 0.2, 4.3), 0.3, 0.4, 0.6, blanc, { cube = true })
		end
	end
	bloc(an, "Queue", v(0, 5.0, -5.8), 1.6, 1.4, 1.6, fonce, { rot = rot(-15) })
	local T = A.repere(v(0, 4.8, 5.4), -8)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 3.6, 4.0, blanc)
	chaine(an, "Museau", { p(T, 0, -0.4, 1.6), p(T, 0, -0.8, 4.0) }, { 2.4, 1.4 }, { 2.0, 1.2 }, blanc)
	dans(an, "Nez", T, 0, -0.6, 4.25, 1.0, 0.8, 0.4, noir, { cube = true })
	for _, s in COTES do
		-- bandes noires du masque, des yeux jusqu'aux oreilles
		dans(an, "Bande" .. s[1], T, s[2] * 1.2, 0.5, 0.4, 1.0, 1.3, 4.3, noir)
		dans(an, "Oreille" .. s[1], T, s[2] * 2.0, 1.4, -1.2, 0.9, 0.9, 0.6, noir)
		dans(an, "OreilleBord" .. s[1], T, s[2] * 2.0, 1.95, -1.2, 1.0, 0.25, 0.7, blanc, { cube = true })
	end
	A.yeux(an, T, 1.25, 0.5, 2.3, 0.7)
	-- fraise des bois dans la gueule
	bloc(an, "Fraise", p(T, 0.6, -1.6, 3.6), 1.2, 1.4, 1.2, c("#E8343A"))
	bloc(an, "FraiseQueue", p(T, 0.6, -0.8, 3.6), 1.0, 0.3, 1.0, c("#4AA040"), { cube = true })
	for i = 1, 3 do
		bloc(an, "Graine" .. i, p(T, 0.6 + (i - 2) * 0.35, -1.6 - (i % 2) * 0.4, 4.22), 0.15, 0.2, 0.1, c("#FFE08A"), { cube = true })
	end
end)

-- 4. Renard roux (Peu commun) : un brin de fougère derrière l'oreille
ajouter("RenardRoux", 4, "PeuCommun", function(an)
	local C = { poil = c("#E0702A"), ventre = c("#FFF4E8"), nez = NOIR, oeil = 0.85 }
	local noir, rose, fougere = c("#2A1E1A"), c("#FFC2B0"), c("#4A9A3A")
	bloc(an, "Corps", v(0, 6.4, 0), 5.0, 4.6, 9.0, C.poil)
	bloc(an, "Poitrine", v(0, 6.4, 3.6), 4.6, 5.0, 3.0, C.ventre)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 1.7, 5.2, 3.4, noir, { ep = 1.2 })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 1.8, 5.8, -3.2, C.poil, { ep = 1.3, cuisse = 1.5, couleurPied = noir })
	end
	-- grande queue touffue qui descend, bout blanc
	local q = A.courbe(v(0, 7.2, -4.4), v(0, 6.6, -8.4), v(0, 3.8, -10.6), v(0, 2.4, -12.4), 5)
	chaine(an, "Queue", q, { 2.0, 3.0, 3.6, 3.6, 3.2, 2.6 }, { 2.0, 3.0, 3.6, 3.6, 3.2, 2.6 }, C.poil)
	bloc(an, "QueueBout", q[#q] + v(0, -0.6, -0.8), 2.4, 2.2, 2.0, C.ventre)
	chaine(an, "Cou", { v(0, 7.4, 3.8), v(0, 8.8, 5.0) }, { 3.4, 3.0 }, { 3.2, 2.8 }, C.poil)
	local T = A.repere(v(0, 10.4, 5.8), -4)
	tete(an, T, C, 0.8)
	for _, s in COTES do
		local base, haut = p(T, s[2] * 1.7, 2.0, -0.8), p(T, s[2] * 2.2, 4.8, -1.1)
		chaine(an, "Oreille" .. s[1], { base, (base + haut) / 2, haut }, { 2.6, 1.6, 0.5 }, { 0.8, 0.7, 0.6 }, C.poil)
		chaine(an, "OreilleBout" .. s[1], { haut - (haut - base).Unit * 0.9, haut + (haut - base).Unit * 0.3 }, { 0.9, 0.4 }, { 0.75, 0.6 }, noir)
		chaine(an, "OreilleInt" .. s[1], { p(T, s[2] * 1.7, 2.4, -0.3), p(T, s[2] * 2.0, 4.0, -0.65) }, { 1.6, 0.5 }, { 0.3, 0.3 }, rose)
	end
	-- brin de fougère derrière l'oreille gauche
	local f0, f1 = p(T, -2.2, 1.6, -1.4), p(T, -4.0, 5.6, -2.4)
	chaine(an, "Fougere", { f0, f1 }, { 0.25, 0.2 }, { 0.25, 0.2 }, fougere)
	for i = 1, 4 do
		local o = f0:Lerp(f1, i / 5)
		for _, s in COTES do
			plat(an, "Foliole" .. i .. s[1], o, o + (v(s[2] * 0.9, 0.5, -0.3)).Unit * (1.4 - i * 0.2), 0.5, 0.15, fougere, Vector3.zAxis)
		end
	end
end)

-- 5. Hibou grand-duc (Rare) : aigrettes et grands yeux orange
ajouter("HibouGrandDuc", 5, "Rare", function(an)
	local brun, fonce, creme, orange = c("#8A6040"), c("#5A3E28"), c("#E8D0A8"), c("#FF9A2A")
	-- debout, corps en œuf, ailes repliées, serres
	bloc(an, "Corps", v(0, 6.4, 0), 7.0, 8.6, 6.4, brun)
	bloc(an, "Ventre", v(0, 5.8, 2.4), 5.4, 6.8, 2.0, creme)
	for i = 1, 4 do
		bloc(an, "Raie" .. i, v(((i % 2) - 0.5) * 1.2, 8.4 - i * 1.4, 3.42), 1.6, 0.3, 0.2, fonce, { cube = true })
	end
	for _, s in COTES do
		-- aile repliée le long du flanc, plumes de bout qui dépassent derrière
		bloc(an, "Aile" .. s[1], v(s[2] * 3.6, 6.4, -0.6), 1.2, 6.4, 5.0, fonce, { rot = rot(-8) })
		A.plumesRepliees(an, "Plume" .. s[1], s[2], v(s[2] * 3.6, 6.4, -0.6), -8, 1.2, 6.4, 5.0, { brun, c("#73513A"), fonce }, 3, 4)
		for i = 1, 3 do
			plat(an, "Remige" .. s[1] .. i, v(s[2] * 3.6, 3.6, -1.8 + i * 0.6), v(s[2] * 3.4, 1.8, -3.0 + i * 0.4), 0.9, 0.3, i % 2 == 0 and brun or fonce, Vector3.xAxis)
		end
		bloc(an, "Patte" .. s[1], v(s[2] * 1.4, 1.4, 1.0), 1.4, 2.0, 1.4, creme)
		for i = -1, 1 do
			bloc(an, "Serre" .. s[1] .. (i + 2), v(s[2] * 1.4 + i * 0.55, 0.3, 1.6), 0.35, 0.6, 0.9, c("#3A3434"), { cube = true })
		end
	end
	bloc(an, "Queue", v(0, 2.6, -3.0), 3.0, 2.2, 1.0, fonce, { rot = rot(-25) })
	local T = A.repere(v(0, 12.6, 0.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 6.6, 5.0, 5.4, brun)
	-- disque facial clair et grands yeux orange cerclés
	dans(an, "Disque", T, 0, -0.2, 2.2, 5.4, 4.2, 1.4, creme)
	for _, s in COTES do
		dans(an, "Iris" .. s[1], T, s[2] * 1.35, 0.3, 3.0, 1.9, 1.9, 0.2, orange, { cube = true })
		-- aigrettes
		chaine(an, "Aigrette" .. s[1], { p(T, s[2] * 2.2, 2.0, -0.4), p(T, s[2] * 3.2, 4.6, -1.0) }, { 1.4, 0.6 }, { 0.8, 0.5 }, fonce)
	end
	A.yeux(an, T, 1.15, 0.3, 3.4, 1.0)
	chaine(an, "Bec", { p(T, 0, -0.6, 2.9), p(T, 0, -1.6, 3.4) }, { 0.8, 0.4 }, { 0.8, 0.4 }, c("#3A3434"))
end)

-- 6. Sanglier (Rare) : défenses blanches, crinière hérissée, éclaboussures de boue
ajouter("Sanglier", 6, "Rare", function(an)
	local brun, fonce, groin, boue = c("#6A4A36"), c("#3E2A20"), c("#C88A7A"), c("#5A4030")
	-- avant massif, garrot haut, arrière plus fin
	bloc(an, "Corps", v(0, 8.0, -0.6), 7.0, 6.4, 12.0, brun)
	bloc(an, "Garrot", v(0, 9.0, 3.4), 7.6, 7.6, 5.0, brun)
	-- crinière hérissée le long du dos
	for i = 1, 6 do
		local f = 5.2 - i * 1.7
		plat(an, "Soie" .. i, v(0, 12.2 - i * 0.3, f), v(0, 14.0 - i * 0.4, f - 0.8), 1.4, 0.6, fonce, Vector3.xAxis)
	end
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.4, 6.0, 4.6, fonce, { ep = 1.6, pied = 0.9, sabot = true })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 2.4, 6.6, -5.0, brun, { ep = 1.7, cuisse = 1.3, pied = 0.9, couleurPied = fonce, sabot = true })
		-- éclaboussures de boue sur les pattes et les flancs
		bloc(an, "Boue" .. s[1], v(s[2] * 3.55, 5.6, 1.6), 0.25, 1.6, 2.2, boue, { cube = true })
		bloc(an, "BoueAr" .. s[1], v(s[2] * 3.55, 6.4, -4.0), 0.25, 1.0, 1.4, boue, { cube = true })
	end
	bloc(an, "Queue", v(0, 9.6, -6.8), 0.6, 2.4, 0.6, fonce, { rot = rot(-25), cube = true })
	bloc(an, "QueueTouffe", v(0, 8.4, -7.4), 1.0, 1.0, 1.0, fonce, { cube = true })
	local T = A.repere(v(0, 9.0, 6.8), -14)
	dans(an, "Tete", T, 0, 0, 0, 5.0, 4.6, 5.0, brun)
	chaine(an, "Hure", { p(T, 0, -0.6, 2.0), p(T, 0, -1.2, 5.0) }, { 3.4, 2.6 }, { 3.0, 2.4 }, brun)
	dans(an, "Groin", T, 0, -1.2, 5.3, 2.6, 2.2, 0.6, groin)
	for _, s in COTES do
		dans(an, "Narine" .. s[1], T, s[2] * 0.6, -1.2, 5.65, 0.5, 0.7, 0.15, fonce, { cube = true })
		-- défenses qui sortent de la bouche et remontent
		chaine(an, "Defense" .. s[1], { p(T, s[2] * 1.3, -2.2, 4.2), p(T, s[2] * 1.8, -1.4, 5.2), p(T, s[2] * 1.9, 0.2, 5.4) }, { 0.6, 0.5, 0.3 }, { 0.6, 0.5, 0.3 }, BLANC)
		dans(an, "Oreille" .. s[1], T, s[2] * 2.0, 2.6, -1.0, 1.2, 1.8, 0.6, fonce, { rot = rot(-15, 0, s[2] * 20) })
	end
	A.yeux(an, T, 1.9, 0.8, 2.0, 0.75)
end)

-- 7. Lynx (Épique) : pinceaux noirs aux oreilles, un papillon bleu posé sur l'une d'elles
ajouter("Lynx", 7, "Epique", function(an)
	local C = { poil = c("#C8A880"), ventre = c("#F4E8D4"), nez = c("#B07060"), oeil = 0.95 }
	local tache, noir, bleu, bleuF = c("#7A5A40"), c("#2A1E1A"), c("#3A8AFF"), c("#1E5AC8")
	bloc(an, "Corps", v(0, 10.0, -0.4), 6.8, 6.0, 13.0, C.poil)
	bloc(an, "Poitrine", v(0, 9.8, 5.2), 6.2, 6.6, 4.0, C.ventre)
	for i, t in { { -3.45, 11.0, 2.0 }, { 3.45, 10.4, -1.0 }, { -3.45, 9.6, -3.6 }, { 3.45, 11.4, 2.8 }, { -3.45, 11.6, -1.0 }, { 3.45, 9.2, -4.4 } } do
		bloc(an, "Tache" .. i, v(t[1], t[2], t[3]), 0.3, 1.0, 1.2, tache, { cube = true })
	end
	for _, s in COTES do
		-- grandes pattes larges (raquettes à neige)
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.2, 8.6, 5.2, C.poil, { ep = 2.0, couleurPied = C.ventre })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 2.3, 9.8, -5.0, C.poil, { ep = 2.1, cuisse = 1.5, couleurPied = C.ventre })
	end
	-- queue courte à bout noir
	chaine(an, "Queue", { v(0, 11.6, -6.8), v(0, 11.0, -8.8) }, { 1.8, 1.6 }, { 1.8, 1.6 }, C.poil)
	bloc(an, "QueueBout", v(0, 10.8, -9.1), 1.6, 1.6, 1.0, noir)
	chaine(an, "Cou", { v(0, 11.0, 5.8), v(0, 13.0, 7.2) }, { 4.0, 3.6 }, { 3.8, 3.4 }, C.poil)
	local T = A.repere(v(0, 14.8, 8.2), -4)
	tete(an, T, C, 0.3)
	for _, s in COTES do
		-- collerette de favoris sous les joues
		chaine(an, "Favori" .. s[1], { p(T, s[2] * 2.8, -1.0, 0.6), p(T, s[2] * 4.0, -2.8, 0.0) }, { 1.6, 0.6 }, { 1.4, 0.5 }, C.ventre)
		-- oreilles triangulaires, longs pinceaux noirs
		local base, haut = p(T, s[2] * 1.7, 2.0, -0.8), p(T, s[2] * 2.1, 4.4, -1.1)
		chaine(an, "Oreille" .. s[1], { base, (base + haut) / 2, haut }, { 2.6, 1.6, 0.5 }, { 0.8, 0.7, 0.6 }, C.poil)
		chaine(an, "Pinceau" .. s[1], { haut, haut + v(s[2] * 0.2, 2.0, -0.2) }, { 0.4, 0.25 }, { 0.4, 0.25 }, noir)
		dans(an, "Larme" .. s[1], T, s[2] * 1.3, -0.4, 2.42, 0.25, 1.1, 0.25, noir, { cube = true })
	end
	-- papillon bleu posé sur l'oreille droite
	local P = p(T, 2.5, 3.6, -0.6)
	for _, s in COTES do
		plat(an, "PapillonAile" .. s[1], P, P + v(s[2] * 1.2, 0.8, 0.3), 1.2, 0.12, bleu, Vector3.zAxis)
		plat(an, "PapillonAileBas" .. s[1], P, P + v(s[2] * 0.9, -0.4, 0.2), 0.8, 0.12, bleuF, Vector3.zAxis)
	end
	bloc(an, "PapillonCorps", P, 0.25, 1.0, 0.25, noir, { cube = true })
end)

-- 8. Ours brun (Mythique) : le roi de la forêt, un rayon de miel entre les pattes
ajouter("OursBrun", 8, "Mythique", function(an)
	local brun, clair, fonce, nez = c("#7A5232"), c("#A87A52"), c("#4E3420"), c("#2A1E1A")
	local miel, mielF, feuille = c("#FFB830"), c("#E89018"), c("#4A9A3A")
	-- debout sur ses pattes arrière, le rayon de miel tenu devant lui
	bloc(an, "Corps", v(0, 11.6, 0), 10.0, 12.0, 8.4, brun)
	bloc(an, "Ventre", v(0, 10.4, 3.6), 7.0, 8.4, 2.0, clair)
	bloc(an, "Bosse", v(0, 16.4, -1.4), 7.6, 3.2, 5.0, brun)
	for _, s in COTES do
		chaine(an, "Jambe" .. s[1], { v(s[2] * 3.0, 6.4, 0), v(s[2] * 3.2, 3.2, 0.8), v(s[2] * 3.2, 1.4, 0.4) }, { 4.2, 3.6, 3.4 }, { 4.4, 3.8, 3.4 }, brun)
		bloc(an, "Pied" .. s[1], v(s[2] * 3.2, 0.7, 1.4), 3.8, 1.4, 5.0, fonce)
		for i = 1, 3 do
			bloc(an, "Griffe" .. s[1] .. i, v(s[2] * (2.0 + i * 0.6), 0.45, 4.05), 0.35, 0.5, 0.5, c("#E8E0D0"), { cube = true })
		end
		chaine(an, "Bras" .. s[1], { v(s[2] * 5.4, 15.2, 0.4), v(s[2] * 5.6, 11.6, 3.0), v(s[2] * 2.6, 11.0, 5.6) }, { 3.4, 3.0, 2.6 }, { 3.6, 3.2, 2.8 }, brun)
	end
	-- rayon de miel en alvéoles, une coulée de miel
	bloc(an, "Rayon", v(0, 11.0, 5.2), 4.4, 3.6, 1.4, miel)
	for i = 0, 5 do
		local x, y = (i % 3 - 1) * 1.3, 11.6 - math.floor(i / 3) * 1.3
		bloc(an, "Alveole" .. i, v(x, y, 5.95), 0.8, 0.8, 0.15, mielF, { cube = true, rot = rot(0, 0, 30) })
	end
	bloc(an, "Coulee", v(1.0, 9.0, 5.6), 0.6, 1.6, 0.6, miel, { cube = true })
	local T = A.repere(v(0, 20.4, 1.2), -6)
	dans(an, "Tete", T, 0, 0, 0, 7.0, 6.0, 6.0, brun)
	dans(an, "Museau", T, 0, -1.2, 3.4, 3.6, 2.8, 2.4, clair)
	dans(an, "Nez", T, 0, -0.3, 4.75, 1.6, 1.0, 0.4, nez, { cube = true })
	dans(an, "Bouche", T, 0, -2.3, 4.5, 1.4, 0.3, 0.5, fonce, { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.8, 3.2, -0.6, 1.8, 1.8, 1.2, brun)
		dans(an, "OreilleInt" .. s[1], T, s[2] * 2.8, 3.1, 0.1, 1.0, 1.0, 0.2, fonce, { cube = true })
	end
	A.yeux(an, T, 1.9, 0.7, 3.05, 1.0)
	-- couronne de feuilles du roi de la forêt
	for i = 0, 6 do
		local a = math.rad(-90 + i * 30)
		local o = p(T, math.sin(a) * 2.6, 2.8, -0.2 - math.cos(a) * 0.2)
		plat(an, "FeuilleCouronne" .. i, o, o + v(math.sin(a) * 0.6, 1.8, 0), 1.0, 0.2, i % 2 == 0 and feuille or c("#7AC050"), Vector3.zAxis)
	end
end)

-- 9. Cerf blanc (Secret) : la légende des forêts, des lucioles dans les bois
ajouter("CerfBlanc", 0, "Secret", function(an)
	local blanc, ombre, sabot, bois, luciole = c("#F4F6FA"), c("#DCE2EC"), c("#8A8A96"), c("#E8DCC0"), c("#FFE45A")
	bloc(an, "Corps", v(0, 15.0, -0.4), 7.0, 6.4, 15.0, blanc)
	bloc(an, "Poitrine", v(0, 14.6, 6.0), 6.4, 7.0, 4.0, blanc)
	bloc(an, "Ventre", v(0, 12.2, 0), 5.4, 1.2, 11.0, ombre)
	for _, s in COTES do
		A.patteAv(an, "PatteAv" .. s[1], s[2] * 2.2, 12.6, 6.0, blanc, { ep = 1.5, pied = 1.0, couleurPied = sabot, sabot = true })
		A.patteAr(an, "PatteAr" .. s[1], s[2] * 2.3, 14.0, -5.8, blanc, { ep = 1.9, cuisse = 1.5, pied = 1.0, couleurPied = sabot, sabot = true })
	end
	bloc(an, "Queue", v(0, 16.6, -8.2), 1.6, 2.2, 1.0, blanc, { rot = rot(-20) })
	chaine(an, "Cou", { v(0, 16.0, 7.0), v(0, 19.6, 9.4), v(0, 22.0, 10.2) }, { 3.6, 3.0, 2.6 }, { 3.8, 3.2, 2.8 }, blanc)
	local T = A.repere(v(0, 23.4, 11.0), -16)
	dans(an, "Tete", T, 0, 0, 0, 3.6, 3.4, 4.0, blanc)
	chaine(an, "Museau", { p(T, 0, -0.4, 1.6), p(T, 0, -1.0, 4.4) }, { 2.4, 1.8 }, { 2.2, 1.6 }, blanc)
	dans(an, "Nez", T, 0, -0.8, 4.65, 1.2, 0.9, 0.4, c("#3A3A44"), { cube = true })
	for _, s in COTES do
		dans(an, "Oreille" .. s[1], T, s[2] * 2.2, 1.0, -1.0, 2.2, 0.9, 1.2, blanc, { rot = rot(0, 0, -s[2] * 25) })
		dans(an, "OreilleInt" .. s[1], T, s[2] * 2.25, 1.0, -0.38, 1.6, 0.6, 0.2, c("#FFD0DC"), { rot = rot(0, 0, -s[2] * 25), cube = true })
		-- grands bois ramifiés
		local b0, b1, b2, b3 = p(T, s[2] * 1.0, 1.6, -0.6), p(T, s[2] * 2.6, 4.6, -1.2), p(T, s[2] * 3.8, 7.8, -1.8), p(T, s[2] * 4.2, 10.6, -2.8)
		chaine(an, "Bois" .. s[1], { b0, b1, b2, b3 }, { 0.8, 0.7, 0.55, 0.4 }, { 0.8, 0.7, 0.55, 0.4 }, bois)
		local ramures = {
			{ b1, b1 + v(s[2] * 2.0, 1.6, 1.2) },
			{ b2, b2 + v(s[2] * 2.4, 1.4, 0.6) },
			{ b2, b2 + v(-s[2] * 0.6, 2.2, 1.0) },
			{ b3, b3 + v(s[2] * 1.6, 1.0, -0.4) },
		}
		for i, r in ramures do
			chaine(an, "Andouiller" .. s[1] .. i, r, { 0.45, 0.3 }, { 0.45, 0.3 }, bois)
			-- une luciole posée au bout de chaque andouiller
			bloc(an, "Luciole" .. s[1] .. i, r[2] + (r[2] - r[1]).Unit * 0.4, 0.5, 0.5, 0.5, luciole, { cube = true })
		end
	end
	A.yeux(an, T, 1.65, 0.4, 1.6, 0.85)
end)

if _G.AnimVers then
	return A.zone(5, ANIMAUX, _G.AnimVers)
end
return A.zone(5, ANIMAUX)
