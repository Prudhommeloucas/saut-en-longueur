-- Musique (musique_spawn, Sons et musique.md) : boucle jouée hors du couloir (spawn, enclos, stands), coupée en
-- fondu au-dessus du couloir, où l'ambiance du biome prend le relais. Son gratuit du Creator Store (bibliothèque
-- sous licence), inscrit au registre des sons.
local Musique = {}

Musique.SPAWN = "rbxassetid://1835450413" -- Little Toys (APM Music)
Musique.VOLUME = 0.25

-- Fondu à l'entrée et à la sortie du couloir (s)
Musique.FONDU = 2
-- Intervalle de vérification (s)
Musique.INTERVALLE = 0.5
-- Volume du groupe Musique de SoundService, créé s'il manque (la révélation le baisse pour les grands animaux)
Musique.VOLUME_GROUPE = 1

return Musique
