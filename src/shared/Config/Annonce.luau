-- Annonce au serveur (Effets visuels.md, Sons et musique.md : `annonce_serveur`) : quand un joueur attrape un animal
-- assez rare, tout le serveur voit un bandeau en haut de l'écran et entend une fanfare courte. Envoyée par le service
-- Capture (événement AnnonceCapture), montrée par le contrôleur AnnonceCapture.
local Annonce = {}

-- Ce qui déclenche l'annonce : un secret (rang 0), ou une de ces tailles, ou une de ces mutations
Annonce.SECRET = true
Annonce.TAILLES = { Titan = true }
Annonce.MUTATIONS = {} -- par exemple { Galaxie = true }

-- Bandeau
Annonce.DUREE = 6 -- s à l'écran, entrée et sortie comprises
Annonce.ENTREE = 0.45 -- s de la glissade d'entrée (et de sortie)
Annonce.FILE_MAX = 4 -- annonces gardées en attente au plus (les plus vieilles sautent)
-- Pendant un saut et sa révélation, l'écran est masqué : l'annonce attend (H-034)
Annonce.APRES_SAUT = 1.2 -- s d'écran visible avant de montrer une annonce (plus que la pause entre deux sauts automatiques)
Annonce.DUREE_LUE = 3 -- s ; masquée par un saut avant ce temps, l'annonce repasse après lui

-- Son (Config/Sons.Annonce) : volume, vitesse
Annonce.SON_VOLUME = 0.6
Annonce.SON_VITESSE = 1

return Annonce
