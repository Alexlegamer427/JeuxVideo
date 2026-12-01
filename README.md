# Grow It Or Die

**Créateur :** Alexis Grenier

## Introduction

Dans *Grow It Or Die* qui es en dettes et tu dois la repayer rapidement. Il t'offre une dernière option de repayer la dette en 2 quotas qui seront payer au portes  en travaillant dans le trou et tu doit cultiver des plantes et en braver les dangers qui s'y trouve

## Concepts utilisés

Les deux fonctionnalités techniques présentées ci-dessous sont la minimap et le système d'agriculture. Elles contribuent directement à l'exploration et à la progression du joueur.

## 1. Minim​ap

La minimap permet au joueur de mieux se repérer dans les niveaux en affichant une vue d'ensemble de son environnement. Elle est particulièrement utile puisque la caméra principale du joueur ne fait que montrer une partie plus petite de la carte.

Pour réaliser cette fonctionnalité , j'utilise un **SubViewport** qui permet de prendre une deuxième vue secondaire du monde. Dans l'implémentation ,je copie les cellules utilisées du `TileMapLayer` du niveau dans un autre `TileMapLayer` à la minimap. Une caméra dédiée (`MiniCam`) suit ensuite la position du joueur sur cette camera secondaire.

J'ajoute également des icônes par-dessus la carte. Le joueur est représenté par son propre sprite, tandis que les ennemis sont représentés par des icônes rouges.

### Emplacement dans le projet 
- Scène : `scenes/minimap/minimap.tscn`
- Script : `scripts/minimap/minimap_container.gd`
- Intégration et mise à jour de la carte lors du changement de niveau : `scripts/world.gd`

### Image de la minimap

Apercu de la minicarte du jeu :

*Figure 1 : Minimap affichant une vue secondaire de la carte et la position du joueur.*

![Gameplay](img/minimap.png)

*Figure 2 : apercu de plus loin des icônes rouges permettent de repérer les ennemis sur la minimap.*

![Gameplay](img/danger.png)

### Source d'information

- [Documentation officielle de Godot – Viewports](https://docs.godotengine.org/en/stable/tutorials/rendering/viewports.html)

- [Godot Create Your First 2D Minimap | by Merxon22
](https://medium.com/@merxon22/godot-create-your-first-2d-minimap-c43dfda01802)

- [A Bit Awake](https://abitawake.com/news/articles/create-a-2d-minimap-with-fog-of-war-in-godot)

## 2. le système d'Agriculture

L'agriculture est l'une des mécaniques principales de *Grow It Or Die*. Elle sert à la fois de système d'interaction et de progression. le joueur doit planter et récolter des cultures pour obtenir les ressources nécessaires afin de franchir les portes et accéder aux prochains niveaux.

Dans le projet, le joueur peut planter une graine sur une case du terrain prévue pour l'agriculture. Lorsqu'il interagit avec le terrain, le jeu vérifie la tuile et consulte la donnée personnalisée `Farmable`. La croissance des plantes est divisée en plusieurs stades. Pour gérer les différentes cultures, j'ai créé une ressource personnalisée appelée `CropData`. Elle contient les informations de chaque plante

Lorsque la plante a fini de grandir , le joueur peut la récolter. La plante est retirée du terrain et l'objet correspondant est ajouté à l'inventaire. Ensuite elle peuvent être utiliser sur une porte qui demandes des exigences qui sont des plantes pour progresser


### Emplacement dans le projet 
- Gestion de la plantation, de la récolte et de la progression : `scripts/world.gd`
- Gestion de la croissance des plantes : `scripts/crops/crops.gd`
- Données des différentes cultures : `scripts/crops/crop_data.gd` et `ressources/crops/`
- Gestion de l'inventaire : `scripts/inventory/inventory.gd`
- Vérification des exigences des portes : `scripts/porte/porte.gd` et `scripts/exigence/exigence.gd`

### Image du  système d'Agriculture

*Figure 3 : Exemple de culture dans le jeu.

![Système d'agriculture](img/farming.png)

*Figure 4 : Exemple de l'inventaire .

![Système d'agriculture](img/inventory.png)

*Figure 5 : Exemple de la porte de transition de niveau .

![Système d'agriculture](img/door.png)