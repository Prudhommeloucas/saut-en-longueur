--!nocheck
-- Service Achats : un achat payé est livré une fois, exactement (Conception/Monétisation.md)

local function possederPasse(t, s, userId, cle)
	t.nuage.passes[userId] = t.nuage.passes[userId] or {}
	t.nuage.passes[userId][s:config("Passes").LISTE[cle].id] = true
end

return {
	{
		"chaque produit est livré, confirmé et sauvé",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			local total = 0
			for cle, produit in s:config("Produits").LISTE do
				local avant = { s:argent(p).Value, s:donnees(p).sautsChanceux, s:donnees(p).squat.niveau }
				t.vrai(s:acheter(p, cle), cle .. " pas confirmé")
				total += produit.prix
				if produit.genre == "argent" then
					t.vrai(s:argent(p).Value > avant[1], cle .. " : pas d'argent")
				elseif produit.genre == "sauts" then
					t.egal(s:donnees(p).sautsChanceux, avant[2] + produit.sauts, cle)
					t.egal(p:GetAttribute("SautsChanceux"), avant[2] + produit.sauts, cle .. " (attribut)")
				elseif produit.genre == "sueur" then
					t.vrai(s:donnees(p).squat.niveau > avant[3], cle .. " : pas de niveau")
				else
					t.vrai(s.workspace:GetAttribute("ChanceServeur") >= produit.multiplicateur, cle)
				end
			end
			t.egal(t.profil(1).robuxDepenses, total, "Robux dépensés")
			t.egal(t.profil(1).sautsChanceux, s:donnees(p).sautsChanceux, "sauts sauvés")
		end,
	},
	{
		"reçu présenté deux fois : livré une seule fois",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			local _, recu = s:acheter(p, "SautsChanceux3")
			t.vrai(s:presenter(recu), "pas confirmé la deuxième fois")
			t.egal(s:donnees(p).sautsChanceux, 3, "sauts")
			t.egal(s:donnees(p).robuxDepenses, recu.infos.CurrencySpent, "Robux")
		end,
	},
	{
		"sauvegarde en panne : pas confirmé, puis repris au retour sans doubler",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			t.nuage.panne = function()
				return "avant"
			end
			t.egal(s:acheter(p, "SautsChanceux10"), false, "confirmé sans sauvegarde")
			t.nuage.panne = nil
			s:partir(p)
			t.attendre(10)
			local s2 = t.nuage:serveur()
			local q = s2:jouer(1)
			s2:representer(q)
			t.egal(#t.nuage.recus, 0, "reçus en attente")
			t.egal(s2:donnees(q).sautsChanceux, 10, "sauts")
		end,
	},
	{
		"serveur planté avant la sauvegarde : l'achat est livré au retour",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			t.nuage.panne = function()
				return "avant"
			end
			s:acheter(p, "SautsChanceux10")
			s:planter()
			t.nuage.panne = nil
			t.attendre(700)
			local s2 = t.nuage:serveur()
			local q = s2:jouer(1)
			t.egal(s2:donnees(q).sautsChanceux, 0, "avant le reçu")
			s2:representer(q)
			t.egal(s2:donnees(q).sautsChanceux, 10, "sauts")
		end,
	},
	{
		"reçu arrivé avant le profil : gardé pour plus tard",
		function(t)
			local s = t.nuage:serveur()
			t.nuage.latence = 5
			local p = s:arriver(1)
			t.egal(s:acheter(p, "Argent15"), false, "confirmé sans profil")
		end,
	},
	{
		"produit inconnu : jamais confirmé",
		function(t)
			local s = t.nuage:serveur()
			s:jouer(1)
			local recu = { userId = 1, infos = { PlayerId = 1, ProductId = 42, PurchaseId = "x", CurrencySpent = 5 } }
			t.egal(s:presenter(recu), false, "confirmé")
		end,
	},
	{
		"les cent derniers reçus sont gardés, pas plus",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			local dernier
			for _ = 1, 105 do
				_, dernier = s:acheter(p, "Argent15")
				t.attendre(1)
			end
			local n = 0
			for _ in s:donnees(p).recus do
				n += 1
			end
			t.egal(n, 100, "reçus")
			t.vrai(s:donnees(p).recus[dernier.infos.PurchaseId], "le dernier reçu a été oublié")
		end,
	},
	{
		"cadeau : livré au destinataire, compté à l'acheteur, un seul achat",
		function(t)
			local s = t.nuage:serveur()
			local a, b = s:jouer(1), s:jouer(2)
			s:envoyer(a, "ChoisirCadeau", 2, "SautsChanceux3")
			t.attendre(0.1)
			t.egal(s:dernier(a, "CadeauChoisi")[1], true, "cadeau refusé")
			t.vrai(s:acheter(a, "SautsChanceux3"), "pas confirmé")
			t.egal(s:donnees(b).sautsChanceux, 3, "destinataire")
			t.egal(s:donnees(a).sautsChanceux, 0, "acheteur")
			t.vrai(s:donnees(a).robuxDepenses > 0 and s:donnees(b).robuxDepenses == 0, "Robux")
			s:acheter(a, "SautsChanceux3")
			t.egal(s:donnees(a).sautsChanceux, 3, "second achat, sans cadeau choisi")
		end,
	},
	{
		"cadeau confirmé seulement quand le destinataire est sauvé",
		function(t)
			local s = t.nuage:serveur()
			local a, b = s:jouer(1), s:jouer(2)
			s:envoyer(a, "ChoisirCadeau", 2, "SautsChanceux3")
			t.attendre(0.1)
			t.nuage.panne = function(_, cle)
				return if cle == "joueur_2" then "avant" else nil
			end
			local confirme, recu = s:acheter(a, "SautsChanceux3")
			t.egal(confirme, false, "confirmé alors que le cadeau n'est écrit nulle part")
			t.nuage.panne = nil
			t.vrai(s:presenter(recu), "pas confirmé une fois la panne finie")
			t.egal(t.profil(2).sautsChanceux, 3, "cadeau sauvé")
			t.egal(s:donnees(b).sautsChanceux, 3, "cadeau doublé")
		end,
	},
	{
		"cadeau : refusé pour soi-même, un absent, un pays interdit, un produit pas offrable, des valeurs folles",
		function(t)
			local s = t.nuage:serveur()
			t.nuage.restreints[3] = true
			local a = s:jouer(1)
			s:jouer(3)
			for _, essai in
				{
					{ 1, "Argent15" },
					{ 9, "Argent15" },
					{ 3, "SautsChanceux3" },
					{ 3, "ChanceServeur2" },
					{ 3, "Rien" },
					{ "3", {} },
				}
			do
				s:envoyer(a, "ChoisirCadeau", essai[1], essai[2])
				t.attendre(0.1)
				t.egal(s:dernier(a, "CadeauChoisi")[1], false, "cadeau accepté")
			end
		end,
	},
	{
		"cadeau abandonné, trop vieux ou destinataire parti : l'achat revient à l'acheteur",
		function(t)
			local s = t.nuage:serveur()
			local a, b = s:jouer(1), s:jouer(2)
			s:envoyer(a, "ChoisirCadeau", 2, "SautsChanceux3")
			s:envoyer(a, "ChoisirCadeau")
			t.attendre(0.1)
			s:acheter(a, "SautsChanceux3")
			s:envoyer(a, "ChoisirCadeau", 2, "SautsChanceux3")
			t.attendre(130)
			s:acheter(a, "SautsChanceux3")
			s:envoyer(a, "ChoisirCadeau", 2, "SautsChanceux3")
			t.attendre(0.1)
			t.egal(s:donnees(b).sautsChanceux, 0, "destinataire")
			s:partir(b)
			s:acheter(a, "SautsChanceux3")
			t.egal(s:donnees(a).sautsChanceux, 9, "acheteur")
		end,
	},
	{
		"chance du serveur : le plus grand multiplicateur, durée ajoutée, une heure au plus, puis fin",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			local Produits = s:config("Produits")
			s:acheter(p, "ChanceServeur8")
			s:acheter(p, "ChanceServeur2")
			t.egal(Produits.chanceServeur(), 8, "multiplicateur")
			for _ = 1, 5 do
				s:acheter(p, "ChanceServeur2")
			end
			t.attendre(3500)
			t.egal(Produits.chanceServeur(), 8, "avant une heure")
			t.attendre(200)
			t.egal(Produits.chanceServeur(), 1, "après une heure")
		end,
	},
	{
		"saut chanceux : un par saut, seulement s'il est permis et en réserve",
		function(t)
			local s = t.nuage:serveur()
			t.nuage.restreints[2] = true
			local p, q = s:jouer(1), s:jouer(2)
			s:donnees(p).captures, s:donnees(q).captures = 50, 50 -- après les captures scénarisées
			s:acheter(p, "SautsChanceux3")
			s:donnees(q).sautsChanceux = 1
			s:envoyer(p, "ActiverSautChanceux", true)
			s:envoyer(q, "ActiverSautChanceux", true)
			t.attendre(0.1)
			t.egal(q:GetAttribute("SautChanceuxActif"), false, "pays interdit")
			for reste = 2, 0, -1 do
				s:sauter(p)
				t.egal(s:donnees(p).sautsChanceux, reste, "réserve")
			end
			t.egal(p:GetAttribute("SautChanceuxActif"), false, "réserve vide")
			s:sauter(p)
			t.egal(s:donnees(p).sautsChanceux, 0, "réserve")
		end,
	},
	{
		"passes : achat en jeu compté et sauvé, gardé si Roblox ne répond pas au retour",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			t.egal(p:GetAttribute("PasseChance"), false, "passe pas acheté")
			possederPasse(t, s, 1, "Chance")
			local id = s:config("Passes").LISTE.Chance.id
			s.services.MarketplaceService.PromptGamePassPurchaseFinished:tirer(p, id, true)
			t.attendre(2)
			t.egal(p:GetAttribute("PasseChance"), true, "attribut")
			t.egal(t.profil(1).robuxDepenses, 100, "Robux")
			s:partir(p)
			t.attendre(5)
			t.nuage.passesEnPanne = true
			t.egal(s:jouer(1):GetAttribute("PasseChance"), true, "au retour")
			t.egal(t.profil(1).robuxDepenses, 100, "Robux comptés deux fois")
		end,
	},
	{
		"passe acheté en test dans Studio : actif, mais aucun Robux compté",
		function(t)
			local s = t.nuage:serveur({ studio = true, nom = "" })
			local p = s:jouer(1)
			local id = s:config("Passes").LISTE.Chance.id
			s.services.MarketplaceService.PromptGamePassPurchaseFinished:tirer(p, id, true)
			t.attendre(2)
			t.egal(p:GetAttribute("PasseChance"), true, "attribut")
			t.egal(t.profil(1).robuxDepenses, 0, "Robux")
		end,
	},
	{
		"numéros des passes et des produits : tous remplis, tous différents",
		function(t)
			local s = t.nuage:serveur()
			for _, liste in { s:config("Passes").LISTE, s:config("Produits").LISTE } do
				local vus = {}
				for cle, x in liste do
					t.vrai(x.id > 0 and not vus[x.id], "numéro vide ou en double : " .. cle)
					vus[x.id] = true
				end
			end
		end,
	},
}
