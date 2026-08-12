extends SceneTree

var failures := 0

func _initialize() -> void:
	var asteroid = load("res://scenes/asteroid/asteroid.tscn").instantiate()
	_assert_true(asteroid.is_in_group("asteroid"), "Asteroid instance is in the 'asteroid' group")
	get_root().add_child(asteroid)
	var was_hit := [false]  # array wrapper: see the note in test_mineral.gd — a plain `var` assigned
	                         # inside a lambda does not propagate back to the outer scope in GDScript.
	asteroid.hit.connect(func(): was_hit[0] = true)
	asteroid.register_hit(Vector2(1, 0))
	_assert_true(was_hit[0], "register_hit emits the hit signal")
	_test_recoil_direction_default_away_from_ship()
	_test_recoil_direction_toward_pull_source()
	if failures == 0:
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("%d TEST(S) FAILED" % failures)
		quit(1)

func _assert_true(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		print("FAIL: %s" % label)
	else:
		print("PASS: %s" % label)

func _test_recoil_direction_default_away_from_ship() -> void:
	var AsteroidScript = load("res://scenes/asteroid/asteroid.gd")
	var direction: Vector2 = AsteroidScript.recoil_direction(Vector2(1, 0), Vector2(100, 100), Vector2.ZERO, false)
	_assert_true(direction.is_equal_approx(Vector2(-1, 0)), "recoil_direction without a pull source recoils opposite the ship's knockback direction")

func _test_recoil_direction_toward_pull_source() -> void:
	var AsteroidScript = load("res://scenes/asteroid/asteroid.gd")
	var direction: Vector2 = AsteroidScript.recoil_direction(Vector2(1, 0), Vector2(100, 100), Vector2(200, 100), true)
	_assert_true(direction.is_equal_approx(Vector2(1, 0)), "recoil_direction with a pull source recoils toward the source instead of away from the ship")
