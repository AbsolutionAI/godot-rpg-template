extends Node

const SAVE_PATH: String = "user://savegame.json"

func save_game(data: Dictionary) -> bool:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		return true
	return false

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

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

func save_player_data(stats: Dictionary):
	var data = load_game()
	data["player_stats"] = stats
	save_game(data)

func load_player_data() -> Dictionary:
	var data = load_game()
	return data.get("player_stats", {})
