# Outils

Logiciels, connecteurs et skills utiles au projet, classés par type de tâche. Tout le monde peut faire tous les types de tâches, donc tout le monde peut avoir besoin de tous ces outils. Voir [[Installation]] pour la mise en place.

## État du Poste 1 (vérifié le 2026-11-11)

| Outil | État |
| --- | --- |
| git, GitHub CLI (connecté), Node, Python | Installés |
| Rokit 1.2.0 | Installé |
| Rojo, Selene, StyLua, Wally | Fixés dans `rokit.toml` (T-001, 2026-11-15) : lancer `rokit install` dans le projet |
| Roblox Studio, extension Rojo de Studio | Installés |
| Blender 5.2 | Installé |
| Obsidian | Installé, coffre ouvert |
| PC fixe (vérifié le 2026-12-01) | Tous les outils ci-dessus répondent, `wally install` fait, place du groupe (n° 72697603408670) ouverte et vue par le MCP, extension Blender en version 2.1, déclencheur `SessionStart` (`git pull`) dans `.claude/settings.json` |
| MCP Roblox Studio | Branché sur Claude Code en terminal le 2026-11-26 (`%LOCALAPPDATA%\Roblox\mcp.bat`), connecté |
| MCP Blender | Branché le 2026-11-26 avec `uvx blender-mcp`. Sur ce poste, uv refuse le certificat de PyPI (antivirus qui inspecte le trafic) : il faut l'option `--system-certs` (`uvx --system-certs blender-mcp`). Extension « MCP for Blender » mise à jour avec `PYTHONIOENCODING=utf-8 uvx --system-certs mcp-for-blender install-addon` (sans la variable, la commande plante en affichant son message) ; elle s'installe dans `blender_mcp.py`, l'ancien `blender_mcp_addon.py` est à désactiver |

Les Postes 2 et 3 installent Rokit et l'extension Rojo à la tâche T-003, puisque tout le monde code.

## Communs aux trois postes

| Outil | Rôle |
| --- | --- |
| Obsidian | Lecture et suivi du projet. Aucune extension obligatoire : le suivi repose sur des cases à cocher et des notes incluses. Extensions facultatives : Tasks, Dataview |
| git et GitHub | Partage du dépôt. Claude fait les commandes ; personne n'a besoin de les connaître |
| Team Create (Roblox) | Édition de la même place à trois, en direct |
| MCP Roblox Studio | Permet à Claude d'agir dans Studio : créer des objets, lancer du code, lancer un test, lire la sortie |
| MCP Blender | Permet à Claude d'agir dans Blender : créer et modifier des modèles par script, capturer la vue |
| Recherche web | Documentation de Roblox (`create.roblox.com/docs`). À consulter dès qu'une règle ou une limite de la plateforme est en jeu : elles changent souvent |

## Par type de tâche

### Code

| Outil | Rôle |
| --- | --- |
| Rojo | Envoie les fichiers de `src/` dans Studio |
| Rokit | Installe et fixe la version de Rojo, Selene, StyLua, Wally |
| Selene, StyLua | Détection d'erreurs et mise en forme du Luau |
| Wally | Bibliothèques (ProfileStore pour la sauvegarde) |
| MCP Roblox Studio | Lancer le jeu, lire les erreurs, vérifier un comportement |
| Skills `code-review`, `simplify`, `security-review` | Relecture du code avant chaque fin de phase |
| Skill `xlsx` | Tableur d'équilibrage ([[Économie]]) |
| Skill `dataviz` | Courbes de progression issues de la simulation |
| Agents `Explore` et `Plan` | Recherche dans le code et préparation d'un système complexe |

### Modélisation et animation

| Outil | Rôle |
| --- | --- |
| Claude Design | Plan de chaque monde vu de dessus et planches de modèles (face, profil, trois quarts) avant construction. Ne produit pas de 3D : Claude relit la planche et la reconstruit dans Studio ou Blender ([[Claude Design]]) |
| Blender et MCP Blender | Facultatif : le jeu est en cubes construits dans Studio ([[Direction artistique]]). Sert aux rendus d'icônes si besoin |
| Import 3D de Studio | Import des `.fbx` (geste manuel) |
| MCP Roblox Studio | Construction du décor en Parts, rangement, tags et attributs, lumière |
| Éditeur d'animation de Studio | Animations des personnages ([[Animations]]) |
| Skill `computer-use` (Claude Desktop) | Gestes manuels dans Studio ou Blender quand aucun MCP ne les couvre |

### Tests

| Outil | Rôle |
| --- | --- |
| Lune (`rokit.toml` ; une fois par poste : `rokit trust lune-org/lune`, puis `rokit install`) | Lance du Luau hors de Studio |
| `outils/tests/lancer.luau` | Tests du serveur : sauvegarde, achats, enclos, progression, mémoire ([[Architecture du code]]) |

### Équilibrage

| Outil | Rôle |
| --- | --- |
| `outils/equilibrage/progression.luau` | Modèle de tout le jeu et de son rythme, lancé dans Studio ([[Progression]], [[Économie]]) |
| `outils/equilibrage/joueur_auto.luau` | Joueur automatique qui joue la vraie partie dans une partie de test, pour mesurer le rythme réel (T-308, [[Économie]]) |
| `outils/blender/lanceur_blender.py` | Lance un script Python avec le Python de Blender, sans fenêtre, et écrit les erreurs dans un journal |

