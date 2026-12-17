-- Ciel de coucher de soleil (H-011 à H-015, 2026-12-17, P3) : à coller dans la barre de commande de Studio (mode Edit).
-- Depuis H-015, le fond est l'image de Mathieu (assets/images/ciel/fond_mathieu.webp, faite par lui), posée sur
-- les six faces par assets/images/ciel/projeter_fond.py. Son soleil est à 10° de haut, 15° à gauche du couloir
-- vu du spawn ; la lumière de Lighting vient de la même direction (ClockTime 6,68, latitude 9). Le soleil de
-- Roblox est caché (il est dans l'image). La map n'est pas touchée.
-- Faces de Roblox (relevées avec des faces de repère) : Lf regarde +X (bout du couloir), Rt -X, Bk +Z, Ft -Z.

local L = game:GetService("Lighting")
L.ClockTime = 6.68
L.GeographicLatitude = 9
L.Brightness = 2.4
L.Ambient = Color3.fromRGB(95, 90, 105)
L.OutdoorAmbient = Color3.fromRGB(150, 145, 160)
L.ColorShift_Top = Color3.fromRGB(255, 225, 195)
L.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)

local ciel = L:FindFirstChildOfClass("Sky") or Instance.new("Sky", L)
ciel.SkyboxLf = "rbxassetid://116802879862138"
ciel.SkyboxRt = "rbxassetid://73485553760624"
ciel.SkyboxBk = "rbxassetid://121500429799420"
ciel.SkyboxFt = "rbxassetid://82480409787482"
ciel.SkyboxUp = "rbxassetid://94635135661832"
ciel.SkyboxDn = "rbxassetid://137569990713377"
ciel.SunTextureId = "rbxassetid://104009319634443" -- grosse boule de lumière à bord fondu (Soleil.png)
ciel.SunAngularSize = 30
ciel.MoonTextureId = ""
ciel.StarCount = 0
ciel.CelestialBodiesShown = false -- le soleil est dans l'image de fond

local brume = L:FindFirstChildOfClass("Atmosphere")
brume.Density, brume.Offset, brume.Glare, brume.Haze = 0.05, 0, 0, 0 -- très légère : sinon elle couvre le bas du ciel d'orange
brume.Color = Color3.fromRGB(205, 225, 245)
brume.Decay = Color3.fromRGB(250, 215, 195)

local lueur = L:FindFirstChildOfClass("BloomEffect")
lueur.Intensity, lueur.Size, lueur.Threshold = 1, 56, 0.9
local rayons = L:FindFirstChildOfClass("SunRaysEffect")
rayons.Intensity, rayons.Spread = 0.15, 1 -- discrets : les rayons doux sont peints dans le ciel
local couleurs = L:FindFirstChildOfClass("ColorCorrectionEffect")
couleurs.Contrast, couleurs.Saturation = 0.08, 0.2
couleurs.TintColor = Color3.fromRGB(255, 248, 240)
