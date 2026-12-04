extends Node2D

var sfruit = preload("res://Scene/fruit.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in 5:
		var fruit = sfruit.instantiate()
		add_child(fruit)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
