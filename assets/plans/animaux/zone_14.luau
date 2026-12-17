--!nocheck
-- Animaux de la zone 14 (Orage), anatomie naturelle (T-410). Modèles redessinés un par un le 2026-12-17 : l'orage se lit dans
-- la silhouette (oreilles, queue, crinière), plus aucun éclair collé sur les flancs. Après 00_outils.luau. Remplace les 9
-- modèles de la zone 14 dans ReplicatedStorage.Assets.Animaux (ou range-les dans _G.AnimVers). Pas de socle (D-47), pas de
-- Neon (D-49). Rangs 8 et 0 choisis par Claude (D-55) : Kirin d'orage et Manticore d'orage.
-- Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local CUBE, NOIR = A.CUBE, A.NOIR
local COTES = { { "G", -1 }, { "D", 1 } }
local X, Z = Vector3.xAxis, Vector3.zAxis
local OR, OR2, BLANC = c("#FFDC3A"), c("#FFB020"), c("#F4F6FC")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- 1. Grenouille des flaques (Commun) : une feuille de nénuphar en guise de chapeau de pluie
ajouter("GrenouilleDesFlaques", 1, "Commun", function(an)
	local C = { peau = c("#3F9BE0"), sombre = c("#2A72B8"), ventre = c("#E6F3FB"), bouche = c("#1C3A5A"), iris = OR }
	local T = A.batracien(an, C)
	local feuille, nerf = c("#5CC24A"), c("#8EE070")
	local F = T * CFrame.new(v(0, 1.75, -0.85)) * rot(14)
	A.disque(an, "TeteFeuille", F, 1.75, 0.45, feuille)
	dans(an, "TeteFeuilleInt", F, 0, 0.3, 0, 0.3, 0.2, 2.7, nerf, CUBE)
	dans(an, "TeteFeuilleInt2", F, 0, 0.3, 0.1, 2.7, 0.16, 0.3, nerf, CUBE)
	-- joues roses
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 1.75, -0.05, 1.42, 0.6, 0.42, 0.16, c("#FF9AB0"), CUBE)
	end
end)

-- 2. Corbeau d'orage (Commun) : il a volé un éclair, il le tient dans le bec
ajouter("CorbeauDOrage", 2, "Commun", function(an)
	an.e = 0.1
	local encre, aile, reflet, bec = c("#23263A"), c("#2F3A66"), c("#4A66C0"), c("#59617A")
	local CORPS = A.os(an, "Corps", v(0, 6.2, 1.5), v(0, 4.0, -2.4), 3.2, 3.3, encre)
	bloc(an, "Poitrine", v(0, 5.3, 1.5), 2.8, 2.9, 1.8, encre, { rot = rot(-12) })
	A.segment(an, "Queue", v(0, 4.4, -2.0), v(0, 2.9, -5.8), 1.9, 0.7, encre)
	for _, s in COTES do
		local n, x = s[1], s[2]
		dans(an, "Aile" .. n, CORPS.R, x * 1.75, 0.35, -0.4, 0.8, 2.3, 3.0, aile)
		for i = 1, 3 do
			dans(an, "Plume" .. n .. i, CORPS.R, x * (1.86 - 0.1 * i), 1.15 - i * 0.62, 1.6 + (3 - i) * 0.55, 0.5, 0.85, 2.9, i == 2 and reflet or aile, { cube = true, rot = rot(-5) })
		end
		dans(an, "Plume" .. n .. "Haut", CORPS.R, x * 1.98, 0.7, -0.5, 0.5, 1.1, 2.0, reflet, CUBE)
		local px = x * 0.85
		A.jambe(an, "PatteAr" .. n, px, { { 4.2, -0.4, 1.1, 1.3, encre }, { 2.4, 0.0, 0.55, 0.55 }, { 0.4, 0.3 } }, bec)
		bloc(an, "PatteAr" .. n .. "Pied", v(px, 0.24, 0.75), 1.1, 0.48, 1.9, bec, CUBE)
	end
	A.segment(an, "Cou", v(0, 5.8, 1.3), v(0, 7.4, 2.1), 2.5, 2.6, encre)
	local T = A.repere(v(0, 7.8, 2.3), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 2.6, 2.8, encre)
	chaine(an, "Huppe", { p(T, 0, 1.0, -0.2), p(T, 0, 1.5, -1.5), p(T, 0, 1.5, -2.3) }, { 1.5, 1.0, 0.4 }, { 1.0, 0.7, 0.4 }, aile)
	-- bec fort, arqué au bout
	chaine(an, "Bec", { p(T, 0, 0.0, 0.9), p(T, 0, -0.05, 2.5), p(T, 0, -0.75, 3.5) }, { 1.3, 1.1, 0.5 }, { 1.4, 1.15, 0.6 }, bec)
	A.regard(an, T, 1.22, 0.4, 1.15, 1.0, OR)
	A.foudre(an, "BecEclair", p(T, -2.2, -0.05, 2.5), p(T, 2.7, -1.0, 2.5), 1.05, 0.5, OR, Z)
end)

