--!nocheck
-- Lance les tests du serveur (H-037), depuis la racine du projet :
--   lune run outils/tests/lancer            tous les tests, dans les deux ordres de signaux
--   lune run outils/tests/lancer achats     seulement les fichiers ou les tests dont le nom contient « achats »
-- Un fichier de outils/tests/cas renvoie une liste de { "nom du test", function(t) … end }. Rien ne touche au vrai DataStore.
local fs = require("@lune/fs")
local process = require("@lune/process")
local Monde = require("./monde")

local filtre = process.args[1]

local function texte(v)
	return if type(v) == "string" then `« {v} »` else tostring(v)
end

local function outils()
	local t = { attendre = Monde.attendre, heure = Monde.heure, copie = Monde.copie, nuage = Monde.nuage() }
	function t.vrai(v, message)
		if not v then
			error(message or "vrai attendu", 2)
		end
	end
	function t.egal(obtenu, attendu, message)
		if obtenu ~= attendu then
			error(`{message or "valeur"} : {texte(attendu)} attendu, {texte(obtenu)} obtenu`, 2)
		end
	end
	function t.proche(obtenu, attendu, marge, message)
		if type(obtenu) ~= "number" or not (math.abs(obtenu - attendu) <= marge) then
			error(`{message or "valeur"} : {attendu} ± {marge} attendu, {texte(obtenu)} obtenu`, 2)
		end
	end
	function t.profil(userId)
		return t.nuage:lire("SautEnLongueur_Joueurs", "joueur_" .. userId)
	end
	function t.poserProfil(userId, valeur)
		t.nuage:ecrire("SautEnLongueur_Joueurs", "joueur_" .. userId, valeur)
	end
	return t
end

local reussis, rates = 0, 0
for _, fichier in fs.readDir("outils/tests/cas") do
	local nomFichier = fichier:gsub("%.luau$", "")
	local cas = require("./cas/" .. nomFichier)
	for _, c in cas do
		if filtre and not (nomFichier .. " " .. c[1]):find(filtre, 1, true) then
			continue
		end
		for _, signaux in { "differe", "immediat" } do
			Monde.signaux = signaux
			local t, debut = outils(), os.clock()
			local ok, err = Monde.derouler(function()
				c[2](t)
				for _, s in t.nuage.serveurs do
					if #s.erreurs > 0 then
						error(`{#s.erreurs} erreur(s) de script, la première : {s.erreurs[1]}`, 0)
					end
				end
			end)
			if os.clock() - debut > 5 then
				print(string.format("lent (%.0f s) : %s", os.clock() - debut, c[1]))
			end
			if ok then
				reussis += 1
			else
				rates += 1
				print(`RATÉ {nomFichier} > {c[1]} (signaux {signaux})\n     {err}`)
			end
		end
	end
end

print(`{reussis} réussis, {rates} ratés`)
process.exit(if rates > 0 or reussis == 0 then 1 else 0)
