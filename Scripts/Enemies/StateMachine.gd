## Generic finite state machine. Each child node is a state that may implement
## enter(), exit(), update(delta) and physics_update(delta).
## Change states by short name, e.g. change_state("chase").
extends Node

class_name StateMachine

## Emitted after the active state changes, with the requested state name.
signal state_changed(new_state: String)

## State entered on startup (short name, e.g. "idle").
@export var initial_state: String = "idle"
var current_state: Node
var states: Dictionary = {}


## Registers child states, wires their back-references, and enters the initial state.
func _ready():
	for child in get_children():
		if child is Node:
			var key := child.name.to_lower()
			states[key] = child
			# Scene nodes are named e.g. "IdleState"; also register the short name "idle".
			if key.ends_with("state") and key.length() > 5:
				states[key.trim_suffix("state")] = child
			child.state_machine = self
			# Give each state a reference to the enemy body that owns this machine.
			child.enemy = get_parent()

	if states.has(initial_state):
		change_state(initial_state)

func _process(delta):
	if current_state and current_state.has_method("update"):
		current_state.update(delta)

func _physics_process(delta):
	if current_state and current_state.has_method("physics_update"):
		current_state.physics_update(delta)


## Exits the current state, switches, and enters the new one. Unknown names are ignored.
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
