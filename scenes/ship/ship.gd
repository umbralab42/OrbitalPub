extends Area2D
class_name Ship

signal mineral_collected(value: int)
signal asteroid_hit
signal planet_hit
signal black_hole_hit

const MAX_SPEED := 900.0
const KNOCKBACK_SPEED := 700.0
const KNOCKBACK_FRICTION := 2800.0

var target_position: Vector2
var _dragging := false
var _knockback_velocity := Vector2.ZERO
var _spinning_time_left := 0.0
var _damage_time_left := 0.0
@onready var visual: Sprite2D = $Visual

static func clamp_to_bounds(pos: Vector2, viewport_size: Vector2) -> Vector2:
	return pos.clamp(Vector2.ZERO, viewport_size)

static func knockback_direction(ship_pos: Vector2, hazard_pos: Vector2) -> Vector2:
	var direction := ship_pos - hazard_pos
	return Vector2.UP if direction.length() < 0.001 else direction.normalized()

func _ready() -> void:
	target_position = position
	area_entered.connect(_on_area_entered)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.index == 0:
		_dragging = event.pressed
		if _dragging: target_position = event.position
	elif event is InputEventScreenDrag and event.index == 0 and _dragging:
		target_position = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if _dragging: target_position = event.position
	elif event is InputEventMouseMotion and _dragging:
		target_position = event.position

func _physics_process(delta: float) -> void:
	target_position = clamp_to_bounds(target_position, get_viewport_rect().size)
	var speed_factor := 0.38 if _damage_time_left > 0.0 else 1.0
	position = position.move_toward(target_position, MAX_SPEED * speed_factor * GameState.speed_multiplier() * delta)
	if _knockback_velocity.length() > 1.0:
		position += _knockback_velocity * delta
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, KNOCKBACK_FRICTION * delta)
	if _spinning_time_left > 0.0:
		_spinning_time_left -= delta
		rotation += 14.0 * delta
	elif abs(rotation) > 0.01:
		rotation = lerp_angle(rotation, 0.0, min(delta * 7.0, 1.0))
	if _damage_time_left > 0.0:
		_damage_time_left -= delta
		visual.position = Vector2(randf_range(-14.0, 14.0), randf_range(-10.0, 10.0))
	else:
		visual.position = Vector2.ZERO

func apply_knockback(direction: Vector2) -> void:
	_knockback_velocity = direction.normalized() * KNOCKBACK_SPEED

func start_black_hole_spin() -> void:
	_spinning_time_left = 1.25

func apply_planet_damage() -> void:
	_damage_time_left = 3.0

func _on_area_entered(area: Node2D) -> void:
	if area.is_in_group("mineral"):
		mineral_collected.emit(area.value)
		area.collect()
	elif area.is_in_group("asteroid"):
		var direction := knockback_direction(position, area.position)
		apply_knockback(direction)
		area.register_hit(direction)
		asteroid_hit.emit()
	elif area.is_in_group("planet"):
		apply_knockback(knockback_direction(position, area.position))
		planet_hit.emit()
		area.queue_free()
	elif area.is_in_group("black_hole"):
		black_hole_hit.emit()
		area.queue_free()
