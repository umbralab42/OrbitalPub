extends CanvasLayer
class_name Hud

signal pause_requested
signal resume_requested
signal music_toggled(enabled: bool)
signal sounds_toggled(enabled: bool)
signal track_selected(index: int)
signal menu_requested(opened: bool)

const MIN_TOUCH_SIZE := Vector2(108, 108)

@onready var score_label: Label = %ScoreLabel
@onready var high_score_label: Label = %HighScoreLabel
@onready var speed_label: Label = %SpeedLabel
@onready var event_label: Label = %EventLabel
@onready var pause_button: Button = %PauseButton
@onready var menu_button: Button = %MenuButton
@onready var resume_overlay: Control = %ResumeOverlay
@onready var resume_button: Button = %ResumeButton
@onready var new_record_label: Label = %NewRecordLabel
@onready var menu_panel: Control = %MenuPanel
@onready var music_check: Button = %MusicCheck
@onready var sounds_check: Button = %SoundsCheck
@onready var track_select: OptionButton = %TrackSelect
@onready var exit_button: Button = %ExitButton
@onready var close_menu_button: Button = %CloseMenuButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_button.custom_minimum_size = MIN_TOUCH_SIZE
	menu_button.custom_minimum_size = MIN_TOUCH_SIZE
	resume_overlay.visible = false
	menu_panel.visible = false
	event_label.visible = false
	pause_button.pressed.connect(func() -> void: pause_requested.emit())
	resume_button.pressed.connect(func() -> void: resume_requested.emit())
	menu_button.pressed.connect(_toggle_menu)
	music_check.toggled.connect(_on_music_toggled)
	sounds_check.toggled.connect(_on_sounds_toggled)
	track_select.item_selected.connect(func(index: int) -> void: track_selected.emit(index))
	exit_button.pressed.connect(func() -> void: get_tree().quit())
	close_menu_button.pressed.connect(_toggle_menu)
	GameState.score_changed.connect(_on_score_changed)
	_on_score_changed(GameState.score, GameState.high_score)

func _on_score_changed(score: int, high_score: int) -> void:
	score_label.text = "Рахунок: %d" % score
	high_score_label.text = "Рекорд: %d" % high_score
	speed_label.text = "Швидкість: x%.2f" % GameState.speed_multiplier_for_score(score)

func show_event(message: String) -> void:
	event_label.text = message
	event_label.modulate.a = 1.0
	event_label.visible = true
	var tween := create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(event_label, "modulate:a", 0.0, 0.35)
	tween.tween_callback(func() -> void: event_label.visible = false)

func show_paused(is_new_record: bool) -> void:
	resume_overlay.visible = true
	new_record_label.visible = is_new_record

func hide_paused() -> void: resume_overlay.visible = false

func _toggle_menu() -> void:
	menu_panel.visible = not menu_panel.visible
	menu_requested.emit(menu_panel.visible)

func _on_music_toggled(enabled: bool) -> void:
	music_check.text = "♫  МУЗИКА: %s" % ("УВІМК." if enabled else "ВИМК.")
	music_toggled.emit(enabled)

func _on_sounds_toggled(enabled: bool) -> void:
	sounds_check.text = "🔊  ЗВУКИ: %s" % ("УВІМК." if enabled else "ВИМК.")
	sounds_toggled.emit(enabled)
