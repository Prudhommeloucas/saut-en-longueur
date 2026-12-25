--!nocheck
-- Service Enclos : animaux, ventes, places, et demandes truquées
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3

local function mettre(s, p, animaux)
	s:donnees(p).animaux = animaux
end

return {
	{
		"cinq joueurs, cinq enclos ; un départ libère le sien",
		function(t)
			local s = t.nuage:serveur()
			local joueurs, vus = {}, {}
			for id = 1, 5 do
				joueurs[id] = s:jouer(id)
				local n = joueurs[id]:GetAttribute("Enclos")
				t.vrai(n and not vus[n], "enclos en double")
				vus[n] = true
			end
			s:partir(joueurs[3])
			t.attendre(1)
			t.egal(s:jouer(6):GetAttribute("Enclos"), 3, "enclos libéré")
		end,
	},
	{
		"poser, retirer, garder, vendre : le bon animal et le bon prix",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:donner(p, "Z1R1", true)
			s:donner(p, "Z1R2")
			s:donner(p, "Z1R3")
			t.egal(p:GetAttribute("AnimauxEnclos"), 1, "posés")
			t.egal(p:GetAttribute("RevenuParSeconde"), 1, "revenu")
			s:envoyer(p, "GarderAnimal", 2, "Z1R2", nil, nil, true)
			t.attendre(1)
			s:envoyer(p, "VendreAnimal", 1, "Z1R1") -- posé : refusé
			t.attendre(1)
			s:envoyer(p, "VendreAnimal", 2, "Z1R2") -- gardé : refusé
			t.attendre(1)
			s:envoyer(p, "VendreAnimal", 2, "Z1R3") -- pas le bon numéro : refusé
			t.attendre(1)
			t.egal(#s:donnees(p).animaux, 3, "animaux après les refus")
			local avant = s:argent(p).Value
			s:envoyer(p, "VendreAnimal", 3, "Z1R3")
			t.attendre(0.1)
			t.proche(s:argent(p).Value, avant + 5 * 20, 2, "prix de vente")
			t.egal(#s:donnees(p).animaux, 2, "animaux")
		end,
	},
	{
		"double clic sur vendre : payé une fois",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			mettre(s, p, { { espece = "Z1R3", dansEnclos = false }, { espece = "Z1R3", dansEnclos = false } })
			s:envoyer(p, "VendreAnimal", 1, "Z1R3")
			s:envoyer(p, "VendreAnimal", 1, "Z1R3")
			s:envoyer(p, "VendreTout")
			t.attendre(0.1)
			t.egal(s:argent(p).Value, 100, "argent")
			t.egal(#s:donnees(p).animaux, 1, "animaux")
		end,
	},
	{
		"vendre tout laisse les animaux posés et gardés",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			mettre(s, p, {
				{ espece = "Z1R1", dansEnclos = true },
				{ espece = "Z1R2", dansEnclos = false, garde = true },
				{ espece = "Z1R3", dansEnclos = false },
				{ espece = "Z1R3", dansEnclos = false },
			})
			s:envoyer(p, "VendreTout")
			t.attendre(0.1)
			t.egal(s:argent(p).Value, 200, "argent")
			t.egal(#s:donnees(p).animaux, 2, "animaux restants")
		end,
	},
	{
		"enclos plein : refusé, et dix places de plus avec le passe",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			for _ = 1, 11 do
				s:donner(p, "Z1R1", true)
			end
			t.egal(p:GetAttribute("AnimauxEnclos"), 10, "posés")
			p:SetAttribute("PasseGrandEnclos", true)
			t.attendre(1)
			t.egal(p:GetAttribute("PlacesEnclos"), 20, "places")
			s:envoyer(p, "RangerAnimal", 11, "Z1R1", nil, nil, true)
			t.attendre(0.1)
			t.egal(p:GetAttribute("AnimauxEnclos"), 11, "posés avec le passe")
		end,
	},
	{
		"agrandir : payé une fois, refusé sans argent, arrêté au dernier niveau",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:envoyer(p, "AmeliorerEnclos")
			t.attendre(1)
			t.egal(p:GetAttribute("NiveauEnclos"), 1, "sans argent")
			s:argent(p).Value = 15
			s:envoyer(p, "AmeliorerEnclos")
			s:envoyer(p, "AmeliorerEnclos")
			t.attendre(1)
			t.egal(p:GetAttribute("NiveauEnclos"), 2, "niveau")
			t.egal(s:argent(p).Value, 5, "argent")
			s:argent(p).Value = 1e40
			for _ = 1, 40 do
				s:envoyer(p, "AmeliorerEnclos")
				t.attendre(1)
			end
			t.egal(p:GetAttribute("NiveauEnclos"), #s:config("Enclos").NIVEAUX, "dernier niveau")
		end,
	},
	{
		"position truquée (NaN, infini, loin) : l'animal reste dans l'enclos et le profil se sauve",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			local nan, inf = 0 / 0, math.huge
			for i, position in { Vector3.new(nan, 0, nan), Vector3.new(inf, 0, -inf), Vector3.new(1e9, 0, 1e9) } do
				s:donner(p, "Z1R1")
				t.attendre(0.3)
				s:envoyer(p, "RangerAnimal", i, "Z1R1", nil, nil, true, position)
				t.attendre(0.3)
				local a = s:donnees(p).animaux[i]
				t.egal(a.dansEnclos, true, "posé")
				t.vrai(math.abs(a.x) <= 30 and math.abs(a.z) <= 20, `hors de l'enclos : {a.x}, {a.z}`)
			end
			s:partir(p)
			t.attendre(5)
			t.egal(#t.profil(1).animaux, 3, "animaux sauvés")
		end,
	},
	{
		"demandes folles : aucune erreur, rien de gagné",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:donner(p, "Z1R1")
			local fous = { 0 / 0, -1, 0, 1.5, math.huge, "1", {}, true, Vector3.new(1, 2, 3) }
			for _, nom in
				{
					"LancerSaut",
					"AnneauSaut",
					"ChoisirPuissance",
					"RecupererIndex",
					"AmeliorerEnclos",
					"AcheterChaussures",
					"PorterChaussures",
					"DemanderChaussures",
					"AmeliorerCage",
					"ToucherPastille",
					"DemanderAnimaux",
					"RangerAnimal",
					"TenirAnimal",
					"VendreAnimal",
					"VendreTout",
					"GarderAnimal",
					"ChoisirCadeau",
					"ActiverSautChanceux",
					"TricheForce",
				}
			do
				if nom == "VendreTout" then
					continue
				end
				for _, v in fous do
					s:envoyer(p, nom, v, v, v, v, v, v)
					t.attendre(0.4)
				end
				s:envoyer(p, nom)
				t.attendre(0.4)
			end
			t.egal(s:argent(p).Value, 0, "argent")
			t.egal(s:donnees(p).squat.niveau, 1, "niveau")
			t.egal(#s:donnees(p).animaux, 1, "animaux")
			s:partir(p)
			t.attendre(5)
			t.egal(t.profil(1)._verrou, nil, "profil pas sauvé")
		end,
	},
}
