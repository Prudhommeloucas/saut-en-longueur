--!nocheck
-- Squat, saut, chaussures, index, revenus, guide, classements, machines
local function classement(t, nom, userId)
	return t.nuage:lire("SautEnLongueur_Classement" .. nom, tostring(userId))
end

-- Profil complet d'un joueur parti il y a `absence` secondes avec un animal posé (1 $/s)
local function profilAbsent(t, absence, autres)
	local d = {
		version = 4,
		derniereSauvegarde = t.heure() - absence,
		pieces = 0,
		record = 0,
		guide = 10,
		animaux = { { espece = "Z1R1", dansEnclos = true, x = 0, z = 0 } },
	}
	for k, v in autres or {} do
		d[k] = v
	end
	return d
end

return {
	{
		"squat : sueur et niveaux seulement sur sa propre machine",
		function(t)
			local s = t.nuage:serveur()
			local p, q = s:jouer(1), s:jouer(2)
			s:surMachine(p)
			s:placer(q, s.workspace.Enclos1.PosteSquat.Machine.PrimaryPart.Position + p.Character.PrimaryPart.Size)
			t.attendre(30)
			t.proche(s:donnees(p).squat.niveau, 13, 2, "niveau après 30 s") -- 60 répétitions, 4,5 de sueur par niveau
			t.egal(p:GetAttribute("PuissanceMax"), 39 + s:donnees(p).squat.niveau, "puissance")
			t.egal(s:donnees(q).squat.niveau, 1, "sur la machine d'un autre")
		end,
	},
	{
		"cage : achat payé, refusé sans argent et pendant les squats",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			local prix = s:config("Squat").prixCage(2)
			s:argent(p).Value = prix
			s:surMachine(p)
			s:envoyer(p, "AmeliorerCage")
			t.attendre(1)
			t.egal(s:donnees(p).squat.cage, 1, "pendant les squats")
			s:auStand(p)
			s:envoyer(p, "AmeliorerCage")
			t.attendre(1)
			s:envoyer(p, "AmeliorerCage")
			t.attendre(1)
			t.egal(s:donnees(p).squat.cage, 2, "cage")
			t.egal(s:argent(p).Value, 0, "argent")
		end,
	},
	{
		"machine posée : suit la cage, même pour un joueur arrivé avant le démarrage du code",
		function(t)
			local tot
			local s = t.nuage:serveur({
				avantDemarrage = function(s)
					tot = s:arriver(1)
				end,
			})
			t.attendre(3)
			t.vrai(s:donnees(tot), "joueur arrivé tôt pas chargé")
			local tard = s:jouer(2)
			for _, p in { tot, tard } do
				s:donnees(p).squat.cage = 3
				s:argent(p).Value = 1e6
				s:envoyer(p, "AmeliorerCage")
				t.attendre(1)
				local machine = s.workspace["Enclos" .. p:GetAttribute("Enclos")].PosteSquat.Machine
				t.egal(machine:GetAttribute("Machine"), "Fer", `machine du joueur {p.UserId}`)
			end
		end,
	},
	{
		"saut : un animal de la bonne sous-zone, record, puis fin du saut",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:donnees(p).squat.niveau = 400
			s:service("Squats").ajouterSueur(p, 1)
			t.attendre(0.1)
			s:sauter(p)
			local espece = s:donnees(p).animaux[1].espece
			t.egal(espece:match("^Z(%d+)"), "2", "zone de " .. espece) -- 219 m : zone 2
			t.proche(p:GetAttribute("Record"), 219.5, 0.01, "record")
			t.egal(p.leaderstats:FindFirstChild("Record (m)").Value, 219, "record affiché")
			t.egal(p:GetAttribute("EnSaut"), nil, "encore en saut")
			t.vrai(s:donnees(p).index.trouves[espece], "index")
		end,
	},
	{
		"saut refusé loin de l'aire, anneaux bornés, pas deux sauts à la fois",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:envoyer(p, "LancerSaut")
			t.attendre(12)
			t.egal(#s:donnees(p).animaux, 0, "saut depuis le spawn")
			s:placer(p, s.workspace.AireSaut.Position)
			s:envoyer(p, "LancerSaut")
			s:envoyer(p, "LancerSaut")
			t.attendre(2)
			for n = 1, 50 do
				s:envoyer(p, "AnneauSaut", n)
				s:envoyer(p, "AnneauSaut", n)
			end
			t.attendre(15)
			t.egal(#s:donnees(p).animaux, 1, "animaux")
			t.proche(p:GetAttribute("Record"), 20 * 1.06, 0.01, "record avec trois anneaux")
		end,
	},
	{
		"chaussures : dans l'ordre, au stand, payées une fois",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:argent(p).Value = 100
			s:envoyer(p, "AcheterChaussures", "Baskets")
			t.attendre(1)
			t.egal(p:GetAttribute("Chaussures"), "Chaussons", "loin du stand")
			s:auStand(p)
			s:envoyer(p, "AcheterChaussures", "Crampons")
			t.attendre(1)
			t.egal(p:GetAttribute("Chaussures"), "Chaussons", "dans le désordre")
			s:envoyer(p, "AcheterChaussures", "Baskets")
			t.attendre(1)
			s:envoyer(p, "AcheterChaussures", "Baskets")
			t.attendre(1)
			t.egal(p:GetAttribute("Chaussures"), "Baskets", "paire portée")
			t.egal(s:argent(p).Value, 86, "argent")
			s:envoyer(p, "PorterChaussures", "Crampons")
			t.attendre(1)
			t.egal(p:GetAttribute("Chaussures"), "Baskets", "paire pas possédée")
		end,
	},
	{
		"index : page complète payée une fois, bonus gardé au retour",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:donner(p, "Z1R1", true)
			local trouves = s:donnees(p).index.trouves
			for r = 1, 7 do
				trouves["Z1R" .. r] = { ["Aucune:Normale"] = true }
			end
			s:envoyer(p, "RecupererIndex", 1)
			t.attendre(0.1)
			t.egal(p:GetAttribute("BonusIndex"), 0, "page incomplète")
			trouves.Z1R8 = { ["Aucune:Normale"] = true }
			local avant = s:argent(p).Value
			s:envoyer(p, "RecupererIndex", 1)
			s:envoyer(p, "RecupererIndex", 1)
			t.attendre(0.1)
			t.proche(s:argent(p).Value, avant + 1800, 40, "coffre")
			t.egal(p:GetAttribute("RevenuParSeconde"), 1.02, "revenu avec le bonus")
			s:partir(p)
			t.attendre(5)
			t.egal(s:jouer(1):GetAttribute("BonusIndex"), 0.02, "bonus au retour")
		end,
	},
	{
		"revenus : versés chaque seconde, centimes compris",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:donner(p, "Z1R1", true)
			p:SetAttribute("PassePieces", true)
			t.attendre(1)
			local avant = s:argent(p).Value
			t.attendre(100)
			t.proche(s:argent(p).Value - avant, 200, 5, "revenus de 100 s avec Argent × 2")
		end,
	},
	{
		"hors ligne : absence payée une fois, plafond de 2 h",
		function(t)
			t.poserProfil(1, profilAbsent(t, 1000))
			t.poserProfil(2, profilAbsent(t, 50000))
			t.poserProfil(3, profilAbsent(t, 30))
			local s = t.nuage:serveur()
			for id, attendu in { 1000, 7200, 0 } do
				local p = s:jouer(id)
				t.proche(s:argent(p).Value, attendu, 10, "gains du joueur " .. id)
				s:partir(p)
				t.attendre(5)
				p = s:jouer(id)
				t.proche(s:argent(p).Value, attendu, 15, "payés deux fois au joueur " .. id)
			end
		end,
	},
	{
		"hors ligne : les passes comptent même si Roblox répond lentement",
		function(t)
			t.poserProfil(1, profilAbsent(t, 50000))
			local s = t.nuage:serveur()
			local passes = s:config("Passes").LISTE
			t.nuage.passes[1] = { [passes.Pieces.id] = true, [passes.Repos.id] = true }
			t.nuage.delaiPasse[passes.Pieces.id] = 3 -- « Argent × 2 » répond après « Repos prolongé »
			local p = s:jouer(1)
			t.attendre(5)
			t.proche(s:argent(p).Value, 43200 * 2, 30, "gains avec Repos prolongé et Argent × 2")
		end,
	},
	{
		"hors ligne : partir avant le versement ne fait pas perdre l'absence",
		function(t)
			t.poserProfil(1, profilAbsent(t, 5000))
			local s = t.nuage:serveur()
			for _, passe in s:config("Passes").LISTE do
				t.nuage.delaiPasse[passe.id] = 6
			end
			local p = s:jouer(1)
			s:partir(p)
			t.attendre(5)
			p = s:jouer(1)
			t.attendre(10)
			t.proche(s:argent(p).Value, 5000, 40, "gains de l'absence")
		end,
	},
	{
		"guide : un joueur neuf commence, un ancien ne voit rien",
		function(t)
			t.poserProfil(2, profilAbsent(t, 10, { guide = 0 }))
			local s = t.nuage:serveur()
			local neuf, ancien = s:jouer(1), s:jouer(2)
			t.egal(neuf:GetAttribute("EtapeGuide"), 1, "joueur neuf")
			t.egal(ancien:GetAttribute("EtapeGuide"), nil, "ancien joueur")
			s:sauter(neuf)
			t.attendre(1)
			t.egal(neuf:GetAttribute("EtapeGuide"), 3, "après le premier saut")
		end,
	},
	{
		"classements : les quatre scores sont écrits au départ du joueur",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			t.attendre(20)
			s:sauter(p)
			s:donner(p, "Z1R3", true)
			s:acheter(p, "Argent15")
			t.attendre(20)
			local temps = s:service("Donnees").tempsDeJeu(p)
			s:partir(p)
			t.attendre(10)
			t.vrai(classement(t, "Record", 1) >= 2000, "record")
			t.vrai((classement(t, "Revenu", 1) or 0) > 0, "revenu")
			t.egal(classement(t, "Robux", 1), 24, "Robux")
			t.proche(classement(t, "Temps", 1), temps, 2, "temps de jeu")
		end,
	},
	{
		"classements : écrits aussi à l'arrêt du serveur",
		function(t)
			local s = t.nuage:serveur()
			for id = 1, 5 do
				s:jouer(id)
			end
			t.attendre(30)
			for id = 1, 5 do
				s:acheter(s.services.Players:GetPlayerByUserId(id), "Argent15")
			end
			s:eteindre()
			for id = 1, 5 do
				t.egal(classement(t, "Robux", id), 24, "Robux du joueur " .. id)
				t.vrai(classement(t, "Temps", id) >= 28, "temps du joueur " .. id)
			end
		end,
	},
	{
		"classement : un score ne descend jamais",
		function(t)
			t.nuage:ecrire("SautEnLongueur_ClassementRecord", "1", 999999)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:sauter(p)
			s:partir(p)
			t.attendre(10)
			t.egal(classement(t, "Record", 1), 999999, "record")
		end,
	},
	{
		"prix : cages, chaussures et enclos de plus en plus chers",
		function(t)
			local s = t.nuage:serveur()
			local Squat = s:config("Squat")
			for c = 2, #Squat.CAGES do
				t.vrai(Squat.prixCage(c) > Squat.prixCage(c - 1), "cage " .. c)
			end
			for _, liste in { s:config("Chaussures").PAIRES, s:config("Enclos").NIVEAUX } do
				for i = 2, #liste do
					t.vrai(liste[i].prix > liste[i - 1].prix, liste[i].nom)
				end
			end
		end,
	},
}
