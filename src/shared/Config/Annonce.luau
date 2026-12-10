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
-- Le joueur qui attrape voit sa propre annonce une fois sa révélation finie (attribut EnSaut retombé), au plus tard
-- après ATTENTE_SOI secondes
Annonce.ATTENTE_SOI = 30

-- Son (Config/Sons.Annonce) : volume, vitesse
Annonce.SON_VOLUME = 0.6
Annonce.SON_VITESSE = 1

return Annonce
