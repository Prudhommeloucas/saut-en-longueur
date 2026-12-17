--!nocheck
-- Animaux de la zone 20 (Galaxie), anatomie naturelle (T-410). Modèles redessinés un par un le 2026-12-17 : deux ou trois
-- couleurs par animal et un seul grand signe du ciel chacun (étoile tenue, planète à la queue, croissant serré), plus de
-- confettis. Après 00_outils.luau. Remplace les 9 modèles de la zone 20 dans ReplicatedStorage.Assets.Animaux (ou range-les
-- dans _G.AnimVers). Pas de socle (D-47), pas de Neon (D-49). Rangs 8 et 0 choisis par Claude (D-55) : Capricorne stellaire
-- et Dragon galaxie. Repère : x = côté, y = hauteur, f = avant.

local A = _G.Anim
local v, p, bloc, dans, chaine, rot = A.v, A.p, A.bloc, A.dans, A.chaine, A.rot
local c = A.c
local CUBE, NOIR = A.CUBE, A.NOIR
local COTES = { { "G", -1 }, { "D", 1 } }
local X, Z = Vector3.xAxis, Vector3.zAxis
local NUIT, INDIGO, VIOLET, ROSE, CYAN, LAIT = c("#2E1E6E"), c("#4630A8"), c("#9A5CF5"), c("#FF5FB4"), c("#3CD8FF"), c("#F7F0FF")
local OR, ETOILE = c("#FFC832"), c("#FFE36A")

local ANIMAUX = {}
local function ajouter(id, rang, rarete, f)
	table.insert(ANIMAUX, { id = id, rang = rang, rarete = rarete, f = f })
end

-- 1. Hamster des étoiles (Commun) : boule mauve aux joues gonflées, il serre une étoile
ajouter("HamsterDesEtoiles", 1, "Commun", function(an)
	an.e = 0.1
	local poil = c("#B98CF2")
	bloc(an, "Corps", v(0, 3.0, -0.4), 5.4, 5.2, 4.8, poil)
	bloc(an, "Ventre", v(0, 2.6, 1.9), 3.9, 4.0, 0.9, LAIT)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		bloc(an, ar .. "Pied", v(x * 1.5, 0.4, 1.6), 1.5, 0.8, 2.4, ROSE)
		A.jambe(an, av, x * 2.4, { { 4.0, 1.2, 1.1, 1.2 }, { 3.0, 2.6, x = x * 1.7 } }, poil)
		bloc(an, av .. "Main", v(x * 1.55, 2.9, 2.9), 0.9, 0.9, 0.8, ROSE)
	end
	bloc(an, "Queue", v(0, 1.6, -3.0), 1.1, 1.1, 1.0, ROSE)
	local T = A.repere(v(0, 6.2, 0.5), 0)
	dans(an, "Tete", T, 0, 0, 0, 5.4, 4.0, 4.2, poil)
	dans(an, "Museau", T, 0, -0.75, 1.9, 2.4, 1.7, 1.0, LAIT)
	dans(an, "Nez", T, 0, -0.2, 2.4, 0.75, 0.5, 0.34, ROSE, CUBE)
	dans(an, "Dent", T, 0, -1.75, 2.2, 0.8, 0.7, 0.34, A.BLANC, CUBE)
	for _, s in COTES do
		local x, n = s[2], s[1]
		-- bajoues énormes
		dans(an, "Bajoue" .. n, T, x * 2.15, -0.9, 1.1, 2.0, 2.2, 2.3, LAIT)
		dans(an, "Oeil" .. n, T, x * 1.6, 0.75, 2.08, 1.0, 1.15, 0.34, NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 1.6 + 0.18, 1.05, 2.22, 0.4, 0.4, 0.24, A.BLANC, CUBE)
		dans(an, "Oreille" .. n, T, x * 1.8, 2.3, -0.4, 1.7, 1.5, 0.7, poil)
		dans(an, "OreilleInt" .. n, T, x * 1.8, 2.3, 0.0, 1.0, 0.85, 0.16, ROSE, CUBE)
	end
	A.astre(an, "Etoile", CFrame.new(v(0, 2.8, 3.4)), 1.65, 0.8, OR)
end)

