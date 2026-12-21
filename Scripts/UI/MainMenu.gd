## Main menu: New Game, Load Game (disabled when no save exists), and Quit.
extends Control

func _ready():
	$VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$VBoxContainer/LoadButton.pressed.connect(_on_load_pressed)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)

	var save = SaveManager.load_game()
	$VBoxContainer/LoadButton.disabled = save.is_empty()

func _on_start_pressed():
	get_tree().change_scene_to_file("res://Scenes/Levels/TestLevel.tscn")


## Restores the saved score, then opens the test level.
func _on_load_pressed():
	var data = SaveManager.load_game()
	var stats = data.get("player_stats", {})
	if stats:
		GameManager.score = stats.get("score", 0)
	get_tree().change_scene_to_file("res://Scenes/Levels/TestLevel.tscn")

func _on_quit_pressed():
	get_tree().quit()
