extends Control

const DISPLAY_SECONDS := 2.4

func _ready() -> void:
	get_tree().create_timer(DISPLAY_SECONDS).timeout.connect(_open_title)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		_open_title()

func _open_title() -> void:
	if get_tree().current_scene == self:
		get_tree().change_scene_to_file("res://scenes/title/title.tscn")