-- 3. Lapin tonnerre (Peu commun) : assis, ses oreilles sont deux éclairs, sa queue un petit nuage
ajouter("LapinTonnerre", 3, "PeuCommun", function(an)
	an.e = 0.08
	local gris, clair, rose = c("#6C7BA8"), BLANC, c("#FF9AB0")
	bloc(an, "Corps", v(0, 3.2, -0.9), 4.0, 4.6, 4.6, gris, { rot = rot(16) })
	bloc(an, "Epaules", v(0, 4.5, 0.9), 3.3, 3.6, 2.8, gris)
	bloc(an, "Poitrail", v(0, 4.4, 2.2), 2.2, 2.8, 0.8, clair)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		bloc(an, ar, v(x * 1.95, 2.1, -0.9), 1.6, 3.5, 3.7, gris)
		bloc(an, ar .. "Pied", v(x * 2.05, 0.45, 1.1), 1.35, 0.9, 3.7, clair)
		A.jambe(an, av, x * 0.95, { { 3.8, 1.7, 1.2, 1.3 }, { 0.6, 2.3 } }, gris)
		bloc(an, av .. "Pied", v(x * 0.95, 0.42, 2.6), 1.25, 0.84, 1.5, clair)
	end
	bloc(an, "Queue", v(0, 2.0, -3.7), 2.2, 2.1, 1.7, clair)
	local T = A.repere(v(0, 7.2, 1.5), 0)
	dans(an, "Tete", T, 0, 0, 0, 3.7, 3.2, 3.4, gris)
	dans(an, "Museau", T, 0, -0.65, 1.6, 2.1, 1.4, 1.1, clair)
	dans(an, "Nez", T, 0, -0.2, 2.15, 0.7, 0.45, 0.34, rose, CUBE)
	A.yeux(an, T, 1.72, 0.35, 1.2, 1.1)
	for _, s in COTES do
		local x, n = s[2], s[1]
		A.segment(an, "Oreille" .. n, p(T, x * 0.95, 1.2, -0.3), p(T, x * 1.2, 2.7, -0.4), 1.3, 0.95, gris)
		A.foudre(an, "OreilleEclair" .. n, p(T, x * 1.0, 2.2, -0.4), p(T, x * 2.1, 7.6, -0.5), 1.7, 0.75, OR, Z * -x)
	end
end)

-- 4. Chat éclair (Peu commun) : gris orage, sa queue dressée est un grand éclair
ajouter("ChatEclair", 4, "PeuCommun", function(an)
	local gris, clair, blanc, rose = c("#3D4360"), c("#5D6790"), BLANC, c("#FF9AB0")
	local CORPS = A.tronc(an, "Corps", 6.4, -0.1, 3.7, 3.6, 7.0, gris)
	A.tronc(an, "Epaules", 6.5, 2.9, 3.9, 4.1, 3.2, gris)
	A.tronc(an, "Croupe", 6.5, -3.2, 3.8, 3.9, 3.2, gris)
	bloc(an, "Poitrail", v(0, 6.2, 4.3), 2.4, 2.8, 0.8, blanc)
	for i, f in { 1.0, -0.5, -2.0 } do
		A.bague(an, "CorpsBande" .. i, CORPS, f + 0.1, 0.7, clair, i == 2 and -0.4 or 0.3, 8)
	end
	for _, s in COTES do
		local x, av, ar = s[2] * 1.2, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 6.2, 3.1, 1.6, 1.9 }, { 3.4, 2.9, 1.3, 1.35 }, { 0.6, 3.1 } }, gris)
		A.jambe(an, ar, x, { { 6.4, -3.4, 1.8, 2.6 }, { 3.7, -2.6, 1.35, 1.5 }, { 2.1, -4.0, 1.15, 1.2 }, { 0.6, -3.7 } }, gris)
		bloc(an, av .. "Pied", v(x, 0.5, 3.4), 1.5, 1.0, 1.9, blanc)
		bloc(an, ar .. "Pied", v(x, 0.5, -3.4), 1.5, 1.0, 1.9, blanc)
	end
	A.segment(an, "Queue", v(0, 7.3, -4.3), v(0, 8.7, -6.2), 1.1, 1.1, gris)
	A.foudre(an, "QueueEclair", v(0, 8.0, -6.0), v(0, 15.6, -8.4), 2.3, 0.9, OR, X)
	A.os(an, "Cou", v(0, 7.2, 3.4), v(0, 8.9, 5.0), 2.6, 2.9, gris)
	local T = A.repere(v(0, 9.6, 5.8), -2)
	dans(an, "Tete", T, 0, 0, 0, 4.5, 3.7, 3.6, gris)
	dans(an, "Museau", T, 0, -0.85, 1.9, 2.3, 1.3, 1.0, blanc)
	dans(an, "Nez", T, 0, -0.35, 2.4, 0.7, 0.45, 0.34, rose, CUBE)
	A.oeil(an, T, 1.12, 0.35, 1.76, 1.05, OR, NOIR)
	for _, s in COTES do
		dans(an, "Joue" .. s[1], T, s[2] * 1.95, -0.85, 0.5, 0.8, 1.2, 1.7, blanc, CUBE)
		A.oreille(an, s, T, 1.45, 1.5, -0.3, 2.4, 1.8, gris, rose)
	end
