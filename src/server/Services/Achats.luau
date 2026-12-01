-- Achats en Robux (T-602) : passes et produits de Config/Boutique.
-- Passes : vérifiés à l'arrivée du joueur et à chaque achat, posés en attribut (vrai s'il le possède), gardés en
-- copie dans le profil au cas où Roblox ne répond pas.
-- Produits : livrés uniquement ici, dans ProcessReceipt. Chaque reçu est noté dans le profil et n'est confirmé à
-- Roblox qu'une fois la sauvegarde faite : jamais deux fois, même après une coupure (sinon Roblox le renvoie).
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Boutique = require(Config:WaitForChild("Boutique"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Donnees = require(script.Parent.Donnees)
local Recompenses = require(script.Parent.Recompenses)

local Achats = {}

local ATTENTE_CHARGEMENT = 15 -- secondes pour que le profil d'un joueur qui vient d'arriver se charge
local ATTENTE_SAUVEGARDE = 20 -- secondes pour que la sauvegarde qui contient le reçu soit faite

local function notif(player: Player, message: string)
	Remotes.Notif:FireClient(player, message)
end

-- ---------------------------------------------------------------- Passes

local function poserPasse(player: Player, cle: string, possede: boolean)
	player:SetAttribute(cle, possede)
	local d = Donnees.donnees(player)
	if d then
		d.achats.passes[cle] = if possede then true else nil
	end
end

local function verifierPasses(player: Player)
	local d = Donnees.donnees(player)
	for cle, passe in Boutique.PASSES do
		task.spawn(function()
			local ok, possede = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passe.id)
			end)
			if player.Parent ~= Players then
				return
			end
			if ok then
				poserPasse(player, cle, possede == true)
			else
				-- Roblox ne répond pas : on garde ce que le profil connaît
				player:SetAttribute(cle, d and d.achats.passes[cle] == true or false)
			end
		end)
	end
end

local function surPasseAchete(player: Player, id: number, achete: boolean)
	if not achete then
		return
	end
	local cle, passe = Boutique.passeDe(id)
	if cle then
		poserPasse(player, cle, true)
		notif(player, string.format(Textes.ACHAT_PASSE, passe.nom))
	end
end

-- ---------------------------------------------------------------- Produits

-- Applique le contenu d'un produit. Renvoie faux si ce produit ne peut pas encore être livré.
local function livrer(player: Player, produit): boolean
	if produit.pasEncore then
		return false
	end
	if produit.gemmes or produit.boost then
		Recompenses.donner(player, { gemmes = produit.gemmes, boost = produit.boost }, Textes.ACHAT_PRODUIT)
	end
	if produit.toursRoue then
		Recompenses.ajouterToursRoue(player, produit.toursRoue)
		notif(player, string.format(Textes.ACHAT_TOURS_ROUE, produit.toursRoue))
	end
	if produit.vent then
		local maintenant = Workspace:GetServerTimeNow()
		local fin = math.max(Workspace:GetAttribute("VentFavorableFin") or 0, maintenant) + Boutique.VENT_DUREE
		Workspace:SetAttribute("VentFavorableFin", fin)
		Workspace:SetAttribute("VentFavorableNom", player.DisplayName)
		Remotes.Notif:FireAllClients(string.format(Textes.VENT_FAVORABLE, player.DisplayName))
	end
	return true
end

-- Vrai quand la dernière sauvegarde réussie du profil contient ce reçu ; sinon force une sauvegarde et l'attend
local function sauvegardeContient(profil, recu: string): boolean
	local function dedans(): boolean
		local sauve = profil.LastSavedData
		return sauve ~= nil and sauve.achats ~= nil and table.find(sauve.achats.recus, recu) ~= nil
	end
	if dedans() then
		return true
	end
	local fini = false
	local lien = profil.OnAfterSave:Connect(function()
		if dedans() then
			fini = true
		end
	end)
	profil:Save()
	local debut = os.clock()
	while not fini and profil:IsActive() and os.clock() - debut < ATTENTE_SAUVEGARDE do
		task.wait(0.5)
	end
	lien:Disconnect()
	return dedans()
end

local function traiterRecu(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- Roblox le renverra à sa prochaine venue
	end
	local debut = os.clock()
	while not Donnees.estCharge(player) and player.Parent == Players and os.clock() - debut < ATTENTE_CHARGEMENT do
		task.wait(0.25)
	end
	local profil = Donnees.profil(player)
	if not (profil and profil:IsActive()) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local recu = tostring(info.PurchaseId)
	local achats = profil.Data.achats

	if not table.find(achats.recus, recu) then
		local cle, produit = Boutique.produitDe(info.ProductId)
		if not (cle and livrer(player, produit)) then
			warn("Produit non livrable pour l'instant :", info.ProductId, cle)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		table.insert(achats.recus, recu)
		while #achats.recus > Boutique.RECUS_GARDES do
			table.remove(achats.recus, 1)
		end
	end

	if sauvegardeContient(profil, recu) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	-- Livré mais pas encore sauvegardé : Roblox renverra le reçu, il ne sera pas livré une seconde fois
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

function Achats.demarrer()
	Donnees.auChargement(verifierPasses)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(surPasseAchete)
	MarketplaceService.ProcessReceipt = function(info)
		local ok, decision = pcall(traiterRecu, info)
		if not ok then
			warn("Erreur pendant la livraison d'un achat :", decision)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		return decision
	end
end

return Achats
