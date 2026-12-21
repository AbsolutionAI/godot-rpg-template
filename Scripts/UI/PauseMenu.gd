## Pause menu with Resume, Save Game, and Main Menu.
## Runs while paused (process_mode = always in the scene).
## The pause action (Escape / gamepad Start) toggles it open and closed.
extends Control

func _ready():
	# Keep receiving input while the tree is paused so pause can close the menu.
	process_mode = Node.PROCESS_MODE_ALWAYS
	$VBoxContainer/ResumeButton.pressed.connect(_on_resume_pressed)
	$VBoxContainer/SaveButton.pressed.connect(_on_save_pressed)
	$VBoxContainer/MenuButton.pressed.connect(_on_menu_pressed)

## Toggles between paused (menu visible) and running (menu hidden).
func toggle_pause() -> void:
	if get_tree().paused:
		resume_game()
	else:
		pause_game()


## Pauses the scene tree and shows the menu.
func pause_game() -> void:
	get_tree().paused = true
	show()


## Hides the menu and resumes the scene tree.
func resume_game() -> void:
	hide()
	get_tree().paused = false


## Opens or closes the menu when the pause action is pressed.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()


func _on_resume_pressed():
	resume_game()


## Saves player stats, position, score, level, and inventory as JSON, then flashes "SAVED!".
func _on_save_pressed():
	if not SaveManager.save_current_game():
		return
	$VBoxContainer/SaveButton.text = "SAVED!"
	# process_always timer so the label resets even though the tree is paused.
	await get_tree().create_timer(1.0, true, false, true).timeout
	$VBoxContainer/SaveButton.text = "SAVE GAME"


func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/UI/MainMenu.tscn")
