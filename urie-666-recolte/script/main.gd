extends Node2D

const LIFE_NBR : int = 10

@onready var hud_label: Label = $CanvasLayer/HUDLabel

var life: int = LIFE_NBR:
	set(value):
		life = max(0, value)
		actualiser_hud()

var score: int = 0:
	set(value):
		score = value
		actualiser_hud()

var sfruit = preload("res://Scene/fruit.tscn")

func _ready() -> void:
	actualiser_hud()
	for i in 5:
		var fruit = sfruit.instantiate()
		add_child(fruit)

func actualiser_hud() -> void:
	if is_node_ready():
		hud_label.text = "Score : %d   |   life : %d" % [score, life]
