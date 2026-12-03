-- Effets visuels du saut (T-111). Les effets eux-mêmes (particules, traînée) sont construits dans Studio
-- et rangés dans ReplicatedStorage.Assets.Effets ; ici, seulement les réglages lus par le code.
local Effets = {}

-- Secondes avant de retirer un effet ponctuel (le temps que ses particules retombent)
Effets.DUREE = 6

-- La gerbe de sable grossit avec la distance du saut (service Saut), bornée
Effets.SABLE_ECHELLE_MIN = 0.6
Effets.SABLE_ECHELLE_MAX = 2.5

-- Traînée du corps, de la tête aux hanches : écart entre ses deux attaches (studs)
Effets.TRAINEE_HAUTEUR = 2.2

-- Couleur de la traînée du corps
Effets.TRAINEE_NORMALE = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 160, 60))

return Effets
