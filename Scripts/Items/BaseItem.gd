## Item definition resource (class ItemData). Create .tres files from it to add items.
extends Resource

class_name ItemData

@export var id: String = ""
@export var name: String = "Item"
@export var description: String = ""
@export var icon: Texture2D
@export var stackable: bool = false
@export var quantity: int = 1
@export var item_type: String = "consumable"
## Action applied by InventoryManager.use_item(), e.g. "heal".
@export var use_action: String = ""
@export var value: int = 10
@export var rarity: String = "common"


## Converts the resource into the Dictionary format the inventory stores.
func create_pickup_data() -> Dictionary:
	return {
		"id": id,
		"name": name,
		"description": description,
		"stackable": stackable,
		"quantity": quantity,
		"item_type": item_type,
		"use_action": use_action,
		"value": value,
		"rarity": rarity
	}