end)

-- 5. Renard foudre (Rare) : bleu roi, énorme queue touffue dont le bout claque comme la foudre
ajouter("RenardFoudre", 5, "Rare", function(an)
	local bleu, blanc, nuit = c("#3B62DC"), BLANC, c("#1F2650")
	A.tronc(an, "Corps", 7.3, -0.3, 3.8, 3.7, 7.2, bleu)
	A.tronc(an, "Epaules", 7.4, 2.9, 4.0, 4.2, 3.2, bleu)
	A.tronc(an, "Croupe", 7.3, -3.4, 3.9, 4.0, 3.2, bleu)
	bloc(an, "Ventre", v(0, 5.4, -0.2), 2.8, 0.9, 6.0, blanc)
	bloc(an, "Poitrail", v(0, 7.4, 4.6), 3.2, 3.8, 1.5, blanc, { rot = rot(-14) })
	for _, s in COTES do
		local x, av, ar = s[2] * 1.2, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 7.0, 3.1, 1.6, 2.0 }, { 4.2, 2.9, 1.3, 1.4, nuit }, { 0.6, 3.1 } }, bleu)
		A.jambe(an, ar, x, { { 7.2, -3.6, 1.9, 2.8 }, { 4.2, -2.7, 1.4, 1.6 }, { 2.5, -4.3, 1.2, 1.3, nuit }, { 0.6, -4.0 } }, bleu)
		bloc(an, av .. "Pied", v(x, 0.5, 3.4), 1.5, 1.0, 2.0, nuit)
		bloc(an, ar .. "Pied", v(x, 0.5, -3.7), 1.5, 1.0, 2.0, nuit)
	end
	-- queue : fine à l'attache, très large, puis la pointe dorée en zigzag
	chaine(an, "Queue", { v(0, 8.0, -4.5), v(0, 7.6, -6.8), v(0, 8.6, -9.0), v(0, 11.0, -10.4), v(0, 12.6, -10.6) }, { 1.4, 2.4, 3.2, 3.0, 2.4 }, { 1.4, 2.6, 3.4, 3.2, 2.4 }, bleu)
	A.foudre(an, "QueueEclair", v(0, 12.0, -10.6), v(0, 17.8, -11.8), 2.9, 1.4, OR, X)
	A.os(an, "Cou", v(0, 8.0, 3.4), v(0, 10.0, 5.2), 2.9, 3.2, bleu)
	local T = A.repere(v(0, 10.8, 6.0), -4)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 3.5, 3.4, bleu)
	chaine(an, "Museau", { p(T, 0, -0.75, 1.2), p(T, 0, -0.9, 2.6), p(T, 0, -0.95, 3.9) }, { 2.3, 1.8, 1.2 }, { 1.7, 1.3, 0.95 }, blanc)
	dans(an, "MuseauPont", T, 0, 0.0, 2.2, 1.4, 0.8, 1.8, bleu, { rot = rot(-12) })
	dans(an, "Nez", T, 0, -0.65, 4.0, 0.85, 0.65, 0.5, NOIR, CUBE)
	A.oeil(an, T, 1.2, 0.35, 1.66, 0.95, OR, NOIR)
	for _, s in COTES do
		-- joues blanches en pointe vers l'extérieur
		dans(an, "Joue" .. s[1], T, s[2] * 2.1, -0.75, 0.3, 1.3, 1.5, 2.0, blanc, { cube = true, rot = rot(0, 0, s[2] * 18) })
		A.oreille(an, s, T, 1.45, 1.4, -0.4, 3.2, 2.0, bleu, blanc, nuit)
	end
end)

