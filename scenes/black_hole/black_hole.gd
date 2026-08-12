extends Area2D
class_name BlackHole

@export var fall_speed := 190.0

func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	rotation -= 0.6 * delta
	if position.y > get_viewport_rect().size.y + 180.0:
		queue_free()
