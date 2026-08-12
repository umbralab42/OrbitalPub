extends Area2D
class_name Planet

@export var fall_speed := 150.0

func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	rotation += 0.08 * delta
	if position.y > get_viewport_rect().size.y + 220.0:
		queue_free()
