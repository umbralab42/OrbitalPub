extends SceneTree

var failures := 0

func _initialize() -> void:
	_test_start_button_resolved_and_labeled()
	_test_start_button_connected_to_handler()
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

func _get_title() -> Node:
	var title_scene = load("res://scenes/title/title.tscn")
	var title = title_scene.instantiate()
	get_root().add_child(title)
	title._ready()
	return title

func _test_start_button_resolved_and_labeled() -> void:
	var title = _get_title()
	_assert_true(title.start_button != null, "StartButton is resolved via %StartButton")
	_assert_true(title.start_button.text == "Почати", "StartButton text is hardcoded Ukrainian 'Почати'")

func _test_start_button_connected_to_handler() -> void:
	var title = _get_title()
	_assert_true(title.start_button.pressed.is_connected(title._on_start_pressed), "pressed is connected to _on_start_pressed")
