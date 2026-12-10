-- Achats en Robux (T-701 ; repris du service de l'ancien jeu, branche ancien-achats). Ici, les passes (Config/Passes) :
-- vérifiés auprès de Roblox à l'arrivée du joueur et à chaque achat, posés en attribut « Passe<cle> » (vrai s'il le
-- possède), et gardés en copie dans le profil (passes[cle] = true) au cas où Roblox ne répond pas.
-- Les produits (achats répétables, reçus notés et confirmés après sauvegarde) viendront à T-702.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Passes = require(Config:WaitForChild("Passes"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Donnees = require(script.Parent.Donnees)

local Achats = {}

local function poserPasse(player: Player, cle: string, possede: boolean)
	player:SetAttribute(Passes.attribut(cle), possede)
	local d = Donnees.donnees(player)
	if d then
		d.passes = d.passes or {}
		d.passes[cle] = if possede then true else nil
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
				poserPasse(player, cle, possede == true)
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
		poserPasse(player, cle, true)
		Remotes.Notif:FireClient(player, string.format(Textes.ACHAT_PASSE, passe.nom))
		task.spawn(Donnees.sauvegarderAsync, player)
	end
end

function Achats.demarrer()
	Donnees.auChargement(verifierPasses)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(surPasseAchete)
end

return Achats