-- 2. Coccinelle constellation (Commun) : carapace violette bombée, de gros points d'or
ajouter("CoccinelleConstellation", 2, "Commun", function(an)
	an.e = 0.12
	local noir = c("#2A2240")
	bloc(an, "Dessous", v(0, 1.8, -0.4), 5.0, 1.3, 6.4, noir)
	local DOS = A.tronc(an, "Corps", 3.5, -0.6, 6.4, 3.3, 6.6, VIOLET)
	local HAUT = A.tronc(an, "ElytreHaut", 5.4, -0.7, 4.8, 1.5, 4.9, VIOLET)
	bloc(an, "Suture", v(0, 3.55, -0.6), 0.5, 3.35, 6.85, noir, CUBE)
	bloc(an, "SutureHaut", v(0, 5.45, -0.7), 0.42, 1.55, 5.15, noir, CUBE)
	for _, s in COTES do
		local x = s[2]
		A.tache(an, "Tache" .. s[1] .. 1, DOS, x, 0.1, 1.5, 1.7, 1.7, 0, OR)
		A.tache(an, "Tache" .. s[1] .. 2, DOS, x, 0.2, -1.5, 1.6, 1.6, 0, OR)
		A.tache(an, "Tache" .. s[1] .. 3, HAUT, "dos", x * 1.25, 0.2, 1.5, 1.6, 0, OR)
		for _, l in { { "Av", 2.0, 1.2 }, { "Mil", -0.5, 0.0 }, { "Ar", -2.8, -1.2 } } do
			chaine(an, "Patte" .. l[1] .. s[1], { v(x * 2.0, 1.7, l[2]), v(x * 3.6, 1.9, l[2] + l[3] * 0.5), v(x * 4.2, 0.2, l[2] + l[3]) }, { 0.75, 0.7, 0.6 }, { 0.75, 0.7, 0.6 }, noir)
		end
	end
	local T = A.repere(v(0, 3.2, 3.6), 0)
	dans(an, "Tete", T, 0, 0, 0, 4.0, 3.2, 2.6, noir)
	dans(an, "Bouche", T, 0, -0.95, 1.36, 1.2, 0.24, 0.2, ROSE, CUBE)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "OeilContour" .. n, T, x * 1.1, 0.35, 1.32, 1.5, 1.7, 0.3, A.BLANC, CUBE)
		dans(an, "Pupille" .. n, T, x * 0.95, 0.3, 1.46, 0.85, 1.1, 0.24, NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 0.95 + 0.14, 0.6, 1.58, 0.34, 0.34, 0.18, A.BLANC, CUBE)
		dans(an, "Joue" .. n, T, x * 1.65, -0.85, 1.32, 0.6, 0.45, 0.24, ROSE, CUBE)
		-- antennes terminées par une étoile
		chaine(an, "Antenne" .. n, { p(T, x * 0.9, 1.4, 0.4), p(T, x * 1.5, 2.9, 1.0), p(T, x * 2.1, 3.7, 1.9) }, { 0.5, 0.45, 0.4 }, { 0.5, 0.45, 0.4 }, noir, CUBE)
		A.astre(an, "AntenneEtoile" .. n, T * CFrame.new(v(x * 2.2, 4.1, 2.0)) * rot(0, x * -12), 1.05, 0.45, OR)
	end
end)

-- 3. Manchot nébuleuse (Peu commun) : dos de nuit, ventre en trois bandes de nébuleuse
ajouter("ManchotNebuleuse", 3, "PeuCommun", function(an)
	an.e = 0.08
	local dos = c("#3A2C90")
	bloc(an, "Corps", v(0, 4.1, -0.2), 5.0, 7.0, 4.2, dos)
	bloc(an, "Epaules", v(0, 7.2, -0.1), 4.2, 2.4, 3.7, dos)
	for i, t in { { 6.4, 3.0, 1.9, CYAN }, { 4.6, 3.8, 2.1, VIOLET }, { 2.6, 3.7, 2.2, ROSE } } do
		bloc(an, "Nebuleuse" .. i, v(0, t[1], 1.85), t[2], t[3], 0.6 + 0.08 * i, t[4], CUBE)
	end
	for _, s in COTES do
		local x, n = s[2], s[1]
		chaine(an, "Aile" .. n, { v(x * 2.3, 7.0, -0.1), v(x * 3.3, 4.9, 0.0), v(x * 4.1, 3.2, 0.3) }, { 0.9, 0.85, 0.6 }, { 2.0, 2.0, 1.2 }, dos)
		bloc(an, "PatteAr" .. n .. "Pied", v(x * 1.35, 0.4, 1.0), 1.9, 0.8, 3.0, OR)
	end
	bloc(an, "Queue", v(0, 1.4, -2.5), 1.8, 1.0, 1.4, dos, { rot = rot(20) })
	local T = A.repere(v(0, 9.6, 0.2), 0)
	dans(an, "Tete", T, 0, 0, 0, 4.2, 3.5, 3.7, dos)
	for _, s in COTES do
		local x, n = s[2], s[1]
		-- masque clair en cœur
		dans(an, "Joue" .. n, T, x * 0.95, -0.1, 1.78, 1.7, 2.0, 0.34, LAIT, CUBE)
		dans(an, "Oeil" .. n, T, x * 1.05, 0.15, 1.98, 0.85, 1.0, 0.24, NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 1.05 + 0.15, 0.42, 2.08, 0.34, 0.34, 0.2, A.BLANC, CUBE)
		-- aigrettes d'or couchées vers l'arrière
		chaine(an, "Aigrette" .. n, { p(T, x * 1.3, 1.5, 1.2), p(T, x * 2.0, 2.2, -0.4), p(T, x * 2.6, 2.3, -2.0) }, { 0.7, 0.65, 0.4 }, { 0.6, 0.55, 0.4 }, OR, CUBE)
	end
	dans(an, "Menton", T, 0, -1.1, 1.75, 1.9, 0.8, 0.34, LAIT, CUBE)
	A.segment(an, "Bec", p(T, 0, -0.5, 1.6), p(T, 0, -0.75, 2.9), 1.2, 0.8, OR)
end)

