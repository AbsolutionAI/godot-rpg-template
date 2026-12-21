## Attack state: damages the player on entry and again whenever the cooldown allows.
## Returns to chase when the player moves out of attack range.
extends Node

var state_machine: StateMachine
var enemy: BaseEnemy

func enter():
	enemy.attack_player()

func update(delta):
	if enemy.get_distance_to_player() > enemy.attack_range:
		state_machine.change_state("chase")
		return

	if enemy.can_attack:
		enemy.attack_player()

func exit():
	pass
