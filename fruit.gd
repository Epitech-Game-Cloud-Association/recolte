extends Area2D

signal caught
signal missed

@export var speed := 200.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("fruit ready")
	body_entered.connect(_on_body_entered)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	position.y += speed * delta
	if position.y > get_viewport_rect().size.y:
		missed.emit()
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		caught.emit()
		queue_free()