-- 4. Koala stellaire (Peu commun) : il dort presque, accroché à son croissant de lune
ajouter("KoalaStellaire", 4, "PeuCommun", function(an)
	local poil, sombre = c("#8C94E8"), c("#3A3480")
	bloc(an, "Corps", v(0, 3.4, -0.6), 4.7, 5.4, 4.0, poil)
	bloc(an, "Ventre", v(0, 3.4, 1.35), 3.2, 4.0, 0.7, LAIT)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, ar, 0, { { 1.7, -0.2, 1.9, 2.0, x = x * 1.7 }, { 1.4, 3.0, x = x * 2.5 } }, poil)
		bloc(an, ar .. "Pied", v(x * 2.5, 1.5, 3.2), 1.6, 2.0, 1.0, sombre)
		A.jambe(an, av, 0, { { 5.3, 0.2, 1.5, 1.6, x = x * 2.3 }, { 3.9, 1.7, 1.35, 1.4, x = x * 2.9 }, { 4.0, 3.4, x = x * 1.7 } }, poil)
		bloc(an, av .. "Main", v(x * 1.6, 4.0, 3.6), 1.2, 1.2, 1.2, sombre)
	end
	A.croissant(an, "LuneCroissant", CFrame.new(v(0, 4.0, 3.6)) * rot(0, 0, 90), 2.6, 1.0, ETOILE)
	local T = A.repere(v(0, 8.2, 0.5), -4)
	dans(an, "Tete", T, 0, 0, 0, 5.2, 4.3, 4.0, poil)
	dans(an, "Menton", T, 0, -1.5, 1.5, 3.2, 1.2, 1.4, LAIT)
	-- le gros nez ovale du koala
	dans(an, "Nez", T, 0, -0.25, 2.2, 1.35, 2.0, 0.9, sombre)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Oeil" .. n, T, x * 1.5, 0.3, 2.02, 0.9, 1.05, 0.3, NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 1.5 + 0.16, 0.58, 2.13, 0.36, 0.36, 0.22, A.BLANC, CUBE)
		dans(an, "Joue" .. n, T, x * 1.95, -0.75, 2.0, 0.8, 0.5, 0.24, ROSE, CUBE)
		-- oreilles en houppes : un disque de poils blancs, l'intérieur rose
		dans(an, "Oreille" .. n, T, x * 3.1, 1.6, -0.3, 2.6, 2.7, 1.1, poil)
		dans(an, "OreilleHouppe" .. n, T, x * 3.5, 1.2, -0.05, 2.2, 2.1, 1.2, LAIT)
		dans(an, "OreilleInt" .. n, T, x * 2.95, 1.6, 0.45, 1.3, 1.4, 0.4, ROSE, CUBE)
	end
end)

