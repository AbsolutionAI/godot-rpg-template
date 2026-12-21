## Wander state: walks at half speed toward a random nearby point for 2-4 s,
## then returns to idle. Switches to chase when the player comes into range.
extends Node

var state_machine: StateMachine
var enemy: BaseEnemy
var wander_target: Vector2
var wander_timer: float = 0.0
var wander_duration: float = 3.0


## Picks a new random target within 100 px and a random wander duration.
func enter():
	wander_timer = 0.0
	wander_duration = randf_range(2.0, 4.0)
	wander_target = enemy.global_position + Vector2(
		randf_range(-100, 100),
		randf_range(-100, 100)
	)
	enemy.play_anim("walk")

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
