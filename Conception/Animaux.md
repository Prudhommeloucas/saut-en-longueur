# Animaux

Ce qu'on attrape en atterrissant. Les animaux vont dans le sac à dos, puis dans l'[[Enclos]] où ils rapportent des pièces. Voir [[Chaussures]], [[Map]] et [[Effets visuels]].

## Répartition

- **Huit animaux par zone** : trois dans la sous-zone 1, deux dans la sous-zone 2, trois dans la sous-zone 3, rangés du moins rare au plus rare.
- **Un animal secret** de plus dans chaque sous-zone 3, très rare.
- Chaque espèce a un **revenu de base par seconde**. Il augmente avec le rang dans la zone, puis d'une zone à l'autre.
- Les espèces de chaque zone vont avec son biome ([[Map]]) : animaux réels au sol, puis de plus en plus fantastiques dans le ciel et l'espace.

| Sous-zone | Rang | Rareté |
| --- | --- | --- |
| 1 | 1, 2, 3 | Commun, Commun, Peu commun |
| 2 | 4, 5 | Peu commun, Rare |
| 3 | 6, 7, 8 | Rare, Épique, Légendaire (Mythique à partir de la zone 3) |
| 3 (secret) | — | Secret |

Raretés dans l'ordre : Commun, Peu commun, Rare, Épique, Légendaire, Mythique, Secret.

## Liste des espèces

Fixée à T-102 (2026-12-01, P2, validée par Loucas). 80 animaux et 10 secrets. Les identifiants (sans accents ni espaces) sont le nom écrit d'un seul tenant : `Poussin`, `Ane`, `LapinCornu`, `SerpentASonnette` ; ceux de la zone 1 sont déjà les noms des modèles dans `Assets.Animaux` ([[Contrats]], [[Registre des modèles]]) ; les noms anglais à la traduction (T-802).

| Zone | Sous-zone 1 (rangs 1, 2, 3) | Sous-zone 2 (rangs 4, 5) | Sous-zone 3 (rangs 6, 7, 8) | Secret |
| --- | --- | --- | --- | --- |
| 1 Plaine | Poussin, Lapin, Mouton | Cochon, Vache | Âne, Cheval, Cerf | Lapin cornu |
| 2 Désert | Gerboise, Scorpion, Lézard | Fennec, Tatou | Serpent à sonnette, Dromadaire, Caracal | Sphinx |
| 3 Banquise | Manchot, Phoque, Lièvre arctique | Renard polaire, Morse | Loup blanc, Ours polaire, Orque | Yéti |
| 4 Volcan | Salamandre, Crabe des braises, Chauve-souris | Bélier de cendre, Tortue volcanique | Lion de magma, Golem de lave, Phénix | Dragon de lave |
| 5 Nuages | Colombe, Agneau nuage, Papillon céleste | Hibou du ciel, Raie volante | Aigle tempête, Pégase, Griffon | Baleine des nuages |
| 6 Bonbons | Ourson gélifié, Chaton guimauve, Escargot sucre d'orge | Grenouille réglisse, Poney sucette | Écureuil caramel, Licorne barbe à papa, Dragon chocolat | Hippo glace |
| 7 Orage | Corbeau, Méduse volante, Furet éclair | Chèvre tonnerre, Loup d'orage | Tigre foudre, Raie électrique, Oiseau-tonnerre | Hydre de l'orage |
| 8 Cristaux | Luciole, Escargot quartz, Tatou améthyste | Renard cristal, Chouette opale | Panthère saphir, Serpent émeraude, Dragon diamant | Kirin de cristal |
| 9 Lune | Souris des cratères, Tortue cosmique, Poulpe astronaute | Chien astronaute, Méduse spatiale | Axolotl astral, Loup lunaire, Lion céleste | Lapin de jade |
| 10 Galaxie | Étoile de mer stellaire, Poisson comète, Chat nébuleuse | Hibou galactique, Renard nova | Tortue planète, Serpent comète, Dragon galaxie | Ourson trou noir |

## Tirage

Fait par le serveur à l'atterrissage, en trois tirages indépendants.