-- 6. Coq girouette (Rare) : il porte au bec la flèche de laiton de la girouette
ajouter("CoqGirouette", 6, "Rare", function(an)
	local ardoise, clair, rouge, petrole, nuit = c("#4A5880"), c("#6F80B0"), c("#E8352E"), c("#1FA0A0"), c("#28305A")
	local CORPS = A.os(an, "Corps", v(0, 8.6, 2.2), v(0, 7.2, -2.8), 4.6, 4.7, ardoise)
	bloc(an, "Poitrine", v(0, 7.7, 2.3), 4.2, 4.8, 3.0, ardoise)
	for _, s in COTES do
		local n, x = s[1], s[2]
		dans(an, "Aile" .. n, CORPS.R, x * 2.45, 0.2, -0.3, 0.9, 3.0, 3.8, clair)
		for i = 1, 3 do
			dans(an, "Plume" .. n .. i, CORPS.R, x * (2.6 - 0.12 * i), 1.1 - i * 0.75, 2.2 + (3 - i) * 0.5, 0.55, 1.0, 2.8, i == 2 and OR2 or nuit, { cube = true, rot = rot(-6) })
		end
		local px = x * 1.15
		A.jambe(an, "PatteAr" .. n, px, { { 6.2, -0.4, 1.9, 2.4, ardoise }, { 3.7, 0.1, 0.75, 0.75 }, { 0.5, 0.0 } }, OR2)
		bloc(an, "PatteAr" .. n .. "Pied", v(px, 0.3, 0.7), 1.7, 0.6, 2.6, OR2)
		bloc(an, "PatteAr" .. n .. "Ergot", v(px, 1.3, -0.7), 0.5, 0.5, 1.0, OR2, CUBE)
	end
	-- grandes faucilles de la queue, en éventail
	for i, t in { { 0, 15.0, -8.6, petrole }, { -0.8, 13.2, -9.6, OR2 }, { 0.8, 13.6, -9.4, nuit }, { -0.5, 11.2, -9.8, petrole }, { 0.5, 10.6, -9.6, OR2 } } do
		local q = A.courbe(v(t[1] * 0.7, 8.4, -2.2), v(t[1], t[2] + 0.5, -2.6), v(t[1], t[2] + 2.2, -7.0), v(t[1] * 1.3, t[2] - 5.0, t[3]), 4)
		chaine(an, "QueuePlume" .. i .. "x", q, { 1.5, 1.7, 1.7, 1.4, 0.6 }, { 0.75, 0.7, 0.66, 0.6, 0.4 }, t[4], { cote = Z, cube = true })
	end
	-- camail doré, plus large à la base du cou
	bloc(an, "CouBas", v(0, 10.2, 2.6), 4.4, 2.2, 3.9, OR2, { rot = rot(-14) })
	A.os(an, "Cou", v(0, 10.4, 2.8), v(0, 14.0, 4.0), 3.1, 3.2, OR)
	local T = A.repere(v(0, 14.8, 4.4), 0)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 2.7, 2.9, OR)
	chaine(an, "Bec", { p(T, 0, 0.0, 1.2), p(T, 0, -0.1, 2.4), p(T, 0, -0.5, 3.1) }, { 1.3, 0.95, 0.5 }, { 1.3, 0.95, 0.5 }, c("#FF8A1E"))
	for i, t in { { 1.1, 1.0, 1.6 }, { 0.2, 1.3, 2.3 }, { -0.8, 1.2, 1.9 }, { -1.6, 0.8, 1.1 } } do
		dans(an, "Crete" .. i, T, 0, 1.1 + t[3] / 2, t[1], 0.75 + 0.06 * (i % 2), t[3], t[2], rouge, CUBE)
	end
	for _, s in COTES do
		dans(an, "Barbillon" .. s[1], T, s[2] * 0.5, -1.7, 1.35, 0.7, 1.5, 0.8, rouge, CUBE)
		dans(an, "JoueRouge" .. s[1], T, s[2] * 1.36, 0.1, 0.8, 0.3, 1.5, 1.3, rouge, CUBE)
		dans(an, "Oeil" .. s[1], T, s[2] * 1.4, 0.25, 0.85, 0.46, 0.85, 0.85, NOIR, CUBE)
		dans(an, "Reflet" .. s[1], T, s[2] * 1.5, 0.42, 1.0, 0.4, 0.32, 0.32, BLANC, CUBE)
	end
	-- la flèche
	local laiton = c("#E8A83A")
	dans(an, "BecFlecheTige", T, 0, -0.35, 2.5, 8.0, 0.5, 0.5, laiton, CUBE)
	for i, l in { 2.9, 2.1, 1.3, 0.5 } do
		dans(an, "BecFlechePointe" .. i, T, 3.3 + i * 0.5, -0.35, 2.5, 0.56, l, 0.6, laiton, CUBE)
	end
	for _, y in { 0.45, -0.45 } do
		dans(an, "BecFlechePenne" .. (y > 0 and "H" or "B"), T, -3.9, -0.35 + y, 2.5, 1.6, 0.5, 0.56, laiton, { cube = true, rot = rot(0, 0, y > 0 and -35 or 35) })
	end
