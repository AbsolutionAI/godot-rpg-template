extends CharacterBody2D

signal enemy_destroyed(points: int)

@export var max_health: int = 30
@export var speed: float = 80.0
@export var damage: int = 5
@export var score_value: int = 100
@export var detection_range: float = 200.0
@export var attack_range: float = 32.0
@export var attack_cooldown: float = 1.5

var current_health: int
var player_ref: Node2D
var can_attack: bool = true

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: StateMachine = $StateMachine
@onready var hitbox: Area2D = $Hitbox

func _ready():
	current_health = max_health
	player_ref = get_tree().get_first_node_in_group("player")

func take_damage(amount: int) -> void:
	current_health -= amount
	animation_player.play("hit")
	var tween = create_tween()
	tween.tween_property($Sprite2D, "modulate", Color(1, 0.3, 0.3), 0.1)
	tween.tween_property($Sprite2D, "modulate", Color.WHITE, 0.1)

	if current_health <= 0:
		die()

func die() -> void:
	set_physics_process(false)
	enemy_destroyed.emit(score_value)
	GameManager.add_score(score_value)
	animation_player.play("death")
	await animation_player.animation_finished
	queue_free()

func attack_player() -> void:
	if not can_attack or not player_ref:
		return
	can_attack = false
	if player_ref.has_method("take_damage"):
		player_ref.take_damage(damage)
	animation_player.play("attack")
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func get_distance_to_player() -> float:
	if not player_ref:
		return INF
	return global_position.distance_to(player_ref.global_position)

func get_direction_to_player() -> Vector2:
	if not player_ref:
		return Vector2.ZERO
	return global_position.direction_to(player_ref.global_position)
