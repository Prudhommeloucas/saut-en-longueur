--!nocheck
-- Vitrine du décor : tous les modèles des biomes, en rangées, loin de la map (Workspace.VitrineDecor).
-- Après 00 à 10. Pour vérifier les modèles ; relancer remplace la vitrine. La supprimer après usage.
local D = _G.Decor
local ORDRE = { "Plaine", "Desert", "Banquise", "Volcan", "Foret", "Savane", "Jungle", "Marais", "Canyon", "Montagne" }
local SOLS = {
	"#1fd40c",
	"#e8c26a",
	"#eef6fc",
	"#55494a",
	"#3f9a2e",
	"#c9b45a",
	"#2fae4a",
	"#6b7d3a",
	"#d2733f",
	"#8d8d8d",
}
local ORIGINE = Vector3.new(0, 300, 3000)
local PAS_X, PAS_Z = 16, 34

local ancienne = workspace:FindFirstChild("VitrineDecor")
if ancienne then
	ancienne:Destroy()
end
local vitrine = Instance.new("Folder")
vitrine.Name = "VitrineDecor"
vitrine.Parent = workspace

for i, nom in ORDRE do
	local b = D.biomes[nom]
	local rangee = Instance.new("Folder")
	rangee.Name = nom
	local z = ORIGINE.Z + (i - 1) * PAS_Z
	local sol = Instance.new("Part")
	sol.Anchored = true
	sol.Size = Vector3.new(19 * PAS_X, 1, PAS_Z - 4)
	sol.CFrame = CFrame.new(ORIGINE.X + 9 * PAS_X - 8, ORIGINE.Y - 0.5, z)
	sol.Color = Color3.fromHex(SOLS[i])
	sol.Parent = rangee
	local x = ORIGINE.X
	-- Trois variantes de chaque arbre, puis deux de chaque élément
	for _, a in b.arbres do
		for v = 1, 3 do
			local m = a.f(Random.new(v * 7919 + i))
			m:PivotTo(CFrame.new(x, ORIGINE.Y, z))
			m.Parent = rangee
			x += PAS_X
		end
	end
	for _, d in b.decors do
		for v = 1, 2 do
			local m
			if d.mur then
				local mur = Instance.new("Part")
				mur.Anchored = true
				mur.Size = Vector3.new(10, 24, 2)
				mur.CFrame = CFrame.new(x, ORIGINE.Y + 12, z + 1)
				mur.Color = Color3.fromHex("#5a3d22")
				mur.Parent = rangee
				m = d.f(Random.new(v * 104729 + i), { hauteur = 24 })
				m:PivotTo(CFrame.new(x, ORIGINE.Y + 24, z))
			else
				m = d.f(Random.new(v * 104729 + i))
				m:PivotTo(CFrame.new(x, ORIGINE.Y, z))
			end
			m.Parent = rangee
			x += PAS_X * 0.8
		end
	end
	rangee.Parent = vitrine
	task.wait()
end

return "Vitrine construite"
