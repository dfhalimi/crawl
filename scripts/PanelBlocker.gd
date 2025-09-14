class_name PanelBlocker
extends Interactable

@export var screws_total := 4
@export var seconds_per_screw := 1.25
@onready var blocker: StaticBody3D = $Blocker

var screws_done := 0
var screw_time := 0.0
var is_open := false

func can_interact(player) -> bool:
	return not is_open and player.has_item("screwdriver")

func get_prompt(player) -> String:
	if is_open: 
		return ""
	elif not can_interact(player):
		return "Screwdriver required"
		
	return "Unscrew panel (%d/%d)" % [screws_done, screws_total]

func get_progress() -> float:
	if is_open: return 1.0
	var base := float(screws_done) / float(screws_total)
	var partial: Variant = clamp(screw_time / seconds_per_screw, 0.0, 1.0) / float(screws_total)
	return base + partial
	
func is_progressable() -> bool:
	return true

func step_work(player, dt: float) -> bool:
	if is_open: return true

	screw_time += dt
	var progressed := false
	while screw_time >= seconds_per_screw and not is_open:
		screw_time -= seconds_per_screw
		screws_done += 1
		progressed = true
		_play_screw_sfx()

		if screws_done >= screws_total:
			_open_panel()

	# return true when fully done
	return is_open

func _open_panel() -> void:
	is_open = true
	blocker.collision_layer = 0
	blocker.collision_mask = 0
	blocker.visible = false
	_play_open_sfx()

func _play_screw_sfx(): pass
func _play_open_sfx(): pass
