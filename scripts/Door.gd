class_name Door
extends Interactable

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var locked: bool = true
var open: bool = false

func can_interact(player: Player) -> bool:
	return locked and player.has_item("keycard")
	
func interact(player: Player) -> void:
	if not can_interact(player):
		return
		
	if open:
		open = false
		animation_player.play("close")
	else:
		open = true
		animation_player.play("open")
	
func get_prompt(player: Player) -> String:
	if not can_interact(player):
		return "Keycard required"
		
	if open:
		return "[E] Close"
		
	return "[E] Open"
