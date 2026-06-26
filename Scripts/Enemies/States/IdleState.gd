extends Node

var state_machine: StateMachine
var enemy: BaseEnemy
var idle_timer: float = 0.0
var idle_duration: float = 2.0

func enter():
	idle_timer = 0.0
	idle_duration = randf_range(1.0, 3.0)
	enemy.animation_player.play("idle")

func update(delta):
	idle_timer += delta
	if idle_timer >= idle_duration:
		state_machine.change_state("wander")

	if enemy.get_distance_to_player() <= enemy.detection_range:
		state_machine.change_state("chase")

func exit():
	pass
