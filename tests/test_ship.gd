extends SceneTree

var failures := 0

func _initialize() -> void:
	var ShipScript = load("res://scenes/ship/ship.gd")
	_test_clamp_keeps_in_bounds_position(ShipScript)
	_test_clamp_pulls_back_out_of_bounds_position(ShipScript)
	_test_knockback_direction_points_away_from_hazard(ShipScript)
	_test_knockback_direction_has_fallback_when_overlapping(ShipScript)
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

func _test_clamp_keeps_in_bounds_position(ShipScript) -> void:
	var result: Vector2 = ShipScript.clamp_to_bounds(Vector2(500, 800), Vector2(1080, 1920))
	_assert_true(result.is_equal_approx(Vector2(500, 800)), "clamp_to_bounds leaves an in-bounds position unchanged")

func _test_clamp_pulls_back_out_of_bounds_position(ShipScript) -> void:
	var result: Vector2 = ShipScript.clamp_to_bounds(Vector2(-50, 3000), Vector2(1080, 1920))
	_assert_true(result.is_equal_approx(Vector2(0, 1920)), "clamp_to_bounds pulls an out-of-bounds position back to the edge")

func _test_knockback_direction_points_away_from_hazard(ShipScript) -> void:
	var direction: Vector2 = ShipScript.knockback_direction(Vector2(100, 100), Vector2(200, 100))
	_assert_true(direction.is_equal_approx(Vector2(-1, 0)), "knockback direction points from the hazard toward the ship")

func _test_knockback_direction_has_fallback_when_overlapping(ShipScript) -> void:
	var direction: Vector2 = ShipScript.knockback_direction(Vector2(50, 50), Vector2(50, 50))
	_assert_true(direction.is_equal_approx(Vector2.UP), "knockback direction falls back to UP when ship and hazard exactly overlap")