end)

-- Robe du tigre, flanc par flanc : { bloc, { d, f, l }… } (A.trait) ; de grandes rayures, peu nombreuses
local ROBE = {
	G = {
		{ "Epaules", { -2.6, 0.9, 0.4 }, { -0.8, 1.2, 0.75 }, { 0.9, 0.7, 0.8 }, { 2.6, 0.9, 0.2 } },
		{ "Epaules", { -2.0, -0.9, 0.3 }, { -0.6, -0.6, 0.65 }, { 0.9, -0.9, 0.65 }, { 2.0, -0.7, 0.2 } },
		{ "Corps", { -2.8, 0.9, 0.4 }, { -0.8, 1.4, 0.75 }, { 0.9, 1.0, 0.8 }, { 2.7, 0.5, 0.2 } },
		{ "Corps", { -2.4, -1.1, 0.4 }, { -0.6, -0.8, 0.7 }, { 0.9, -1.1, 0.7 }, { 2.0, -0.8, 0.2 } },
		{ "Croupe", { -2.8, 0.2, 0.4 }, { -0.8, 0.6, 0.75 }, { 0.7, 0.2, 0.75 }, { 2.2, 0.7, 0.2 } },
	},
	D = {
		{ "Epaules", { -2.2, 1.2, 0.3 }, { -0.6, 1.0, 0.7 }, { 0.9, 1.1, 0.7 }, { 2.1, 0.8, 0.2 } },
		{ "Epaules", { -2.6, -0.7, 0.4 }, { -0.8, -0.3, 0.75 }, { 0.9, -0.8, 0.8 }, { 2.7, -0.6, 0.2 } },
		{ "Corps", { -2.4, 1.3, 0.4 }, { -0.6, 1.1, 0.7 }, { 0.9, 1.3, 0.7 }, { 1.9, 1.1, 0.2 } },
		{ "Corps", { -2.8, -0.8, 0.4 }, { -0.8, -0.3, 0.75 }, { 0.9, -0.8, 0.8 }, { 2.7, -0.4, 0.2 } },
		{ "Croupe", { -2.8, -0.3, 0.4 }, { -0.8, 0.2, 0.75 }, { 0.7, -0.2, 0.75 }, { 2.1, 0.4, 0.2 } },
	},
}

