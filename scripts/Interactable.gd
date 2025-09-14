class_name Interactable
extends Node

func can_interact(player) -> bool: return true
func get_prompt(player) -> String: return "Interact"
func interact(player) -> void: pass

# Optional for “work” interactions (hold to act; resumable)
func step_work(player, dt: float) -> bool: return true   # return true when done
func get_progress() -> float: return -1.0                # 0..1 (or -1 if N/A)
func is_progressable() -> bool: return false
