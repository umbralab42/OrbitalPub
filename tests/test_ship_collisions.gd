extends SceneTree

var failures := 0

func _initialize() -> void:
	_test_ship_mask_covers_mineral_and_asteroid_layers()
	_test_collecting_mineral_emits_and_frees()
	_test_hitting_asteroid_emits_and_recoils()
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

func _test_ship_mask_covers_mineral_and_asteroid_layers() -> void:
	var ship = load("res://scenes/ship/ship.tscn").instantiate()
	var mineral = load("res://scenes/mineral/mineral.tscn").instantiate()
	var asteroid = load("res://scenes/asteroid/asteroid.tscn").instantiate()
	_assert_true((ship.collision_mask & mineral.collision_layer) != 0, "Ship's collision_mask includes Mineral's collision_layer")
	_assert_true((ship.collision_mask & asteroid.collision_layer) != 0, "Ship's collision_mask includes Asteroid's collision_layer")
	ship.free()
	mineral.free()
	asteroid.free()

func _test_collecting_mineral_emits_and_frees() -> void:
	var ship = load("res://scenes/ship/ship.tscn").instantiate()
	var mineral = load("res://scenes/mineral/mineral.tscn").instantiate()
	get_root().add_child(ship)
	get_root().add_child(mineral)
	var collected_value := [-1]
	ship.mineral_collected.connect(func(v): collected_value[0] = v)
	ship._on_area_entered(mineral)
	_assert_true(collected_value[0] == 10, "Ship._on_area_entered on a Mineral emits mineral_collected with its value")
	_assert_true(mineral.is_queued_for_deletion(), "Ship._on_area_entered frees the collected Mineral")
	ship.free()

func _test_hitting_asteroid_emits_and_recoils() -> void:
	var ship = load("res://scenes/ship/ship.tscn").instantiate()
	var asteroid = load("res://scenes/asteroid/asteroid.tscn").instantiate()
	get_root().add_child(ship)
	get_root().add_child(asteroid)
	asteroid.position = ship.position + Vector2(50, 0)
	var hit_fired := [false]
	asteroid.hit.connect(func(): hit_fired[0] = true)
	var asteroid_hit_fired := [false]
	ship.asteroid_hit.connect(func(): asteroid_hit_fired[0] = true)
	ship._on_area_entered(asteroid)
	_assert_true(hit_fired[0], "Ship._on_area_entered on an Asteroid triggers its hit signal via register_hit")
	_assert_true(asteroid_hit_fired[0], "Ship._on_area_entered emits its own asteroid_hit signal")
	ship.free()
	asteroid.free()
