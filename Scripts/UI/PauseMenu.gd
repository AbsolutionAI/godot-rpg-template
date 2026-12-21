## Pause menu with Resume, Save Game, and Main Menu.
## Runs while paused (process_mode = always in the scene).
extends Control

func _ready():
	$VBoxContainer/ResumeButton.pressed.connect(_on_resume_pressed)
	$VBoxContainer/SaveButton.pressed.connect(_on_save_pressed)
	$VBoxContainer/MenuButton.pressed.connect(_on_menu_pressed)

func _on_resume_pressed():
	hide()
	get_tree().paused = false


## Saves health, score, level, and position as JSON, then flashes "SAVED!".
func _on_save_pressed():
	var stats = {
		"health": GameManager.player.stats.current_health,
		"max_health": GameManager.player.stats.max_health,
		"score": GameManager.score,
		"level": GameManager.current_level,
		"position": {
			"x": GameManager.player.global_position.x,
			"y": GameManager.player.global_position.y
		}
	}
	SaveManager.save_player_data(stats)
	$VBoxContainer/SaveButton.text = "SAVED!"
	await get_tree().create_timer(1.0).timeout
	$VBoxContainer/SaveButton.text = "SAVE GAME"

func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/UI/MainMenu.tscn")
