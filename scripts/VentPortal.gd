class_name VentPortal
extends Interactable

@onready var entry: Marker3D = $EntrySocket
@onready var exit:  Marker3D = $ExitSocket

func get_prompt(player: Player) -> String:
	return "[E] Exit vent" if player.is_in_vent else "[E] Enter vent"

func can_interact(player: Player) -> bool:
	# Optional: check facing angle / distance so you must be “lined up”
	return true
	
	#var cam: Vector3 = player.cam.global_transform.basis
	#var fwd := -cam.z
	#var to_socket: Vector3 = (entry.global_transform.origin - player.global_transform.origin).normalized()
	#return fwd.dot(to_socket) > 0.4  # roughly facing the entry

func interact(player: Player) -> void:
	if player.is_in_vent:
		_snap_and_switch_to_walk(player, exit)
	else:
		_snap_and_switch_to_crawl(player, entry)

func _snap_and_switch_to_crawl(player: Player, socket: Marker3D) -> void:
	player.lock_input(true)
	# Align player to socket (pos + yaw)
	var tgt := socket.global_transform
	# keep only yaw
	var y_only: Vector3 = player.rotation
	y_only.y = tgt.basis.get_euler().y
	player.global_position = tgt.origin
	player.rotation = y_only
	await player.switch_movement()  # camera/collider tween on the Player
	player.lock_input(false)

func _snap_and_switch_to_walk(player, socket: Marker3D) -> void:
	player.lock_input(true)
	var tgt := socket.global_transform
	var y_only: Vector3 = player.rotation
	y_only.y = tgt.basis.get_euler().y
	player.global_position = tgt.origin
	player.rotation = y_only
	await player.switch_movement()
	player.lock_input(false)