-- 5. Panda galactique (Rare) : assis, indigo là où les autres sont noirs, il croque son bambou
ajouter("PandaGalactique", 5, "Rare", function(an)
	local ind, vert, vert2 = c("#3F2F9C"), c("#5CC84A"), c("#3E9A36")
	bloc(an, "Corps", v(0, 4.4, -0.6), 6.6, 7.0, 5.4, LAIT)
	bloc(an, "Epaules", v(0, 7.2, -0.4), 6.0, 2.6, 5.0, ind)
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, ar, 0, { { 1.9, 0.0, 2.6, 2.8, x = x * 2.4 }, { 1.6, 3.6, x = x * 3.4 } }, ind)
		bloc(an, ar .. "Pied", v(x * 3.4, 1.9, 4.0), 2.3, 2.7, 1.2, ind)
		bloc(an, ar .. "Coussinet", v(x * 3.4, 1.8, 4.6), 1.3, 1.3, 0.24, ROSE, CUBE)
		local main = s[1] == "D" and v(2.4, 6.2, 4.0) or v(-2.8, 4.4, 3.6)
		A.os(an, av, v(x * 3.0, 7.4, -0.2), v(x * 3.8, 5.3, 1.6), 2.0, 2.2, ind)
		A.os(an, av .. "2", v(x * 3.75, 5.6, 1.3), main, 1.8, 1.9, ind)
		bloc(an, av .. "Main", main + v(0, 0, 0.1), 1.8, 1.7, 1.7, ind)
	end
	-- bambou tenu de la main droite
	local B, H = v(3.2, 3.2, 4.9), v(1.9, 9.6, 4.6)
	A.segment(an, "PatteAvDBambou", B, H, 0.95, 0.95, vert)
	for i, t in { 0.3, 0.66 } do
		local o, u = B:Lerp(H, t), (H - B).Unit * 0.22
		A.segment(an, "PatteAvDBambouNoeud" .. i, o - u, o + u, 1.2, 1.2, vert2, CUBE)
	end
	for i, t in { { 0.82, 1.9, 0.9 }, { 0.5, 2.1, 0.8 } } do
		local o = B:Lerp(H, t[1])
		A.segment(an, "PatteAvDBambouFeuille" .. i, o, o + v(t[2], t[3], 0.2), 0.34, 1.0, i == 1 and vert or vert2, CUBE)
	end
	local T = A.repere(v(0, 10.4, 0.6), -4)
	dans(an, "Tete", T, 0, 0, 0, 6.2, 5.0, 4.8, LAIT)
	dans(an, "Museau", T, 0, -1.1, 2.4, 2.6, 1.7, 1.1, LAIT)
	dans(an, "Nez", T, 0, -0.65, 3.0, 1.2, 0.7, 0.4, ind, CUBE)
	dans(an, "Bouche", T, 0, -1.5, 2.96, 1.0, 0.2, 0.2, ind, CUBE)
	for _, s in COTES do
		local x, n = s[2], s[1]
		-- grandes taches des yeux, tombantes
		dans(an, "Tache" .. n, T, x * 1.55, 0.2, 2.42, 1.7, 2.1, 0.3, ind, { cube = true, rot = rot(0, 0, x * 24) })
		dans(an, "Oeil" .. n, T, x * 1.45, 0.35, 2.56, 0.9, 1.0, 0.3, A.BLANC, CUBE)
		dans(an, "Pupille" .. n, T, x * 1.38, 0.33, 2.68, 0.6, 0.75, 0.24, NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 1.38 + 0.1, 0.52, 2.78, 0.26, 0.26, 0.16, A.BLANC, CUBE)
		dans(an, "Oreille" .. n, T, x * 2.4, 2.8, -0.4, 2.0, 1.9, 1.1, ind)
		dans(an, "OreilleInt" .. n, T, x * 2.4, 2.8, 0.2, 1.1, 1.0, 0.16, ROSE, CUBE)
	end
	A.astre(an, "EtoileFront", T * CFrame.new(v(0, 1.75, 2.35)), 0.95, 0.4, OR)
end)

