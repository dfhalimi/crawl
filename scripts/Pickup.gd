class_name Pickup
extends Interactable

@export var item_id := "screwdriver"

func get_prompt(_player) -> String:
	return "Pick up %s" % item_id

func interact(player) -> void:
	player.add_item(item_id)
	queue_free()
