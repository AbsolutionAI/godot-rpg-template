## Autoload that reads and writes a single JSON save file in user://.
## Save format: {"player_stats": {health, max_health, score, level, position:{x,y}},
## "inventory": [item Dictionaries]}. build_save_data() and apply_save_data() keep
## the pause menu save and the main menu Load Game in sync.
extends Node

const SAVE_PATH: String = "user://savegame.json"


## Writes the whole Dictionary as JSON. Returns false if the file cannot be opened.
func save_game(data: Dictionary) -> bool:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		return true
	return false


## Returns the saved Dictionary, or an empty one if missing or invalid.
func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json = JSON.new()
		var error = json.parse(file.get_as_text())
		if error == OK and json.data is Dictionary:
			return json.data
	return {}


## Deletes the save file if it exists.
func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)


## Merges player stats into the existing save under "player_stats".
func save_player_data(stats: Dictionary):
	var data = load_game()
	data["player_stats"] = stats
	save_game(data)


## Returns the "player_stats" section of the save, or an empty Dictionary.
func load_player_data() -> Dictionary:
	var data = load_game()
	return data.get("player_stats", {})

## Builds a save Dictionary from the live game: player stats, position, score, level,
## and a copy of the inventory. Returns an empty Dictionary if no player is active.
func build_save_data() -> Dictionary:
	var player = GameManager.player
	if player == null or not is_instance_valid(player):
		return {}
	return {
		"player_stats": {
			"health": player.stats.current_health,
			"max_health": player.stats.max_health,
			"score": GameManager.score,
			"level": GameManager.current_level,
			"position": {"x": player.global_position.x, "y": player.global_position.y},
		},
		"inventory": InventoryManager.items.duplicate(true),
	}


## Saves the live game state to disk. Returns false if there is no player or writing failed.
func save_current_game() -> bool:
	var data := build_save_data()
	if data.is_empty():
		return false
	return save_game(data)


## Restores score, level, player stats and position, and inventory from the save file.
## The player must already be in the scene (call after it registers with GameManager).
## Returns false when there is no valid save.
func apply_save_data() -> bool:
	var data := load_game()
	if data.is_empty():
		return false
	var stats = data.get("player_stats", {})
	if not (stats is Dictionary):
		stats = {}

	# JSON numbers come back as floats, so convert back to int where needed.
	GameManager.score = int(stats.get("score", 0))
	GameManager.current_level = int(stats.get("level", 1))
	GameManager.score_changed.emit(GameManager.score)

	var player = GameManager.player
	if player != null and is_instance_valid(player):
		if stats.has("max_health"):
			player.stats.max_health = int(stats["max_health"])
		if stats.has("health"):
			player.stats.current_health = int(stats["health"])
		var pos = stats.get("position", {})
		if pos is Dictionary and pos.has("x") and pos.has("y"):
			player.global_position = Vector2(float(pos["x"]), float(pos["y"]))
		player.update_health_ui()

	# Replace the inventory with the saved items, keeping only Dictionary entries.
	InventoryManager.items.clear()
	var items = data.get("inventory", [])
	if items is Array:
		for entry in items:
			if entry is Dictionary:
				InventoryManager.items.append((entry as Dictionary).duplicate(true))
	InventoryManager.inventory_changed.emit()
	return true


