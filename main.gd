extends Node2D

@export var FruitScene : PackedScene
var score := 0
var score_label

func _ready() -> void:
	print("Main ready")
	$Timer.timeout.connect(_on_timer_timeout)
	score_label = $CanvasLayer/ScoreLabel
	update_score_display()
	$Timer.start()

func _on_timer_timeout() -> void:
	print("tick")
	var fruit_scene_root := FruitScene.instantiate()
	var width := get_viewport_rect().size.x
	fruit_scene_root.position = Vector2(randf_range(150.0, width - 150.0), 50.0)
	fruit_scene_root.get_node("Fruit").speed = randf_range(150.0, 300.0)
	fruit_scene_root.get_node("Fruit").caught.connect(_on_caught)
	add_child(fruit_scene_root)

func _on_caught() -> void:
	score += 1
	update_score_display()

func update_score_display() -> void:
	score_label.text = "SCORE: " + str(score)