-- 6. Fennec des étoiles (Rare) : assis, oreilles immenses ouvertes sur la nuit, une étoile dans chacune
ajouter("FennecDesEtoiles", 6, "Rare", function(an)
	local sable, creme = c("#FFC46A"), c("#FFF4E2")
	A.os(an, "Corps", v(0, 6.6, 1.0), v(0, 2.6, -2.2), 3.7, 3.9, sable)
	A.tronc(an, "Croupe", 2.7, -2.0, 4.3, 4.4, 4.0, sable)
	bloc(an, "Poitrail", v(0, 5.6, 2.1), 2.7, 4.0, 1.5, creme, { rot = rot(-12) })
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		bloc(an, ar, v(x * 1.95, 2.3, -1.2), 1.6, 3.8, 3.8, sable)
		bloc(an, ar .. "Pied", v(x * 2.1, 0.45, 0.7), 1.4, 0.9, 2.8, creme)
		A.jambe(an, av, x * 1.05, { { 5.4, 1.6, 1.4, 1.6 }, { 0.8, 2.2 } }, sable)
		bloc(an, av .. "Pied", v(x * 1.05, 0.45, 2.6), 1.5, 0.9, 1.9, creme)
	end
	-- queue en panache, le bout couleur de nuit
	chaine(an, "Queue", { v(0, 1.6, -3.6), v(0, 1.6, -5.8), v(0, 3.4, -7.4), v(0, 5.8, -7.6) }, { 1.5, 2.2, 2.6, 2.2 }, { 1.5, 2.2, 2.6, 2.2 }, sable)
	A.segment(an, "QueueBout", v(0, 5.4, -7.6), v(0, 7.6, -7.0), 1.8, 1.8, INDIGO)
	A.os(an, "Cou", v(0, 6.6, 1.0), v(0, 8.2, 1.8), 2.6, 2.8, sable)
	local T = A.repere(v(0, 9.3, 2.2), -2)
	dans(an, "Tete", T, 0, 0, 0, 4.4, 3.6, 3.5, sable)
	chaine(an, "Museau", { p(T, 0, -0.75, 1.3), p(T, 0, -0.9, 2.6), p(T, 0, -0.95, 3.5) }, { 2.2, 1.6, 1.0 }, { 1.6, 1.2, 0.85 }, creme)
	dans(an, "Nez", T, 0, -0.65, 3.6, 0.75, 0.6, 0.44, NOIR, CUBE)
	for _, s in COTES do
		local x, n = s[2], s[1]
		dans(an, "Oeil" .. n, T, x * 1.3, 0.3, 1.78, 1.0, 1.15, 0.3, NOIR, CUBE)
		dans(an, "Reflet" .. n, T, x * 1.3 + 0.18, 0.62, 1.9, 0.4, 0.4, 0.22, A.BLANC, CUBE)
		dans(an, "Joue" .. n, T, x * 1.95, -0.85, 0.7, 1.0, 1.3, 1.8, creme, CUBE)
		-- oreilles : large pavillon en pointe, intérieur indigo, une étoile
		local E = T * CFrame.new(v(x * 1.75, 1.2, -0.3)) * rot(-4, 0, -x * 20)
		dans(an, "Oreille" .. n .. "a", E, 0, 1.6, 0, 2.9, 3.8, 0.9, sable)
		dans(an, "Oreille" .. n .. "b", E, 0, 4.15, -0.08, 2.2, 2.5, 0.7, sable)
		dans(an, "Oreille" .. n .. "c", E, 0, 5.8, -0.1, 1.2, 1.6, 0.6, sable)
		dans(an, "OreilleInt" .. n .. "a", E, 0, 2.0, 0.42, 2.0, 2.9, 0.4, INDIGO, CUBE)
		dans(an, "OreilleInt" .. n .. "b", E, 0, 4.0, 0.3, 1.4, 2.0, 0.5, INDIGO, CUBE)
		A.astre(an, "OreilleEtoile" .. n, E * CFrame.new(v(0, 2.4, 0.6)), 0.95, 0.3, OR)
	end
end)

-- 7. Cygne de la Voie lactée (Épique) : cou en S, ailes relevées en corolle, du lait au violet
ajouter("CygneDeLaVoieLactee", 7, "Epique", function(an)
	local CORPS = A.tronc(an, "Corps", 4.6, -0.6, 6.2, 5.0, 8.6, LAIT)
	A.tronc(an, "Poitrine", 5.2, 3.2, 5.6, 5.4, 3.8, LAIT, 12)
	bloc(an, "Croupe", v(0, 5.2, -5.0), 4.6, 3.6, 3.0, LAIT, { rot = rot(-16) })
	for i, t in { { 0, 1.8, 3.0 }, { -1.3, 1.5, 2.4 }, { 1.3, 1.5, 2.4 } } do
		A.segment(an, "Queue" .. i, v(t[1] * 0.6, 5.6, -5.6), v(t[1] * 1.4, 5.6 + t[2] * 1.1, -5.6 - t[3] * 1.1), 1.7, 0.7 + 0.08 * i, i == 1 and VIOLET or LAIT)
	end
	for _, s in COTES do
		local x, n = s[2], s[1]
		bloc(an, "PatteAr" .. n .. "Pied", v(x * 1.6, 0.4, 0.6), 2.0, 0.8, 3.0, c("#FF9A2E"))
		A.segment(an, "PatteAr" .. n, v(x * 1.6, 2.6, -0.4), v(x * 1.6, 0.5, 0.0), 0.9, 0.9, c("#FF9A2E"))
		-- aile : cinq grandes plumes en éventail, courtes devant, longues derrière ; le bout passe au violet
		dans(an, "Aile" .. n, CORPS.R, x * 3.2, 0.9, 0.2, 1.2, 3.4, 6.2, LAIT, { rot = rot(10) })
		local nrm = v(1, x * -0.34, 0).Unit
		for i = 1, 5 do
			local t = (i - 1) / 4
			local a = v(x * 3.5, 6.0, 2.2 - 4.6 * t)
			local d = v(x * 0.34, 1, -0.28 - 0.75 * t).Unit
			local l = 6.4 + 3.4 * math.sin(math.pi * (0.18 + 0.62 * t))
			local e = 0.55 + 0.12 * (i % 2)
			A.plat(an, "Plume" .. n .. i .. "a", a, a + d * l * 0.62, 2.3, e, LAIT, nrm)
			A.plat(an, "Plume" .. n .. i .. "b", a + d * l * 0.58, a + d * l * 0.86, 2.0, e * 0.9, c("#C9A6FF"), nrm)
			A.plat(an, "Plume" .. n .. i .. "c", a + d * l * 0.82, a + d * l, 1.4, e * 0.8, VIOLET, nrm)
		end
	end
	local q = { v(0, 6.6, 4.2), v(0, 9.0, 6.4), v(0, 12.0, 6.6), v(0, 14.6, 5.2), v(0, 17.0, 5.4) }
	for i = 1, 4 do
		local u = (q[i + 1] - q[i]).Unit
		A.os(an, "Cou" .. i, q[i] - u * 0.5, q[i + 1] + u * 0.3, 2.5 - 0.16 * i, 2.7 - 0.2 * i, LAIT)
	end
	local T = A.repere(v(0, 17.8, 6.2), -10)
	dans(an, "Tete", T, 0, 0, 0, 2.8, 2.6, 3.2, LAIT)
	dans(an, "BecMasque", T, 0, -0.1, 1.5, 1.9, 1.7, 0.8, NUIT)
	chaine(an, "Bec", { p(T, 0, -0.2, 1.6), p(T, 0, -0.45, 3.0), p(T, 0, -0.75, 4.2) }, { 1.4, 1.2, 0.9 }, { 1.1, 0.8, 0.5 }, c("#FF9A2E"))
	A.yeux(an, T, 1.28, 0.3, 0.9, 0.95)
	-- petite couronne à trois pointes
	dans(an, "Couronne", T, 0, 1.5, -0.2, 2.0, 0.7, 2.0, OR, CUBE)
	for i, x in { -0.75, 0, 0.75 } do
		dans(an, "CouronnePointe" .. i, T, x, 2.1 + (i == 2 and 0.3 or 0), 0.55, 0.5, i == 2 and 1.3 or 0.8, 0.5, OR, CUBE)
	end
end)

