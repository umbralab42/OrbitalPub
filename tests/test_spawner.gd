extends SceneTree

var failures := 0

func _initialize() -> void:
	var SpawnerScript = load("res://scenes/spawner/spawner.gd")
	_test_pick_spawn_x_stays_within_margins(SpawnerScript)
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

func _test_pick_spawn_x_stays_within_margins(SpawnerScript) -> void:
	var all_within_bounds := true
	for i in range(50):
		var x: float = SpawnerScript.pick_spawn_x(1080.0, 60.0)
		if x < 60.0 or x > 1020.0:
			all_within_bounds = false
			break
	_assert_true(all_within_bounds, "pick_spawn_x always stays within [margin, width - margin] across 50 samples")
