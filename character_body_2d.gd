extends CharacterBody2D


const SPEED = 300.0


func _physics_process(delta: float) -> void:
	position.y = 200
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	position += dir * SPEED * delta
	move_and_slide()
