--!nocheck
-- Service Donnees : ne rien perdre, ne rien doubler (Réalisation/Sauvegarde.md)

-- Fait échouer les écritures de profils tant que `condition` est vraie
local function panneProfils(t, genre)
	t.nuage.panne = function(nom)
		return if nom == "SautEnLongueur_Joueurs" then genre else nil
	end
end

local function profilV1()
	return {
		version = 1,
		creeLe = 5,
		derniereSauvegarde = 0,
		pieces = 1234,
		record = 88.5,
		gemmes = 9,
		compagnons = { "Chat" },
		index = {
			chance = 2,
			pages = { ["zone:3"] = true, ["oeuf:1"] = true },
			trouves = {
				Griffon = { ["Aucune:Normale"] = true },
				DragonCerfVolant = { ["Dore:Normale"] = true },
				NarvalCosmique = { ["Aucune:Titan"] = true },
			},
		},
		animaux = { { espece = "Griffon", dansEnclos = false }, { espece = "LionDeLOrage", dansEnclos = false } },
	}
end

return {
	{
		"quitter puis revenir garde toute la progression",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:argent(p).Value = 5000
			s:donner(p, "Z1R3", true)
			s:auStand(p)
			s:envoyer(p, "AcheterChaussures", "Baskets")
			t.attendre(1)
			s:envoyer(p, "AmeliorerEnclos")
			s:envoyer(p, "AmeliorerCage")
			t.attendre(1)
			s:sauter(p)
			local d = s:donnees(p)
			local argent, record, captures = s:argent(p).Value, p:GetAttribute("Record"), d.captures
			t.vrai(record > 0 and captures == 1, "le saut n'a rien donné")
			s:partir(p)
			t.attendre(5)
			t.egal(t.profil(1)._verrou, nil, "verrou après le départ")

			local s2 = t.nuage:serveur()
			local q = s2:jouer(1)
			local e = s2:donnees(q)
			t.vrai(s2:argent(q).Value >= argent, "argent perdu")
			t.egal(q:GetAttribute("Record"), record, "record")
			t.egal(e.captures, captures, "captures")
			t.egal(#e.animaux, 2, "animaux")
			t.egal(e.animaux[1].dansEnclos, true, "animal posé")
			t.egal(q:GetAttribute("Chaussures"), "Baskets", "paire portée")
			t.egal(q:GetAttribute("NiveauEnclos"), 2, "enclos")
			t.egal(q:GetAttribute("NiveauCage"), 2, "cage")
		end,
	},
	{
		"changer de serveur aussitôt attend la sauvegarde du premier",
		function(t)
			local a, b = t.nuage:serveur(), t.nuage:serveur()
			t.nuage.latence = 2 -- DataStore lent
			local p = a:jouer(1)
			t.attendre(200)
			a:argent(p).Value = 777
			a:partir(p)
			local q = b:jouer(1)
			t.vrai(b:donnees(q), "profil pas chargé")
			t.egal(b:argent(q).Value, 777, "argent")
		end,
	},
	{
		"revenir aussitôt sur le même serveur garde la partie",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:argent(p).Value = 321
			s:partir(p)
			local q = s:jouer(1)
			t.egal(s:argent(q).Value, 321, "argent")
		end,
	},
	{
		"même joueur sur deux serveurs : le second est renvoyé, la partie du premier reste",
		function(t)
			local a, b = t.nuage:serveur(), t.nuage:serveur()
			local p = a:jouer(1)
			a:argent(p).Value = 50
			b:jouer(1)
			t.vrai(b.expulses[1], "le second serveur a accepté le joueur")
			t.attendre(200)
			t.egal(a.expulses[1], nil, "premier serveur")
			t.egal(t.profil(1).pieces, 50, "argent sauvé")
		end,
	},
	{
		"serveur planté : au plus une autosauvegarde de perdue, verrou repris après 10 min",
		function(t)
			local a = t.nuage:serveur()
			local p = a:jouer(1)
			a:argent(p).Value = 900
			t.attendre(400)
			a:planter()
			local b = t.nuage:serveur()
			b:jouer(1)
			t.vrai(b.expulses[1], "verrou encore valable ignoré")
			t.attendre(600)
			local q = b:jouer(1)
			t.egal(b:argent(q).Value, 900, "argent")
		end,
	},
	{
		"verrou volé : l'ancien serveur n'écrit plus rien et renvoie le joueur",
		function(t)
			local a = t.nuage:serveur()
			local p = a:jouer(1)
			t.attendre(200)
			local v = t.copie(t.profil(1))
			v.pieces = 10
			v._verrou = { serveur = "ailleurs", session = "autre", heure = t.heure() }
			t.poserProfil(1, v)
			a:argent(p).Value = 99999
			t.attendre(200)
			t.vrai(a.expulses[1], "joueur gardé sans verrou")
			t.egal(t.profil(1).pieces, 10, "la partie de l'autre serveur a été écrasée")
			t.egal(t.profil(1)._verrou.session, "autre", "verrou")
		end,
	},
	{
		"DataStore en panne à l'arrivée : joueur renvoyé, sauvegarde intacte, verrou rendu",
		function(t)
			for _, genre in { "avant", "apres" } do
				local id = if genre == "avant" then 1 else 2
				local s = t.nuage:serveur()
				local p = s:jouer(id)
				s:argent(p).Value = 640
				s:partir(p)
				t.attendre(5)
				local restantes = 5 -- cinq tentatives de chargement
				t.nuage.panne = function(nom)
					if nom == "SautEnLongueur_Joueurs" and restantes > 0 then
						restantes -= 1
						return genre
					end
					return nil
				end
				s:jouer(id)
				t.attendre(60)
				t.vrai(s.expulses[id], "joueur accepté sans ses données")
				t.egal(t.profil(id).pieces, 640, "argent")
				t.egal(t.profil(id)._verrou, nil, "verrou")
				t.nuage.panne = nil
			end
		end,
	},
	{
		"panne pendant la sauvegarde finale : réessaie jusqu'à y arriver",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:argent(p).Value = 55
			panneProfils(t, "avant")
			s:partir(p)
			t.attendre(6)
			t.nuage.panne = nil
			t.attendre(30)
			t.egal(t.profil(1).pieces, 55, "argent")
			t.egal(t.profil(1)._verrou, nil, "verrou")
		end,
	},
	{
		"arrêt du serveur : les cinq joueurs sont sauvés à temps",
		function(t)
			local s = t.nuage:serveur()
			for id = 1, 5 do
				s:argent(s:jouer(id)).Value = id * 100
			end
			t.vrai(s:eteindre(), "arrêt trop long (30 s)")
			for id = 1, 5 do
				t.egal(t.profil(id).pieces, id * 100, "argent du joueur " .. id)
				t.egal(t.profil(id)._verrou, nil, "verrou du joueur " .. id)
			end
		end,
	},
	{
		"arrêt du serveur pendant un chargement : verrou rendu",
		function(t)
			local s = t.nuage:serveur()
			t.nuage.latence = 1
			s:arriver(1)
			t.attendre(0.5)
			t.vrai(s:eteindre(), "arrêt trop long")
			t.egal(t.profil(1)._verrou, nil, "verrou")
		end,
	},
	{
		"partir pendant le chargement : verrou rendu",
		function(t)
			local s = t.nuage:serveur()
			t.nuage.latence = 1
			local p = s:arriver(1)
			t.attendre(0.5)
			s:partir(p)
			t.attendre(10)
			t.egal(t.profil(1)._verrou, nil, "verrou")
		end,
	},
	{
		"migrations : un profil v1 arrive à la version actuelle sans rien perdre",
		function(t)
			t.poserProfil(1, profilV1())
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			local d = s:donnees(p)
			t.egal(d.version, s:config("Donnees").VERSION, "version")
			t.egal(s:argent(p).Value, 1234, "argent")
			t.egal(d.record, 88.5, "record")
			t.egal(d.gemmes, nil, "gemmes de l'ancien jeu")
			t.egal(d.index.pages["zone:3"], true, "page de zone")
			t.egal(d.index.pages["oeuf:1"], nil, "page d'œuf")
			t.egal(d.animaux[1].espece, "DragonCerfVolant", "Griffon")
			t.egal(d.animaux[2].espece, "KirinDOrage", "LionDeLOrage")
			local trouves = d.index.trouves
			t.vrai(trouves.DragonCerfVolant["Aucune:Normale"] and trouves.DragonCerfVolant["Dore:Normale"], "variantes")
			t.vrai(trouves.DragonGalaxie["Aucune:Titan"], "NarvalCosmique")
			t.vrai(d.chaussures.possede.Chaussons, "clé manquante pas remplie")
		end,
	},
	{
		"profil plus récent que le code : jamais réécrit, verrou rendu",
		function(t)
			t.poserProfil(1, { version = 99, pieces = 7, record = 0, futur = "à garder" })
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:argent(p).Value = 1
			t.attendre(400)
			s:partir(p)
			t.attendre(5)
			t.egal(t.profil(1).pieces, 7, "argent")
			t.egal(t.profil(1).futur, "à garder", "clé inconnue")
			t.egal(t.profil(1)._verrou, nil, "verrou")
		end,
	},
	{
		"profil abîmé : joueur renvoyé, valeur intacte, serveur pas bloqué",
		function(t)
			local s = t.nuage:serveur()
			local abimes = {
				"du texte",
				{ pieces = 5 }, -- sans version
				{ version = 4, pieces = { "objet" }, record = 0 },
				{ version = 4, pieces = 3, record = "loin" },
				{ version = 4, pieces = 3, record = 0, animaux = 12 },
				{ version = 4, pieces = 3, record = 0, squat = { niveau = "dix" } },
			}
			for id, valeur in abimes do
				t.poserProfil(id, valeur)
				s:jouer(id)
				t.attendre(5)
				t.vrai(s.expulses[id], `profil abîmé n° {id} accepté`)
				local v = t.profil(id)
				if type(v) == "table" then
					t.egal(v._verrou, nil, `verrou du profil n° {id}`)
					t.egal(type(v.pieces), type((valeur :: any).pieces), `argent du profil n° {id}`)
				else
					t.egal(v, valeur, "valeur illisible")
				end
			end
			t.vrai(s:eteindre(), "l'arrêt du serveur attend pour toujours")
		end,
	},
	{
		"temps de jeu : cumulé d'une session à l'autre, sans l'absence",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			t.attendre(100)
			s:partir(p)
			t.attendre(1000)
			p = s:jouer(1)
			t.attendre(50)
			s:partir(p)
			t.attendre(5)
			t.proche(t.profil(1).tempsDeJeu, 152, 3, "temps de jeu")
		end,
	},
	{
		"très grande fortune : gardée exacte (fin de jeu)",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:argent(p).Value = 2.1e29
			s:partir(p)
			t.attendre(5)
			t.egal(s:argent(s:jouer(1)).Value, 2.1e29, "argent")
		end,
	},
	{
		"dix mille animaux dans le sac : le profil tient dans la limite du DataStore",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			local animaux = s:donnees(p).animaux
			for i = 1, 10000 do
				animaux[i] =
					{ espece = "HippocampeDeNeptune", mutation = "Emeraude", taille = "Colossal", dansEnclos = false }
			end
			s:partir(p)
			t.attendre(5)
			t.egal(#t.profil(1).animaux, 10000, "animaux sauvés")
		end,
	},
	{
		"Studio en mode réel : même sauvegarde",
		function(t)
			local s = t.nuage:serveur({ studio = true, nom = "" })
			local p = s:jouer(1)
			s:argent(p).Value = 12
			s:partir(p)
			t.attendre(5)
			t.egal(t.profil(1).pieces, 12, "argent")
		end,
	},
}
