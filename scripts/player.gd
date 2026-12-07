extends CharacterBody2D
## Le panier : il se déplace à gauche et à droite et attrape ce qui tombe dedans.

## Émis quand un objet entre dans l'ouverture du panier.
signal item_caught(item: Item)

@export var speed : float = 520.0
## Demi-largeur du panier, pour qu'il ne sorte pas de l'écran.
@export var half_width : float = 80.0

## Mis à false par la scène principale quand la partie n'est pas en cours.
var active : bool = true

var _base_scale : Vector2
var _squash_tween : Tween

@onready var visual : Sprite2D = $Visual
@onready var catch_zone : Area2D = $CatchZone


func _ready() -> void:
	_base_scale = visual.scale
	catch_zone.area_entered.connect(_on_catch_zone_area_entered)


func _physics_process(_delta: float) -> void:
	var direction := 0.0
	if active:
		direction = Input.get_axis("move_left", "move_right")

	velocity.x = direction * speed
	velocity.y = 0

	move_and_slide()

	# On se base sur la largeur réelle de la fenêtre plutôt que sur une valeur fixe.
	var screen_width := get_viewport_rect().size.x
	position.x = clampf(position.x, half_width, screen_width - half_width)


func _on_catch_zone_area_entered(area: Area2D) -> void:
	if active and area is Item:
		item_caught.emit(area)


## Petit effet d'écrasement quand on attrape quelque chose.
func squash() -> void:
	if _squash_tween:
		_squash_tween.kill()
	visual.scale = _base_scale * Vector2(1.12, 0.86)
	_squash_tween = create_tween()
	_squash_tween.tween_property(visual, "scale", _base_scale, 0.25) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
