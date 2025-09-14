class_name WalkMovementController
extends MovementController

@export var mouse_sensitivity := 0.002
@export var move_speed := 5.0
@export var jump_velocity := 4.0

@export_group("Headbob")
@export var headbob_frequency: float = 2.0
@export var headbob_amplitude: float = 0.04
var headbob_time: float = 0.0

@export_group("Footsteps")
@export_subgroup("Grass")
@export var grass_sounds: Array[AudioStream] = []
@export_subgroup("Wood")
@export var wood_sounds: Array[AudioStream] = []

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var y_velocity : float = 0.0

var footstep_can_play: bool = true
var footstep_landed

func handle_input(event):
	if event is InputEventMouseMotion:
		_apply_look(event.relative)
		
func update_movement(delta):
	var axis_x := Input.get_action_strength("look_right") - Input.get_action_strength("look_left")
	var axis_y := Input.get_action_strength("look_down") - Input.get_action_strength("look_up")

	if abs(axis_x) > 0.01 or abs(axis_y) > 0.01:
		# scale stick motion into something like mouse delta
		# (tweak multiplier so stick look feels natural)
		var stick_sens := 60.0
		_apply_look(Vector2(axis_x, axis_y) * stick_sens)
	
	var direction: Vector3 = Vector3.ZERO

	if Input.is_action_pressed("move_forward"):
		direction -= player.transform.basis.z
	if Input.is_action_pressed("move_back"):
		direction += player.transform.basis.z
	if Input.is_action_pressed("move_left"):
		direction -= player.transform.basis.x
	if Input.is_action_pressed("move_right"):
		direction += player.transform.basis.x

	direction = direction.normalized()
	player.velocity.x = direction.x * move_speed
	player.velocity.z = direction.z * move_speed

	if not player.is_on_floor():
		y_velocity -= gravity * delta
	else:
		if Input.is_action_just_pressed("jump"):
			y_velocity = jump_velocity
		else:
			y_velocity = 0

	player.velocity.y = y_velocity
	player.move_and_slide()
	
	var speed_len := player.velocity.length()
	headbob_time += delta * speed_len * float(player.is_on_floor())
	
	var bob := _headbob_offset()
	cam.position = base_cam_local + bob

	if (not footstep_landed and player.is_on_floor()) or (footstep_landed and not player.is_on_floor()):
		_play_footstep_sound()
	footstep_landed = player.is_on_floor()

func _headbob_offset() -> Vector3:
	var off := Vector3.ZERO
	off.y = sin(headbob_time * headbob_frequency) * headbob_amplitude
	off.x = cos(headbob_time * headbob_frequency / 2.0) * headbob_amplitude

	# Example threshold trigger—kept from your code if you like it:
	var footstep_threshold = -headbob_amplitude + 0.002
	if off.y > footstep_threshold:
		footstep_can_play = true
	elif off.y < footstep_threshold and footstep_can_play:
		footstep_can_play = false
		_play_footstep_sound()

	return off
	
func _apply_look(rel: Vector2):
	player.rotate_y(deg_to_rad(-rel.x * 0.05))
	head_pitch.rotate_x(deg_to_rad(-rel.y * 0.05))
	head_pitch.rotation.x = clamp(head_pitch.rotation.x, deg_to_rad(-80), deg_to_rad(90))
	
func _play_footstep_sound():
	pass
	#if floor_ray.is_colliding():
	#	var ground = floor_ray.get_collider()
	#	var sound: AudioStream = null
#
#		if ground.is_in_group("wood"):
#			sound = wood_sounds.pick_random()
#		elif ground.is_in_group("grass"):
#			sound = grass_sounds.pick_random()
#
#		if sound:
#			foot_step_audio.stream = sound
#			foot_step_audio.play()