Les outils de l'ancien jeu (`simulation.luau`, `tableur.py`) ont été retirés à T-308.

### Interface

| Outil | Rôle |
| --- | --- |
| Claude Design | Maquettes des écrans aux tailles réelles, icônes d'interface, logo, habillage des miniatures ([[Claude Design]]) |
| Skill `artifact-design` et outil Artifact | Autre façon de maquetter un écran, en page HTML partageable par lien |
| MCP Roblox Studio | Construction des écrans dans `StarterGui`, captures |
| Émulateur d'appareils de Studio | Vérification sur téléphone, tablette, ordinateur |

### Sons

| Outil | Rôle |
| --- | --- |
| Boîte à outils de Studio, onglet Audio | Recherche et écoute des sons et musiques du Creator Store |
| Générateur d'effets en ligne (famille sfxr) | Création de sons d'interface et de pièces |
| Audacity | Découpe, mélange, volume |
| ElevenLabs (facultatif, compte requis, serveur MCP disponible) | Effets générés sur description |

### Images

| Outil | Rôle |
| --- | --- |
| MCP Blender (facultatif) | Rendus d'icônes ou de cadres par script (`assets/images/interface/cadres_rarete/t306_cadres.py`) |
| Dessin SVG écrit par Claude, converti en PNG | Icônes d'interface, logo, cadres |
| Captures de Studio | Miniatures et icône du jeu |
| Générateurs de textures et de matières de Studio | Matières du décor |

### Page du jeu, passes et produits

| Outil | Rôle |
| --- | --- |
| Skill `claude-in-chrome` ou navigateur intégré | Création des passes et produits sur le Creator Hub, réglages du jeu, lecture des statistiques. Les achats et les publications restent validés par l'équipier |

### Pilotage

| Outil | Rôle |
| --- | --- |
| Skill `deep-research` | Étude des jeux du même genre avant une décision de conception |
| Skill `schedule` | Rappel hebdomadaire : relire les mesures, préparer la mise à jour |
| Skill `skill-creator` | Création des skills du projet (voir plus bas) |
| Connecteur Google Drive | Stockage des fichiers trop lourds pour git (vidéos, sources audio longues) |
| Connecteur Todoist ou Google Agenda (facultatif) | Rappels personnels ; le suivi officiel reste dans Obsidian |

## Skills du projet (tâche T-012)

Rangés dans `.claude/skills/<nom>/SKILL.md` et partagés par git, ils donnent les mêmes gestes aux trois postes, quel que soit le genre de la tâche. Claude les charge au début d'une session : après un `git pull` qui en apporte un nouveau, ouvrir une nouvelle session. On les appelle en tapant `/prendre-tache`, ou en le disant avec ses mots (« je prends T-105 »). Ils renvoient aux notes au lieu de recopier les règles : une règle se corrige dans la note, pas dans le skill.

| Skill | Ce qu'il fait | État |
| --- | --- | --- |
| `debut-session` | Lit le tableau de l'équipe et le poste, propose la tâche en cours, les tâches assignées ou des tâches libres | fait (2026-12-01, revu 2026-12-16) |
| `suivi-equipe` | Dit qui fait quoi, ce qui est fait, ce qui reste | fait (2026-12-16) |
| `prendre-tache` | Vérifie que la tâche et ses fichiers sont libres, prévient sinon, crée la réservation et l'envoie | fait (2026-12-01, revu 2026-12-16) |
| `assigner-tache` | Assigne une tâche, la rend libre, ou crée une tâche hors plan | fait (2026-12-16) |
| `fin-tache` | Vérifie les réservations des autres, coche [[Tâches]], met à jour journal, notes et registres, libère la tâche, envoie sur GitHub, synchronise la place si du code a changé | fait (2026-12-01, revu 2026-12-16) |
| `sync-place` | Vérifie que le dépôt est à jour et propre, puis guide la synchronisation Rojo de la place partagée | fait (2026-12-01) |
| `demande` | Crée une demande à un autre poste ou à tous, au bon format, ou y répond | fait (2026-12-01) |
| `modele-3d` | Déroule la chaîne Blender → export → import → registre, avec ses vérifications |
| `ecran-hud` | Construit un écran selon [[HUD]] et [[Contrats]], avec captures sur trois tailles |
| `son` | Cherche trois candidats, teste, inscrit le son retenu |
| `test-jeu` | Lance une partie par le MCP, lit la sortie, déroule la liste de contrôle de la tâche |

Derrière ces skills, `outils/equipe/equipe.ps1` fait les vérifications et les envois, et des hooks affichent les avertissements ([[Travailler à plusieurs]]).

## Limites à connaître

- Les trois membres ont un abonnement Claude Pro : les longues séances de modélisation ou de code consomment vite le quota. Préférer des tâches courtes et bien délimitées, et éviter de faire relire tout le coffre à Claude ([[Travailler à plusieurs]]).
- Claude ne génère pas d'images ni de sons lui-même : il pilote des outils qui le font.
- L'import 3D, la publication d'une animation et la création d'un produit demandent une validation humaine.
