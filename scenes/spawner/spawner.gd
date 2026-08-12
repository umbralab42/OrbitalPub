extends Node2D
class_name Spawner

const MINERAL_SCENE := preload("res://scenes/mineral/mineral.tscn")
const ASTEROID_SCENE := preload("res://scenes/asteroid/asteroid.tscn")
const BLACK_HOLE_SCENE := preload("res://scenes/black_hole/black_hole.tscn")
const PLANET_SCENE := preload("res://scenes/planet/planet.tscn")

@export var mineral_interval_range := Vector2(0.4, 0.9)
@export var asteroid_interval_range := Vector2(2.8, 4.8)
@export var black_hole_interval_range := Vector2(34.0, 52.0)
@export var planet_interval_range := Vector2(10.0, 17.0)
@export var max_active_objects := 16
@export var spawn_margin := 60.0

var _mineral_timer: Timer
var _asteroid_timer: Timer
var _black_hole_timer: Timer
var _planet_timer: Timer

static func pick_spawn_x(viewport_width: float, margin: float) -> float:
	return randf_range(margin, viewport_width - margin)

func _ready() -> void:
	_mineral_timer = _make_timer(_spawn_mineral)
	_asteroid_timer = _make_timer(_spawn_asteroid)
	_black_hole_timer = _make_timer(_spawn_black_hole)
	_planet_timer = _make_timer(_spawn_planet)
	_schedule(_mineral_timer, mineral_interval_range)
	_schedule(_asteroid_timer, asteroid_interval_range)
	_schedule(_black_hole_timer, black_hole_interval_range)
	_schedule(_planet_timer, planet_interval_range)

func _make_timer(callback: Callable) -> Timer:
	var timer := Timer.new()
	timer.one_shot = true
	timer.timeout.connect(callback)
	add_child(timer)
	return timer

func _schedule(timer: Timer, interval_range: Vector2) -> void:
	timer.start(randf_range(interval_range.x, interval_range.y))

func _active_object_count() -> int:
	return get_tree().get_nodes_in_group("mineral").size() + get_tree().get_nodes_in_group("asteroid").size()

func _spawn_mineral() -> void:
	if _active_object_count() < max_active_objects:
		var mineral := MINERAL_SCENE.instantiate()
		mineral.position = Vector2(pick_spawn_x(get_viewport_rect().size.x, spawn_margin), -60.0)
		get_parent().add_child(mineral)
	_schedule(_mineral_timer, mineral_interval_range)

func _spawn_asteroid() -> void:
	if _active_object_count() < max_active_objects:
		var asteroid := ASTEROID_SCENE.instantiate()
		asteroid.position = Vector2(pick_spawn_x(get_viewport_rect().size.x, spawn_margin), -80.0)
		get_parent().add_child(asteroid)
	_schedule(_asteroid_timer, asteroid_interval_range)

func _spawn_black_hole() -> void:
	# Black holes are rare and never spawn while a planet is on screen.
	if get_tree().get_nodes_in_group("black_hole").is_empty() and get_tree().get_nodes_in_group("planet").is_empty():
		var black_hole := BLACK_HOLE_SCENE.instantiate()
		black_hole.position = Vector2(pick_spawn_x(get_viewport_rect().size.x, spawn_margin * 2.0), -140.0)
		get_parent().add_child(black_hole)
	_schedule(_black_hole_timer, black_hole_interval_range)

func _spawn_planet() -> void:
	# Planets occur more often, but never overlap the black-hole encounter.
	if _active_object_count() < max_active_objects and get_tree().get_nodes_in_group("planet").is_empty() and get_tree().get_nodes_in_group("black_hole").is_empty():
		var planet := PLANET_SCENE.instantiate()
		planet.position = Vector2(pick_spawn_x(get_viewport_rect().size.x, 160.0), -180.0)
		get_parent().add_child(planet)
	_schedule(_planet_timer, planet_interval_range)
