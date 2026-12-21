-- Traduction côté client (T-802). Les textes des écrans se traduisent seuls : le tableau
-- assets/traduction/textes.csv est la table de localisation LocalizationService.Textes, et Roblox traduit tout
-- TextLabel dont le texte correspond à une ligne (paramètres {1}, {2:translate} compris). Ce module sert aux
-- textes assemblés par morceaux, que la table ne peut pas reconnaître d'un bloc : le nom complet d'un animal.
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Traduction = {}

-- Langues où le nom vient avant ses adjectifs ; les autres les mettent devant, dans l'ordre inverse
local NOM_D_ABORD = { fr = true, es = true, pt = true, it = true, id = true, vi = true, th = true, ar = true }

local traducteur: Translator? = nil
local cherche = false

local function obtenir(): Translator?
	if not cherche and RunService:IsClient() then
		cherche = true
		local ok, t = pcall(function()
			return LocalizationService:GetTranslatorForPlayerAsync(Players.LocalPlayer)
		end)
		traducteur = if ok then t else nil
	end
	return traducteur
end

-- Texte source (français) dans la langue du joueur ; inchangé sans traduction
function Traduction.texte(source: string): string
	local t = obtenir()
	if not t then
		return source
	end
	local ok, r = pcall(t.Translate, t, game, source)
	return if ok and type(r) == "string" and r ~= "" then r else source
end

-- Langue du joueur, « fr » par défaut
function Traduction.langue(): string
	local t = obtenir()
	return if t then string.sub(t.LocaleId, 1, 2) else "fr"
end

-- Nom complet d'un animal, chaque mot traduit et dans l'ordre de la langue : « Cerf Galaxie Titan » en
-- français, « Titan Galaxy Deer » en anglais (où l'adjectif passe avant le nom, la taille en premier).
function Traduction.nomAnimal(espece: string, mutation: string?, taille: string?): string
	local mots = { Traduction.texte(espece) }
	if mutation then
		table.insert(mots, Traduction.texte(mutation))
	end
	if taille then
		table.insert(mots, Traduction.texte(taille))
	end
	if not NOM_D_ABORD[Traduction.langue()] then
		local inverse = {}
		for i = #mots, 1, -1 do
			table.insert(inverse, mots[i])
		end
		mots = inverse
	end
	return table.concat(mots, " ")
end

return Traduction
