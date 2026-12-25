--!nocheck
-- Parties au hasard : plusieurs joueurs, plusieurs serveurs, pannes du DataStore, départs, plantages et achats.
-- Quoi qu'il arrive : aucune erreur de script, chaque Robux livré une fois, jamais deux sauvegardes mélangées.
local JOUEURS = 6
local ACTIONS = 120 -- 400 et dix graines : version longue (4 min), passée le 2026-12-26

local function partie(t, graine)
	math.randomseed(graine)
	local nuage = t.nuage
	local serveurs = { nuage:serveur(), nuage:serveur() }
	local places = {} -- [userId] = { serveur, joueur }
	local achetes = {} -- [userId] = sauts chanceux payés (jamais dépensés dans ce test)
	for id = 1, JOUEURS do
		achetes[id] = 0
	end
	local nuagePanne = 0
	nuage.panne = function()
		local x = math.random()
		return if x < nuagePanne / 2 then "avant" elseif x < nuagePanne then "apres" else nil
	end

	local function agir(s, p)
		local d = s:donnees(p)
		if not d then
			return
		end
		local x = math.random(1, 12)
		if x == 1 then
			s:sauter(p)
		elseif x == 2 then
			s:surMachine(p)
			t.attendre(math.random(1, 20))
		elseif x == 3 then
			s:auStand(p)
			local paires = s:config("Chaussures").PAIRES
			s:envoyer(p, "AcheterChaussures", paires[math.random(1, 6)].id)
		elseif x == 4 then
			s:envoyer(p, "AmeliorerEnclos")
		elseif x == 5 then
			s:envoyer(p, "AmeliorerCage")
		elseif x <= 8 and #d.animaux > 0 then
			local n = math.random(1, #d.animaux)
			local a = d.animaux[n]
			if x == 6 then
				s:envoyer(p, "RangerAnimal", n, a.espece, a.mutation, a.taille, not a.dansEnclos)
			elseif x == 7 then
				s:envoyer(p, "VendreAnimal", n, a.espece, a.mutation, a.taille)
			else
				s:envoyer(p, "GarderAnimal", n, a.espece, a.mutation, a.taille, math.random() < 0.5)
			end
		elseif x == 9 then
			s:envoyer(p, "VendreTout")
		elseif x >= 10 then
			achetes[p.UserId] += 3
			s:acheter(p, "SautsChanceux3")
		end
	end

	for _ = 1, ACTIONS do
		nuagePanne = if math.random() < 0.2 then 0.6 else 0
		local id = math.random(1, JOUEURS)
		local place = places[id]
		local x = math.random()
		if place and (place.serveur.mort or place.joueur.Parent == nil) then
			places[id] = nil
		elseif not place then
			local s = serveurs[math.random(1, 2)]
			if #s.services.Players:GetPlayers() < 5 then
				local p = s:jouer(id)
				if s:donnees(p) then
					places[id] = { serveur = s, joueur = p }
					s:representer(p)
				end
			end
		elseif x < 0.08 then
			place.serveur:partir(place.joueur)
			places[id] = nil
		elseif x < 0.1 then
			local i = table.find(serveurs, place.serveur)
			if math.random() < 0.5 then
				place.serveur:planter()
			else
				place.serveur:eteindre()
			end
			serveurs[i] = nuage:serveur()
		else
			agir(place.serveur, place.joueur)
			if place.joueur.Parent then
				local argent = place.serveur:argent(place.joueur).Value
				t.vrai(argent >= 0 and argent < math.huge, `argent impossible : {argent}`)
				t.egal(argent % 1, 0, "argent pas entier")
			end
		end
		t.attendre(math.random() * 5)
	end

	-- Tout le monde s'en va, les pannes finissent, les verrous des serveurs plantés expirent, puis chacun revient
	nuagePanne = 0
	for _, s in serveurs do
		s:eteindre()
	end
	t.attendre(700)
	local s = nuage:serveur()
	for id = 1, JOUEURS do
		local p = s:jouer(id)
		t.vrai(s:donnees(p), `joueur {id} refusé après les pannes`)
		s:representer(p)
		t.egal(s:donnees(p).sautsChanceux, achetes[id], `sauts payés du joueur {id} (graine {graine})`)
		s:partir(p)
		t.attendre(5)
		t.egal(t.profil(id)._verrou, nil, "verrou du joueur " .. id)
	end
	t.egal(#nuage.recus, 0, "reçus jamais confirmés")
end

local cas = {}
for graine = 1, 5 do
	table.insert(cas, {
		`partie au hasard n° {graine}`,
		function(t)
			partie(t, graine)
		end,
	})
end
return cas
