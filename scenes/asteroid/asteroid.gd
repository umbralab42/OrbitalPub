extends Area2D
class_name Asteroid

signal hit

const RECOIL_SPEED := 400.0
const RECOIL_FRICTION := 1800.0

@export var fall_speed: float = 300.0
@export var rotation_speed: float = 1.2

var _knockback_velocity := Vector2.ZERO
var _pull_source: Node2D = null

# ship_knockback_direction is the direction the SHIP bounces in (away from
# this asteroid). With no black hole pulling, the asteroid recoils the
# opposite way — away from the ship, same as before this mechanic existed.
# Inside a black hole's pull field, the asteroid recoils toward the hole
# instead: this is what "push the asteroid into the hole" means mechanically.
static func recoil_direction(ship_knockback_direction: Vector2, asteroid_pos: Vector2, pull_source_pos: Vector2, has_pull_source: bool) -> Vector2:
	if has_pull_source:
		var to_source := pull_source_pos - asteroid_pos
		if to_source.length() > 0.001:
			return to_source.normalized()
	return -ship_knockback_direction.normalized()

func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	rotation += rotation_speed * delta
	if _knockback_velocity.length() > 1.0:
		position += _knockback_velocity * delta
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, RECOIL_FRICTION * delta)
	if position.y > get_viewport_rect().size.y + 120.0:
		queue_free()

func register_hit(knockback_direction: Vector2) -> void:
	hit.emit()
	var has_source := _pull_source != null and is_instance_valid(_pull_source)
	var source_pos: Vector2 = _pull_source.global_position if has_source else Vector2.ZERO
	var direction := recoil_direction(knockback_direction, global_position, source_pos, has_source)
	_knockback_velocity = direction * RECOIL_SPEED

func enter_pull_field(source: Node2D) -> void:
	_pull_source = source

func exit_pull_field(source: Node2D) -> void:
	if _pull_source == source:
		_pull_source = null
