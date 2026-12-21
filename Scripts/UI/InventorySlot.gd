extends Button

## One inventory grid slot. Shows an item name and quantity; pressing it asks the
## inventory UI to use that item.

signal use_requested(index: int)

var _index: int = -1


## Fills the slot with an inventory entry and remembers its index.
func setup(item: Dictionary, index: int) -> void:
	_index = index
	text = "%s x%s" % [str(item.get("name", item.get("id", "?"))), str(item.get("quantity", 1))]
	if not pressed.is_connected(_emit_use):
		pressed.connect(_emit_use)


func _emit_use() -> void:
	use_requested.emit(_index)
