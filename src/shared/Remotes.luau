-- Liste unique des événements réseau. Le serveur les crée dans ReplicatedStorage.Remotes,
-- le client les attend. Tout nouvel événement s'ajoute ici, avec son sens et ses arguments.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EVENEMENTS = {
	-- joueur → serveur : () clic sur la jauge du saut (T-303)
	"LancerSaut",
	-- serveur → joueur : (arrivee: Vector3?, distance: number?, anneaux: { {f, cote, haut} }?, arrivees: { Vector3 }?,
	-- monstre: string?) point au sol où le saut atterrit sans anneau, distance de base et anneaux du vol (D-40),
	-- arrivées après 0, 1, 2… anneaux, monstre légendaire du vol (H-058, Config/MonstresRares) ; arrivee nil : refusé
	"SautDepart",
	-- joueur → serveur : (n: number) le joueur vient de traverser l'anneau n de son vol (D-40)
	"AnneauSaut",
	-- serveur → joueur : (capture: {espece, mutation?, taille?, revenu, nouveau, connu}?, distance: number) à
	-- l'atterrissage : animal attrapé (T-304), tiré sur la distance finale ; capture nil : rien
	"SautCapture",
	-- joueur → serveur : (puissance: number) puissance choisie au panneau ; au maximum ou plus : toujours le maximum
	"ChoisirPuissance",
	-- serveur → joueur : (message: string, genre: "erreur"?) ; affiché par le contrôleur Notifications
	"Notif",
	-- serveur → joueur : (index: { trouves, pages })
	"IndexEtat",
	-- joueur → serveur : (zone: number) récupérer la récompense de la page complète de cette zone de l'index
	"RecupererIndex",
	-- serveur → joueurs : (nom: string, position: Vector3, echelle: number?) effet ponctuel d'Assets.Effets à jouer
	-- chez chaque joueur (T-111 : ParticleEmitter:Emit sur le serveur ne se voit pas chez les joueurs)
	"Effet",
	-- joueur → serveur : () bouton vert du panneau en bois devant son enclos : acheter le niveau suivant (T-305)
	"AmeliorerEnclos",
	-- joueur → serveur : (id: string) acheter cette paire au stand de chaussures de son enclos (T-306)
	"AcheterChaussures",
	-- joueur → serveur : (id: string) porter une paire possédée
	"PorterChaussures",
	-- joueur → serveur : () renvoie-moi l'état de mes chaussures (à l'ouverture de l'écran du stand)
	"DemanderChaussures",
	-- serveur → joueur : (etat: { possede = { [id] = true }, porte = id })
	"ChaussuresEtat",
	-- joueur → serveur : () panneau au-dessus de sa machine à squat : acheter le niveau de cage suivant (T-302)
	"AmeliorerCage",
	-- serveur → joueur : (id: number?, duree: number?) une pastille du squat apparaît pour duree secondes (T-302) ;
	-- id nil : le joueur a quitté sa machine, retirer la pastille affichée
	"PastilleSquat",
	-- joueur → serveur : (id: number) le joueur a touché la pastille id à temps
	"ToucherPastille",
	-- serveur → joueur : (animaux: { { espece, mutation?, taille?, revenu, prix, dansEnclos, garde } }) tous ses
	-- animaux, dans l'ordre du profil (la position dans la liste, vérifiée par espèce, mutation et taille, sert
	-- d'identifiant à RangerAnimal, VendreAnimal, GarderAnimal ; prix : prix de vente)
	"AnimauxEtat",
	-- joueur → serveur : () renvoyer AnimauxEtat : la liste envoyée à l'arrivée a pu partir avant que le sac à dos
	-- l'écoute (un événement en attente ne va qu'au premier écouteur, ici le HUD)
	"DemanderAnimaux",
	-- joueur → serveur : (n: number, espece: string, mutation: string?, taille: string?, dansEnclos: boolean,
	-- position: Vector3?) poser l'animal n dans son enclos (à cette position si elle est sur son sol, sinon au hasard)
	-- ou le remettre dans le sac à dos ; si l'animal n n'est pas celui-là, le serveur renvoie la liste à jour
	"RangerAnimal",
	-- joueur → serveur : (n: number?, espece: string?, mutation: string?, taille: string?) tenir dans la main l'animal n
	-- du sac à dos (visible de tous) ; n nil : main vide
	"TenirAnimal",
	-- joueur → serveur : (n: number, espece: string, mutation: string?, taille: string?) vendre l'animal n (refusé
	-- s'il est gardé ; s'il n'est pas celui-là, le serveur renvoie la liste à jour) (T-305)
	"VendreAnimal",
	-- joueur → serveur : () vendre tout le sac à dos, sauf les animaux gardés
	"VendreTout",
	-- joueur → serveur : (n: number, espece: string, mutation: string?, taille: string?, garde: boolean) poser ou ôter
	-- le cadenas de l'animal n (même vérification que VendreAnimal)
	"GarderAnimal",
	-- serveur → joueur : (montant: number, nombre: number) vente faite : pièces reçues, animaux vendus
	"VenteFaite",
	-- serveur → joueurs : (espece: string, mutation: string?, taille: string?, pivot: CFrame) un animal posé dans un
	-- enclos vient d'être vendu, à cet endroit : chaque joueur joue sa dislocation (EffetsVente)
	"AnimalVendu",
	-- serveur → joueur : (montant: number, absence: number, plafond: number) au retour, pièces déjà versées pour les
	-- revenus de l'enclos pendant l'absence (secondes ; plafond : absence maximale payée) (T-305, écran HorsLigne)
	"RevenusHorsLigne",
	-- serveur → joueurs : (userId: number, nom: string, espece: string, mutation: string?, taille: string?) un joueur
	-- vient d'attraper un animal assez rare pour être annoncé à tout le serveur (Config/Annonce, contrôleur AnnonceCapture)
	"AnnonceCapture",
	-- joueur → serveur : (userId: number?, cle: string?) offrir le produit `cle` (Config/Produits) à ce joueur du serveur ;
	-- à faire juste avant PromptProductPurchase (T-702). userId nil : plus de cadeau en attente
	"ChoisirCadeau",
	-- serveur → joueur : (ok: boolean, texte: string) réponse à ChoisirCadeau : ok, texte = nom du destinataire (lancer
	-- l'achat) ; refusé, texte = la raison à afficher
	"CadeauChoisi",
	-- joueur → serveur : (actif: boolean) dépenser un saut chanceux de la réserve à chaque saut, ou plus (T-702)
	"ActiverSautChanceux",
	-- joueur → serveur : () bouton de test « Force » : + Squat.TRICHE_NIVEAUX niveaux de squat (en Studio seulement)
	"TricheForce",
}

local Remotes = {} :: { [string]: RemoteEvent }

if RunService:IsServer() then
	local dossier = ReplicatedStorage:FindFirstChild("Remotes")
	if not dossier then
		dossier = Instance.new("Folder")
		dossier.Name = "Remotes"
		dossier.Parent = ReplicatedStorage
	end
	for _, nom in EVENEMENTS do
		local ev = dossier:FindFirstChild(nom)
		if not ev then
			ev = Instance.new("RemoteEvent")
			ev.Name = nom
			ev.Parent = dossier
		end
		Remotes[nom] = ev
	end
else
	local dossier = ReplicatedStorage:WaitForChild("Remotes")
	for _, nom in EVENEMENTS do
		Remotes[nom] = dossier:WaitForChild(nom)
	end
end

return Remotes