-- 7. Tigre foudre (Épique) : tête basse, dents de sabre, rayures d'or courbes, queue en éclair
ajouter("TigreFoudre", 7, "Epique", function(an)
	local bleu, blanc, nuit, rose = c("#3F4F9A"), c("#EEF1FB"), c("#1C2140"), c("#E89AA8")
	local S = {
		Corps = A.tronc(an, "Corps", 8.7, -0.4, 6.0, 5.3, 8.6, bleu),
		Epaules = A.tronc(an, "Epaules", 9.2, 4.0, 6.8, 6.5, 5.0, bleu),
		Croupe = A.tronc(an, "Croupe", 8.8, -4.9, 6.4, 5.7, 4.8, bleu),
	}
	bloc(an, "Ventre", v(0, 6.4, -0.4), 4.2, 1.4, 9.0, blanc)
	bloc(an, "Poitrail", v(0, 8.4, 6.3), 3.9, 3.8, 1.1, blanc)
	for _, s in COTES do
		for i, t in ROBE[s[1]] do
			A.trait(an, "CorpsRaie" .. s[1] .. i .. "x", S[t[1]], s[2], { t[2], t[3], t[4], t[5] }, OR)
		end
		local x, av, ar = s[2] * 2.2, "PatteAv" .. s[1], "PatteAr" .. s[1]
		local J = A.jambe(an, av, x, { { 8.4, 4.3, 2.4, 2.8 }, { 4.4, 3.8, 2.0, 2.1 }, { 0.9, 4.2 } }, bleu)
		local K = A.jambe(an, ar, x, { { 8.6, -5.1, 2.5, 3.6 }, { 4.8, -3.8, 1.9, 2.1 }, { 2.7, -6.0, 1.6, 1.7 }, { 0.8, -5.4 } }, bleu)
		A.bague(an, av .. "Raie1", J[1], 0.9, 0.65, OR, -0.5, 8)
		A.bague(an, av .. "Raie2", J[2], -0.2, 0.55, OR, -0.35, -7)
		A.bague(an, ar .. "Raie1", K[1], 0.7, 0.7, OR, -0.6, 12)
		bloc(an, av .. "Pied", v(x, 0.7, 4.6), 2.4, 1.4, 2.9, blanc)
		bloc(an, ar .. "Pied", v(x, 0.7, -5.0), 2.4, 1.4, 2.9, blanc)
	end
	chaine(an, "Queue", { v(0, 10.2, -6.8), v(0, 9.4, -9.0), v(0, 9.8, -11.0) }, { 1.5, 1.3, 1.2 }, { 1.5, 1.3, 1.2 }, bleu)
	A.foudre(an, "QueueEclair", v(0, 9.0, -11.0), v(0, 16.8, -13.6), 2.8, 1.2, OR, X)
	A.os(an, "Cou", v(0, 9.8, 5.0), v(0, 11.0, 8.0), 4.4, 4.6, bleu)
	local T = A.repere(v(0, 11.4, 9.2), -6)
	dans(an, "Tete", T, 0, 0, 0, 5.4, 4.5, 4.4, bleu)
	dans(an, "Museau", T, 0, -1.15, 2.6, 3.1, 1.8, 1.9, blanc)
	dans(an, "MuseauPont", T, 0, 0.0, 2.45, 1.5, 1.1, 1.7, bleu)
	dans(an, "Nez", T, 0, -0.25, 3.5, 1.1, 0.55, 0.44, rose, CUBE)
	dans(an, "Menton", T, 0, -2.3, 2.0, 2.2, 0.8, 1.9, blanc)
	A.oeil(an, T, 1.2, 0.4, 2.15, 1.0, OR, nuit)
	dans(an, "RaieFront", T, 0, 1.95, 2.0, 0.6, 1.0, 0.5, OR, CUBE)
	for _, s in COTES do
		local g, n = s[2], s[1]
		dans(an, "RaieFront" .. n, T, g * 1.15, 2.0, 1.95, 1.3, 0.46, 0.5, OR, { cube = true, rot = rot(0, 0, g * 22) })
		dans(an, "Joue" .. n, T, g * 2.4, -1.0, 0.5, 0.9, 1.7, 2.0, blanc, CUBE)
		dans(an, "Croc" .. n, T, g * 1.0, -2.5, 3.1, 0.5, 1.7, 0.5, A.BLANC, CUBE)
		dans(an, "Oreille" .. n, T, g * 1.75, 2.6, -0.4, 1.6, 1.5, 0.8, bleu)
		dans(an, "OreilleInt" .. n, T, g * 1.75, 2.6, 0.03, 0.9, 0.85, 0.16, rose, CUBE)
	end
end)

