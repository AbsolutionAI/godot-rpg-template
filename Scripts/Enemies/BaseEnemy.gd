## Base class for enemies: health, damage, death, and helpers the AI states call.
## The four AI states (idle, wander, chase, attack) live under the child StateMachine.
extends CharacterBody2D
class_name BaseEnemy

## Emitted on death with the score value this enemy is worth.
signal enemy_destroyed(points: int)

## Tuning values; override them per enemy scene in the Inspector.
@export var max_health: int = 30
@export var speed: float = 80.0
@export var damage: int = 5
@export var score_value: int = 100
## Distance at which the enemy notices the player and starts chasing.
@export var detection_range: float = 200.0
## Distance at which a chasing enemy switches to attacking.
@export var attack_range: float = 32.0
## Seconds between consecutive attacks.
@export var attack_cooldown: float = 1.5

var current_health: int
var player_ref: Node2D
## False while the attack cooldown timer is running.
var can_attack: bool = true

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: StateMachine = $StateMachine
@onready var hitbox: Area2D = $Hitbox


## Starts at full health and finds the player through the "player" group.
func _ready():
	current_health = max_health
	player_ref = get_tree().get_first_node_in_group("player")

## Plays an animation if the AnimationPlayer exists and has it.
## The template ships empty AnimationPlayers, so missing clips are skipped quietly.
func play_anim(anim_name: String) -> void:
	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)


## Applies damage, plays a hit flash, and dies when health reaches zero.
func take_damage(amount: int) -> void:
	current_health -= amount
	play_anim("hit")
	var tween = create_tween()
	tween.tween_property($Sprite2D, "modulate", Color(1, 0.3, 0.3), 0.1)
	tween.tween_property($Sprite2D, "modulate", Color.WHITE, 0.1)

	if current_health <= 0:
		die()


## Stops moving, awards score, and removes the enemy from the scene.
func die() -> void:
	set_physics_process(false)
	enemy_destroyed.emit(score_value)
	GameManager.add_score(score_value)
	play_anim("death")
	# Only wait when a death clip is actually playing; otherwise free right away.
	if animation_player and animation_player.is_playing():
		await animation_player.animation_finished
	queue_free()


## Damages the player once, then blocks further attacks until the cooldown ends.
func attack_player() -> void:
	if not can_attack or not player_ref:
		return
	can_attack = false
	if player_ref.has_method("take_damage"):
		player_ref.take_damage(damage)
	play_anim("attack")
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


## Distance to the player, or INF when no player exists (so range checks fail safely).
func get_distance_to_player() -> float:
	if not player_ref:
		return INF
	return global_position.distance_to(player_ref.global_position)


## Unit vector pointing from this enemy toward the player.
func get_direction_to_player() -> Vector2:
	if not player_ref:
		return Vector2.ZERO
	return global_position.direction_to(player_ref.global_position)
