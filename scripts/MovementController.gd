class_name MovementController
extends Node

var player: Player
var head_yaw: Node3D
var head_pitch: Node3D
var cam: Camera3D

var base_cam_local: Vector3 = Vector3.ZERO

@export var cam_pos: Node3D
@export var collision_shape: CollisionShape3D

func enter() -> void:
	# Cache Player and key nodes
	player     				 = get_parent() as Player
	head_yaw   				 = player.head_yaw
	head_pitch 				 = player.head_pitch
	cam        				 = player.cam
	cam.global_transform		 = cam_pos.global_transform
	collision_shape.disabled = false
	
	if cam_pos:
		var parent := cam.get_parent()
		base_cam_local = parent.to_local(cam_pos.global_transform.origin)
		cam.position = base_cam_local

func exit() -> void:
	collision_shape.disabled = true

func handle_input(_event: InputEvent) -> void:
	pass

func update_movement(_delta: float) -> void:
	pass
