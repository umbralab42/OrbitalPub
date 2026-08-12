extends SceneTree

var failures := 0

func _initialize() -> void:
	_test_activate_sets_active_and_emits()
	_test_deactivate_resets_and_emits()
	_test_deactivate_when_inactive_is_a_no_op()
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

func _test_activate_sets_active_and_emits() -> void:
	var ship = load("res://scenes/ship/ship.tscn").instantiate()
	var emitted := []
	ship.bullet_mode_changed.connect(func(active, seconds_left): emitted.append([active, seconds_left]))
	ship.activate_bullet_mode()
	_assert_true(ship.bullet_mode_active == true, "activate_bullet_mode sets bullet_mode_active to true")
	_assert_true(emitted.size() == 1 and emitted[0][0] == true, "activate_bullet_mode emits bullet_mode_changed(true, ...)")
	ship.free()

func _test_deactivate_resets_and_emits() -> void:
	var ship = load("res://scenes/ship/ship.tscn").instantiate()
	ship.activate_bullet_mode()
	var emitted := []
	ship.bullet_mode_changed.connect(func(active, seconds_left): emitted.append([active, seconds_left]))
	ship.deactivate_bullet_mode()
	_assert_true(ship.bullet_mode_active == false, "deactivate_bullet_mode sets bullet_mode_active to false")
	_assert_true(emitted.size() == 1 and emitted[0][0] == false, "deactivate_bullet_mode emits bullet_mode_changed(false, 0.0)")
	ship.free()

func _test_deactivate_when_inactive_is_a_no_op() -> void:
	var ship = load("res://scenes/ship/ship.tscn").instantiate()
	var emitted := []
	ship.bullet_mode_changed.connect(func(active, seconds_left): emitted.append([active, seconds_left]))
	ship.deactivate_bullet_mode()
	_assert_true(emitted.is_empty(), "deactivate_bullet_mode on an already-inactive ship does not emit a signal")
	ship.free()
