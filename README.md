# recolte
Un 2d collider pour attraper des fruits

## Le jeu

Un panier se déplace en bas de l'écran pour attraper ce qui tombe du ciel.
Fait avec Godot 4.7.

| Objet | Effet |
| --- | --- |
| Pomme, orange, prune | +10, +15, +20 points. En rater une coûte une vie. |
| Pomme dorée | +50 points, tombe plus vite. |
| Cœur | Rend une vie (n'apparaît que s'il en manque une). |
| Bombe | Fait perdre une vie si elle est attrapée. |

La partie commence avec 3 vies. Les objets tombent de plus en plus vite et
de plus en plus souvent pendant les 90 premières secondes. Le record est
sauvegardé entre les parties.

## Touches

| Touche | Action |
| --- | --- |
| Flèches gauche / droite (ou Q / D) | Déplacer le panier |
| Entrée ou Espace | Jouer, rejouer |
| Échap | Pause |

## Lancer le jeu

Ouvrir le dossier dans Godot 4.7 puis F5, ou en ligne de commande :

```sh
godot --path .
```

## Organisation

- `scenes/node_2d.tscn` : scène principale (panier, décor, interface, sons)
- `scenes/item.tscn` : un objet qui tombe
- `scripts/main.gd` : règles du jeu, score, vies, difficulté
- `scripts/player.gd` : déplacement du panier et zone de capture
- `scripts/item.gd` : chute des objets et leurs types
