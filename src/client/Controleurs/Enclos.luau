-- Enclos (T-305) : côté joueur.
--   - L'invite « Améliorer » du panneau en bois n'apparaît que devant son propre enclos (le serveur la refuse
--     de toute façon aux autres) ;
--   - un son quand son enclos monte de niveau.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Sons = require(Shared:WaitForChild("Config"):WaitForChild("Sons"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))

local joueur = Players.LocalPlayer

local Controleur = {}

-- Le serveur active l'invite ; ici on la cache si l'enclos n'est pas le nôtre (réglage local, non répliqué)
local function suivreEnclos(modele: Instance)
	local function invite(): ProximityPrompt?
		local p = modele:FindFirstChild("Ameliorer", true)
		return if p and p:IsA("ProximityPrompt") then p else nil
	end
	local function verifier()
		local p = invite()
		if p and p.Enabled and modele:GetAttribute("Proprietaire") ~= joueur.UserId then
			p.Enabled = false
		end
	end
	local branchee: ProximityPrompt? = nil
	local function brancher()
		local p = invite()
		if p and p ~= branchee then
			branchee = p
			p:GetPropertyChangedSignal("Enabled"):Connect(verifier)
		end
		verifier()
	end
	modele:GetAttributeChangedSignal("Proprietaire"):Connect(verifier)
	modele.DescendantAdded:Connect(function(d)
		if d:IsA("ProximityPrompt") then
			brancher()
		end
	end)
	brancher()
end

function Controleur.demarrer()
	Map.surChaque("Enclos", suivreEnclos)

	local son = Instance.new("Sound")
	son.Name = "SonAmeliorationEnclos"
	son.SoundId = Sons.Amelioration
	son.Volume = 0.8
	son.Parent = SoundService
	local niveau = joueur:GetAttribute("NiveauEnclos")
	joueur:GetAttributeChangedSignal("NiveauEnclos"):Connect(function()
		local nouveau = joueur:GetAttribute("NiveauEnclos")
		if type(niveau) == "number" and type(nouveau) == "number" and nouveau > niveau then
			son:Play()
		end
		niveau = nouveau
	end)
end

return Controleur
