-- Tous les textes affichés aux joueurs, en français (base de la traduction).
-- Les %s sont remplacés par string.format.
return {
	OBJET_MANQUE = "Il te manque $%s pour %s",
	DONNEES_INDISPONIBLES = "Impossible de charger tes données pour l'instant. Reviens dans une minute.",
	DONNEES_AILLEURS = "Ta partie a été ouverte sur un autre serveur.",
	-- Enclos (T-305)
	ENCLOS_PLACES = "%d > %d", -- panneau en bois : animaux dans l'enclos > places après amélioration
	ENCLOS_PLACES_MAX = "%d / %d", -- au niveau maximal : animaux / places
	ENCLOS_PRIX = "$%s",
	ENCLOS_BOUTON_MAX = "MAX",
	ENCLOS_REVENU = "%s /s",
	ENCLOS_AMELIORE = "Enclos amélioré : %s, %d places !",
	ENCLOS_DEJA_MAX = "Ton enclos est déjà au niveau maximal.",
	ENCLOS_PAS_A_TOI = "Ce n'est pas ton enclos.",
	ENCLOS_AUCUN = "Plus d'enclos libre sur ce serveur.",
	ENCLOS_PLEIN = "Ton enclos est plein : améliore-le ou retires-en un.",
	SAC_POSER = "Clique dans ton enclos pour poser %s",
	SAC_POSER_MANETTE = "Va dans ton enclos, puis %s pour poser %s", -- touche, animal (H-049)
	CAGE_TITRE = "Cage : %s", -- charge du niveau suivant
	CAGE_SUEUR = "%s 💧 par squat",
	CAGE_PRIX = "$%s",
	CAGE_MAX = "MAX",
	CAGE_DESCENDRE = "Descends !", -- à la place du prix tant que le joueur est sur sa machine
	CAGE_AMELIOREE = "Cage améliorée : %s ! %s 💧 par squat",
	-- Gains partis du joueur pendant les squats (HudSquat, demande de Mathieu le 2026-12-18)
	SQUAT_GAIN_SUEUR = "+%s", -- à côté de la goutte
	SQUAT_NIVEAU_UP = "NIVEAU UP!", -- grand titre doré d'un niveau gagné (police sans accents : Luckiest Guy)
	SQUAT_GAIN_PUISSANCE = "+%s FORCE", -- sous le titre « NIVEAU UP! »
	-- Pastille du squat (T-302, contrôleur PastilleSquat)
	PASTILLE_BOOST = "VITESSE x%s !",
	PASTILLE_BADGE = "x%s",
	PASTILLE_SERIE = "Série %d",
	PASTILLE_FEU = "EN FEU !",
	REVELATION_CONTINUER = "Clique pour continuer", -- sous le revenu de l'animal, au dernier plan (T-404)
	REVELATION_CONTINUER_MANETTE = "Appuie sur %s pour continuer",
	MONSTRE_ANNONCE = "%s a vu le %s ! 1 chance sur 100 000 000", -- monstre légendaire du vol, à tout le serveur (H-058)
	CAPTURE_RATEE = "Rien à attraper ici !", -- atterrissage hors des sous-zones (T-304 ; plus de lien avec les chaussures, D-41)
	ANNONCE_CAPTURE = "%s a attrapé %s !", -- bandeau de l'annonce au serveur : joueur, animal (contrôleur AnnonceCapture)
	CHAUSSURES_TITRE = "Chaussures", -- écran du stand de chaussures (T-306)
	CHAUSSURES_GROUPE = "Zone %d · %s", -- titre d'un groupe de trois paires
	CHAUSSURES_BONUS = "Mutation/taille ×%s", -- bonus de la paire sur les chances de l'animal attrapé (D-41)
	CHAUSSURES_SANS_BONUS = "Sans bonus",
	CHAUSSURES_PRIX = "%s",
	CHAUSSURES_GRATUIT = "GRATUIT",
	CHAUSSURES_PORTER = "PORTER",
	CHAUSSURES_PORTEE = "PORTÉE",
	CHAUSSURES_VERROU = "VERROUILLÉ",
	CHAUSSURES_PIECES = "$%s",
	CHAUSSURES_AVANT = "Achète d'abord : %s",
	CHAUSSURES_LOIN = "Va sur l'anneau de ton stand de chaussures pour acheter.",
	SAUT_CONSIGNE = "Clique pour sauter !", -- jauge du saut (T-303)
	SAUT_CONSIGNE_TACTILE = "Touche l'écran pour sauter !",
	SAUT_CONSIGNE_MANETTE = "Appuie sur %s pour sauter !",
	SAUT_BONUS = "+%d",
	SAUT_PARFAIT = "Parfait !",
	SAUT_ZONE = "ZONE %d · %s", -- bannière quand le vol entre dans une zone
	SAUT_SOUS_ZONE = "%s %d", -- sous le compteur à l'atterrissage : « Désert 2 »
	PUISSANCE_REGLAGE = "%s / %s", -- panneau de puissance : choisie / maximum
	PUISSANCE_MAX = "MAX",
	-- Écran des animaux (EcranAnimaux)
	ANIMAUX_COMPTEUR = "%d/%d", -- animaux dans l'enclos / places
	ANIMAUX_ENCLOS = "Dans ton enclos %d/%d",
	ANIMAUX_SAC = "Sac à dos %d",
	ANIMAUX_REVENU = "$%s/s",
	REVELATION_ANNONCE = "%s a attrapé : %s !", -- bannière de la grande révélation (joueur, animal)
	ANIMAUX_RETIRER = "RETIRER",
	ANIMAUX_POSER = "POSER",
	ANIMAUX_VENDRE = "VENDRE",
	ANIMAUX_GARDE = "GARDÉ", -- bouton de vente d'un animal sous cadenas
	VENTE_SUR = "SÛR ?", -- deuxième clic demandé avant de vendre un animal rare ou tout le sac
	VENTE_GAIN = "+$%s", -- monte depuis l'argent du HUD après une vente
	VENTE_TAMPON = "VENDU", -- tampon posé sur la carte d'un animal vendu
	VENTE_VIDE = "Ton sac à dos est vide. Saute et attrape des animaux !", -- menu du marchand sans rien à vendre
	-- Écran de l'index (EcranIndex)
	INDEX_INCONNU = "???",
	INDEX_POURCENT = "(%d%%)",
	INDEX_PROGRES = "%d/%d",
	INDEX_DEBLOQUE = "Trouvés : %d/%d",
	INDEX_RECOMPENSE = "Traînée %s",
	INDEX_BONUS = "Coffre et +%d %% d'argent et de sueur",
	INDEX_VERROUILLE = "VERROUILLÉ",
	INDEX_RECUPERER = "RÉCUPÉRER",
	INDEX_RECUPERE = "RÉCUPÉRÉ", -- récompense de la page déjà prise
	-- Boutique en Robux (EcranBoutique) ; \u{E002} est l'icône Robux des polices de Roblox
	BOUTIQUE_PRIX = "\u{E002} %d",
	BOUTIQUE_PASSES = "Passes",
	BOUTIQUE_ACQUIS = "Acquis", -- passe déjà possédé
	BOUTIQUE_ANNULER = "ANNULER", -- bouton « CADEAU ! » pendant le choix d'un cadeau
	BOUTIQUE_POUR = "Pour %s", -- titre de la boutique pendant le choix d'un cadeau
	BOUTIQUE_VALEUR_SERVEUR = "× %d, %d min",
	ACHAT_PASSE = "Merci ! Passe « %s » activé",
	SAUT_AUTO = "Auto",
	-- Produits en Robux (service Achats, T-702)
	ACHAT_PRODUIT = "Merci ! %s",
	PRODUIT_SAUTS = "+%d sauts chanceux",
	PRODUIT_ARGENT = "+$%s",
	PRODUIT_PUISSANCE = "+%s Puissance",
	PRODUIT_CHANCE_SERVEUR = "Chance × %d pour tout le serveur",
	CHANCE_SERVEUR_ANNONCE = "%s offre la chance × %d à tout le serveur !",
	CHANCE_SERVEUR = "Chance du serveur × %d", -- badge, suivi du temps restant
	CADEAU_RECU = "%s t'offre un cadeau : %s",
	CADEAU_ENVOYE = "Cadeau envoyé à %s : %s",
	CADEAU_IMPOSSIBLE = "Ce joueur ne peut pas recevoir ce cadeau",
	CADEAU_PAS_OFFRABLE = "Cet achat ne s'offre pas",
	CADEAU_TITRE = "Cadeau",
	CADEAU_CHOISIR = "À qui l'offrir ?",
	CADEAU_PERSONNE = "Tu es seul sur ce serveur. Invite un ami pour lui offrir un cadeau !",
	-- Saut chanceux (contrôleur SautChanceux)
	SAUT_CHANCEUX = "× %d CHANCE",
	SAUT_CHANCEUX_RESERVE = "%d en réserve",
	SAUT_CHANCEUX_ACTIF = "ACTIVÉ",
	SAUT_CHANCEUX_ACTIVER = "Appuie pour activer",
	SAUT_CHANCEUX_COUPER = "Appuie pour couper",
	SAUT_CHANCEUX_VOIR = "Voir les chances",
	SAUT_CHANCEUX_ACHETER = "Acheter \u{E002} %d",
	-- panneau des chances du saut chanceux (règle des tirages payants)
	CHANCES_TITRE = "Chances",
	CHANCES_ENTETE = "sans → × %d",
	CHANCES_LIGNE = "%s → %s",
	CHANCES_MUTATION = "Mutation",
	CHANCES_AUCUNE = "Aucune",
	CHANCES_TAILLE = "Taille",
	CHANCES_MINI = "< 0,01 %",
	CHANCES_INFO_SAUT = "Chances à chaque saut chanceux",
	CHANCES_INFO_SERVEUR = "Pour tout le serveur, pendant %d min",
	-- valeur d'un lot, au-dessus de son prix
	BOUTIQUE_VALEUR_ARGENT = "+$%s",
	BOUTIQUE_VALEUR_PUISSANCE = "+%s Puissance",
	BOUTIQUE_VALEUR_SAUTS = "+%s sauts",
	-- Écran de vente (EcranVente)
	VENTE_TOUT = "Tout vendre (%d)",
	VENTE_VALEUR = "TON SAC VAUT", -- ce que « Tout vendre » rapporte (sans les animaux gardés)
	-- Écran du retour (HorsLigne)
	HORS_LIGNE_ABSENCE = "Tu étais absent %s", -- durée de l'absence
	HORS_LIGNE_TITRE = "Tes animaux ont rapporté",
	HORS_LIGNE_MONTANT = "+$%s",
	HORS_LIGNE_PLAFOND = "Gains limités à %s d'absence",
	DUREE_MIN = "%d min",
	DUREE_H = "%d h %02d",
	DUREE_H_PILE = "%d h",
	DUREE_J = "%d j %d h",
	CLASSEMENT_ROBUX = "\u{E002} %s", -- panneau « Robux dépensés » (H-026) : icône Robux et montant abrégé
	PUISSANCE_ATTERRISSAGE = "Atterrissage : zone %d-%d",
	PUISSANCE_ATTERRISSAGE_INCONNU = "Atterrissage : ?",
	-- Premières minutes guidées (T-801, Config/Guide) : une consigne par étape
	GUIDE_AIRE = "Suis les flèches et saute !",
	GUIDE_SAUT = "",
	GUIDE_ANNEAUX = "Vise les anneaux : chacun t'emmène plus loin !", -- pendant le vol, aux premiers sauts
	GUIDE_ANNEAUX_TACTILE = "Glisse le doigt vers les anneaux pour aller plus loin !",
	GUIDE_ANNEAUX_MANETTE = "Vise les anneaux avec le stick gauche pour aller plus loin !",
	GUIDE_POSER = "Clique sur ton animal en bas, puis dans ton enclos !",
	GUIDE_POSER_TACTILE = "Touche ton animal en bas, puis ton enclos !",
	GUIDE_POSER_MANETTE = "%s : choisis ton animal. %s : pose-le dans ton enclos !",
	GUIDE_RESSAUTER = "Ressaute : attrape un autre animal !",
	GUIDE_MACHINE = "Fais des squats pour sauter plus loin !",
	GUIDE_PASTILLE = "Touche le cercle bleu : squats x2 !",
	GUIDE_PASTILLE_MANETTE = "Appuie sur %s au cercle bleu : squats x2 !",
	GUIDE_CAGE = "Améliore ta cage : sueur x2 !",
	GUIDE_CHAUSSURES = "Achète des chaussures : plus de mutations !",
	GUIDE_ENCLOS = "Agrandis ton enclos : plus d'animaux !",
	GUIDE_BRAVO = "Bravo ! Saute toujours plus loin !",
	GUIDE_VALIDEE = "Bien joué !",
	RAPPEL_MUTE = "Un animal %s ! Il rapporte bien plus que les autres.",
	RAPPEL_PLEIN = "Enclos plein : vends tes animaux faibles au marchand !",
}
