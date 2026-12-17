--!nocheck
-- Aides de la vitrine (T-410), à coller dans execute_luau après 00_outils.luau. Une partie de test efface _G :
-- recoller alors les deux fichiers.
--   _G.AnimVitrine(zone, ordre, ANIMAUX) : construit (ou remplace) les animaux dans Workspace.VitrineAnatomie.ZoneN,
--     les aligne et renvoie le bilan : Parts, faces superposées visibles, pièces décollées, positions.
--   _G.AnimPoser(zone, ids?) : copie la vitrine validée (ou seulement les ids donnés) dans ReplicatedStorage.Assets.Animaux (pivot à l'origine) et range
--     les anciens modèles dans ServerStorage.AnimauxAvantT410.
--   _G.AnimRetailler(zones) : met les modèles posés (Assets.Animaux) de ces zones à la hauteur de leur rang
--     (A.HAUTEUR_RANG), sans les reconstruire ; sans effet s'ils y sont déjà.
-- Rangée de la zone N : z = 7000 + 100 × N, y = 800, x à partir de 5999, animaux tournés vers -X ; une caméra du
-- côté des z plus petits voit leur flanc droit.

local A = _G.Anim

local function etendueX(m)
	local mn, mx = math.huge, -math.huge
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local h = p.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local x = p.CFrame:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)).X
						mn, mx = math.min(mn, x), math.max(mx, x)
					end
				end
			end
		end
	end
	return mn, mx
end

_G.AnimAligner = function(zone, ordre)
	local dossier = workspace.VitrineAnatomie:FindFirstChild("Zone" .. zone)
	local z = 7000 + 100 * zone
	local x, out = 5999, {}
	for _, n in ordre do
		local m = dossier:FindFirstChild(n)
		if m then
			m:PivotTo(CFrame.new(0, 800, z) * CFrame.Angles(0, math.rad(90), 0))
			local mn, mx = etendueX(m)
			m:PivotTo(CFrame.new(x - mn, 800, z) * CFrame.Angles(0, math.rad(90), 0))
			table.insert(out, string.format("%s %.0f..%.0f", n, x, x + mx - mn))
			x += mx - mn + 6
		end
	end
	return table.concat(out, ", ")
end

_G.AnimVitrine = function(zone, ordre, ANIMAUX)
	local V = workspace:FindFirstChild("VitrineAnatomie") or Instance.new("Folder")
	V.Name = "VitrineAnatomie"
	V.Parent = workspace
	local dossier = V:FindFirstChild("Zone" .. zone) or Instance.new("Folder")
	dossier.Name = "Zone" .. zone
	dossier.Parent = V
	local res = A.zone(zone, ANIMAUX, dossier)
	local pos = _G.AnimAligner(zone, ordre)
	local vis, dec = {}, {}
	for _, a in ANIMAUX do
		local m = dossier[a.id]
		local l = A.visibles(m)
		if #l > 0 then
			table.insert(vis, m.Name .. ":" .. table.concat(l, ","))
		end
		local d = A.decolles(m)
		if #d > 0 then
			table.insert(dec, m.Name .. ":" .. table.concat(d, ","))
		end
	end
	return res .. "\nvisibles: " .. table.concat(vis, " ; ") .. "\ndécollés: " .. table.concat(dec, " ; ") .. "\n" .. pos
end

_G.AnimPoser = function(zone, ids)
	local garder
	if ids then
		garder = {}
		for _, id in ids do
			garder[id] = true
		end
	end
	local dest = game.ReplicatedStorage.Assets.Animaux
	local sauve = game.ServerStorage:FindFirstChild("AnimauxAvantT410") or Instance.new("Folder")
	sauve.Name = "AnimauxAvantT410"
	sauve.Parent = game.ServerStorage
	local out = {}
	for _, m in workspace.VitrineAnatomie["Zone" .. zone]:GetChildren() do
		if garder and not garder[m.Name] then
			continue
		end
		local ancien = dest:FindFirstChild(m.Name)
		if ancien then
			-- on garde le tout premier modèle d'avant T-410, pas les versions intermédiaires
			if sauve:FindFirstChild(m.Name) then
				ancien:Destroy()
			else
				ancien.Parent = sauve
			end
		end
		local copie = m:Clone()
		copie:PivotTo(CFrame.identity)
		copie.Parent = dest
		table.insert(out, string.format("%s=%d", copie.Name, #copie:GetChildren()))
	end
	return table.concat(out, ", ") .. " | sauvegarde=" .. #sauve:GetChildren()
end

-- À la main et pas par ScaleTo, qui changerait l'échelle de référence lue par le jeu (HabillageAnimal.echelle)
_G.AnimRetailler = function(zones)
	local out = {}
	for _, m in game.ReplicatedStorage.Assets.Animaux:GetChildren() do
		local but = A.HAUTEUR_RANG[m:GetAttribute("Rang")]
		if not (but and table.find(zones, m:GetAttribute("Zone"))) then
			continue
		end
		local pivot = m:GetPivot()
		local bas, haut = math.huge, -math.huge
		local parts = {}
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				local cf, t = pivot:ToObjectSpace(p.CFrame), p.Size / 2
				local e = math.abs(cf.XVector.Y) * t.X + math.abs(cf.YVector.Y) * t.Y + math.abs(cf.ZVector.Y) * t.Z
				bas, haut = math.min(bas, cf.Y - e), math.max(haut, cf.Y + e)
				parts[p] = cf
			end
		end
		local k = but / (haut - bas)
		if math.abs(k - 1) > 0.03 then
			for p, cf in parts do
				p.Size *= k
				p.PivotOffset = p.PivotOffset.Rotation + p.PivotOffset.Position * k
				p.CFrame = pivot * (cf.Rotation + cf.Position * k)
			end
			table.insert(out, string.format("%s ×%.2f", m.Name, k))
		end
	end
	return #out .. " modèles : " .. table.concat(out, ", ")
end

return "vitrine prête"
