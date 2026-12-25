--!nocheck
-- Mémoire du serveur : un joueur parti ne laisse rien derrière lui

local function rienDe(t, s, objet, quand)
	local traces = s:traces(objet)
	t.egal(#traces, 0, `joueur {quand} encore gardé dans {table.concat(traces, ", ")}`)
end

return {
	{
		"le suivi voit bien un joueur présent",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			local traces = table.concat(s:traces(p), " ")
			t.vrai(traces:find("Donnees.profils", 1, true) and traces:find("Enclos.parJoueur", 1, true), traces)
		end,
	},
	{
		"départ après une partie complète : plus aucune table ne garde le joueur",
		function(t)
			local s = t.nuage:serveur()
			local p = s:jouer(1)
			s:jouer(2)
			local perso = p.Character
			s:argent(p).Value = 1e6
			s:donner(p, "Z1R1", true)
			s:surMachine(p)
			t.attendre(20)
			s:auStand(p)
			s:envoyer(p, "AcheterChaussures", "Baskets")
			s:envoyer(p, "AmeliorerEnclos")
			s:envoyer(p, "AmeliorerCage")
			s:envoyer(p, "DemanderAnimaux")
			s:envoyer(p, "ChoisirCadeau", 2, "Argent15")
			t.attendre(1)
			s:sauter(p)
			t.attendre(60)
			s:partir(p)
			t.attendre(120)
			rienDe(t, s, p, "parti")
			rienDe(t, s, perso, "parti (personnage)")
		end,
	},
	{
		"départ en plein saut",
		function(t)
			local s = t.nuage:serveur()
			for _, moment in { 1, 3, 5, 6.5 } do -- charge, vol, atterrissage, révélation
				local p = s:jouer(1)
				s:placer(p, s.workspace.AireSaut.Position)
				s:envoyer(p, "LancerSaut")
				t.attendre(moment)
				s:partir(p)
				t.attendre(120)
				rienDe(t, s, p, `parti {moment} s après le lancer`)
			end
		end,
	},
	{
		"départ pendant le chargement, et joueur renvoyé",
		function(t)
			local s = t.nuage:serveur()
			t.nuage.latence = 1
			local p = s:arriver(1)
			t.attendre(0.5)
			s:partir(p)
			t.attendre(30)
			rienDe(t, s, p, "parti pendant le chargement")
			t.poserProfil(2, "illisible")
			p = s:arriver(2)
			t.attendre(30)
			rienDe(t, s, p, "renvoyé")
		end,
	},
	{
		"cinquante passages : ni boucle, ni objet, ni table qui grossit",
		function(t)
			local s = t.nuage:serveur()
			local function passage(id)
				local p = s:jouer(id)
				s:donner(p, "Z1R1", true)
				s:sauter(p)
				s:envoyer(p, "TenirAnimal", 2, s:donnees(p).animaux[2].espece)
				t.attendre(1)
				s:partir(p)
				t.attendre(60)
			end
			passage(1)
			local fils, objets = s:filsEnAttente(), #s.workspace:GetDescendants()
			for id = 2, 50 do
				passage(id)
			end
			t.vrai(s:filsEnAttente() <= fils + 2, `boucles : {fils} puis {s:filsEnAttente()}`)
			t.egal(#s.workspace:GetDescendants(), objets, "objets dans le Workspace")
			for _, suivie in s.suivies do
				local n = 0
				for _ in suivie.table do
					n += 1
				end
				t.vrai(n <= 200, `{suivie.nom} grossit : {n} entrées`)
			end
		end,
	},
}
