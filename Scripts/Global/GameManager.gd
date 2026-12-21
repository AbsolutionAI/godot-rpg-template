## Autoload that tracks the active player, score, and level, and re-emits player
## health changes so UI and game-over logic can listen in one place.
extends Node

signal game_over
signal score_changed(new_score: int)
signal health_changed(current: int, max: int)
signal level_changed(new_level: int)

var player: Node2D
var score: int = 0
var current_level: int = 1
## Set by the main menu Load Game button; the next player to register restores the save.
var load_pending: bool = false


## Keeps running while the tree is paused so menus still receive signals.
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS


## Called by the player in its _ready(); stores it and forwards its health signal.
func register_player(p: Node2D):
	player = p
	player.health_changed.connect(_on_player_health_changed)
	if load_pending:
		load_pending = false
		# Player is in the tree now, so position and stats can be restored safely.
		SaveManager.apply_save_data()

func add_score(points: int):
	score += points
	score_changed.emit(score)

func next_level():
	current_level += 1
	level_changed.emit(current_level)


## Re-emits health changes and raises game_over when health reaches zero.
func _on_player_health_changed(current: int, max_hp: int):
	health_changed.emit(current, max_hp)
	if current <= 0:
		game_over.emit()


## Clears score and level for a new game.
func reset_game():
	score = 0
	current_level = 1
