extends Area2D
class_name Mineral

# Local lifecycle hook only (e.g. for attaching a particle effect directly to
# Mineral later). Scoring is driven entirely by Ship.mineral_collected, which
# Ship._on_area_entered emits itself after reading this node's `value` — this
# signal is not meant to duplicate that path.
signal collected(value: int)

@export var value: int = 10
@export var fall_speed: float = 420.0
var drift_velocity := Vector2.ZERO

func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	position += drift_velocity * delta
	if position.y > get_viewport_rect().size.y + 80.0:
		queue_free()

func collect() -> void:
	collected.emit(value)
	queue_free()

func drop_from_ship(velocity: Vector2) -> void:
	drift_velocity = velocity
	fall_speed = 180.0
	collision_layer = 0
