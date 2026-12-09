--!nocheck
-- Contrôle des faces superposées (z-fighting) : deux faces de blocs tournées du même côté, dans le même plan
-- (à moins de 0,02 stud), qui se recouvrent, se disputent l'affichage et clignotent (« bug de texture »).
-- Ne regarde que les Parts en bloc visibles (pas les cylindres ni les boules). Les dessous (face tournée vers le
-- bas) sont comptés à part : posés sur un socle, ils ne se voient jamais.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Régler RACINES : chaque Model enfant
-- est contrôlé à part (les pièces de deux Models différents ne sont pas comparées entre elles).

local RACINES = { game.ServerStorage:FindFirstChild("MachinesSquat") }
local ECART_PLAN = 0.02 -- deux faces plus proches que ça sont dans le même plan
local RECOUVREMENT = 0.01 -- deux faces qui se touchent juste par un bord ne comptent pas

local function faces(p)
	local cf, s = p.CFrame, p.Size / 2
	local R, U, L = cf.RightVector, cf.UpVector, -cf.LookVector
	local t = {}
	for _, a in { { R, s.X, U, s.Y, L, s.Z }, { U, s.Y, R, s.X, L, s.Z }, { L, s.Z, R, s.X, U, s.Y } } do
		for _, sg in { 1, -1 } do
			local n = a[1] * sg
			table.insert(t, { n = n, c = cf.Position + n * a[2], u = a[3], hu = a[4], v = a[5], hv = a[6] })
		end
	end
	return t
end

local function proj(f, ax)
	local c = f.c:Dot(ax)
	local r = math.abs(f.u:Dot(ax)) * f.hu + math.abs(f.v:Dot(ax)) * f.hv
	return c - r, c + r
end

-- Deux rectangles du même plan se recouvrent s'ils se chevauchent sur chacun de leurs axes
local function recouvre(a, b)
	for _, ax in { a.u, a.v, b.u, b.v } do
		local a0, a1 = proj(a, ax)
		local b0, b1 = proj(b, ax)
		if math.min(a1, b1) - math.max(a0, b0) < RECOUVREMENT then
			return false
		end
	end
	return true
end

local sortie = {}
for _, racine in RACINES do
	for _, m in racine:GetChildren() do
		if m:IsA("Model") then
			local blocs = {}
			for _, p in m:GetDescendants() do
				if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Transparency < 1 then
					table.insert(blocs, p)
				end
			end
			local visibles, dessous = 0, 0
			for i = 1, #blocs do
				local fa = faces(blocs[i])
				for j = i + 1, #blocs do
					for _, a in fa do
						for _, b in faces(blocs[j]) do
							local memePlan = a.n:Dot(b.n) > 0.9999 and math.abs((b.c - a.c):Dot(a.n)) < ECART_PLAN
							if memePlan and recouvre(a, b) then
								if a.n.Y < -0.99 then
									dessous += 1
								else
									visibles += 1
									table.insert(
										sortie,
										m:GetFullName() .. " : " .. blocs[i].Name .. " / " .. blocs[j].Name
									)
								end
							end
						end
					end
				end
			end
			table.insert(sortie, m:GetFullName() .. " -> visibles " .. visibles .. ", dessous " .. dessous)
		end
	end
end
return table.concat(sortie, "\n")
