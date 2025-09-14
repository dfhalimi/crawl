class_name InteractionUI
extends Control

@onready var prompt_label: Label = $Prompt
@onready var progress_bar: ProgressBar = $ProgressBar

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	hide()
	progress_bar.hide()

func show_prompt(text: String, progress: float = -1.0) -> void:
	prompt_label.text = text
	show()
	if progress >= 0.0 and progress < 1.0:
		progress_bar.show()
		progress_bar.value = progress * 100.0
	else:
		progress_bar.hide()

func hide_prompt() -> void:
	hide()

func start_progress() -> void:
	progress_bar.value = 0
	progress_bar.show()

func update_progress(progress: float) -> void:
	if progress >= 0.0:
		progress_bar.value = progress * 100.0

func stop_progress(cancelled: bool = false) -> void:
	progress_bar.hide()
	# optionally: flash red if cancelled
