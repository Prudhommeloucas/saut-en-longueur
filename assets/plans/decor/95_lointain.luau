--!nocheck
-- Couloir visible de loin (H-059, 2026-12-28, P3, demande de Mathieu : « ça ne charge pas au loin, optimise sans que
-- ça bugue, pour que ça charge au loin et que ce soit beau »).
-- Le streaming ne charge le couloir que jusqu'à StreamingTargetRadius (1 024 studs) : au-delà, le vide. SLIM
-- (Model.LevelOfDetail = SLIM, docs Roblox « SLIM ») affiche à la place une version légère, calculée par Roblox, des
-- Models statiques qui ne sont pas chargés, et regroupe leurs pièces en peu d'appels de dessin quand c'est plus
-- rapide. Il ne s'applique qu'aux Models (pas aux Folders) entièrement ancrés et immobiles.
--
-- Ce plan transforme les dossiers Sol, Murs et Decor de chaque Map.Couloir.ZoneN en Models du même nom, avec les
-- mêmes enfants, attributs et tags, réglés en SLIM. Ce qui bouge (DecorMurs, DecorCiel, Surprises : tag DecorAnime)
-- n'y est pas. Les ponts et arcs-en-ciel de DecorCiel sont réglés en SLIM par 96_ciel.luau, les planètes y restent
-- toujours chargées (Persistent).
-- Le code et les plans lisent ces dossiers par leur nom : rien d'autre à changer. Un plan qui les recrée en Folder
-- (map.luau, 99_placement.luau) fait perdre le réglage : relancer ensuite ce plan. Relancer ne change rien de plus.
-- SLIM demande une place publiée en Team Create (c'est le cas de la place partagée) ; l'image légère se calcule au
-- premier lancement, une à deux minutes plus tard.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit).

local CollectionService = game:GetService("CollectionService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local NOMS = { "Sol", "Murs", "Decor" }

local function enModele(dossier: Instance): Model
	if dossier:IsA("Model") then
		return dossier
	end
	local m = Instance.new("Model")
	m.Name = dossier.Name
	for nom, v in dossier:GetAttributes() do
		m:SetAttribute(nom, v)
	end
	for _, tag in CollectionService:GetTags(dossier) do
		CollectionService:AddTag(m, tag)
	end
	m.Parent = dossier.Parent
	for _, enfant in dossier:GetChildren() do
		enfant.Parent = m
	end
	dossier:Destroy()
	return m
end

local enregistrement = ChangeHistoryService:TryBeginRecording("Couloir visible de loin (H-059)")
local faits, ignores = 0, {}
for _, zone in workspace.Map.Couloir:GetChildren() do
	if zone.Name:match("^Zone%d+$") then
		for _, nom in NOMS do
			local d = zone:FindFirstChild(nom)
			if d then
				-- Rien d'animé ni de physique dans un Model SLIM
				local anime = false
				for _, x in d:GetDescendants() do
					if
						CollectionService:HasTag(x, "DecorAnime")
						or (x:IsA("BasePart") and not x.Anchored)
						or x:IsA("Humanoid")
					then
						anime = true
						break
					end
				end
				if anime then
					table.insert(ignores, zone.Name .. "." .. nom)
				else
					local m = enModele(d)
					m.LevelOfDetail = Enum.ModelLevelOfDetail.SLIM
					m.ModelStreamingMode = Enum.ModelStreamingMode.Default
					faits += 1
				end
			end
		end
		task.wait()
	end
end
if enregistrement then
	ChangeHistoryService:FinishRecording(enregistrement, Enum.FinishRecordingOperation.Commit)
end
return ("Couloir en SLIM : %d Models%s"):format(
	faits,
	#ignores > 0 and (" ; laissés (quelque chose bouge) : " .. table.concat(ignores, ", ")) or ""
)
