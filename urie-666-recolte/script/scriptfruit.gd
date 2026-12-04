extends Area2D

@export var speed: float = 300

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	all_pos(get_viewport_rect().size.x)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var screen = get_viewport_rect().size
	position.y += speed * delta
	if position.y >= screen.y :
		all_pos(screen.x)
		
func all_pos(screen: float) -> void :
	position.y = -randf_range(0, 1000)
	position.x = randf_range(50, screen)
