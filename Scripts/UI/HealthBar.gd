## Health bar that follows a player's health_changed signal.
## Turns red when health drops to 30% or below.
extends ProgressBar

@export var player_path: NodePath

func _ready():
	if player_path:
		var player = get_node(player_path)
		if player and player.has_signal("health_changed"):
			player.health_changed.connect(_on_health_changed)

func _on_health_changed(current: int, max_hp: int):
	max_value = max_hp
	value = current
	modulate = Color.WHITE if current > max_hp * 0.3 else Color.RED