1. **L'espèce**, parmi celles de la sous-zone que permettent les [[Chaussures]]. Chances de base : 75 %, 20 %, 5 % dans les sous-zones à trois animaux ; 80 %, 20 % dans la sous-zone 2 ; 0,1 % pour le secret de la sous-zone 3.
2. **La mutation** (une au plus).
3. **La taille**.

Les noms sont fixés ([[Décisions]], D-18) ; les chances et valeurs sont des valeurs de départ, à régler par simulation ([[Économie]]). Les noms sont les nôtres : chaque mutation est d'abord un **effet visuel** ([[Effets visuels]]).

| Mutation | Chance | Valeur |
| --- | --- | --- |
| Doré | 10 % | × 1,5 |
| Cristal | 3 % | × 3 |
| Flamme | 1 % | × 5 |
| Foudre | 0,3 % | × 10 |
| Galaxie | 0,05 % | × 25 |

| Taille | Chance | Valeur | Échelle du modèle |
| --- | --- | --- | --- |
| Normale | le reste | × 1 | × 1 |
| Grand | 15 % | × 1,5 | × 1,3 |
| Énorme | 3 % | × 2,5 | × 1,7 |
| Géant | 0,8 % | × 4 | × 2,2 |
| Colossal | 0,15 % | × 8 | × 3 |
| Titan | 0,02 % | × 20 | × 4 |

`revenu par seconde = revenu de l'espèce × mutation × taille`

**Saut chanceux** (Robux) : mutation garantie (au moins Doré) et chances des tailles × 10 pour ce saut ([[Monétisation]]). Comme c'est un tirage payant, ses chances sont affichées avant l'achat.

## Index

- Deux onglets : **Zones** et **Limités** (animaux d'événement et d'œufs payants).
- Une page par zone : l'image du biome et le pourcentage complété à gauche, la grille des huit animaux (et du secret) au centre, une barre « 4 / 8 », la récompense à droite. En bas : le total débloqué sur tout le jeu.
- Chaque case porte la couleur de sa rareté. Un animal pas encore attrapé apparaît en silhouette noire avec « ??? ».
- **Récompense d'une zone complète** : une traînée pour les chaussures, aux couleurs du biome, avec un petit bonus permanent (par exemple + 0,5 % d'expérience de squat). Elle reste « verrouillée » tant que la page n'est pas complète.

## Œufs payants (plus tard)

Œufs en Robux avec des animaux exclusifs, comme les œufs d'événement des références. Le nom, le contenu et l'apparence restent à inventer. Chances toujours affichées, et rien n'est proposé là où `PolicyService` interdit les tirages payants ([[Monétisation]]).

## Apparence

Chaque animal est un assemblage de quelques cubes : corps, tête, pattes, oreilles ou cornes, deux yeux. Il se reconnaît à sa silhouette et à ses couleurs. Ses mouvements (petits bonds, rotation sur place, joie à la capture) sont faits par le code ([[Animations]], [[Direction artistique]]).

**Règles de style (planche de la zone 1, validée par Loucas le 2026-12-01)** : on doit avoir envie de les attraper.

- Proportions mignonnes : tête presque aussi grosse que le corps.
- Grands yeux noirs avec un reflet blanc, joues roses.
- Un accessoire ou un détail qui donne un caractère, et une petite phrase (coquille du poussin, carotte du lapin, bandana du cochon, cloche de la vache, chapeau de l'âne, crinière d'or du cheval, bois d'or fleuris du cerf).
- Plus l'animal est rare, plus il brille : paillettes bleues (Rare), violettes (Épique), dorées avec halo (Légendaire), corps étoilé et halo cyan (Secret). Paillettes et halos sont des effets ([[Effets visuels]], T-402), pas des Parts.
- Détails en petits blocs (2026-12-02, demande de Loucas) : sabots ou pieds d'une autre couleur, museau ou groin bordé, narines, ventre plus clair, taches, mèche, oreilles avec un intérieur rose. Sourcils seulement dans une couleur proche du pelage : foncés, ils donnent un air fâché.
- 50 Parts au plus par animal.

Planches [[Claude Design]] : zone 1 « Animaux de la zone 1 » (https://claude.ai/artifact/APsHTjeqa4nyfAFbHyraFJ, privée : à partager depuis la page pour P1 et P3). Une planche par zone, dans le même style.
