## Player stat block (class PlayerStats). Edit DefaultStats.tres to tune a new game.
extends Resource

class_name PlayerStats

@export var max_health: int = 100
@export var current_health: int = 100
@export var speed: float = 200.0
@export var attack_damage: int = 10
@export var attack_cooldown: float = 0.5
@export var dodge_cooldown: float = 1.0
