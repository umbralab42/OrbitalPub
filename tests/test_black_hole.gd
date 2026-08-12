extends SceneTree

var failures := 0

func _initialize() -> void:
	_test_black_hole_in_group()
	_test_consume_emits_fed_and_frees_both()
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

func _test_black_hole_in_group() -> void:
	var black_hole = load("res://scenes/black_hole/black_hole.tscn").instantiate()
	_assert_true(black_hole.is_in_group("black_hole"), "BlackHole instance is in the 'black_hole' group")
	black_hole.free()

func _test_consume_emits_fed_and_frees_both() -> void:
	var black_hole = load("res://scenes/black_hole/black_hole.tscn").instantiate()
	var asteroid = load("res://scenes/asteroid/asteroid.tscn").instantiate()
	get_root().add_child(black_hole)
	get_root().add_child(asteroid)
	var fed_fired := [false]
	black_hole.fed.connect(func(): fed_fired[0] = true)
	black_hole._consume(asteroid)
	_assert_true(fed_fired[0], "_consume emits the fed signal")
	_assert_true(asteroid.is_queued_for_deletion(), "_consume frees the consumed asteroid")
	_assert_true(black_hole.is_queued_for_deletion(), "_consume frees the black hole itself (one-shot)")