-- 8. Kirin d'orage (Mythique) : cerf élancé à tête de dragon, crinière et chevilles de nuage, bois d'or
ajouter("KirinDOrage", 8, "Mythique", function(an)
	local bleu, creme, nuage, ombre = c("#2C9CC8"), c("#FBF0D0"), BLANC, c("#C8D4F0")
	A.tronc(an, "Corps", 11.2, -0.4, 4.4, 4.3, 7.4, bleu)
	A.tronc(an, "Epaules", 11.5, 3.0, 4.8, 5.0, 3.8, bleu)
	A.tronc(an, "Croupe", 11.3, -3.8, 4.6, 4.7, 3.8, bleu)
	bloc(an, "Ventre", v(0, 9.1, -0.3), 3.4, 1.0, 7.4, creme)
	bloc(an, "Poitrail", v(0, 11.4, 5.0), 3.0, 4.0, 1.0, creme, { rot = rot(-10) })
	for _, s in COTES do
		local x, av, ar = s[2] * 1.5, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 10.6, 3.2, 1.9, 2.4 }, { 6.2, 3.0, 1.3, 1.4 }, { 1.2, 3.2 } }, bleu)
		A.jambe(an, ar, x, { { 11.0, -4.0, 2.2, 3.4 }, { 7.0, -3.0, 1.6, 1.8 }, { 4.6, -4.9, 1.3, 1.4 }, { 1.2, -4.6 } }, bleu)
		for _, l in { { av, 3.2 }, { ar, -4.6 } } do
			bloc(an, l[1] .. "Nuage", v(x, 2.1, l[2]), 2.3, 1.5, 2.4, nuage)
			bloc(an, l[1] .. "Pied", v(x, 0.65, l[2] + 0.15), 1.6, 1.3, 1.9, OR2)
		end
	end
	-- encolure relevée, crinière de nuage : quatre bosses inégales de la nuque au garrot
	chaine(an, "Cou", { v(0, 12.0, 3.4), v(0, 15.4, 5.2), v(0, 18.2, 5.6) }, { 3.2, 2.6, 2.2 }, { 3.8, 3.0, 2.6 }, bleu)
	for i, t in { { 19.2, 4.2, 2.2 }, { 17.0, 3.3, 2.8 }, { 14.8, 1.9, 3.2 }, { 13.8, -0.6, 2.4 } } do
		bloc(an, "Criniere" .. i, v(i % 2 == 0 and 0.3 or -0.2, t[1], t[2]), t[3], t[3] * 0.95, t[3] * 1.05, i % 2 == 0 and ombre or nuage)
	end
	-- queue : un nuage qui monte
	A.segment(an, "Queue", v(0, 12.6, -5.2), v(0, 13.2, -7.0), 1.3, 1.3, bleu)
	for i, t in { { 13.2, -7.5, 2.4 }, { 14.0, -9.2, 3.2 }, { 15.8, -10.6, 2.7 }, { 17.5, -10.7, 1.8 } } do
		bloc(an, "QueueNuage" .. i, v(i % 2 == 0 and 0.2 or -0.2, t[1], t[2]), t[3], t[3], t[3] * 0.95, i % 2 == 0 and nuage or ombre)
	end
	local T = A.repere(v(0, 19.0, 6.7), -10)
	dans(an, "Tete", T, 0, 0, 0, 3.4, 3.1, 3.6, bleu)
	dans(an, "Museau", T, 0, -0.4, 2.7, 2.6, 1.9, 2.6, bleu)
	dans(an, "MuseauNez", T, 0, 0.35, 3.6, 2.1, 0.9, 1.0, bleu)
	dans(an, "Machoire", T, 0, -1.4, 2.2, 2.1, 0.7, 2.6, creme)
	A.regard(an, T, 1.5, 0.55, 1.65, 1.15, OR)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Narine" .. n, T, x * 0.6, 0.45, 4.1, 0.5, 0.4, 0.2, c("#17506E"), CUBE)
		chaine(an, "Moustache" .. n, { p(T, x * 1.2, -0.3, 3.7), p(T, x * 2.4, 0.3, 4.6), p(T, x * 3.2, -0.9, 4.0) }, { 0.5, 0.42, 0.25 }, { 0.5, 0.42, 0.25 }, OR, CUBE)
		chaine(an, "Oreille" .. n, { p(T, x * 1.4, 0.9, -1.0), p(T, x * 2.6, 1.5, -1.8), p(T, x * 3.3, 1.7, -2.4) }, { 1.0, 1.1, 0.5 }, { 0.5, 0.5, 0.4 }, bleu, { cote = Z })
		-- bois dorés, une fourche chacun
		chaine(an, "Bois" .. n, { p(T, x * 0.9, 1.2, -0.4), p(T, x * 1.7, 3.6, -1.4), p(T, x * 2.6, 5.4, -1.2), p(T, x * 2.5, 7.4, -0.4) }, { 1.0, 0.9, 0.8, 0.5 }, { 1.0, 0.9, 0.8, 0.5 }, OR)
		chaine(an, "Bois" .. n .. "Fourche", { p(T, x * 1.75, 3.5, -1.3), p(T, x * 1.5, 5.0, 0.4), p(T, x * 1.5, 6.0, 0.8) }, { 0.75, 0.7, 0.45 }, { 0.75, 0.7, 0.45 }, OR)
	end
end)

