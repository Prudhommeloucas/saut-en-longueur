--!nocheck
-- Joueur automatique (T-308, 2026-12-15, P2) : joue la vraie partie dans une partie de test de Studio, par les mêmes
-- événements réseau que l'interface, pour mesurer le rythme réel et le comparer au modèle (progression.luau).
-- Mode d'emploi (copie personnelle, Config/Donnees.MODE_STUDIO = "fictif" le temps de l'essai, jamais envoyé) :
--   1. Lancer une partie de test. Côté serveur (execute_luau, Server), couper les passes que Studio donne au
--      propriétaire, sauf le saut automatique :
--        for _, p in game.Players:GetPlayers() do for _, c in {"Pieces","Squats","Chance","GrandEnclos","Repos"} do
--          p:SetAttribute("Passe" .. c, false) end end
--   2. Charger ce fichier côté client : le mettre dans un ModuleScript de la copie (ReplicatedStorage.OutilsT308.
--      JoueurAuto, hors de Rojo), puis execute_luau (Client) `require(...)`. Il met le joueur à sa machine et attend.
--   3. Allumer le bouton « Auto » (clic sur LocalPlayer.PlayerGui.SautAuto.Auto) : la mesure commence.
--   4. Lire l'avancement : execute_luau (Client) `return _G.JOUEUR_AUTO.rapport()`. Arrêt : `_G.JOUEUR_AUTO.stop = true`.
-- Comportement, celui du joueur « actif » du modèle : il s'entraîne sur le socle de sa machine (les répétitions ne
-- demandent que d'y être, côté serveur) et touche chaque pastille 0,5 s après son apparition ; quand un saut est utile
-- (enclos pas plein, ou le plus commun de la sous-zone atteinte vaut plus de deux fois le moins bon de l'enclos), il
-- saute (le bouton Auto lance la jauge), puis s'entraîne 1,5 fois la durée du saut (40 % du temps à sauter) ; il
-- garde dans l'enclos les meilleurs animaux et vend le reste ; il achète toujours l'objet le moins cher qu'il peut
-- payer (cage, paire au stand de son enclos, niveau d'enclos). Il ne vise pas les anneaux.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DUREE = 25 * 60 -- secondes de jeu mesurées
local REACTION_PASTILLE = 0.5
local PART_SQUAT_APRES_SAUT = 1.5 -- 40 % du temps à sauter, comme le joueur actif du modèle
local SQUAT_SEUL = 15 -- secondes d'entraînement quand un saut n'est pas utile

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Squat = require(Config.Squat)
local Chaussures = require(Config.Chaussures)
local Enclos = require(Config.Enclos)
local Animaux = require(Config.Animaux)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local A = { stop = false, evenements = {}, sauts = {}, debut = os.clock(), etat = "départ" }
_G.JOUEUR_AUTO = A

local function t()
	return os.clock() - A.debut
end

local function hms(s)
	return string.format("%d:%02d", s // 60, s % 60)
end

local function note(texte)
	table.insert(A.evenements, hms(t()) .. "  " .. texte)
end

local function court(x)
	for _, s in { { 1e15, "Qa" }, { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } } do
		if x >= s[1] then
			return string.format("%.3g %s", x / s[1], s[2])
		end
	end
	return string.format("%.3g", x)
end

local function argent()
	local ls = player:FindFirstChild("leaderstats")
	local a = ls and ls:FindFirstChild("Argent")
	return a and a.Value or 0
end

local function hrp()
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
end

local function monTag(tag)
	for _, i in CollectionService:GetTagged(tag) do
		if i:GetAttribute("Enclos") == player:GetAttribute("Enclos") and i:IsDescendantOf(workspace) then
			return i
		end
	end
end

local function poserSur(part, ancre)
	local r, hum = hrp()
	if not (r and hum and part) then
		return
	end
	-- Déplacé sans être ancré : un personnage ancré chez le joueur ne transmet plus sa position au serveur
	local cible = CFrame.new(part.Position + Vector3.new(0, part.Size.Y / 2 + hum.HipHeight + r.Size.Y / 2, 0))
	r.Anchored = false
	r.AssemblyLinearVelocity = Vector3.zero
	r.CFrame = cible
	if ancre then
		-- le temps que le serveur le voie arriver ; tenu sur place (sinon le bouton Auto l'emmène sur l'aire)
		local fin = os.clock() + 0.4
		while os.clock() < fin do
			RunService.Heartbeat:Wait()
			if not r.Anchored and (r.Position - cible.Position).Magnitude > 3 then
				r.AssemblyLinearVelocity = Vector3.zero
				r.CFrame = cible
			end
		end
		r.AssemblyLinearVelocity = Vector3.zero
		r.Anchored = true
	end
end

local function allerMachine()
	local poste = monTag("PosteSquat")
	local machine = poste and poste:FindFirstChild("Machine")
	poserSur(machine and machine.PrimaryPart, true)
end

-- État des animaux, tenu à jour par le serveur
local animaux = {}
Remotes.AnimauxEtat.OnClientEvent:Connect(function(liste)
	animaux = liste
end)

-- Pastilles : touchées après REACTION_PASTILLE s
local pastilles, touchees = 0, 0
Remotes.PastilleSquat.OnClientEvent:Connect(function(id)
	if id and not A.stop then
		pastilles += 1
		task.delay(REACTION_PASTILLE, function()
			touchees += 1
			Remotes.ToucherPastille:FireServer(id)
		end)
	end
end)

-- Captures : sous-zone atteinte
local derniereCapture, sousZoneMax = nil, 0
Remotes.SautCapture.OnClientEvent:Connect(function(capture, distance)
	derniereCapture = { capture = capture, distance = distance }
	if capture then
		note(
			string.format(
				"capture %s %s %s : %s/s",
				capture.espece,
				capture.mutation or "",
				capture.taille or "",
				court(capture.revenu or 0)
			)
		)
	end
	local s = math.floor((distance or 0) / 60) + 1
	if s > sousZoneMax then
		sousZoneMax = s
		note(string.format("arrivée en %d-%d (%.0f studs)", (s - 1) // 3 + 1, (s - 1) % 3 + 1, distance))
	end
end)

-- Contrôle : ventes, captures, et toute hausse d'argent bien plus forte que le revenu de l'enclos
Remotes.VenteFaite.OnClientEvent:Connect(function(montant, nombre)
	A.ventes = (A.ventes or 0) + montant
	if montant > 1000 * math.max(player:GetAttribute("RevenuParSeconde") or 1, 1) then
		note(string.format("vente de %d animaux : %s", nombre, court(montant)))
	end
end)
task.spawn(function()
	local avant = argent()
	while not A.stop do
		task.wait(1)
		local maintenant = argent()
		local revenu = player:GetAttribute("RevenuParSeconde") or 0
		if maintenant - avant > 100 * math.max(revenu, 1) and maintenant > 10 * math.max(avant, 1000) then
			note(string.format("argent %s → %s en 1 s (revenu %s/s)", court(avant), court(maintenant), court(revenu)))
		end
		avant = maintenant
	end
end)

local function sousZoneAtteinte()
	local p = player:GetAttribute("PuissanceMax") or Squat.PUISSANCE_DEPART
	return math.clamp(math.floor(Squat.distance(p) / 60) + 1, 1, 60)
end

local function places()
	return player:GetAttribute("PlacesEnclos") or Enclos.NIVEAUX[1].places
end

local function sautUtile()
	local dansEnclos, pire = 0, math.huge
	for _, a in animaux do
		if a.dansEnclos then
			dansEnclos += 1
			pire = math.min(pire, a.revenu)
		end
	end
	return dansEnclos < places() or Animaux.revenu(sousZoneAtteinte(), 1) * 2 > pire
end

-- Garde les meilleurs dans l'enclos, vend le reste
local function rangerEtVendre()
	local ordre = {}
	for n, a in animaux do
		table.insert(ordre, { n = n, a = a })
	end
	table.sort(ordre, function(x, y)
		return x.a.revenu > y.a.revenu
	end)
	local garder = {}
	for i = 1, math.min(places(), #ordre) do
		garder[ordre[i].n] = true
	end
	-- d'abord libérer les places, puis poser
	for _, passe in { false, true } do
		for _, e in ordre do
			local a = e.a
			if a.dansEnclos ~= (garder[e.n] == true) and (garder[e.n] == true) == passe then
				Remotes.RangerAnimal:FireServer(e.n, a.espece, a.mutation, a.taille, passe)
				task.wait(Enclos.POSE_ECART)
			end
		end
	end
	task.wait(0.5)
	-- un par un, du dernier au premier (les numéros suivants se décalent) : « Tout vendre » vide aussi l'enclos
	local liste = animaux
	for n = #liste, 1, -1 do
		local a = liste[n]
		if not a.dansEnclos and not a.garde then
			Remotes.VendreAnimal:FireServer(n, a.espece, a.mutation, a.taille)
			task.wait(0.25)
		end
	end
end

local function paireActuelle()
	return Chaussures.NUMERO[player:GetAttribute("Chaussures")] or 1
end

-- Achète l'objet le moins cher tant qu'il est payable
local function acheter()
	for _ = 1, 30 do
		local cage = player:GetAttribute("NiveauCage") or 1
		local paire = paireActuelle()
		local enclos = player:GetAttribute("NiveauEnclos") or 1
		local choix, prix = nil, math.huge
		if cage < #Squat.CAGES and Squat.prixCage(cage + 1) < prix then
			choix, prix = "cage", Squat.prixCage(cage + 1)
		end
		if paire < #Chaussures.PAIRES and Chaussures.PAIRES[paire + 1].prix < prix then
			choix, prix = "paire", Chaussures.PAIRES[paire + 1].prix
		end
		if enclos < #Enclos.NIVEAUX and Enclos.NIVEAUX[enclos + 1].prix < prix then
			choix, prix = "enclos", Enclos.NIVEAUX[enclos + 1].prix
		end
		if not choix or prix > argent() then
			return
		end
		if choix == "cage" then
			Remotes.AmeliorerCage:FireServer()
		elseif choix == "enclos" then
			Remotes.AmeliorerEnclos:FireServer()
		else
			local stand = monTag("StandChaussures")
			poserSur(stand and stand:FindFirstChild("ZoneInteraction", true), true)
			task.wait(0.4) -- le serveur doit voir le joueur au stand
			Remotes.AcheterChaussures:FireServer(Chaussures.PAIRES[paire + 1].id)
		end
		task.wait(0.7)
		local apres = if choix == "cage"
			then player:GetAttribute("NiveauCage")
			elseif choix == "enclos" then player:GetAttribute("NiveauEnclos")
			else paireActuelle()
		local avant = if choix == "cage" then cage elseif choix == "enclos" then enclos else paire
		if apres == avant then
			note("achat refusé : " .. choix)
			return
		end
		A.achats = (A.achats or 0) + 1
		A.attenteMax = math.max(A.attenteMax or 0, t() - (A.dernierAchat or 0))
		A.dernierAchat = t()
		note(string.format("achat %s %d (%s)", choix, apres, court(prix)))
	end
end

local function sauter()
	local r, hum = hrp()
	local aire = workspace:FindFirstChild("AireSaut", true)
	for _, i in CollectionService:GetTagged("AireSaut") do
		aire = i
	end
	if not (r and hum and aire) then
		return 0
	end
	local debut = t()
	derniereCapture = nil
	poserSur(aire, false) -- le bouton Auto lance la jauge
	local limite = os.clock() + 8
	while not player:GetAttribute("EnSaut") and os.clock() < limite do
		task.wait(0.1)
	end
	if not player:GetAttribute("EnSaut") then
		note("saut pas parti")
		return t() - debut
	end
	while player:GetAttribute("EnSaut") do
		task.wait(0.1)
	end
	-- retour au spawn, après la révélation : le rattraper avant que le bouton Auto le remette sur l'aire
	limite = os.clock() + 30
	while os.clock() < limite do
		r = hrp()
		local cam = workspace.CurrentCamera
		if r and not r.Anchored and cam.CameraType == Enum.CameraType.Custom then
			break
		end
		RunService.Heartbeat:Wait()
	end
	allerMachine()
	local d = t() - debut
	table.insert(A.sauts, d)
	return d
end

function A.rapport()
	local somme = 0
	for _, d in A.sauts do
		somme += d
	end
	local lignes = table.clone(A.evenements)
	table.insert(
		lignes,
		string.format(
			"[%s] %s ; niveau %s, cage %s, paire %d, enclos %s (%d/%d), argent %s, revenu %s/s ; %d sauts (%.1f s en moyenne), pastilles %d/%d, %d achats, attente max %s",
			hms(t()),
			A.etat,
			tostring(player:GetAttribute("NiveauSquat")),
			tostring(player:GetAttribute("NiveauCage")),
			paireActuelle(),
			tostring(player:GetAttribute("NiveauEnclos")),
			player:GetAttribute("AnimauxEnclos") or 0,
			places(),
			court(argent()),
			court(player:GetAttribute("RevenuParSeconde") or 0),
			#A.sauts,
			if #A.sauts > 0 then somme / #A.sauts else 0,
			touchees,
			pastilles,
			A.achats or 0,
			hms(A.attenteMax or 0)
		)
	)
	return table.concat(lignes, "\n")
end

task.spawn(function()
	while not (player:GetAttribute("Enclos") and player:FindFirstChild("leaderstats")) do
		task.wait(0.5)
	end
	-- À la machine (ancré : le bouton Auto ne le met pas sur l'aire), puis attendre que le bouton Auto soit allumé
	allerMachine()
	local auto = player:WaitForChild("PlayerGui"):WaitForChild("SautAuto"):WaitForChild("Auto")
	while auto.BackgroundColor3:ToHex():upper() ~= "2BD94A" do
		task.wait(0.2)
	end
	A.debut = os.clock()
	note("début")
	while not A.stop and t() < DUREE do
		acheter()
		if sautUtile() then
			A.etat = "saut"
			local d = sauter()
			task.wait(1)
			rangerEtVendre()
			acheter()
			A.etat = "squat"
			allerMachine()
			task.wait(math.max(d * PART_SQUAT_APRES_SAUT, 3))
		else
			A.etat = "squat"
			allerMachine()
			task.wait(SQUAT_SEUL)
		end
	end
	A.etat = "fini"
	note("fin")
end)

return A
