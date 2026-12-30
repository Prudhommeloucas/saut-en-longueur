-- Démarre les contrôleurs du joueur, dans l'ordre.
local Controleurs = script:WaitForChild("Controleurs")
require(script:WaitForChild("Interface")).demarrer()

local ORDRE = {
	"Audio", -- sons d'interface
	"Ambiance", -- ambiance du biome sous le joueur (zones du couloir)
	"Musique", -- musique du spawn, hors du couloir (après Ambiance, dont elle lit le biome)
	"Meteo", -- flocons, braises, feuilles, pluie… du biome sous le joueur (après Ambiance, dont elle lit le biome)
	"HudPrincipal", -- HUD permanent : boutons de menu, puissance, argent, sac à dos
	"SacADos", -- barre du sac à dos, liste des animaux du joueur, pose dans l'enclos
	"PanneauPuissance", -- réglage de la puissance, ouvert par le bouton Regler du HUD
	"EffetsVente", -- animal vendu : tampon « VENDU » sur sa carte, dislocation dans l'enclos
	"EcranAnimaux", -- enclos et sac à dos, ouvert par le bouton Animaux du HUD
	"HorsLigne", -- écran « Bon retour ! » : revenus de l'enclos pendant l'absence
	"EcranIndex", -- index des animaux, ouvert par le bouton Index du HUD
	"EcranBoutique", -- boutique en Robux, ouverte par le bouton Boutique du HUD
	"EcranVente", -- vente des animaux, ouvert sur l'anneau du stand de vente
	"JaugeSaut", -- jauge du mode saut (effet fictif)
	"CinemaSaut", -- habillage de la cinématique du saut : bandes, compteur, effets, sons
	"PoseCharge", -- pose de puissance de la charge, aussi sur les autres joueurs pendant leur charge
	"Revelation", -- révélation de l'animal attrapé, jouée par Saut entre l'atterrissage et le retour
	"AnnonceCapture", -- bandeau en haut quand un joueur du serveur attrape un secret ou un Titan
	"Notifications", -- messages du serveur en petits bandeaux, avec le son d'erreur ou de notification
	"Guide", -- premières minutes guidées : consigne en haut, chevrons et flèche vers la cible (T-801)
	"SautAuto", -- bouton Auto du passe « Saut automatique » (lu par Saut)
	"SautChanceux", -- offre « × 10 chance » pendant la jauge, badge de la chance du serveur (T-702)
	"Saut", -- mode saut : jauge, élan, vol, retour au spawn
	"MonstresRares", -- monstre légendaire du vol, 1 saut sur 100 000 000 (après Saut et CinemaSaut)
	"PoseSquat", -- mouvement du joueur à la machine à squat, barre sur les épaules (aussi chez les autres)
	"HudSquat", -- barre de progression du squat (niveau, sueur), à la place du sac à dos pendant les squats
	"PastilleSquat", -- pastille du squat (réflexe) : la toucher accélère les répétitions, badge du boost
	"CageSquat", -- panneau au-dessus de sa machine à squat : achat du niveau de cage suivant
	"Effets", -- effets du saut annoncés par le serveur : sable, confettis, appel parfait
	"DecorAnime", -- décor qui tourne, flotte, se balance ou pulse
	"SonsDecor", -- eau, lave, feu, vent et surprises du décor, entendus de près (après DecorAnime)
	"PromenadeAnimaux", -- animaux de l'enclos qui se promènent (bonds, pauses, joie), côté joueur
	"Enclos", -- panneau d'amélioration : invite du seul propriétaire, son de l'amélioration
	"Chaussures", -- stand de chaussures : visible du seul propriétaire, écran d'achat sur l'anneau
	"EffetsChaussures", -- effet à la course sous les chaussures de chaque joueur
	-- "Triche", -- bouton de test « FORCE +1000 » (Studio seulement) : retiré le 2026-12-16 à la demande de Mathieu
	-- (il couvrait la Boutique) ; remettre cette ligne pour le retrouver
}

for _, nom in ORDRE do
	require(Controleurs:WaitForChild(nom)).demarrer()
end
