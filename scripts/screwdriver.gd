class_name Screwdriver
extends Area3D

var player_in: Node = null

func _ready():
	monitoring = true
	connect("body_entered", _on_body_entered)
	connect("body_exited", _on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_in = body

func _on_body_exited(body):
	if body == player_in:
		player_in = null

func _unhandled_input(event):
	if player_in and event.is_action_pressed("interact"):
		# give player the screwdriver
		if "give_screwdriver" in player_in:
			print("Screwdriver acquired.")
			player_in.give_screwdriver()
		else:
			player_in.has_screwdriver = true
		# (optional: play pickup sfx)
		queue_free()
