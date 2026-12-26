-- Premières minutes guidées (T-801, Conception/Premières minutes.md) : étapes, rappels, réglages des flèches et de la bulle.
-- Le service Guide fait avancer l'étape (profil : guide) et la pose sur le joueur (attributs EtapeGuide, GuidePret,
-- RappelGuide) ; le contrôleur Guide montre la consigne et les flèches.
local Guide = {}

-- Icônes de la bulle (Registre des images, icônes du HUD)
local PORTEE = "rbxassetid://129568656812547" -- flèche dorée vers un drapeau
local ENCLOS = "rbxassetid://89087075470633" -- clôture
local FORCE = "rbxassetid://92615896778042" -- bras (autocollant de P3)
local BASKET = "rbxassetid://101150828758335" -- basket à ressort

-- Étapes, dans l'ordre. cle : nom envoyé à l'entonnoir d'AnalyticsService et suffixe du texte (Textes.GUIDE_<cle>) ;
-- cible : où pointe la flèche (contrôleur Guide) ; nil : pas de flèche (la consigne suffit, ou rien n'est montré) ;
-- icone : image à gauche du texte de la bulle.
Guide.ETAPES = {
	{ cle = "AIRE", cible = "Aire", icone = PORTEE }, -- 1. courir vers l'aire de saut
	{ cle = "SAUT" }, -- 2. premier saut (la jauge et le vol ont leurs propres consignes) : rien de plus
	{ cle = "POSER", cible = "Enclos", icone = ENCLOS }, -- 3. poser son premier animal dans l'enclos
	{ cle = "RESSAUTER", cible = "Aire", icone = PORTEE }, -- 4. deuxième saut
	{ cle = "MACHINE", cible = "Machine", icone = FORCE }, -- 5. monter sur sa machine à squat
	{ cle = "PASTILLE", icone = FORCE }, -- 6. toucher une pastille (elle se voit d'elle-même)
	{ cle = "CAGE", cible = "Cage", icone = FORCE }, -- 7. acheter la cage suivante (dès qu'il a l'argent)
	{ cle = "CHAUSSURES", cible = "Chaussures", icone = BASKET }, -- 8. acheter les Baskets (dès qu'il a l'argent)
	{ cle = "ENCLOS", cible = "Agrandir", icone = ENCLOS }, -- 9. agrandir l'enclos (dès qu'il a l'argent)
}
Guide.FIN = #Guide.ETAPES + 1 -- valeur du profil quand le guide est fini (ou n'a jamais servi : ancien joueur)

Guide.INTERVALLE = 0.5 -- s entre deux vérifications du serveur
Guide.PASTILLE_MAX = 15 -- s sur la machine à l'étape 6 : passée même sans pastille touchée
Guide.BRAVO_DUREE = 4 -- s d'affichage de « Bravo » à la fin

-- Rappels : une fois chacun par profil (rappels[cle] = true), montrés à la place de la consigne pendant duree secondes,
-- dès l'étape RAPPELS_DES. Texte : Textes.RAPPEL_<cle>. La première nouvelle zone n'a pas de rappel : la bannière du
-- vol et l'index suffisent.
--   MUTE : premier animal muté (en principe le 3e attrapé, Config/Animaux.DEBUT), après sa révélation ;
--   PLEIN : enclos plein avec un animal au moins dans le sac à dos (le sac n'a pas de limite) ; flèche vers le marchand.
Guide.RAPPELS = {
	MUTE = { duree = 6, icone = "rbxassetid://112275876993455" }, -- liasse (autocollant de P3)
	PLEIN = { duree = 12, icone = "rbxassetid://113518508125210", cible = "Vente" }, -- étiquette de vente
}
Guide.RAPPELS_DES = 4 -- étape à partir de laquelle un rappel peut passer (le premier animal est posé)

-- Flèches (contrôleur Guide)
Guide.COULEUR = Color3.fromHex("FFD43B") -- jaune vif des chevrons et de la grosse flèche
Guide.CONTOUR = Color3.fromHex("1B1B2F") -- contour sombre de la grosse flèche
Guide.CHEVRONS = "rbxassetid://101049722743075" -- texture des chevrons au sol (Registre des images, assets/images/interface/guide)
Guide.CHEVRONS_LARGEUR = 2.2 -- studs
Guide.CHEVRONS_LONGUEUR = 2.5 -- studs par motif
Guide.CHEVRONS_VITESSE = 1.2 -- motifs par seconde
Guide.CHEVRONS_PRES = 10 -- studs : plus de chevrons quand le joueur est aussi près de la cible
Guide.FLECHE_HAUTEUR = 7 -- studs au-dessus de la cible
Guide.FLECHE_TAILLE = 3 -- studs (largeur de la pointe), cubes à plots comme la map
Guide.FLECHE_TOUR = 4 -- s pour un tour sur elle-même
Guide.FLECHE_REBOND = 1 -- studs d'amplitude
Guide.FLECHE_PERIODE = 1.1 -- s par rebond

-- Consigne des anneaux pendant le vol (contrôleur Saut, H-042) : aux sauts faits jusqu'à cette étape comprise
Guide.ANNEAUX_JUSQUA = 4

-- Bulle (en haut au centre), au style des écrans (Style, D-57) : bleu nuit pour une consigne, vert pour une étape finie,
-- or pour un rappel. Sur téléphone, plus petite et tout en haut, dans la bande de Roblox (vide au
-- centre), pour laisser voir le jeu (H-042).
Guide.BULLE_HAUT = 70 -- px depuis le haut de l'écran
Guide.BULLE_HAUT_TACTILE = 8 -- px depuis le vrai haut de l'écran
Guide.BULLE_FACTEUR_TACTILE = 0.8 -- × l'échelle des écrans
Guide.BULLE_ECART_ANNONCE = 8 -- px sous le bandeau d'AnnonceCapture ou les bandeaux de Notifications : la bulle descend tant qu'ils sont affichés
Guide.BULLE_GLISSE = 12 -- vitesse à laquelle la bulle descend ou remonte (plus grand : plus vite)
Guide.CASE_TAILLE = 54 -- px, case de l'icône, qui déborde à gauche de la bulle
Guide.PLOT_TAILLE = 10 -- px, plots de l'avancement (un par étape, en or quand elle est faite)
Guide.ICONE_VALIDEE = "rbxassetid://99765229470223" -- coche verte (hud_valider)
Guide.VALIDEE_DUREE = 1.2 -- s du « Bien joué ! » avant la consigne suivante

return Guide
