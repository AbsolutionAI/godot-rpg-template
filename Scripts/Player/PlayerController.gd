extends CharacterBody2D

signal health_changed(current: int, max_hp: int)
signal player_died

@export var stats: PlayerStats = preload("res://Scripts/Player/DefaultStats.tres")
@export var speed: float = 200.0

var facing_direction: Vector2 = Vector2.DOWN
var can_attack: bool = true
var invulnerable: bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_area: Area2D = $AttackArea
@onready var hitbox: Area2D = $Hitbox
@onready var health_bar: ProgressBar = $HealthBar

func _ready():
	stats = stats.duplicate()
	update_health_ui()
	GameManager.register_player(self)

func _physics_process(_delta):
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * speed

	if input_dir != Vector2.ZERO:
		facing_direction = input_dir
		update_animation(input_dir)

	move_and_slide()
	update_facing()

func _process(_delta):
	if Input.is_action_just_pressed("attack") and can_attack:
		attack()

func update_animation(direction: Vector2):
	animation_player.play("walk")
	if abs(direction.x) > abs(direction.y):
		sprite.scale.x = -1 if direction.x < 0 else 1

func update_facing():
	var look_target = global_position + facing_direction * 32
	attack_area.global_position = global_position + facing_direction * 24

func attack():
	can_attack = false
	animation_player.play("attack")
	attack_area.monitoring = true

	for body in attack_area.get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(stats.attack_damage)

	await get_tree().create_timer(stats.attack_cooldown).timeout
	attack_area.monitoring = false
	can_attack = true

func take_damage(amount: int):
	if invulnerable:
		return

	stats.current_health -= amount
	update_health_ui()
	invulnerable = true

	animation_player.play("hit")
	var tween = create_tween()
	tween.tween_method(_flash_alpha, 1.0, 0.3, 0.1)
	tween.tween_method(_flash_alpha, 0.3, 1.0, 0.1)

	await get_tree().create_timer(0.5).timeout
	invulnerable = false

	if stats.current_health <= 0:
		player_died.emit()
		die()

func _flash_alpha(value: float):
	sprite.modulate = Color(1, 1, 1, value)

func heal(amount: int):
	stats.current_health = min(stats.current_health + amount, stats.max_health)
	update_health_ui()

func update_health_ui():
	health_bar.max_value = stats.max_health
	health_bar.value = stats.current_health
	health_changed.emit(stats.current_health, stats.max_health)

func die():
	set_physics_process(false)
	animation_player.play("death")
	await animation_player.animation_finished
	queue_free()
