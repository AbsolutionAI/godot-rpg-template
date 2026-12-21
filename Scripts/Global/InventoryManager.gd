## Autoload inventory with a fixed number of slots (20 by default).
## Items are Dictionaries with at least an "id"; stackable items merge by id.
## Emits signals so the inventory UI can refresh without polling.
extends Node

signal inventory_changed
signal item_used(item: Dictionary)
signal item_added(item: Dictionary)
signal item_removed(item_id: String)

var items: Array[Dictionary] = []
var max_slots: int = 20


## Adds an item (stacking onto an existing stack when possible).
## Returns false when the inventory is full.
func add_item(item_data: Dictionary) -> bool:
	if items.size() >= max_slots:
		return false

	var stackable = item_data.get("stackable", false)
	if stackable:
		for existing in items:
			if existing.get("id") == item_data.get("id"):
				existing["quantity"] = existing.get("quantity", 1) + item_data.get("quantity", 1)
				item_added.emit(item_data)
				inventory_changed.emit()
				return true

	items.append(item_data.duplicate())
	item_added.emit(item_data)
	inventory_changed.emit()
	return true


## Removes a quantity from the first matching stack, or the whole non-stackable item.
## Returns false when the item is not present.
func remove_item(item_id: String, quantity: int = 1) -> bool:
	for i in range(items.size()):
		if items[i].get("id") == item_id:
			var stackable = items[i].get("stackable", false)
			if stackable:
				items[i]["quantity"] -= quantity
				if items[i]["quantity"] <= 0:
					items.remove_at(i)
			else:
				items.remove_at(i)
			item_removed.emit(item_id)
			inventory_changed.emit()
			return true
	return false


## True when at least one item with this id is held.
func has_item(item_id: String) -> bool:
	for item in items:
		if item.get("id") == item_id and item.get("quantity", 1) > 0:
			return true
	return false


## Uses the item in a slot by index: applies its use_action (e.g. "heal"),
## emits item_used, and consumes one unit.
func use_item(index: int) -> void:
	if index < 0 or index >= items.size():
		return
	var item = items[index]
	var use_action = item.get("use_action", "")
	if use_action == "heal":
		var heal_amount = item.get("value", 10)
		if GameManager.player and GameManager.player.has_method("heal"):
			GameManager.player.heal(heal_amount)
	item_used.emit(item)
	remove_item(item.get("id"), 1)


## Removes every item.
func clear():
	items.clear()
	inventory_changed.emit()


## Total quantity held of an item id across stacks.
func get_item_count(item_id: String) -> int:
	var count = 0
	for item in items:
		if item.get("id") == item_id:
			count += item.get("quantity", 1)
	return count
