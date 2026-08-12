extends SceneTree

var failures := 0

func _initialize() -> void:
	_test_add_score_increases_score()
	_test_add_score_clamps_at_zero()
	_test_new_high_score_updates_on_record()
	_test_lower_score_after_reset_keeps_high_score()
	_test_save_and_load_round_trip()
	_test_speed_multiplier_starts_at_one()
	_test_speed_multiplier_increases_per_100_score()
	_test_speed_multiplier_caps_at_two()
	if failures == 0:
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("%d TEST(S) FAILED" % failures)
		quit(1)

func _assert_eq(actual, expected, label: String) -> void:
	if actual != expected:
		failures += 1
		print("FAIL: %s - expected %s, got %s" % [label, expected, actual])
	else:
		print("PASS: %s" % label)

func _fresh_state():
	return load("res://autoload/game_state.gd").new()

func _test_add_score_increases_score() -> void:
	var gs = _fresh_state()
	gs.add_score(10)
	_assert_eq(gs.score, 10, "add_score(10) sets score to 10")

func _test_add_score_clamps_at_zero() -> void:
	var gs = _fresh_state()
	gs.add_score(3)
	gs.add_score(-100)
	_assert_eq(gs.score, 0, "add_score never drops score below zero")

func _test_new_high_score_updates_on_record() -> void:
	var gs = _fresh_state()
	gs.add_score(50)
	_assert_eq(gs.high_score, 50, "first positive score becomes high score")

func _test_lower_score_after_reset_keeps_high_score() -> void:
	var gs = _fresh_state()
	gs.add_score(50)
	gs.reset_score()
	gs.add_score(10)
	_assert_eq(gs.high_score, 50, "high score is not overwritten by a lower session score")
	_assert_eq(gs.score, 10, "current score reflects the new session")

func _test_save_and_load_round_trip() -> void:
	var test_path := "user://test_save.cfg"
	var abs_path := ProjectSettings.globalize_path(test_path)
	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(abs_path)

	var writer = _fresh_state()
	writer.save_path = test_path
	writer.high_score = 77
	writer.save_progress()

	var reader = _fresh_state()
	reader.save_path = test_path
	reader.load_progress()

	_assert_eq(reader.high_score, 77, "load_progress restores saved high score")

	DirAccess.remove_absolute(abs_path)

func _test_speed_multiplier_starts_at_one() -> void:
	var GameStateScript = load("res://autoload/game_state.gd")
	_assert_eq(GameStateScript.speed_multiplier_for_score(0), 1.0, "score 0 gives multiplier x1.00")
	_assert_eq(GameStateScript.speed_multiplier_for_score(99), 1.0, "score just under 100 still gives multiplier x1.00")

func _test_speed_multiplier_increases_per_100_score() -> void:
	var GameStateScript = load("res://autoload/game_state.gd")
	_assert_eq(GameStateScript.speed_multiplier_for_score(100), 1.08, "score 100 gives multiplier x1.08")
	_assert_eq(GameStateScript.speed_multiplier_for_score(300), 1.24, "score 300 (3 levels) gives multiplier x1.24")

func _test_speed_multiplier_caps_at_two() -> void:
	var GameStateScript = load("res://autoload/game_state.gd")
	_assert_eq(GameStateScript.speed_multiplier_for_score(100000), 2.0, "very high score is capped at multiplier x2.00")
