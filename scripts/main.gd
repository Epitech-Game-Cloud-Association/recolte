extends Node2D
## Scène principale : fait tomber les objets, compte le score et les vies,
## gère le menu, la pause et la fin de partie.

enum State { MENU, PLAYING, GAME_OVER }

const ITEM_SCENE := preload("res://scenes/item.tscn")
const SAVE_PATH := "user://best_score.save"
const MAX_LIVES := 3
## Hauteur de la bande d'herbe en bas de l'écran (voir Background/Ground).
const GROUND_HEIGHT := 80.0
## Marge à gauche et à droite où rien n'apparaît.
const SPAWN_MARGIN := 50.0

@export_group("Difficulté")
## Temps entre deux objets au début de la partie (secondes).
@export var start_interval : float = 1.1
## Temps entre deux objets quand la difficulté est au maximum.
@export var min_interval : float = 0.42
@export var start_fall_speed : float = 230.0
@export var max_fall_speed : float = 560.0
## Nombre de secondes pour atteindre la difficulté maximale.
@export var ramp_duration : float = 90.0

var state : State = State.MENU
var score : int = 0
var best : int = 0
var lives : int = MAX_LIVES
## Temps de jeu écoulé depuis le début de la partie.
var elapsed : float = 0.0

var _last_fruit_x : float = -1.0
var _restart_allowed_at : int = 0
var _shake_tween : Tween

@onready var player : CharacterBody2D = $Player
@onready var items : Node2D = $Items
@onready var effects : Node2D = $Effects
@onready var spawn_timer : Timer = $SpawnTimer

@onready var score_label : Label = $HUD/ScoreLabel
@onready var best_label : Label = $HUD/BestLabel
@onready var hearts : HBoxContainer = $HUD/Lives
@onready var overlay : ColorRect = $HUD/Overlay
@onready var title_label : Label = $HUD/Overlay/Center/Box/Title
@onready var subtitle_label : Label = $HUD/Overlay/Center/Box/Subtitle
@onready var hint_label : Label = $HUD/Overlay/Center/Box/Hint

@onready var snd_catch : AudioStreamPlayer = $Sounds/Catch
@onready var snd_bonus : AudioStreamPlayer = $Sounds/Bonus
@onready var snd_life : AudioStreamPlayer = $Sounds/Life
@onready var snd_miss : AudioStreamPlayer = $Sounds/Miss
@onready var snd_bomb : AudioStreamPlayer = $Sounds/Bomb
@onready var snd_game_over : AudioStreamPlayer = $Sounds/GameOver


func _ready() -> void:
	best = _load_best()
	player.item_caught.connect(_on_item_caught)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_show_menu()


func _process(delta: float) -> void:
	if state == State.PLAYING and not get_tree().paused:
		elapsed += delta


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if get_tree().paused:
			_set_paused(false)
		elif state != State.PLAYING and Time.get_ticks_msec() >= _restart_allowed_at:
			start_game()
	elif event.is_action_pressed("ui_cancel") and state == State.PLAYING:
		_set_paused(not get_tree().paused)


# --- Déroulement de la partie ---

func start_game() -> void:
	_clear_items()
	score = 0
	lives = MAX_LIVES
	elapsed = 0.0
	_last_fruit_x = -1.0
	state = State.PLAYING
	player.active = true
	overlay.hide()
	_update_hud()
	spawn_timer.start(0.6)


func _game_over() -> void:
	state = State.GAME_OVER
	player.active = false
	spawn_timer.stop()
	_clear_items()
	snd_game_over.play()

	var new_record := score > best
	if new_record:
		best = score
		_save_best()
	_update_hud()

	title_label.text = "Partie terminée"
	subtitle_label.text = "Score : %d\n%s" % [
		score,
		"Nouveau record !" if new_record else "Record : %d" % best,
	]
	hint_label.text = "Entrée ou Espace pour rejouer"
	overlay.show()
	# Petit délai pour ne pas relancer une partie par accident.
	_restart_allowed_at = Time.get_ticks_msec() + 700


func _show_menu() -> void:
	state = State.MENU
	player.active = false
	_update_hud()
	title_label.text = "Catch !"
	subtitle_label.text = "Attrape les fruits, évite les bombes."
	hint_label.text = "Flèches gauche / droite pour bouger\nEntrée ou Espace pour jouer"
	overlay.show()


func _set_paused(paused: bool) -> void:
	get_tree().paused = paused
	if paused:
		title_label.text = "Pause"
		subtitle_label.text = "Score : %d" % score
		hint_label.text = "Échap ou Entrée pour reprendre"
	overlay.visible = paused


# --- Difficulté ---

## 0.0 au début de la partie, 1.0 quand la difficulté est au maximum.
func difficulty() -> float:
	return clampf(elapsed / ramp_duration, 0.0, 1.0)


func _current_interval() -> float:
	return lerpf(start_interval, min_interval, difficulty())


