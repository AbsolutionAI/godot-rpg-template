## Main menu: New Game, Load Game (disabled when no save exists), and Quit.
extends Control

func _ready():
	$VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$VBoxContainer/LoadButton.pressed.connect(_on_load_pressed)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)

	var save = SaveManager.load_game()
	$VBoxContainer/LoadButton.disabled = save.is_empty()

## Starts a fresh game: clears score, level, inventory, and any pending load.
func _on_start_pressed():
	GameManager.load_pending = false
	GameManager.reset_game()
	InventoryManager.clear()
	get_tree().change_scene_to_file("res://Scenes/Levels/TestLevel.tscn")


## Opens the test level and asks GameManager to restore the save once the player registers.
func _on_load_pressed():
	if SaveManager.load_game().is_empty():
		return
	GameManager.load_pending = true
	get_tree().change_scene_to_file("res://Scenes/Levels/TestLevel.tscn")


func _on_quit_pressed():
	get_tree().quit()
