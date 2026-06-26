extends Node

signal game_over
signal score_changed(new_score: int)
signal health_changed(current: int, max: int)
signal level_changed(new_level: int)

var player: Node2D
var score: int = 0
var current_level: int = 1

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

func register_player(p: Node2D):
	player = p
	player.health_component.health_changed.connect(_on_player_health_changed)

func add_score(points: int):
	score += points
	score_changed.emit(score)

func next_level():
	current_level += 1
	level_changed.emit(current_level)

func _on_player_health_changed(current: int, max_hp: int):
	health_changed.emit(current, max_hp)
	if current <= 0:
		game_over.emit()

func reset_game():
	score = 0
	current_level = 1
