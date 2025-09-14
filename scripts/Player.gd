class_name Player
extends CharacterBody3D

@onready var head_yaw: Node3D   = $HeadYaw
@onready var head_pitch: Node3D = $HeadYaw/HeadPitch
@onready var cam: Camera3D      = $HeadYaw/HeadPitch/Camera3D
@onready var crawl_sfx          = $HeadYaw/HeadPitch/AudioStreamPlayer3D
@onready var glowstick: OmniLight3D = $HeadYaw/HeadPitch/Glowstick
@onready var crawl_movement_controller: CrawlMovementController = $CrawlMovementController
@onready var walk_movement_controller: WalkMovementController = $WalkMovementController
@onready var interactor_ray: InteractorRay = $HeadYaw/HeadPitch/Camera3D/InteractorRay

var is_in_vent: bool = false
var is_interactor_working: bool = false
var input_locked: bool = false

@export var inventory: Dictionary = {}

var active_controller: MovementController

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	active_controller = walk_movement_controller
	active_controller.enter()

func _unhandled_input(event):
	if input_locked:
		return
		
	interactor_ray.handle_input(event)
			
	if event.is_action_pressed("toggle_glowstick"):
		toggle_glowstick()
		
	active_controller.handle_input(event)

func _physics_process(delta):
	if input_locked:
		return
		
	active_controller.update_movement(delta)
	interactor_ray.update(delta)
	
func _switch_to(ctrl: MovementController):
	if active_controller != ctrl:
		active_controller.exit()
		active_controller = ctrl
		active_controller.enter()
		
func switch_movement():
	if active_controller == walk_movement_controller:
		_switch_to(crawl_movement_controller)
		is_in_vent = true
	else:
		_switch_to(walk_movement_controller)
		is_in_vent = false
		
func lock_input(lock_input: bool):
	input_locked = lock_input
		
func has_item(id: String) -> bool:
	return inventory.has(id)

func add_item(id: String) -> void:
	inventory[id] = true

func remove_item(id: String) -> void:
	inventory.erase(id)
	
func toggle_glowstick():
	if has_item("glowstick"):
		glowstick.visible = !glowstick.visible
