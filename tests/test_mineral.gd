extends SceneTree

var failures := 0

func _initialize() -> void:
	var mineral = load("res://scenes/mineral/mineral.tscn").instantiate()
	_assert_true(mineral.is_in_group("mineral"), "Mineral instance is in the 'mineral' group")
	_assert_true(mineral.value == 10, "Mineral default value is 10")
	var collected_value := [-1]  # array wrapper: GDScript lambdas capture locals by value, so a
	                              # plain `var` assigned inside the lambda never reaches this scope —
	                              # wrapping in a mutable Array (a reference type) is the standard workaround.
	mineral.collected.connect(func(v): collected_value[0] = v)
	get_root().add_child(mineral)
	mineral.collect()
	_assert_true(collected_value[0] == 10, "collect() emits collected with the mineral's value")
	_assert_true(not is_instance_valid(mineral) or mineral.is_queued_for_deletion(), "collect() frees the mineral")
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
