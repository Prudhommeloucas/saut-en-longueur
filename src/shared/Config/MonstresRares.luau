-- Monstres légendaires du vol (H-058, idée de Mathieu) : une fois sur CHANCE sauts, un monstre géant surgit autour du
-- joueur pendant son vol, avec une scène démesurée (bandes noires, caméra large, secousses, rugissement). Rien à gagner :
-- c'est un moment à voir, annoncé à tout le serveur. Tiré par le service Saut au lancer, joué par le contrôleur
-- MonstresRares. Effets visuels.md, « Monstres légendaires ».
local MonstresRares = {}

MonstresRares.CHANCE = 100_000_000 -- un saut sur CHANCE

-- Ordre du tirage (une chance égale chacun une fois le monstre tiré) ; nom affiché et couleur du bandeau
MonstresRares.LISTE = { "VerDesSables", "TitanDeLave", "SerpentCeleste" }
MonstresRares.MONSTRES = {
	VerDesSables = { nom = "VER DES SABLES COLOSSAL", couleur = Color3.fromHex("#E8B04A") },
	TitanDeLave = { nom = "TITAN DE LAVE", couleur = Color3.fromHex("#FF5A1F") },
	SerpentCeleste = { nom = "SERPENT CÉLESTE", couleur = Color3.fromHex("#6FE3FF") },
}

-- Scène : elle commence DEBUT s après le décollage et dure la durée du vol moins MARGE (bornée), pour finir avant
-- l'atterrissage et sa révélation
MonstresRares.DEBUT = 0.35
MonstresRares.MARGE = 1.1
MonstresRares.DUREE_MIN = 2.4
MonstresRares.DUREE_MAX = 5
MonstresRares.ENTREE_CAMERA = 0.45 -- s pour passer au plan large du monstre, et autant pour en revenir
MonstresRares.CHAMP = 85 -- champ de la caméra pendant la scène

-- Sons (Pro Sound Effects, sons offerts par Roblox ; registre des sons)
MonstresRares.SONS = {
	Rugissement = "rbxassetid://9113980319", -- Creature Mix Giant Crab Monster Roar Growl 1
	Grondement = "rbxassetid://9125471073", -- Creature Growls Lion Deep Guttural Rumbling 6
	Raclement = "rbxassetid://9118666385", -- Rock Scrape Deep Grinding Impacts 13
	Impact = "rbxassetid://9114036511", -- Deep Impacts 7, comme l'impulsion du saut
	Feu = "rbxassetid://127373861091178", -- fireblast_mushroom_03, comme la mutation Flamme
	Etincelles = "rbxassetid://117011707307950", -- Glitter Sparkle Magic Sound
	Fanfare = "rbxassetid://1846126524", -- Fanfare Announcement (APM), comme l'annonce au serveur
}

return MonstresRares
