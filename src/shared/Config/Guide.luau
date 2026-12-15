-- Premières minutes guidées (T-801, Conception/Premières minutes.md) : étapes, réglages des flèches et de la bulle.
-- Le service Guide fait avancer l'étape (profil : guide) et la pose sur le joueur (attributs EtapeGuide, GuidePret) ;
-- le contrôleur Guide montre la consigne et les flèches de l'étape.
local Guide = {}

-- Étapes, dans l'ordre. cle : nom envoyé à l'entonnoir d'AnalyticsService et suffixe du texte (Textes.GUIDE_<cle>) ;
-- cible : où pointe la flèche (contrôleur Guide) ; nil : pas de flèche (la consigne suffit, ou rien n'est montré).
Guide.ETAPES = {
	{ cle = "AIRE", cible = "Aire" }, -- 1. courir vers l'aire de saut
	{ cle = "SAUT" }, -- 2. premier saut (la jauge et le vol ont leurs propres consignes) : rien de plus
	{ cle = "POSER", cible = "Enclos" }, -- 3. poser son premier animal dans l'enclos
	{ cle = "RESSAUTER", cible = "Aire" }, -- 4. deuxième saut
	{ cle = "MACHINE", cible = "Machine" }, -- 5. monter sur sa machine à squat
	{ cle = "PASTILLE" }, -- 6. toucher une pastille (elle se voit d'elle-même)
	{ cle = "CAGE", cible = "Cage" }, -- 7. acheter la cage suivante (dès qu'il a l'argent)
	{ cle = "CHAUSSURES", cible = "Chaussures" }, -- 8. acheter les Baskets (dès qu'il a l'argent)
	{ cle = "ENCLOS", cible = "Agrandir" }, -- 9. agrandir l'enclos (dès qu'il a l'argent)
}
Guide.FIN = #Guide.ETAPES + 1 -- valeur du profil quand le guide est fini (ou n'a jamais servi : ancien joueur)

Guide.INTERVALLE = 0.5 -- s entre deux vérifications du serveur
Guide.PASTILLE_MAX = 15 -- s sur la machine à l'étape 6 : passée même sans pastille touchée
Guide.BRAVO_DUREE = 4 -- s d'affichage de « Bravo » à la fin

-- Flèches (contrôleur Guide)
Guide.COULEUR = Color3.fromHex("FFD43B") -- jaune vif des chevrons et de la grosse flèche
Guide.CONTOUR = Color3.fromHex("1B1B2F") -- contour sombre de la grosse flèche
Guide.CHEVRONS = "rbxassetid://101049722743075" -- texture des chevrons au sol (Registre des images, assets/images/interface/guide)
Guide.CHEVRONS_LARGEUR = 2.2 -- studs
Guide.CHEVRONS_LONGUEUR = 2.5 -- studs par motif
Guide.CHEVRONS_VITESSE = 1.2 -- motifs par seconde
Guide.CHEVRONS_PRES = 10 -- studs : plus de chevrons quand le joueur est aussi près de la cible
Guide.FLECHE_HAUTEUR = 7 -- studs au-dessus de la cible
Guide.FLECHE_TAILLE = 3 -- studs (largeur de la pointe)
Guide.FLECHE_REBOND = 1 -- studs d'amplitude
Guide.FLECHE_PERIODE = 1.1 -- s par rebond

-- Bulle de consigne (en haut au centre, sous les boutons du haut)
Guide.BULLE_HAUT = 70 -- px depuis le haut de l'écran (échelle 1)
Guide.BULLE_FOND = Color3.fromHex("2A2D3A")
Guide.BULLE_VALIDEE = Color3.fromHex("3DCB6C") -- fond pendant le « ✓ » d'une étape finie
Guide.VALIDEE_DUREE = 1.2 -- s du « ✓ » avant la consigne suivante

return Guide
