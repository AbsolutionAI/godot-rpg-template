extends Node

var state_machine: StateMachine
var enemy: BaseEnemy
var wander_target: Vector2
var wander_timer: float = 0.0
var wander_duration: float = 3.0

func enter():
	wander_timer = 0.0
	wander_duration = randf_range(2.0, 4.0)
	wander_target = enemy.global_position + Vector2(
		randf_range(-100, 100),
		randf_range(-100, 100)
	)
	enemy.animation_player.play("walk")

func physics_update(delta):
	wander_timer += delta
	var direction = enemy.global_position.direction_to(wander_target)
	enemy.velocity = direction * enemy.speed * 0.5
	enemy.move_and_slide()

	if wander_timer >= wander_duration or enemy.global_position.distance_to(wander_target) < 10:
		state_machine.change_state("idle")

	if enemy.get_distance_to_player() <= enemy.detection_range:
		state_machine.change_state("chase")

func exit():
	enemy.velocity = Vector2.ZERO
