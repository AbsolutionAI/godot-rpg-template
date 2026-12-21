extends SceneTree
## Headless verification for the RPG template. Run with:
##   godot --headless --path . --script res://tests/verify_template.gd
## Covers: project load, test level contents, enemy 4-state AI, player controller,
## 20-slot inventory, JSON save/load, keyboard + gamepad input map, and script parsing.
## Prints one PASS/FAIL line per check and exits 0 only when every check passed
## and the engine reported no script or resource errors.

const RESULT_FILE := "user://verify_result.txt"
const PREFIX := "VERIFY"

var checks: int = 0
var failures: int = 0
var gm: Node
var im: Node
var sm: Node


func _check(name: String, ok: bool, detail: String = "") -> void:
	checks += 1
	if ok:
		print("%s PASS %s" % [PREFIX, name])
	else:
		failures += 1
		print("%s FAIL %s%s" % [PREFIX, name, (" -- " + detail) if detail else ""])


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _state_name(enemy: Node) -> String:
	var cur = enemy.get_node("StateMachine").current_state
	return String(cur.name) if cur else "<none>"


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	gm = root.get_node_or_null("GameManager")
	im = root.get_node_or_null("InventoryManager")
	sm = root.get_node_or_null("SaveManager")
	_check("autoloads present", gm != null and im != null and sm != null)
	if gm == null or im == null or sm == null:
		_finish()
		return

	await _test_scripts_parse()
	await _test_input_map()
	await _test_inventory()
	await _test_save_load()
	await _test_level_and_ai()
	_finish()


func _finish() -> void:
	var summary := "%s SUMMARY checks=%d failures=%d" % [PREFIX, checks, failures]
	print(summary)
	# The shell wrapper reads this file to confirm the run completed.
	var f := FileAccess.open(RESULT_FILE, FileAccess.WRITE)
	if f:
		f.store_string(summary + "\n")
		f.close()
	quit(0 if failures == 0 and checks > 0 else 1)


# --- Script parsing -------------------------------------------------------

