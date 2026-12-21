## Inventory panel: rebuilds one InventorySlot per item whenever the inventory changes.
## Pressing a slot uses that item.
extends Control

var inventory: InventoryManager
var slot_scene: PackedScene = preload("res://Scenes/UI/InventorySlot.tscn")

func _ready():
	inventory = InventoryManager
	if inventory:
		inventory.inventory_changed.connect(_refresh)
	_refresh()

func _refresh():
	for child in $GridContainer.get_children():
		child.queue_free()

	if not inventory:
		return

	for i in range(inventory.items.size()):
		var slot = slot_scene.instantiate()
		var item = inventory.items[i]
		slot.setup(item, i)
		slot.use_requested.connect(_on_use_item)
		$GridContainer.add_child(slot)

func _on_use_item(index: int):
	if inventory:
		inventory.use_item(index)
		_refresh()
