class_name Item
extends Area2D
## Un objet qui tombe du ciel : fruit, pomme dorée, cœur ou bombe.

## Émis quand l'objet sort par le bas de l'écran sans avoir été attrapé.
signal missed(item: Item)

enum Kind { APPLE, ORANGE, PLUM, GOLDEN, HEART, BOMB }

const TEXTURES := {
	Kind.APPLE: preload("res://assets/items/apple.svg"),
	Kind.ORANGE: preload("res://assets/items/orange.svg"),
	Kind.PLUM: preload("res://assets/items/plum.svg"),
	Kind.GOLDEN: preload("res://assets/items/golden.svg"),
	Kind.HEART: preload("res://assets/heart.svg"),
	Kind.BOMB: preload("res://assets/items/bomb.svg"),
}

## Points gagnés en attrapant chaque type d'objet.
const POINTS := {
	Kind.APPLE: 10,
	Kind.ORANGE: 15,
	Kind.PLUM: 20,
	Kind.GOLDEN: 50,
	Kind.HEART: 0,
	Kind.BOMB: 0,
}

var kind : Kind = Kind.APPLE
var fall_speed : float = 250.0
var spin : float = 0.0
## Passe à true dès que l'objet est attrapé, pour ne pas le compter deux fois.
var collected : bool = false

@onready var sprite : Sprite2D = $Sprite2D


func _ready() -> void:
	sprite.texture = TEXTURES[kind]
	# Les fruits tournent sur eux-mêmes, le cœur reste droit.
	if kind != Kind.HEART:
		spin = randf_range(-2.5, 2.5)


func _process(delta: float) -> void:
	position.y += fall_speed * delta
	rotation += spin * delta

	if position.y > get_viewport_rect().size.y + 60.0:
		missed.emit(self)
		queue_free()


## Un "vrai" fruit : le rater fait perdre une vie.
func is_fruit() -> bool:
	return kind == Kind.APPLE or kind == Kind.ORANGE or kind == Kind.PLUM


func points() -> int:
	return POINTS[kind]