-- 8. Capricorne stellaire (Mythique) : buste de bouc, grandes cornes annelées, queue de poisson relevée
ajouter("CapricorneStellaire", 8, "Mythique", function(an)
	local robe, clair = c("#4E48C8"), c("#DCE2FF")
	A.tronc(an, "Corps", 9.4, 0.2, 5.4, 5.6, 6.4, robe, 10)
	A.tronc(an, "Epaules", 10.2, 3.2, 5.8, 6.4, 4.4, robe, 6)
	bloc(an, "Poitrail", v(0, 10.0, 5.4), 3.8, 5.4, 1.5, clair, { rot = rot(-8) })
	for _, s in COTES do
		local x, av = s[2] * 1.8, "PatteAv" .. s[1]
		-- les pattes avant seules portent le corps, l'une levée
		local leve = s[1] == "D"
		if leve then
			A.jambe(an, av, x, { { 8.6, 4.0, 2.2, 2.7 }, { 6.6, 7.2, 1.5, 1.6 }, { 4.2, 6.2 } }, robe)
			bloc(an, av .. "Pied", v(x, 3.7, 6.1), 1.9, 1.5, 1.9, OR)
		else
			A.jambe(an, av, x, { { 8.6, 3.6, 2.2, 2.7 }, { 4.8, 3.6, 1.5, 1.7 }, { 1.2, 3.6 } }, robe)
			bloc(an, av .. "Pied", v(x, 0.8, 3.8), 1.9, 1.6, 2.2, OR)
		end
	end
	-- queue de poisson : grands anneaux du bleu au violet puis au rose, posée au sol puis relevée
	local q = A.courbe(v(0, 8.6, -1.8), v(0, 0.2, -5.4), v(0, 1.0, -14.6), v(0, 11.6, -13.4), 7)
	local teintes = { robe, robe, c("#6E50DC"), c("#6E50DC"), VIOLET, VIOLET, ROSE }
	local w = { 5.4, 5.2, 4.7, 4.0, 3.3, 2.6, 2.0 }
	for i = 1, 7 do
		local u = (q[i + 1] - q[i]).Unit
		A.os(an, "Queue" .. i, q[i] - u * 0.5, q[i + 1] + u * 0.25, w[i], w[i] * 1.02, teintes[i])
	end
	-- nageoire caudale en deux palmes
	for _, s in COTES do
		for i, t in { { 0.35, 4.6, 1.9 }, { 0.95, 4.4, 1.7 }, { 1.7, 3.4, 1.4 } } do
			local d = v(s[2] * t[1], 1, 0.1).Unit
			A.plat(an, "QueueNageoire" .. s[1] .. i, q[8] - d * 0.4, q[8] + d * t[2], t[3], 0.5 + 0.12 * i, i == 2 and CYAN or ROSE, Z)
		end
	end
	for i, t in { 0.36, 0.58 } do
		local o = q[math.floor(t * 7) + 1]
		bloc(an, "QueueNageoireDos" .. i, o + v(0, 2.9 - i * 0.4, -0.6), 0.6, 2.4, 2.4, CYAN, { cube = true, rot = rot(-35) })
	end
	A.os(an, "Cou", v(0, 11.6, 3.6), v(0, 15.4, 5.6), 3.5, 4.0, robe)
	local T = A.repere(v(0, 16.4, 6.6), -10)
	dans(an, "Tete", T, 0, 0, 0, 3.8, 3.6, 3.8, robe)
	chaine(an, "Museau", { p(T, 0, -0.5, 1.4), p(T, 0, -0.8, 3.9) }, { 2.7, 2.2 }, { 2.4, 2.0 }, robe)
	dans(an, "MuseauBout", T, 0, -0.85, 3.8, 2.4, 1.7, 1.0, clair)
	dans(an, "Nez", T, 0, -0.35, 4.35, 1.2, 0.6, 0.34, ROSE, CUBE)
	chaine(an, "Barbe", { p(T, 0, -1.7, 2.9), p(T, 0, -3.2, 3.0), p(T, 0, -4.4, 2.5) }, { 1.4, 1.1, 0.5 }, { 1.2, 1.0, 0.5 }, clair)
	A.regard(an, T, 1.78, 0.55, 1.6, 1.2, OR)
	for _, s in COTES do
		local x, n = s[2], s[1]
		chaine(an, "Oreille" .. n, { p(T, x * 1.7, 0.7, -0.8), p(T, x * 3.1, 0.6, -1.4), p(T, x * 4.1, 0.1, -1.6) }, { 1.1, 1.3, 0.7 }, { 0.6, 0.6, 0.5 }, robe, { cote = Vector3.yAxis })
		-- cornes annelées en arc vers l'arrière
		local k = A.courbe(p(T, x * 1.0, 1.4, 0.2), p(T, x * 1.4, 6.4, 1.2), p(T, x * 2.4, 8.6, -4.6), p(T, x * 3.0, 3.6, -6.0), 6)
		local l = { 1.9, 1.75, 1.6, 1.4, 1.15, 0.8 }
		for i = 1, 6 do
			local u = (k[i + 1] - k[i]).Unit
			local S = A.os(an, "Corne" .. n .. i, k[i] - u * 0.3, k[i + 1] + u * 0.15, l[i], l[i], clair)
			if i < 6 then
				A.bague(an, "CorneAnneau" .. n .. i, S, 0.5, 0.5, OR, nil, 0, 1.6)
			end
		end
	end
	A.astre(an, "EtoileFront", T * CFrame.new(v(0, 1.15, 2.0)), 0.95, 0.4, OR)
end)

