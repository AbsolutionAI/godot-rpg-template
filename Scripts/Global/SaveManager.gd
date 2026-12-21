## Autoload that reads and writes a single JSON save file in user://.
## Callers decide what goes in the Dictionary (player stats, position, inventory).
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
