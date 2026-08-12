extends Node2D

const TRACKS := [preload("res://assets/audio/music/delosound-space-ambient-351305.mp3"), preload("res://assets/audio/music/freemusicforvideo-space-ambient-446647.mp3"), preload("res://assets/audio/music/leberch-space-ambient-509783.mp3"), preload("res://assets/audio/music/sigmamusicart-space-ambient-background-music-462074.mp3"), preload("res://assets/audio/music/solarflex-space-571722.mp3"), preload("res://assets/audio/music/solarflex-space-ambient-569588.mp3")]
const BACKGROUNDS := [preload("res://assets/orbital/backgrounds/level-01-cyan-starfield-v1.png"), preload("res://assets/orbital/backgrounds/level-02-violet-starfield-v1.png"), preload("res://assets/orbital/backgrounds/level-03-teal-starfield-v1.png"), preload("res://assets/orbital/backgrounds/level-04-ember-starfield-v1.png"), preload("res://assets/orbital/backgrounds/level-05-aurora-starfield-v1.png"), preload("res://assets/orbital/backgrounds/orbital-mobile-starfield-v1.png")]
const MINERAL_SCENE := preload("res://scenes/mineral/mineral.tscn")

@onready var ship: Ship = $Ship
@onready var hud: Hud = $Hud
@onready var music_player: AudioStreamPlayer = $MusicPlayer
@onready var collect_sfx: AudioStreamPlayer = $CollectSfx
@onready var impact_sfx: AudioStreamPlayer = $ImpactSfx
@onready var black_hole_sfx: AudioStreamPlayer = $BlackHoleSfx
@onready var background_art: Sprite2D = $BackgroundArt
@onready var flash: ColorRect = $Flash
var _is_paused := false
var _music_tween: Tween
var _track_index := 0

func _ready() -> void:
	ship.mineral_collected.connect(_on_mineral_collected)
	ship.asteroid_hit.connect(_on_asteroid_hit)
	ship.planet_hit.connect(_on_planet_hit)
	ship.black_hole_hit.connect(_on_black_hole_hit)
	hud.pause_requested.connect(_pause_game)
	hud.resume_requested.connect(_resume_game)
	hud.music_toggled.connect(_set_music_enabled)
	hud.sounds_toggled.connect(_set_sounds_enabled)
	hud.track_selected.connect(_play_track)
	hud.menu_requested.connect(_set_menu_paused)
	music_player.finished.connect(_next_track)
	flash.modulate.a = 0.0
	collect_sfx.stream = _make_sfx(900.0, 1320.0, 0.12)
	impact_sfx.stream = _make_sfx(170.0, 75.0, 0.30)
	black_hole_sfx.stream = _make_sfx(800.0, 45.0, 0.70)
	_fit_background()
	_play_track(0)

func _notification(what: int) -> void:
	if is_node_ready() and (what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT): _pause_game()

func _fit_background() -> void:
	var viewport_size := get_viewport_rect().size
	var texture_size := background_art.texture.get_size()
	var cover_scale: float = maxf(viewport_size.x / texture_size.x, viewport_size.y / texture_size.y)
	background_art.position = viewport_size * 0.5
	background_art.scale = Vector2.ONE * cover_scale


func _on_mineral_collected(value: int) -> void:
	GameState.add_score(value)
	collect_sfx.play()

func _on_asteroid_hit() -> void:
	var lost := GameState.lose_minerals(0.20)
	impact_sfx.play()
	hud.show_event("-%d БАЛІВ" % lost)

func _on_planet_hit() -> void:
	var lost := GameState.lose_minerals(0.70)
	ship.apply_planet_damage()
	_drop_crystals(lost)
	impact_sfx.play()
	hud.show_event("-%d БАЛІВ" % lost)
	_flash(Color(1.0, 0.3, 0.08, 1.0))

func _on_black_hole_hit() -> void:
	var lost := GameState.lose_minerals(1.0)
	ship.start_black_hole_spin()
	black_hole_sfx.play()
	hud.show_event("-%d БАЛІВ" % lost)
	_flash(Color(0.85, 0.95, 1.0, 1.0))

func _next_track() -> void: _play_track((_track_index + 1) % TRACKS.size())

func _play_track(index: int) -> void:
	_track_index = index
	music_player.stream = TRACKS[index]
	background_art.texture = BACKGROUNDS[index]
	_fit_background()
	music_player.volume_db = -10.0
	music_player.play()

func _flash(color: Color) -> void:
	flash.color = color
	flash.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 0.92, 0.08)
	tween.tween_property(flash, "modulate:a", 0.0, 0.5)

func _drop_crystals(lost: int) -> void:
	var count := clampi(lost / 10, 3, 9)
	for i in count:
		var crystal := MINERAL_SCENE.instantiate()
		crystal.position = ship.position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
		crystal.drop_from_ship(Vector2(randf_range(-260, 260), randf_range(100, 430)))
		add_child(crystal)

func _set_music_enabled(enabled: bool) -> void: music_player.volume_db = -10.0 if enabled else -80.0

func _set_sounds_enabled(enabled: bool) -> void:
	var volume := 0.0 if enabled else -80.0
	collect_sfx.volume_db = volume
	impact_sfx.volume_db = volume
	black_hole_sfx.volume_db = volume

func _set_menu_paused(opened: bool) -> void:
	get_tree().paused = opened

func _make_sfx(start_hz: float, end_hz: float, seconds: float) -> AudioStreamWAV:
	var sample_rate := 22050
	var sample_count := int(sample_rate * seconds)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in sample_count:
		var progress := float(i) / sample_count
		var sample := int(sin(TAU * lerpf(start_hz, end_hz, progress) * float(i) / sample_rate) * sin(progress * PI) * 15000.0)
		data.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _pause_game() -> void:
	if _is_paused: return
	_is_paused = true
	get_tree().paused = true
	hud.show_paused(GameState.score == GameState.high_score and GameState.score > 0)

func _resume_game() -> void:
	if not _is_paused: return
	_is_paused = false
	get_tree().paused = false
	hud.hide_paused()
