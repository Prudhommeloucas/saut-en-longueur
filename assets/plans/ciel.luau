-- Ciel de coucher de soleil (H-011, 2026-12-17, P3) : à coller dans la barre de commande de Studio (mode Edit).
-- Les six faces et le soleil sont dessinés par nous : assets/images/ciel/generer_ciel.py et generer_soleil.py.
-- Le soleil est bas, un peu à gauche du couloir vu du spawn (altitude 13°, 13° vers -Z) ; la lumière de
-- Lighting vient de la même direction (ClockTime 6,88, latitude 11). La map n'est pas touchée.
-- Faces de Roblox (relevées avec des faces de repère) : Lf regarde +X (bout du couloir), Rt -X, Bk +Z, Ft -Z.

local L = game:GetService("Lighting")
L.ClockTime = 6.88
L.GeographicLatitude = 11
L.Brightness = 2.4
L.Ambient = Color3.fromRGB(95, 90, 105)
L.OutdoorAmbient = Color3.fromRGB(150, 145, 160)
L.ColorShift_Top = Color3.fromRGB(255, 225, 195)
L.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)

local ciel = L:FindFirstChildOfClass("Sky") or Instance.new("Sky", L)
ciel.SkyboxLf = "rbxassetid://84259859294457"
ciel.SkyboxRt = "rbxassetid://115959471192974"
ciel.SkyboxBk = "rbxassetid://133807645981463"
ciel.SkyboxFt = "rbxassetid://118154714299807"
ciel.SkyboxUp = "rbxassetid://104116086402316"
ciel.SkyboxDn = "rbxassetid://102870563013707"
ciel.SunTextureId = "rbxassetid://108089681319213" -- gros soleil rond qui brille (Soleil.png)
ciel.SunAngularSize = 22
ciel.MoonTextureId = ""
ciel.StarCount = 0
ciel.CelestialBodiesShown = true

local brume = L:FindFirstChildOfClass("Atmosphere")
brume.Density, brume.Offset, brume.Glare, brume.Haze = 0.08, 0, 0, 0 -- légère : on garde les couleurs du ciel
brume.Color = Color3.fromRGB(255, 215, 185)
brume.Decay = Color3.fromRGB(235, 160, 140)

local lueur = L:FindFirstChildOfClass("BloomEffect")
lueur.Intensity, lueur.Size, lueur.Threshold = 0.8, 40, 0.95
local rayons = L:FindFirstChildOfClass("SunRaysEffect")
rayons.Intensity, rayons.Spread = 0.2, 0.6
local couleurs = L:FindFirstChildOfClass("ColorCorrectionEffect")
couleurs.Contrast, couleurs.Saturation = 0.08, 0.2
couleurs.TintColor = Color3.fromRGB(255, 248, 240)
