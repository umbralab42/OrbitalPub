extends SceneTree

var failures := 0

func _initialize() -> void:
	var mineral_probe = load("res://scenes/mineral/mineral.gd").new()
	var mineral_value: int = mineral_probe.value
	mineral_probe.free()
	var asteroid_penalty: int = load("res://scenes/main.gd").ASTEROID_PENALTY
	var gs = load("res://autoload/game_state.gd").new()
	gs.add_score(mineral_value)  # mineral value, matches Mineral.value default
	_assert_true(gs.score == mineral_value, "collecting one default mineral adds its value in points")
	gs.add_score(asteroid_penalty)  # ASTEROID_PENALTY from main.gd
	_assert_true(gs.score == mineral_value + asteroid_penalty, "an asteroid hit subtracts the penalty (Main.ASTEROID_PENALTY)")
	gs.add_score(-100)
	_assert_true(gs.score == 0, "repeated asteroid hits never drop the score below zero")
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
