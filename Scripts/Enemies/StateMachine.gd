extends Node

class_name StateMachine

signal state_changed(new_state: String)

@export var initial_state: String = "idle"
var current_state: Node
var states: Dictionary = {}

func _ready():
	for child in get_children():
		if child is Node:
			states[child.name.to_lower()] = child
			child.state_machine = self

	if states.has(initial_state):
		change_state(initial_state)

func _process(delta):
	if current_state and current_state.has_method("update"):
		current_state.update(delta)

func _physics_process(delta):
	if current_state and current_state.has_method("physics_update"):
		current_state.physics_update(delta)

func change_state(state_name: String):
	var new_state = states.get(state_name.to_lower())
	if not new_state:
		return

	if current_state and current_state.has_method("exit"):
		current_state.exit()

	current_state = new_state
	state_changed.emit(state_name)

	if current_state and current_state.has_method("enter"):
		current_state.enter()
