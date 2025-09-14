class_name CrawlMovementController
extends MovementController

# --- Look limits ---
const MAX_YAW_DEG      := 50.0     # normal forward peek
const MIN_PITCH_DEG    := -10.0
const MAX_PITCH_DEG    :=  15.0
const LOOKBACK_CENTER  := 120.0    # approx over-shoulder angle
const LOOKBACK_RANGE   := 30.0     # allowed range around center (e.g. 70..130)
var   mouse_sens       := 0.08
var   lookback_sensmul := 0.6      # slower look while peeking back

# --- Reverse steering / turn limits ---
var forward_yaw_ref := 0.0
var reverse_yaw_ref := 0.0
@export var steer_speed_deg := 75.0
@export var forward_turn_window_deg := 55.0
@export var reverse_turn_window_deg := 70.0
@export var reverse_back_speed_scale := 0.75

# --- Pull movement ---
var is_pulling := false
var pull_dir := Vector3.ZERO
@export var pull_distance := 0.5          # same as your step_distance
@export var pull_duration := 0.30         # seconds for one pull (tweak feel)
var pulled_so_far := 0.0                  # meters accumulated this pull

# --- Crawl rules ---
var last_side: String = ""                # "L" or "R"
@export var step_cooldown_time := 0.2    # seconds between pulls (tweak 1–2 sec for pace)

# --- Wobble/lean ---
@export var wobble_roll_deg := 3.5
@export var wobble_yaw_deg  := 2.0
@export var wobble_duration := 0.5

@onready var step_cd: Timer = $"../StepCooldownTimer"

# --- Look-back state ---
var is_looking_back := false       # holding the look-back key?
var lookback_side   := 1           # +1 = right shoulder, -1 = left shoulder

func handle_input(event):
	# toggle/look-back
	if event.is_action_pressed("look_back"):
		_enter_lookback()
	elif event.is_action_released("look_back"):
		_exit_lookback()

	# mouse look
	if event is InputEventMouseMotion:
		_apply_look(event.relative)

	# crawl steps (A/D)
	if event.is_action_pressed("crawl_left"):
		_attempt_pull("L")
	elif event.is_action_pressed("crawl_right"):
		_attempt_pull("R")
	
func update_movement(delta):
	var axis_x := Input.get_action_strength("look_right") - Input.get_action_strength("look_left")
	var axis_y := Input.get_action_strength("look_down") - Input.get_action_strength("look_up")

	if abs(axis_x) > 0.01 or abs(axis_y) > 0.01:
		# scale stick motion into something like mouse delta
		# (tweak multiplier so stick look feels natural)
		var stick_sens := 60.0
		_apply_look(Vector2(axis_x, axis_y) * stick_sens)
	
	# steering always works; window differs by mode
	_apply_steer(delta)

	if is_pulling:
		var dist := (pull_distance * reverse_back_speed_scale) if is_looking_back else pull_distance
		var speed: float = dist / pull_duration
		var step:  float = speed * delta

		# OPTION A: slide-friendly pulls (recommended)
		player.velocity = pull_dir * speed
		player.move_and_slide()
		pulled_so_far += step
		if pulled_so_far + 0.0001 >= dist:
			is_pulling = false

		# OPTION B: your original collide step (comment A if you keep this)
		# var to_move: Vector3 = pull_dir * step
		# var hit := player.move_and_collide(to_move)
		# if hit: is_pulling = false
		# else:
		#     pulled_so_far += step
		#     if pulled_so_far + 0.0001 >= dist: is_pulling = false
	else:
		player.velocity = Vector3.ZERO
		player.move_and_slide()
		
func _enter_lookback():
	is_looking_back = true
	reverse_yaw_ref = player.rotation.y   # anchor for reverse steering clamp
	lookback_side = 1 if (head_yaw.rotation_degrees.y >= 0.0) else -1
	var target := lookback_side * LOOKBACK_CENTER
	var tw = get_tree().create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(head_yaw, "rotation_degrees:y", target, 0.12)

func _exit_lookback():
	is_looking_back = false
	forward_yaw_ref = player.rotation.y
	# return view toward forward (0° yaw on head)
	var tw = get_tree().create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(head_yaw, "rotation_degrees:y", 0.0, 0.12)
	
func _apply_look(rel: Vector2):
	var sens := mouse_sens * lookback_sensmul if is_looking_back else mouse_sens

	var yaw   := head_yaw.rotation_degrees.y - rel.x * sens
	var pitch := head_pitch.rotation_degrees.x - rel.y * sens

	if is_looking_back:
		# clamp around the chosen shoulder window (e.g., 70..130 or -130..-70)
		var lo := lookback_side * (LOOKBACK_CENTER - LOOKBACK_RANGE)
		var hi := lookback_side * (LOOKBACK_CENTER + LOOKBACK_RANGE)
		# ensure lo <= hi for clamp()
		if lo > hi: var t = lo; lo = hi; hi = t
		yaw = clamp(yaw, lo, hi)
	else:
		yaw = clamp(yaw, -MAX_YAW_DEG, MAX_YAW_DEG)

	pitch = clamp(pitch, MIN_PITCH_DEG, MAX_PITCH_DEG)

	head_yaw.rotation_degrees.y = yaw
	head_pitch.rotation_degrees.x = pitch
	
func _apply_steer(delta: float) -> void:
	var steer := Input.get_action_strength("steer_left") - Input.get_action_strength("steer_right")
	if abs(steer) <= 0.001:
		return

	var yaw := player.rotation.y
	var step := deg_to_rad(steer_speed_deg) * steer * delta

	var ref   := reverse_yaw_ref if is_looking_back else forward_yaw_ref
	var limit := deg_to_rad(reverse_turn_window_deg if is_looking_back else forward_turn_window_deg)

	var desired := yaw + step
	var rel := wrapf(desired - ref, -PI, PI)
	rel = clamp(rel, -limit, limit)
	player.rotation.y = ref + rel
	
func _attempt_pull(side: String):
	if is_pulling: return  # don't allow a new step while pulling

	var valid_alt = (last_side == "" or last_side != side)
	if valid_alt and step_cd.is_stopped():
		_start_pull(side)
		last_side = side
		step_cd.start(step_cooldown_time)
		
func _start_pull(side: String):
	if is_pulling: return

	# no body alignment to head anymore (steer with Q/E instead)

	# Pull direction:
	# - normal: forward along body (-Z)
	# - look-back: reverse along body (+Z)
	pull_dir = (player.global_transform.basis.z 
		if is_looking_back
		else -player.global_transform.basis.z).normalized()
		
	if not is_looking_back:
		forward_yaw_ref = player.rotation.y

	is_pulling    = true
	pulled_so_far = 0.0

	# wobble + tiny head yaw nudge only in normal view
	var roll_target_deg: float
	var yaw_push_deg: float
	if side == "L":
		roll_target_deg = -wobble_roll_deg
		yaw_push_deg    =  wobble_yaw_deg
	else:
		roll_target_deg =  wobble_roll_deg
		yaw_push_deg    = -wobble_yaw_deg

	if not is_looking_back:
		var y = head_yaw.rotation_degrees.y
		head_yaw.rotation_degrees.y = clamp(y + yaw_push_deg, -MAX_YAW_DEG, MAX_YAW_DEG)

	var tw2 = get_tree().create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw2.tween_property(cam, "rotation:z", deg_to_rad(roll_target_deg), wobble_duration * 0.5)
	tw2.tween_property(cam, "rotation:z", 0.0, wobble_duration * 0.5)
