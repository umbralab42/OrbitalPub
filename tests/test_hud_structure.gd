extends SceneTree

var failures := 0

func _initialize() -> void:
	_test_hud_onready_variables_resolved()
	_test_button_sizes_set_at_runtime()
	_test_resume_overlay_initially_hidden()
	_test_show_paused_hide_paused()
	_test_pause_button_text()
	_test_weapon_label_hidden_by_default()
	_test_show_hide_weapon_timer()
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

func _get_hud_from_main() -> Node:
	var main_scene = load("res://scenes/main.tscn")
	var main = main_scene.instantiate()
	get_root().add_child(main)
	var hud = main.get_node("Hud")
	hud._ready()
	return hud

func _test_hud_onready_variables_resolved() -> void:
	var hud = _get_hud_from_main()

	# If the %Name lookups work correctly, methods that depend on them work
	# resume_overlay.visible is set in _ready() to false, which proves the nodes exist and are accessible
	_assert_true(hud.resume_overlay.visible == false, "resume_overlay initialized correctly by _ready()")

func _test_button_sizes_set_at_runtime() -> void:
	var hud = _get_hud_from_main()
	# These properties are set in _ready(), which means the @onready variables must have been resolved
	_assert_true(hud.pause_button.custom_minimum_size == Vector2(144, 144), "PauseButton custom_minimum_size is Vector2(144, 144)")
	_assert_true(hud.resume_button.custom_minimum_size == Vector2(216, 144), "ResumeButton custom_minimum_size is Vector2(216, 144)")

func _test_resume_overlay_initially_hidden() -> void:
	var hud = _get_hud_from_main()
	_assert_true(hud.resume_overlay.visible == false, "ResumeOverlay initially hidden")

func _test_show_paused_hide_paused() -> void:
	var hud = _get_hud_from_main()
	hud.show_paused(true)
	_assert_true(hud.resume_overlay.visible == true, "ResumeOverlay visible after show_paused(true)")
	_assert_true(hud.new_record_label.visible == true, "NewRecordLabel visible after show_paused(true)")
	hud.hide_paused()
	_assert_true(hud.resume_overlay.visible == false, "ResumeOverlay hidden after hide_paused()")

func _test_pause_button_text() -> void:
	var hud = _get_hud_from_main()
	_assert_true(hud.pause_button.text == "Пауза", "PauseButton text is hardcoded Ukrainian 'Пауза'")

func _test_weapon_label_hidden_by_default() -> void:
	var hud = _get_hud_from_main()
	_assert_true(hud.weapon_label.visible == false, "WeaponLabel is hidden until bullet mode starts")

func _test_show_hide_weapon_timer() -> void:
	var hud = _get_hud_from_main()
	hud.show_weapon_timer(4.2)
	_assert_true(hud.weapon_label.visible == true, "WeaponLabel visible after show_weapon_timer()")
	_assert_true(hud.weapon_label.text == "Зброя: 4.2с", "WeaponLabel shows the remaining seconds")
	hud.hide_weapon_timer()
	_assert_true(hud.weapon_label.visible == false, "WeaponLabel hidden after hide_weapon_timer()")