func _pick_kind() -> Item.Kind:
	var roll := randf()

	# Pas de bombe pendant les premières secondes, puis de plus en plus.
	if elapsed > 4.0:
		var bomb_chance := lerpf(0.12, 0.28, difficulty())
		if roll < bomb_chance:
			return Item.Kind.BOMB
		roll -= bomb_chance

	if roll < 0.06:
		return Item.Kind.GOLDEN
	roll -= 0.06

	# Un cœur de temps en temps, seulement s'il manque une vie.
	if lives < MAX_LIVES and roll < 0.05:
		return Item.Kind.HEART

	return [Item.Kind.APPLE, Item.Kind.ORANGE, Item.Kind.PLUM].pick_random()


# --- Apparition des objets ---

func _on_spawn_timer_timeout() -> void:
	if state != State.PLAYING:
		return
	_spawn_item(_pick_kind())
	spawn_timer.start(_current_interval() * randf_range(0.85, 1.15))


func _spawn_item(kind: Item.Kind, x: float = -1.0) -> Item:
	var width := get_viewport_rect().size.x
	if x < 0.0:
		x = randf_range(SPAWN_MARGIN, width - SPAWN_MARGIN)

	var item : Item = ITEM_SCENE.instantiate()
	item.kind = kind
	item.fall_speed = lerpf(start_fall_speed, max_fall_speed, difficulty()) * randf_range(0.9, 1.1)
	if kind == Item.Kind.GOLDEN:
		item.fall_speed *= 1.25

	if item.is_fruit():
		# Un fruit ne doit jamais apparaître trop loin du précédent,
		# sinon le panier n'a pas le temps d'y arriver.
		if _last_fruit_x >= 0.0:
			var reach : float = player.speed * _current_interval() * 0.8
			x = clampf(x, _last_fruit_x - reach, _last_fruit_x + reach)
			x = clampf(x, SPAWN_MARGIN, width - SPAWN_MARGIN)
		_last_fruit_x = x

	item.position = Vector2(x, -50.0)
	item.missed.connect(_on_item_missed)
	items.add_child(item)
	return item


func _clear_items() -> void:
	for item in items.get_children():
		item.queue_free()


# --- Ce qui arrive aux objets ---

func _on_item_caught(item: Item) -> void:
	if state != State.PLAYING or item.collected:
		return
	item.collected = true
	player.squash()

	var where := item.position + Vector2(0, -30)
	match item.kind:
		Item.Kind.BOMB:
			snd_bomb.play()
			_shake()
			_popup("Boum !", where, Color(1.0, 0.35, 0.3))
			_lose_life()
		Item.Kind.HEART:
			lives = mini(lives + 1, MAX_LIVES)
			snd_life.play()
			_popup("+1 vie", where, Color(1.0, 0.5, 0.65))
		Item.Kind.GOLDEN:
			score += item.points()
			snd_bonus.play()
			_popup("+%d" % item.points(), where, Color(1.0, 0.85, 0.2))
		_:
			score += item.points()
			snd_catch.play()
			_popup("+%d" % item.points(), where, Color.WHITE)

	item.queue_free()
	_update_hud()


func _on_item_missed(item: Item) -> void:
	# Rater une bombe, une pomme dorée ou un cœur ne coûte rien.
	if state != State.PLAYING or item.collected or not item.is_fruit():
		return
	snd_miss.play()
	var bottom := get_viewport_rect().size.y - GROUND_HEIGHT - 20.0
	_popup("Raté !", Vector2(item.position.x, bottom), Color(1.0, 0.35, 0.3))
	_lose_life()


func _lose_life() -> void:
	lives -= 1
	_update_hud()
	if lives <= 0:
		_game_over()


# --- Affichage ---

func _update_hud() -> void:
	score_label.text = "Score : %d" % score
	best_label.text = "Record : %d" % maxi(best, score)
	for i in hearts.get_child_count():
		var heart : TextureRect = hearts.get_child(i)
		heart.modulate = Color.WHITE if i < lives else Color(0.1, 0.1, 0.15, 0.35)


## Place le panier sur l'herbe, quelle que soit la taille de la fenêtre.
func _layout() -> void:
	var size := get_viewport_rect().size
	player.position.y = size.y - GROUND_HEIGHT - 45.0
	if state != State.PLAYING:
		player.position.x = size.x / 2.0


## Petit texte qui monte et disparaît ("+10", "Raté !", ...).
func _popup(text: String, where: Vector2, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 30)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.15))
	label.add_theme_constant_override("outline_size", 8)
	effects.add_child(label)
	label.position = where - label.get_minimum_size() / 2.0

	var tween := label.create_tween()
	tween.set_parallel()
	tween.tween_property(label, "position:y", label.position.y - 60.0, 0.7) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.7).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(label.queue_free)


## Secoue l'écran quand une bombe explose dans le panier.
func _shake() -> void:
	if _shake_tween:
		_shake_tween.kill()
	_shake_tween = create_tween()
	for i in 6:
		var offset := Vector2(randf_range(-10, 10), randf_range(-10, 10))
		_shake_tween.tween_property(self, "position", offset, 0.04)
	_shake_tween.tween_property(self, "position", Vector2.ZERO, 0.04)


# --- Sauvegarde du record ---

func _load_best() -> int:
	if not FileAccess.file_exists(SAVE_PATH):
		return 0
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return 0
	return file.get_32()


func _save_best() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_32(best)
