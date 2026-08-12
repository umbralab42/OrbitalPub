extends Area2D
class_name Projectile

const SPEED := 1400.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	position.y -= SPEED * delta
	if position.y < -60.0:
		queue_free()

func _on_area_entered(area: Node2D) -> void:
	if area.is_in_group("asteroid"):
		area.queue_free()
		queue_free()
