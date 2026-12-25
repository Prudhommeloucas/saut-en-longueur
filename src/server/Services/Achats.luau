-- Achats en Robux (T-701, T-702 ; repris du service de l'ancien jeu, branche ancien-achats).
-- Passes (Config/Passes) : vérifiés auprès de Roblox à l'arrivée du joueur et à chaque achat, posés en attribut
-- « Passe<cle> » (vrai s'il le possède), et gardés en copie dans le profil (passes[cle] = true) au cas où Roblox ne
-- répond pas.
-- Produits (Config/Produits) : livrés uniquement ici, dans MarketplaceService.ProcessReceipt. Chaque reçu livré est
-- noté dans le profil de l'acheteur (recus[PurchaseId]) pour ne jamais livrer deux fois, et n'est confirmé à Roblox
-- (PurchaseGranted) qu'après une sauvegarde réussie ; sinon Roblox le représentera plus tard.
-- Attributs posés : SautsChanceux (réserve, sur le joueur), TiragesPayantsInterdits (PolicyService, sur le joueur),
-- ChanceServeur, ChanceServeurFin, ChanceServeurNom (sur Workspace, lus par Produits.chanceServeur).
-- Cadeau : l'acheteur choisit d'abord le destinataire et le produit (événement ChoisirCadeau, réponse CadeauChoisi) ;
-- le reçu qui suit, s'il est de ce produit et arrive dans les Produits.CADEAU_DELAI s, est livré au destinataire.
-- Robux dépensés (H-026, classement « Robux ») : ajoutés à robuxDepenses du profil de l'acheteur, au prix réel payé
-- (CurrencySpent du reçu livré ; prix du passe donné par Roblox, à l'achat en jeu, ou à l'arrivée pour un passe
-- possédé que le profil ne connaissait pas : acheté sur la page du jeu).
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Passes = require(Config:WaitForChild("Passes"))
local Produits = require(Config:WaitForChild("Produits"))
local Squat = require(Config:WaitForChild("Squat"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Donnees = require(script.Parent.Donnees)
local Squats = require(script.Parent.Squats)

local Achats = {}

type Cadeau = { pour: number, cle: string, heure: number }
local cadeaux: { [Player]: Cadeau } = {} -- destinataire choisi par chaque acheteur
local aSauver: { [string]: Player } = {} -- [reçu] = destinataire d'un cadeau livré mais pas encore sauvé

---------------------------------------------------------------- Passes

local function poserPasse(player: Player, cle: string, possede: boolean)
	player:SetAttribute(Passes.attribut(cle), possede)
	local d = Donnees.donnees(player)
	if d then
		d.passes = d.passes or {}
		d.passes[cle] = if possede then true else nil
	end
end

-- Ajoute le prix d'un passe aux Robux dépensés du joueur
local function compterPasse(player: Player, id: number)
	local ok, infos = pcall(function()
		return MarketplaceService:GetProductInfoAsync(id, Enum.InfoType.GamePass)
	end)
	local prix = ok and type(infos) == "table" and tonumber(infos.PriceInRobux)
	local d = Donnees.donnees(player)
	if prix and d then
		d.robuxDepenses = (d.robuxDepenses or 0) + prix
	elseif not ok then
		warn(`[Achats] prix du passe {id} introuvable, Robux dépensés de {player.Name} non comptés : {infos}`)
	end
end

local function verifierPasses(player: Player)
	local d = Donnees.donnees(player)
	for cle, passe in Passes.LISTE do
		task.spawn(function()
			local ok, possede = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passe.id)
			end)
			if player.Parent ~= Players then
				return
			end
			if ok then
				-- Roblox fait foi (un achat de test en Studio ne dure que la partie de test)
				local connu = d and d.passes and d.passes[cle] == true
				poserPasse(player, cle, possede == true)
				if possede == true and d and not connu then
					-- Acheté hors du jeu (page du jeu) depuis la dernière visite : compté maintenant
					compterPasse(player, passe.id)
				end
			else
				-- Roblox ne répond pas : on garde ce que le profil connaît
				player:SetAttribute(Passes.attribut(cle), d and d.passes and d.passes[cle] == true or false)
			end
		end)
	end
end

local function surPasseAchete(player: Player, id: number, achete: boolean)
	if not achete then
		return
	end
	local cle, passe = Passes.de(id)
	if cle and passe then
		local deja = Passes.possede(player, cle)
		poserPasse(player, cle, true)
		Remotes.Notif:FireClient(player, string.format(Textes.ACHAT_PASSE, passe.nom))
		task.spawn(function()
			if not deja and not RunService:IsStudio() then -- achat de test : aucun Robux dépensé
				compterPasse(player, id)
			end
			Donnees.sauvegarderAsync(player)
		end)
	end
end

---------------------------------------------------------------- Règles par pays

-- Tirages payants interdits pour ce joueur ? Si Roblox ne répond pas, on les interdit (prudence).
local function verifierPolitique(player: Player)
	local ok, infos = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	if player.Parent ~= Players then
		return
	end
	local interdits = not ok or (type(infos) == "table" and infos.ArePaidRandomItemsRestricted == true)
	player:SetAttribute("TiragesPayantsInterdits", interdits)
end

local function vendable(player: Player, p: Produits.Produit): boolean
	return not (Produits.TIRAGE[p.genre] and player:GetAttribute("TiragesPayantsInterdits") ~= false)
end

---------------------------------------------------------------- Livraison

local function publierSauts(player: Player)
	local d = Donnees.donnees(player)
	player:SetAttribute("SautsChanceux", d and d.sautsChanceux or 0)
end

-- Chance du serveur : le multiplicateur en cours devient le plus grand des deux, la durée s'ajoute au temps restant
local function chanceServeur(acheteur: Player, multiplicateur: number)
	local maintenant = Workspace:GetServerTimeNow()
	local enCours = Produits.chanceServeur()
	local fin = Workspace:GetAttribute("ChanceServeurFin")
	local reste = if enCours > 1 and type(fin) == "number" then math.max(fin - maintenant, 0) else 0
	Workspace:SetAttribute("ChanceServeur", math.max(enCours, multiplicateur))
	Workspace:SetAttribute(
		"ChanceServeurFin",
		maintenant + math.min(reste + Produits.CHANCE_SERVEUR_DUREE, Produits.CHANCE_SERVEUR_MAX)
	)
	Workspace:SetAttribute("ChanceServeurNom", acheteur.DisplayName)
	Remotes.Notif:FireAllClients(string.format(Textes.CHANCE_SERVEUR_ANNONCE, acheteur.DisplayName, multiplicateur))
end

-- Donne le contenu du produit à `pour` ; rend le texte de ce qui a été donné (pour les messages)
local function livrer(acheteur: Player, pour: Player, p: Produits.Produit): string
	local d = Donnees.donnees(pour)
	if p.genre == "sauts" then
		d.sautsChanceux = (d.sautsChanceux or 0) + (p.sauts or 0)
		publierSauts(pour)
		return string.format(Textes.PRODUIT_SAUTS, p.sauts or 0)
	elseif p.genre == "argent" then
		local revenu = pour:GetAttribute("RevenuParSeconde")
		local montant = Produits.argent(
			p.secondes or 0,
			if type(revenu) == "number" then revenu else 0,
			pour:GetAttribute("Chaussures") :: string?
		)
		local ls = pour:FindFirstChild("leaderstats")
		local argent = ls and ls:FindFirstChild("Argent") :: NumberValue?
		if argent then
			argent.Value += montant
		end
		return string.format(Textes.PRODUIT_ARGENT, Nombres.abreger(montant))
	elseif p.genre == "sueur" then
		local avant = d.squat.niveau
		Squats.ajouterSueur(pour, Produits.sueur(p.secondes or 0, d.squat.cage))
		return string.format(
			Textes.PRODUIT_PUISSANCE,
			Nombres.abreger((d.squat.niveau - avant) * Squat.PUISSANCE_PAR_NIVEAU)
		)
	end
	chanceServeur(acheteur, p.multiplicateur or 1)
	return string.format(Textes.PRODUIT_CHANCE_SERVEUR, p.multiplicateur or 1)
end

-- Garde les Produits.RECUS_GARDES reçus les plus récents
local function noterRecu(d: any, recu: string)
	d.recus[recu] = os.time()
	local liste = {}
	for r, t in d.recus do
		table.insert(liste, { r = r, t = t })
	end
	if #liste > Produits.RECUS_GARDES then
		table.sort(liste, function(a, b)
			return a.t > b.t
		end)
		for i = Produits.RECUS_GARDES + 1, #liste do
			d.recus[liste[i].r] = nil
		end
	end
end

-- Destinataire du cadeau choisi par l'acheteur pour ce produit, s'il est encore valable
local function destinataire(acheteur: Player, cle: string, p: Produits.Produit): Player?
	local c = cadeaux[acheteur]
	if not c or c.cle ~= cle or os.clock() - c.heure > Produits.CADEAU_DELAI then
		return nil
	end
	cadeaux[acheteur] = nil
	local pour = Players:GetPlayerByUserId(c.pour)
	if pour and pour ~= acheteur and Donnees.estCharge(pour) and vendable(pour, p) then
		return pour
	end
	return nil
end

-- Reçu livré : confirmé à Roblox une fois le destinataire d'un cadeau, puis l'acheteur, sauvés
local function confirmer(acheteur: Player, recu: string): Enum.ProductPurchaseDecision
	local pour = aSauver[recu]
	if pour and Donnees.estCharge(pour) and not Donnees.sauvegarderAsync(pour) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	aSauver[recu] = nil
	return if Donnees.sauvegarderAsync(acheteur)
		then Enum.ProductPurchaseDecision.PurchaseGranted
		else Enum.ProductPurchaseDecision.NotProcessedYet
end

local function traiterRecu(infos): Enum.ProductPurchaseDecision
	local acheteur = Players:GetPlayerByUserId(infos.PlayerId)
	local d = acheteur and Donnees.donnees(acheteur)
	if not (acheteur and d) then
		-- Joueur parti ou pas encore chargé : Roblox représentera le reçu à son prochain passage
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local recu = tostring(infos.PurchaseId)
	if d.recus[recu] then
		-- Déjà livré : il ne manque que la sauvegarde
		return confirmer(acheteur, recu)
	end
	local cle, p = Produits.de(infos.ProductId)
	if not (cle and p) then
		warn(`[Achats] produit inconnu {infos.ProductId} acheté par {acheteur.Name}, reçu {recu}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local pour = (Produits.OFFRABLE[p.genre] and destinataire(acheteur, cle, p)) or acheteur
	local ok, quoi = pcall(livrer, acheteur, pour, p)
	if not ok then
		warn(`[Achats] livraison de {cle} à {pour.Name} échouée (reçu {recu}) : {quoi}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	noterRecu(d, recu)
	if infos.CurrencyType == Enum.CurrencyType.Robux and type(infos.CurrencySpent) == "number" then
		d.robuxDepenses = (d.robuxDepenses or 0) + infos.CurrencySpent
	end
	if pour ~= acheteur then
		aSauver[recu] = pour
		Remotes.Notif:FireClient(pour, string.format(Textes.CADEAU_RECU, acheteur.DisplayName, quoi))
		Remotes.Notif:FireClient(acheteur, string.format(Textes.CADEAU_ENVOYE, pour.DisplayName, quoi))
	elseif p.genre ~= "serveur" then
		Remotes.Notif:FireClient(acheteur, string.format(Textes.ACHAT_PRODUIT, quoi))
	end
	return confirmer(acheteur, recu)
end

---------------------------------------------------------------- Cadeau

-- Sans argument : l'acheteur renonce (fenêtre d'achat fermée) ; sans cela, le même produit acheté pour lui dans les
-- CADEAU_DELAI s partirait au destinataire
local function surChoixCadeau(acheteur: Player, userId: unknown, cle: unknown)
	if userId == nil then
		cadeaux[acheteur] = nil
		return
	end
	local p = type(cle) == "string" and Produits.LISTE[cle]
	local pour = type(userId) == "number" and Players:GetPlayerByUserId(userId)
	if not (p and Produits.OFFRABLE[p.genre]) then
		cadeaux[acheteur] = nil
		Remotes.CadeauChoisi:FireClient(acheteur, false, Textes.CADEAU_PAS_OFFRABLE)
		return
	end
	if not (pour and pour ~= acheteur and Donnees.estCharge(pour) and vendable(pour, p)) then
		cadeaux[acheteur] = nil
		Remotes.CadeauChoisi:FireClient(acheteur, false, Textes.CADEAU_IMPOSSIBLE)
		return
	end
	cadeaux[acheteur] = { pour = pour.UserId, cle = cle :: string, heure = os.clock() }
	Remotes.CadeauChoisi:FireClient(acheteur, true, pour.DisplayName)
end

-- Saut chanceux activé ou non (il faut des sauts en réserve, et les tirages payants permis)
local function surActiverSaut(player: Player, actif: unknown)
	local d = Donnees.donnees(player)
	local permis = d ~= nil and (d.sautsChanceux or 0) > 0 and player:GetAttribute("TiragesPayantsInterdits") == false
	player:SetAttribute("SautChanceuxActif", actif == true and permis)
end

---------------------------------------------------------------- Interface

-- Vrai si ce produit peut être proposé à ce joueur (règles par pays, produit déjà créé sur Roblox)
function Achats.vendable(player: Player, cle: string): boolean
	local p = Produits.LISTE[cle]
	return p ~= nil and p.id ~= 0 and vendable(player, p)
end

function Achats.demarrer()
	Donnees.auChargement(verifierPasses)
	Donnees.auChargement(publierSauts)
	Players.PlayerAdded:Connect(verifierPolitique)
	for _, player in Players:GetPlayers() do
		task.spawn(verifierPolitique, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		cadeaux[player] = nil
		for recu, pour in aSauver do
			if pour == player then
				aSauver[recu] = nil
			end
		end
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(surPasseAchete)
	MarketplaceService.ProcessReceipt = traiterRecu
	Remotes.ChoisirCadeau.OnServerEvent:Connect(surChoixCadeau)
	Remotes.ActiverSautChanceux.OnServerEvent:Connect(surActiverSaut)
end

return Achats
