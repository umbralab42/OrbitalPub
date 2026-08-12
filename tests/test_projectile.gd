extends SceneTree

var failures := 0

func _initialize() -> void:
	_test_destroys_asteroid_on_contact()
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

func _test_destroys_asteroid_on_contact() -> void:
	var projectile = load("res://scenes/projectile/projectile.tscn").instantiate()
	var asteroid = load("res://scenes/asteroid/asteroid.tscn").instantiate()
	get_root().add_child(projectile)
	get_root().add_child(asteroid)
	projectile._on_area_entered(asteroid)
	_assert_true(asteroid.is_queued_for_deletion(), "Projectile destroys the asteroid it touches")
	_assert_true(projectile.is_queued_for_deletion(), "Projectile destroys itself after hitting an asteroid")
