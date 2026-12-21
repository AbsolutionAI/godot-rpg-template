## Chase state: moves toward the player at full speed.
## Switches to attack within attack range, or back to wander when the player escapes.
extends Node

var state_machine: StateMachine
var enemy: BaseEnemy

func enter():
	enemy.play_anim("walk")

func physics_update(delta):
	if not enemy.player_ref:
		state_machine.change_state("idle")
		return

	var direction = enemy.get_direction_to_player()
	enemy.velocity = direction * enemy.speed
	enemy.move_and_slide()

	if enemy.get_distance_to_player() <= enemy.attack_range:
		state_machine.change_state("attack")

	# Give up the chase once the player is well outside detection range.
	if enemy.get_distance_to_player() > enemy.detection_range * 1.5:
		state_machine.change_state("wander")

func exit():
	enemy.velocity = Vector2.ZERO