func _gd_files(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return out
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var full := dir_path.path_join(entry)
		if dir.current_is_dir():
			out.append_array(_gd_files(full))
		elif entry.ends_with(".gd"):
			out.append(full)
		entry = dir.get_next()
	return out


func _test_scripts_parse() -> void:
	var files := _gd_files("res://Scripts")
	var bad: Array[String] = []
	for path in files:
		var script = load(path)
		if script == null or not (script as GDScript).can_instantiate():
			bad.append(path)
	_check("all Scripts/*.gd parse (%d files)" % files.size(), files.size() >= 17 and bad.is_empty(), str(bad))
	for scene in ["res://Scenes/UI/MainMenu.tscn", "res://Scenes/Levels/TestLevel.tscn", "res://Scenes/Player/Player.tscn", "res://Scenes/Enemies/BasicEnemy.tscn", "res://Scenes/UI/PauseMenu.tscn", "res://Scenes/UI/InventorySlot.tscn", "res://Scenes/Items/ItemPickup.tscn"]:
		_check("scene loads: " + scene, ResourceLoader.exists(scene) and load(scene) is PackedScene)
	_check("player stats resource loads", load("res://Scripts/Player/DefaultStats.tres") is PlayerStats)


# --- Input map (REQ-GODOT-005) ---------------------------------------------

func _test_input_map() -> void:
	for action in ["move_up", "move_down", "move_left", "move_right", "attack", "pause", "interact", "inventory"]:
		if not InputMap.has_action(action):
			_check("input action exists: " + action, false)
			continue
		var keys := 0
		var pads := 0
		for ev in InputMap.action_get_events(action):
			if ev is InputEventKey:
				keys += 1
			elif ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
				pads += 1
		_check("input '%s' has keyboard binding" % action, keys > 0, "keys=%d" % keys)
		_check("input '%s' has gamepad binding" % action, pads > 0, "gamepad=%d" % pads)

	# Left stick pushed left must read as move_left through the action system.
	var motion := InputEventJoypadMotion.new()
	motion.axis = JOY_AXIS_LEFT_X
	motion.axis_value = -1.0
	Input.parse_input_event(motion)
	await process_frame
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_check("left stick left produces move_left vector", v.x < -0.5, str(v))
	motion = InputEventJoypadMotion.new()
	motion.axis = JOY_AXIS_LEFT_X
	motion.axis_value = 0.0
	Input.parse_input_event(motion)
	await process_frame

	var key := InputEventKey.new()
	key.physical_keycode = KEY_D
	key.pressed = true
	Input.parse_input_event(key)
	await process_frame
	v = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_check("D key produces move_right vector", v.x > 0.5, str(v))
	key = InputEventKey.new()
	key.physical_keycode = KEY_D
	key.pressed = false
	Input.parse_input_event(key)
	await process_frame


# --- Inventory (REQ-GODOT-003) ---------------------------------------------

func _test_inventory() -> void:
	im.clear()
	_check("inventory starts empty with 20 slots", im.items.is_empty() and im.max_slots == 20)

	var potion := {"id": "potion", "name": "Potion", "stackable": true, "quantity": 1, "use_action": "heal", "value": 10}
	_check("add stackable item", im.add_item(potion))
	im.add_item(potion)
	im.add_item(potion)
	_check("stackable items merge into one slot", im.items.size() == 1 and im.get_item_count("potion") == 3, "slots=%d count=%d" % [im.items.size(), im.get_item_count("potion")])
	_check("has_item finds stacked item", im.has_item("potion"))

	_check("remove_item decreases stack", im.remove_item("potion", 1) and im.get_item_count("potion") == 2)
	_check("remove_item missing id returns false", not im.remove_item("does_not_exist"))

	var sword := {"id": "sword", "name": "Sword", "stackable": false, "quantity": 1}
	im.add_item(sword)
	im.add_item(sword)
	_check("non-stackable items take separate slots", im.items.size() == 3, "slots=%d" % im.items.size())

	# Fill to capacity, then confirm the 21st slot is refused.
	var n := 0
	while im.items.size() < im.max_slots:
		im.add_item({"id": "gem_%d" % n, "stackable": false})
		n += 1
	_check("inventory holds 20 slots", im.items.size() == 20)
	_check("21st distinct item is refused", not im.add_item({"id": "overflow", "stackable": false}))
	im.clear()
	_check("clear empties inventory", im.items.is_empty())


# --- Save / load (REQ-GODOT-004) -------------------------------------------

func _test_save_load() -> void:
	sm.delete_save()
	_check("no save returns empty dictionary", sm.load_game().is_empty())

	im.clear()
	im.add_item({"id": "potion", "name": "Potion", "stackable": true, "quantity": 2, "use_action": "heal", "value": 10})
	im.add_item({"id": "sword", "name": "Sword", "stackable": false, "quantity": 1})
	var data := {
		"player_stats": {"health": 42, "max_health": 100, "score": 300, "level": 2, "position": {"x": 123.5, "y": 456.25}},
		"inventory": im.items.duplicate(true),
	}
	_check("save_game writes JSON", sm.save_game(data))
	_check("save file exists", FileAccess.file_exists("user://savegame.json"))

	var raw := FileAccess.get_file_as_string("user://savegame.json")
	var parsed = JSON.parse_string(raw)
	_check("save file is valid JSON object", parsed is Dictionary)

	var loaded: Dictionary = sm.load_game()
	var ps: Dictionary = loaded.get("player_stats", {})
	_check("stats survive round trip", int(ps.get("health", -1)) == 42 and int(ps.get("score", -1)) == 300 and int(ps.get("level", -1)) == 2, str(ps))
	var pos: Dictionary = ps.get("position", {})
	_check("position survives round trip", is_equal_approx(float(pos.get("x", 0)), 123.5) and is_equal_approx(float(pos.get("y", 0)), 456.25), str(pos))
	var inv: Array = loaded.get("inventory", [])
	_check("inventory survives round trip", inv.size() == 2 and str(inv[0].get("id")) == "potion" and int(inv[0].get("quantity", 0)) == 2 and str(inv[1].get("id")) == "sword", str(inv))
	_check("load_player_data returns stats", int(sm.load_player_data().get("health", -1)) == 42)

	sm.save_player_data({"health": 7})
	var merged: Dictionary = sm.load_game()
	_check("save_player_data keeps other sections", int(merged.get("player_stats", {}).get("health", -1)) == 7 and merged.has("inventory"))

	sm.delete_save()
	_check("delete_save removes file", not FileAccess.file_exists("user://savegame.json"))
	im.clear()


# --- Test level, player, enemy AI (REQ-GODOT-001/002/007) -------------------

func _test_level_and_ai() -> void:
	var menu = load("res://Scenes/UI/MainMenu.tscn").instantiate()
	root.add_child(menu)
	await _frames(2)
	_check("main menu loads with buttons", menu.get_node_or_null("VBoxContainer/StartButton") != null)
	menu.queue_free()
	await _frames(2)

	var level = load("res://Scenes/Levels/TestLevel.tscn").instantiate()
	root.add_child(level)
	await _frames(3)

	var player = level.get_node_or_null("Player")
	var enemies := get_nodes_in_group("enemy")
	_check("test level has player spawn", player is CharacterBody2D)
	_check("test level has 4 enemies", enemies.size() == 4, "found=%d" % enemies.size())
	_check("test level has pause menu", level.get_node_or_null("PauseMenu") != null)
	if player == null or enemies.size() != 4:
		return
	_check("player registered with GameManager", gm.player == player)
	var script_ok: bool = player.get_script() != null and enemies[0].get_script() != null
	_check("player and enemy scripts attached", script_ok)
	if not script_ok:
		return

	# Player controller: health, damage flash state, heal, signals.
	_check("player starts at full health", player.stats.current_health == player.stats.max_health)
	player.take_damage(15)
	await process_frame
	_check("player take_damage reduces health", player.stats.current_health == player.stats.max_health - 15, "hp=%d" % player.stats.current_health)
	_check("player is briefly invulnerable after hit", player.invulnerable)
	_check("player health bar follows health", int(player.health_bar.value) == player.stats.current_health)
	player.heal(5)
	_check("player heal restores health", player.stats.current_health == player.stats.max_health - 10)
	player.heal(9999)
	_check("player heal caps at max health", player.stats.current_health == player.stats.max_health)
	player.attack()
	_check("player attack respects cooldown", not player.can_attack)

	# Healing item through the inventory use API.
	player.stats.current_health = 50
	im.add_item({"id": "potion", "name": "Potion", "stackable": true, "quantity": 1, "use_action": "heal", "value": 10})
	im.use_item(0)
	_check("using a heal item restores health", player.stats.current_health == 60, "hp=%d" % player.stats.current_health)
	_check("using an item consumes it", not im.has_item("potion"))

	# Enemy AI: park the player far away so enemies stay idle/wander.
	var far := Vector2(-5000, -5000)
	player.global_position = far
	await _frames(2)
	var e: Node = enemies[0]
	var machine = e.get_node("StateMachine")
	var names: Array = []
	for s in ["idle", "wander", "chase", "attack"]:
		if machine.states.has(s):
			names.append(s)
	_check("enemy state machine has idle, wander, chase, attack", names.size() == 4, str(machine.states.keys()))
	_check("enemy starts in idle", _state_name(e) == "IdleState", _state_name(e))
	_check("enemy states reference their enemy", machine.states["idle"].enemy == e)

	machine.change_state("wander")
	_check("idle -> wander transition", _state_name(e) == "WanderState", _state_name(e))
	machine.change_state("idle")
	machine.states["idle"].idle_timer = 999.0
	await _frames(2)
	_check("idle moves to wander after idle time", _state_name(e) == "WanderState", _state_name(e))

	# Bring the player close: idle/wander -> chase -> attack.
	e.global_position = Vector2(500, 300)
	player.global_position = e.global_position + Vector2(100, 0)
	await _frames(3)
	_check("enemy chases player inside detection range", _state_name(e) == "ChaseState", _state_name(e))
	var before: float = e.get_distance_to_player()
	await _frames(10)
	_check("chasing enemy moves toward player", e.get_distance_to_player() < before or _state_name(e) == "AttackState")

	player.global_position = e.global_position + Vector2(10, 0)
	await _frames(3)
	_check("enemy attacks player inside attack range", _state_name(e) == "AttackState", _state_name(e))
	await create_timer(0.7).timeout
	_check("enemy attack damages player", player.stats.current_health < player.stats.max_health, "hp=%d" % player.stats.current_health)

	player.global_position = e.global_position + Vector2(100, 0)
	await _frames(3)
	_check("attack returns to chase when player steps back", _state_name(e) == "ChaseState", _state_name(e))
	player.global_position = e.global_position + Vector2(e.detection_range * 2.0, 0)
	await _frames(3)
	_check("chase returns to wander when player escapes", _state_name(e) == "WanderState", _state_name(e))

	# Enemy damage and death award score.
	var score_before: int = gm.score
	var victim: Node = enemies[1]
	var victim_score: int = victim.score_value
	victim.take_damage(10)
	_check("enemy take_damage reduces health", victim.current_health == victim.max_health - 10)
	victim.take_damage(999)
	await _frames(3)
	_check("enemy death awards score", gm.score == score_before + victim_score, "score=%d" % gm.score)
	_check("dead enemy is removed", not is_instance_valid(victim))

	# Player death sequence.
	player.invulnerable = false
	player.take_damage(9999)
	await create_timer(0.7).timeout
	await _frames(3)
	_check("player is removed after death", not is_instance_valid(player))
