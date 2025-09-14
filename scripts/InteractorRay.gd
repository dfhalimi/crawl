class_name InteractorRay
extends RayCast3D

@onready var player: Player = $"../../../.."
@onready var ui: InteractionUI = $"../../../../UI/InteractionUI"

var target: Interactable = null
var target_node = null

func update(delta):
	force_raycast_update()
	target = null
	target_node = null
	if is_colliding():
		var hit := get_collider()
		# Walk up to find an Interactable on the node or its parent.
		var n: Node = hit
		while n and not (n is Interactable):
			n = n.get_parent()
		if n:
			target = n as Interactable
			target_node = hit
			
			if target.can_interact(player):
				_step_work(delta)
	_update_prompt()

func _update_prompt():
	if target:
		ui.show_prompt(target.get_prompt(player), target.get_progress())
	else:
		ui.hide_prompt()

func handle_input(event: InputEvent):
	if not target: return
	if event.is_action_pressed("interact"):
		if target.can_interact(player):
			if target.is_progressable():
				player.is_interactor_working = true  # simple flag on Player
			else:
				target.interact(player)
			
	if event.is_action_released("interact") and player.is_interactor_working:
		player.is_interactor_working = false

func _step_work(delta: float):
	if target and player.is_interactor_working:
		if target.step_work(player, delta):
			player.is_interactor_working = false
