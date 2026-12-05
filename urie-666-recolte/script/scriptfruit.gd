extends Area2D

@export var speed: float = 300
var catch : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	all_pos(get_viewport_rect().size.x)
	area_entered.connect(if_connected)
	body_entered.connect(if_box_touched)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var screen = get_viewport_rect().size
	position.y += speed * delta
	if position.y >= screen.y :
		if catch == true :
			get_parent().score += 1
			catch = false
		else :
			get_parent().life -= 1
		all_pos(screen.x)
		
func all_pos(screen: float) -> void :
	position.y = -randf_range(0, 1000)
	position.x = randf_range(50, (screen - 50))
func if_connected() -> void :
	all_pos(get_viewport_rect().size.x)

func if_box_touched(body: Node2D) -> void:
	if body is CharacterBody2D:
		catch = true
		all_pos(get_viewport_rect().size.x)
		# ton action ici (score, vie, etc.)
