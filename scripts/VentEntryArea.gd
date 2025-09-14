class_name VentEntryArea
extends Area3D

signal vent_entered
signal vent_exited

var player_in_area: Player

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		player_in_area = body
		print("Entered zone")

func _on_body_exited(body: Node3D) -> void:
	if body is Player:
		player_in_area = null
		print("Exited zone")
		
func _process(_delta):
	if player_in_area:
		if Input.is_action_just_pressed("interact"):
			if player_in_area.is_in_vent:
				vent_exited.emit()
			else:
				vent_entered.emit()
