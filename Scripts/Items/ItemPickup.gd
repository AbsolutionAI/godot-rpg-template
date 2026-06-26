extends Area2D

@export var item_data: ItemData
@onready var sprite: Sprite2D = $Sprite2D
@onready var pickup_sound: AudioStreamPlayer2D = $PickupSound

func _ready():
	if item_data:
		update_visual()
	body_entered.connect(_on_body_entered)

func update_visual():
	if item_data and item_data.icon:
		sprite.texture = item_data.icon

func _on_body_entered(body: Node):
	if body.is_in_group("player"):
		if InventoryManager.add_item(item_data.create_pickup_data()):
				pickup_sound.play()
				await pickup_sound.finished
				queue_free()