-- 9. Manticore d'orage (Secret) : lion indigo, crinière de nuages noirs, ailes de toile, dard en éclair
ajouter("ManticoreDOrage", 0, "Secret", function(an)
	local indigo, clair, noir, fonce, violet, violet2, ivoire = c("#4450C4"), c("#A9B4F0"), c("#2A2D48"), c("#474D74"), c("#8A3FE0"), c("#A765F2"), c("#F4ECD8")
	A.tronc(an, "Corps", 10.2, -1.0, 6.6, 6.2, 9.6, indigo)
	A.tronc(an, "Epaules", 10.8, 3.9, 7.4, 7.4, 5.6, indigo)
	A.tronc(an, "Croupe", 10.2, -5.9, 7.0, 6.6, 5.2, indigo)
	bloc(an, "Ventre", v(0, 7.2, -1.2), 4.8, 1.2, 10.0, clair)
	for _, s in COTES do
		local x, av, ar = s[2] * 2.5, "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x, { { 9.6, 4.4, 2.9, 3.4 }, { 5.0, 4.0, 2.4, 2.6 }, { 1.0, 4.6 } }, indigo)
		A.jambe(an, ar, x, { { 10.0, -6.2, 3.0, 4.4 }, { 5.6, -4.7, 2.3, 2.6 }, { 3.2, -7.2, 1.9, 2.1 }, { 0.9, -6.6 } }, indigo)
		for _, l in { { av, 5.1 }, { ar, -6.1 } } do
			bloc(an, l[1] .. "Pied", v(x, 0.85, l[2]), 3.0, 1.7, 3.6, clair)
			for i = -1, 1 do
				bloc(an, l[1] .. "Griffe" .. (i + 2), v(x + i * 0.95, 0.5, l[2] + 1.95), 0.56, 0.8, 0.7, OR, CUBE)
			end
		end
	end
	-- queue de scorpion : six anneaux qui repassent au-dessus du dos, dard en éclair
	local q = A.courbe(v(0, 12.2, -8.0), v(0, 14.0, -16.5), v(0, 25.0, -15.0), v(0, 24.0, -6.4), 6)
	for i = 1, 6 do
		local u = (q[i + 1] - q[i]).Unit
		local l = 2.7 - 0.14 * i
		A.os(an, "Queue" .. i, q[i] - u * 0.35, q[i + 1] + u * 0.2, l, l, i % 2 == 0 and fonce or indigo)
	end
	A.foudre(an, "QueueEclair", q[7] + v(0, 0.2, -0.6), q[7] + v(0, -3.2, 7.2), 3.2, 1.5, OR, X)
	-- cou et crinière de nuages d'orage, autour de la tête
	A.os(an, "Cou", v(0, 12.0, 5.0), v(0, 14.6, 8.0), 5.4, 5.6, indigo)
	local T = A.repere(v(0, 15.6, 9.6), -4)
	local NUEES = { noir, fonce, c("#6A73A4") }
	for i, t in {
		{ 0, 4.1, -1.2, 3.6, 2 }, { -2.8, 3.4, -1.6, 3.2, 1 }, { 2.9, 3.6, -1.5, 3.0, 3 }, { -4.2, 1.1, -1.2, 3.1, 3 }, { 4.2, 1.0, -1.7, 3.4, 1 },
		{ -4.0, -1.7, -1.5, 3.2, 1 }, { 4.0, -1.8, -1.2, 3.0, 2 }, { -2.3, -3.8, -1.1, 3.0, 2 }, { 2.4, -3.9, -1.4, 3.2, 1 }, { 0, -4.6, -0.8, 2.7, 3 },
		{ -1.6, 2.2, -4.0, 3.6, 3 }, { 1.7, 2.9, -4.2, 3.4, 1 }, { 0, 0.9, -6.2, 3.4, 2 },
	} do
		dans(an, "Criniere" .. i, T, t[1], t[2], t[3], t[4], t[4] * 0.95, t[4] * 0.9, NUEES[t[5]], { rot = rot(0, 0, t[1] * -3) })
	end
	dans(an, "Tete", T, 0, 0, 0.4, 5.8, 5.2, 4.8, indigo)
	dans(an, "Museau", T, 0, -1.2, 3.3, 3.5, 2.0, 2.2, clair)
	dans(an, "MuseauPont", T, 0, 0.1, 3.1, 1.8, 1.3, 1.9, indigo)
	dans(an, "Nez", T, 0, -0.2, 4.35, 1.4, 0.7, 0.5, noir, CUBE)
	dans(an, "Menton", T, 0, -2.5, 2.7, 2.6, 0.9, 2.1, clair)
	A.oeil(an, T, 1.4, 0.55, 2.75, 1.2, OR, noir)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Sourcil" .. n, T, x * 1.45, 1.4, 2.9, 1.9, 0.6, 0.6, noir, { cube = true, rot = rot(0, 0, x * 16) })
		dans(an, "Croc" .. n, T, x * 1.15, -2.5, 4.0, 0.6, 1.6, 0.6, A.BLANC, CUBE)
		dans(an, "Oreille" .. n, T, x * 2.6, 2.9, 0.4, 1.7, 1.7, 0.9, indigo)
		dans(an, "OreilleInt" .. n, T, x * 2.6, 2.9, 0.9, 0.9, 0.9, 0.16, violet2, CUBE)
		chaine(an, "Corne" .. n, { p(T, x * 1.2, 2.3, 0.8), p(T, x * 1.7, 4.8, 0.9), p(T, x * 1.5, 6.9, 2.0) }, { 1.2, 1.0, 0.5 }, { 1.2, 1.0, 0.5 }, ivoire)
		A.voile(an, n, v(x * 3.2, 13.2, 1.6), v(x * 8.6, 21.8, -0.6), v(x * 16.0, 20.4, -4.6), v(x * 3.2, 12.6, -4.4), v(x * 7.6, 8.6, -8.4), 6, 1.0, indigo, { violet, violet2 })
	end
end)

if _G.AnimVers then
	return A.zone(14, ANIMAUX, _G.AnimVers)
end
return A.zone(14, ANIMAUX)
