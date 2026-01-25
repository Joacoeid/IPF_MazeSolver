# Projet Labyrinthe

## Description

Ce projet implémente un système de génération, d'analyse et de résolution de labyrinthes en OCaml. Le programme permet de charger des labyrinthes depuis des fichiers texte au format ASCII, de les afficher, de les résoudre en utilisant l'algorithme de parcours en profondeur (DFS), et de générer des labyrinthes aléatoires.

## Fonctionnalités

- **Chargement de labyrinthes** : Lecture de fichiers au format ASCII avec validation stricte du format
- **Affichage** : Représentation visuelle des labyrinthes en mode console
- **Résolution** : Algorithme DFS pour trouver le chemin le plus court entre le départ et l'arrivée
- **Génération aléatoire** : Création de labyrinthes aléatoires de dimensions personnalisables

## Structure du projet

```
projet-ipf-labyrinthe/
├── grid.ml        # Module de gestion de la grille (chargement, affichage, génération)
├── grid.mli       # Interface du module Grid
├── dfs.ml         # Module de résolution par parcours en profondeur
├── dfs.mli        # Interface du module Dfs
├── maze.ml        # Programme principal (interface en ligne de commande)
├── test_maze.ml   # Suite de tests unitaires
├── dune           # Configuration de compilation Dune
├── dune-project   # Fichier projet Dune
└── test/          # Fichiers de test (labyrinthes exemples)
    ├── maze_2x1.laby
    ├── maze_3x2.laby
    ├── maze_4x4.laby
    ├── maze_4x8.laby
    ├── maze_6x6.laby
    ├── maze_100x100.laby
    ├── dfs/               # Tests algorithme DFS
    │   ├── solution/      # Labyrinthes avec solution
    │   │   ├── maze_01.laby
    │   │   ├── ...
    │   │   └── maze_10.laby
    │   └── no-solution/   # Labyrinthes sans solution
    │       ├── maze_01.laby
    │       ├── ...
    │       └── maze_10.laby
    └── incorrect/         # Fichiers de test pour validation de format
        ├── missing_start.laby     # Absence de point d'entrée 'E'
        ├── missing_end.laby       # Absence de point de sortie 'S'
        ├── invalid_char.laby      # Caractère non autorisé
        ├── bad_alignment.laby     # Mauvais alignement de structure
        └── wrong_structure.laby   # Structure de fichier invalide
```

## Prérequis

- OCaml
- Dune (système de compilation pour OCaml)
- Bibliothèque Unix

## Installation

### Cloner le dépôt

```bash
git clone https://gitlab.dsi.universite-paris-saclay.fr/alejandro.perez-svetlitsky/projet-ipf-labyrinthe.git
cd projet-ipf-labyrinthe
```

### Compiler le projet

```bash
dune build
```

Les exécutables seront générés dans le répertoire `_build/default/` :
- `maze.exe` : Programme principal
- `test_maze.exe` : Suite de tests

## Utilisation

### Afficher l'aide

```bash
_build/default/maze.exe --help
```

### Afficher un labyrinthe

```bash
_build/default/maze.exe print test/maze_4x4.laby
```

### Résoudre un labyrinthe

```bash
_build/default/maze.exe solve test/maze_4x4.laby
```

La solution sera affichée avec le chemin marqué par des astérisques (*).

### Générer un labyrinthe aléatoire

```bash
# Génération avec graine par défaut
_build/default/maze.exe random 5 5

# Génération avec graine personnalisée (pour reproductibilité)
_build/default/maze.exe random 5 5 42
```

## Format des fichiers labyrinthe

Les fichiers labyrinthe utilisent un format ASCII strict :

- `+` : Coins de la grille
- `-` : Murs horizontaux
- `|` : Murs verticaux
- ` ` (espace) : Passages ou cellules
- `E` : Point d'entrée
- `S` : Point de sortie

Exemple de fichier valide :

```
+-+-+-+-+
|E  |   |
+ +-+ + +
|   | | |
+ + + + +
| |   | |
+ + +-+ +
|   |  S|
+-+-+-+-+
```

### Règles de validation

- Un seul point de départ (S) et un seul point d'arrivée (E) obligatoires
- Les caractères doivent être correctement alignés
- Seuls les caractères autorisés sont acceptés
- Les murs du contour sont systématiquement présents

## Tests

Le projet inclut une suite de tests unitaires complète qui vérifie le bon fonctionnement de tous les modules.

### Compilation et exécution

```bash
# Compiler les tests
dune build

# Exécuter tous les tests
dune test

# Exécuter directement la suite de tests
_build/default/test_maze.exe
```

### Organisation des tests

La suite de tests est divisée en plusieurs catégories :

#### Tests du module Grid
- **Chargement** : Vérification de la lecture des fichiers de labyrinthes et extraction correcte des dimensions
- **Accès aux cellules** : Validation de l'accès aux cellules et de leurs propriétés
- **Validation de format** : Tests avec fichiers incorrects pour vérifier que les erreurs sont détectées
  - Fichiers sans point d'entrée ('E')
  - Fichiers sans point de sortie ('S')
  - Fichiers avec caractères non autorisés
  - Fichiers avec mauvais alignement de structure
  - Fichiers avec structure invalide
- **Génération aléatoire** : Tests de création de labyrinthes avec reproductibilité (via graines)
- **Affichage** : Vérification que l'affichage s'exécute sans erreur

#### Tests du module Dfs
- **Voisins** : Validation de la détection des cellules voisines accessibles
- **Résolution** : Tests sur 20 labyrinthes différents
  - 10 labyrinthes **avec solution** : vérification de l'existence et de l'optimalité des chemins trouvés
  - 10 labyrinthes **sans solution** : confirmation qu'aucun chemin n'est trouvé quand il n'existe pas
- **Affichage de solution** : Vérification que l'affichage du chemin fonctionne correctement

Les tests vérifient non seulement que le code fonctionne, mais aussi que les solutions trouvées sont optimales (chemin le plus court).

## Architecture du code

### Module Grid

Gère la structure de données du labyrinthe et les opérations de base :
- `load` : Charge un labyrinthe depuis un fichier
- `print` : Affiche un labyrinthe
- `get` : Accède à une cellule spécifique
- `random` : Génère un labyrinthe aléatoire

### Module Dfs

Implémente l'algorithme de résolution :
- `neighbors` : Retourne les cellules voisines accessibles
- `solve_dfs` : Résout le labyrinthe par parcours en profondeur
- `show_solution` : Affiche le labyrinthe avec la solution

## Auteurs

#### Alejandro Perez Svetlitsky
#### Joaquin Eid Mier