-- 9. Dragon galaxie (Secret) : grand dragon dressé, ailes de nébuleuse, une planète à anneau au bout de la queue
ajouter("DragonGalaxie", 0, "Secret", function(an)
	local robe, clair, or_ = c("#4A36B4"), c("#F0C8FF"), OR
	A.tronc(an, "Corps", 9.6, -1.6, 7.0, 6.8, 9.0, robe, 12)
	A.tronc(an, "Epaules", 11.2, 3.0, 7.6, 7.6, 5.4, robe, 14)
	A.tronc(an, "Croupe", 8.4, -6.0, 7.2, 6.8, 5.0, robe, 6)
	bloc(an, "Ventre", v(0, 6.6, -1.6), 5.0, 1.4, 9.0, clair, { rot = rot(12) })
	bloc(an, "Poitrail", v(0, 10.8, 5.9), 4.8, 6.0, 1.3, clair, { rot = rot(-12) })
	for _, s in COTES do
		local x, av, ar = s[2], "PatteAv" .. s[1], "PatteAr" .. s[1]
		A.jambe(an, av, x * 2.9, { { 9.6, 3.6, 2.8, 3.4 }, { 5.2, 3.2, 2.3, 2.5 }, { 1.1, 4.0 } }, robe)
		A.jambe(an, ar, x * 3.1, { { 8.4, -6.0, 3.3, 4.8 }, { 4.8, -4.4, 2.5, 2.8 }, { 2.8, -7.0, 2.1, 2.3 }, { 0.9, -6.4 } }, robe)
		for _, l in { { av, 2.9, 4.6 }, { ar, 3.1, -5.8 } } do
			bloc(an, l[1] .. "Pied", v(x * l[2], 0.85, l[3]), 3.0, 1.7, 3.6, robe)
			for i = -1, 1 do
				bloc(an, l[1] .. "Griffe" .. (i + 2), v(x * l[2] + i * 0.95, 0.5, l[3] + 2.0), 0.6, 0.85, 0.9, or_, CUBE)
			end
		end
	end
	-- queue qui se relève ; au bout, la planète et son anneau
	local q = A.courbe(v(0, 8.6, -8.0), v(0, 3.6, -14.0), v(0, 6.0, -21.0), v(0, 13.0, -19.4), 6)
	chaine(an, "Queue", q, { 4.4, 3.6, 2.9, 2.3, 1.8, 1.5, 1.2 }, { 4.4, 3.6, 2.9, 2.3, 1.8, 1.5, 1.2 }, robe)
	local O = q[7] + v(0, 1.8, 0.2)
	bloc(an, "QueuePlanete", O, 4.0, 4.0, 4.0, ROSE)
	bloc(an, "QueuePlaneteBande", O + v(0, 0.7, 0), 4.14, 0.8, 4.14, CYAN, CUBE)
	A.anneau(an, "QueueAnneau", O, v(0.35, 1, 0.3), 3.7, 1.3, 0.35, 12, { or_ })
	-- cou dressé et crête : cinq grandes lames du rose au cyan
	local n = { v(0, 12.6, 3.4), v(0, 16.4, 5.8), v(0, 20.2, 5.6), v(0, 22.6, 6.6) }
	for i = 1, 3 do
		local u = (n[i + 1] - n[i]).Unit
		local S = A.os(an, "Cou" .. i, n[i] - u * 0.7, n[i + 1] + u * 0.4, 4.6 - 0.45 * i, 5.0 - 0.5 * i, robe)
		dans(an, "CouVentre" .. i, S.R, 0, -(5.0 - 0.5 * i) / 2, 0, 2.6 - 0.2 * i, 0.9, 3.4, clair)
	end
	-- la première lame tourne avec la tête
	for i, t in { { 22.6, 4.4, 2.8, ROSE }, { 19.6, 3.0, 3.2, VIOLET }, { 16.2, 2.0, 3.2, ROSE }, { 14.2, -0.8, 2.8, VIOLET }, { 12.4, -4.2, 2.4, ROSE }, { 10.8, -7.6, 2.0, VIOLET } } do
		local a, d = v(0, t[1], t[2]), v(0, 1, -0.75).Unit * t[3]
		local nom = i == 1 and "TeteCrete" or "Crete" .. i
		A.segment(an, nom .. "a", a - d * 0.3, a + d * 0.5, 0.8, 2.2, t[4], CUBE)
		A.segment(an, nom .. "b", a + d * 0.4, a + d, 0.7, 1.2, t[4], CUBE)
	end
	local T = A.repere(v(0, 23.6, 7.8), -8)
	dans(an, "Tete", T, 0, 0, 0, 5.6, 4.8, 5.0, robe)
	dans(an, "Museau", T, 0, -0.7, 3.8, 4.0, 2.6, 3.8, robe)
	dans(an, "MuseauBout", T, 0, 0.5, 5.1, 3.4, 1.0, 1.4, robe)
	dans(an, "Machoire", T, 0, -2.2, 3.0, 3.4, 1.1, 4.6, clair)
	A.regard(an, T, 2.6, 0.75, 2.2, 1.6, CYAN, true)
	for _, s in COTES do
		local x, m = s[2], s[1]
		dans(an, "Narine" .. m, T, x * 0.95, 0.6, 5.82, 0.7, 0.5, 0.2, ROSE, CUBE)
		dans(an, "Sourcil" .. m, T, x * 2.4, 2.0, 1.4, 1.4, 0.8, 2.8, VIOLET, { cube = true, rot = rot(-8) })
		dans(an, "Croc" .. m, T, x * 1.5, -1.9, 5.3, 0.6, 1.3, 0.6, A.BLANC, CUBE)
		chaine(an, "Corne" .. m, { p(T, x * 1.5, 2.0, -0.8), p(T, x * 2.4, 4.4, -2.6), p(T, x * 2.4, 7.4, -3.4), p(T, x * 2.0, 9.4, -2.6) }, { 1.6, 1.4, 1.1, 0.5 }, { 1.6, 1.4, 1.1, 0.5 }, or_)
		-- oreilles en nageoire
		for i, t in { { 4.2, 1.6, -2.6, ROSE }, { 4.4, 0.0, -2.8, VIOLET }, { 3.8, -1.5, -2.6, ROSE } } do
			A.segment(an, "Oreille" .. m .. i, p(T, x * 2.4, 0.5 * t[2], -1.2), p(T, x * (2.2 + t[1] * 0.75), t[2] * 1.7, t[3] * 1.5), 0.5, 1.5, t[4], { cube = true, cote = Z })
		end
		A.voile(an, m, v(x * 3.4, 14.0, 1.4), v(x * 9.0, 24.6, -1.6), v(x * 17.6, 23.6, -5.4), v(x * 3.2, 12.4, -5.0), v(x * 8.4, 8.0, -9.4), 7, 1.1, robe, { ROSE, VIOLET })
	end
end)

if _G.AnimVers then
	return A.zone(20, ANIMAUX, _G.AnimVers)
end
return A.zone(20, ANIMAUX)
