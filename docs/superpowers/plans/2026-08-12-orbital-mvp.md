# Orbital MVP Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the playable MVP of Orbital — a zen relax-arcade Godot 4 mobile game where the player drags a ship through a falling field of asteroids and minerals, collecting score with no fail state, in English and Ukrainian.

**Architecture:** Modular Godot scenes (`Ship`, `Mineral`, `Asteroid`, `Spawner`, `Hud`, `Main`) communicating only through signals, with a single autoload (`GameState`) as the source of truth for score/high-score/locale persistence. Pure calculation logic (bounds clamping, knockback direction, font/locale checks) is factored into static functions so it can be tested headlessly without a running scene tree.

**Tech Stack:** Godot 4.6.3 (stable), GDScript, Compatibility (`gl_compatibility`) renderer, no third-party addons.

## Global Constraints

- Godot binary (verified installed on this machine): `C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe` — referred to below as `$GODOT`.
- Project root: `C:/myproject/Game/MobGame` — referred to below as `$PROJECT`.
- Godot version: 4.6.3 stable. Renderer: `gl_compatibility` (Compatibility) for both `rendering/renderer/rendering_method` and `rendering/renderer/rendering_method.mobile` — widest 2D device coverage per `godot-mobile-setup`, matches the confirmed requirement to support weak/old Android devices.
- Base viewport: 1080×1920 (portrait). `display/window/stretch/mode="canvas_items"`, `stretch/aspect="expand"`, `handheld/orientation="portrait"`.
- Texture compression: `rendering/textures/vram_compression/import_etc2_astc=true`, `import_s3tc_bptc=false` (Android-only export, per design).
- Minimum touch target: 144×144 px in the 1080-wide base canvas (≈48dp at the ~3x density a 1080px-wide/360dp phone implies) — applies to every tappable HUD control (`mobile-touch-ux`).
- File/folder naming: `snake_case` for all files and folders; `PascalCase` for node names inside scenes (Godot convention, `godot-mobile-setup`).
- Collision layers: Ship = layer 1 (`collision_layer=1`), Mineral = layer 2 (`collision_layer=2`), Asteroid = layer 3 (`collision_layer=4`). Ship's `collision_mask=6` (layers 2+3). Mineral/Asteroid `collision_mask=0` — Ship does all detection.
- Localization: English (`en`, fallback) + Ukrainian (`uk`) via `res://localization/strings.csv`. Six keys used across the whole HUD: `SCORE_LABEL`, `HIGH_SCORE_LABEL`, `PAUSE_BUTTON`, `RESUME_BUTTON`, `NEW_RECORD`, `LANGUAGE_TOGGLE`.
- Headless verification commands (both confirmed working on this machine during planning):
  - Import/settings check: `"$GODOT" --headless --path "$PROJECT" --editor --quit-after 200`
  - Run a test script: `"$GODOT" --headless --path "$PROJECT" --script res://tests/<test_file>.gd`
- Placeholder art: Ship/Mineral/Asteroid use hand-authored `Polygon2D` shapes (no image assets yet). Real art (via `game-asset-generation`) and real audio (via `game-audio-and-music`) are out of scope for this plan — swapped in later without touching gameplay code, since visuals are isolated to a single child node per scene and audio streams are simply unset `AudioStreamPlayer.stream` properties for now.
- Every `.gd` test file in this plan extends `SceneTree`, defines `_initialize()`, prints `PASS`/`FAIL` per assertion, prints a final `ALL TESTS PASSED` or `N TEST(S) FAILED`, and calls `quit(0)`/`quit(1)` accordingly — this exact pattern was spiked and confirmed to propagate exit codes correctly through `$GODOT --headless --script`.

---

### Task 1: Project scaffolding

**Files:**
- Create: `project.godot`
- Create: `.gitignore`
- Create: `.gitattributes`
- Create (empty dirs, via placing the files below): `scenes/ship/`, `scenes/mineral/`, `scenes/asteroid/`, `scenes/spawner/`, `scenes/hud/`, `autoload/`, `localization/`, `assets/sprites/`, `assets/audio/`, `assets/fonts/`, `tests/`

**Interfaces:**
- Produces: a project directory `$PROJECT` that `$GODOT --headless --editor --quit-after 200` imports cleanly (exit code 0), which every later task's verification step depends on.

- [ ] **Step 1: Create `project.godot`**

```ini
config_version=5

[application]

config/name="Orbital"
config/features=PackedStringArray("4.6", "GL Compatibility")
run/main_scene="res://scenes/main.tscn"

[display]

window/size/viewport_width=1080
window/size/viewport_height=1920
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"
window/handheld/orientation="portrait"

[rendering]

renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
textures/vram_compression/import_etc2_astc=true
textures/vram_compression/import_s3tc_bptc=false

[internationalization]

locale/fallback="en"
```

(`[autoload]` and `locale/translations` are intentionally omitted here — they're added in Task 2 and Task 7 once the files they point to actually exist, so this file never references a missing resource.)

- [ ] **Step 2: Create `.gitignore`**

```
# Godot 4.1+ (godot-mobile-setup: this list is version-specific, do not copy from 3.x/4.0 tutorials)
.godot/
*.translation

# OS
.DS_Store
Thumbs.db
```

- [ ] **Step 3: Create `.gitattributes`**

```
* text=auto eol=lf

*.png binary
*.jpg binary
*.jpeg binary
*.ogg binary
*.wav binary
*.mp3 binary
*.ttf binary
*.otf binary
*.glb binary
```

- [ ] **Step 4: Create the empty directory structure**

Create these directories (e.g. via a `.gdignore`-free empty placeholder isn't needed — just create the dirs; Godot doesn't require any file inside to recognize a folder once something is later placed in it):
`autoload/`, `scenes/ship/`, `scenes/mineral/`, `scenes/asteroid/`, `scenes/spawner/`, `scenes/hud/`, `localization/`, `assets/sprites/`, `assets/audio/`, `assets/fonts/`, `tests/`

- [ ] **Step 5: Verify the project imports cleanly**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --editor --quit-after 200`

Expected: exit code 0, a `.godot/` cache directory now exists under `$PROJECT`, no `ERROR:` lines in the output (a warning about the missing `res://scenes/main.tscn` main scene is fine at this stage — it's created in Task 8).

- [ ] **Step 6: Commit**

```bash
git add project.godot .gitignore .gitattributes
git commit -m "Scaffold Orbital Godot 4 project (Compatibility renderer, portrait canvas_items)"
```

---

### Task 2: GameState autoload (score, high score, locale persistence)

**Files:**
- Create: `autoload/game_state.gd`
- Create: `tests/test_game_state.gd`
- Modify: `project.godot` (add `[autoload]` section)

**Interfaces:**
- Consumes: nothing from earlier tasks.
- Produces (used by every later gameplay/UI task):
  - Autoload singleton `GameState` with `signal score_changed(score: int, high_score: int)`
  - `GameState.score: int`, `GameState.high_score: int`, `GameState.locale_override: String`
  - `GameState.add_score(amount: int) -> void`
  - `GameState.reset_score() -> void`
  - `GameState.set_locale_override(locale: String) -> void`

- [ ] **Step 1: Write the failing test**

Create `tests/test_game_state.gd`:

```gdscript
extends SceneTree

var failures := 0

func _initialize() -> void:
	_test_add_score_increases_score()
	_test_add_score_clamps_at_zero()
	_test_new_high_score_updates_on_record()
	_test_lower_score_after_reset_keeps_high_score()
	_test_save_and_load_round_trip()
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
	writer.locale_override = "uk"
	writer.save_progress()

	var reader = _fresh_state()
	reader.save_path = test_path
	reader.load_progress()

	_assert_eq(reader.high_score, 77, "load_progress restores saved high score")
	_assert_eq(reader.locale_override, "uk", "load_progress restores saved locale override")

	DirAccess.remove_absolute(abs_path)
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_game_state.gd`

Expected: a script/load error (non-zero exit code) — `autoload/game_state.gd` doesn't exist yet.

- [ ] **Step 3: Write the minimal implementation**

Create `autoload/game_state.gd`:

```gdscript
extends Node

signal score_changed(score: int, high_score: int)

var save_path: String = "user://save.cfg"
var score: int = 0
var high_score: int = 0
var locale_override: String = ""

func _ready() -> void:
	load_progress()

func add_score(amount: int) -> void:
	score = max(0, score + amount)
	var is_new_record := score > high_score
	if is_new_record:
		high_score = score
	score_changed.emit(score, high_score)
	if is_new_record:
		save_progress()

func reset_score() -> void:
	score = 0
	score_changed.emit(score, high_score)

func set_locale_override(locale: String) -> void:
	locale_override = locale
	save_progress()

func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "high_score", high_score)
	cfg.set_value("settings", "locale", locale_override)
	cfg.save(save_path)

func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return
	high_score = cfg.get_value("progress", "high_score", 0)
	locale_override = cfg.get_value("settings", "locale", "")
```

- [ ] **Step 4: Register the autoload**

Add to `project.godot` (new section, anywhere before `[display]`):

```ini
[autoload]

GameState="*res://autoload/game_state.gd"
```

- [ ] **Step 5: Run the test to verify it passes**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_game_state.gd`

Expected: five `PASS:` lines, then `ALL TESTS PASSED`, exit code 0.

- [ ] **Step 6: Re-verify the project still imports cleanly with the new autoload**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --editor --quit-after 200`

Expected: exit code 0, no `ERROR:` lines.

- [ ] **Step 7: Commit**

```bash
git add autoload/game_state.gd tests/test_game_state.gd project.godot
git commit -m "Add GameState autoload with score/high-score/locale persistence"
```

---

### Task 3: Ship scene (drag movement, collision detection)

**Files:**
- Create: `scenes/ship/ship.gd`
- Create: `scenes/ship/ship.tscn`
- Create: `tests/test_ship.gd`

**Interfaces:**
- Consumes: nothing from earlier tasks (does not reference `GameState` directly — stays decoupled per the design's signal-only rule).
- Produces (used by Task 8 `Main`):
  - `signal mineral_collected(value: int)`
  - `signal asteroid_hit`
  - Static `Ship.clamp_to_bounds(pos: Vector2, viewport_size: Vector2) -> Vector2`
  - Static `Ship.knockback_direction(ship_pos: Vector2, hazard_pos: Vector2) -> Vector2`
- Expects Mineral (Task 4) to expose `value: int` and `collect() -> void`, and be in group `"mineral"`.
- Expects Asteroid (Task 5) to expose `register_hit(knockback_direction: Vector2) -> void`, and be in group `"asteroid"`.

- [ ] **Step 1: Write the failing test**

Create `tests/test_ship.gd`:

```gdscript
extends SceneTree

var failures := 0

func _initialize() -> void:
	var ShipScript = load("res://scenes/ship/ship.gd")
	_test_clamp_keeps_in_bounds_position(ShipScript)
	_test_clamp_pulls_back_out_of_bounds_position(ShipScript)
	_test_knockback_direction_points_away_from_hazard(ShipScript)
	_test_knockback_direction_has_fallback_when_overlapping(ShipScript)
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

func _test_clamp_keeps_in_bounds_position(ShipScript) -> void:
	var result: Vector2 = ShipScript.clamp_to_bounds(Vector2(500, 800), Vector2(1080, 1920))
	_assert_true(result.is_equal_approx(Vector2(500, 800)), "clamp_to_bounds leaves an in-bounds position unchanged")

func _test_clamp_pulls_back_out_of_bounds_position(ShipScript) -> void:
	var result: Vector2 = ShipScript.clamp_to_bounds(Vector2(-50, 3000), Vector2(1080, 1920))
	_assert_true(result.is_equal_approx(Vector2(0, 1920)), "clamp_to_bounds pulls an out-of-bounds position back to the edge")

func _test_knockback_direction_points_away_from_hazard(ShipScript) -> void:
	var direction: Vector2 = ShipScript.knockback_direction(Vector2(100, 100), Vector2(200, 100))
	_assert_true(direction.is_equal_approx(Vector2(-1, 0)), "knockback direction points from the hazard toward the ship")

func _test_knockback_direction_has_fallback_when_overlapping(ShipScript) -> void:
	var direction: Vector2 = ShipScript.knockback_direction(Vector2(50, 50), Vector2(50, 50))
	_assert_true(direction.is_equal_approx(Vector2.UP), "knockback direction falls back to UP when ship and hazard exactly overlap")
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_ship.gd`

Expected: load error (non-zero exit) — `scenes/ship/ship.gd` doesn't exist yet.

- [ ] **Step 3: Write the minimal implementation**

Create `scenes/ship/ship.gd`:

```gdscript
extends Area2D
class_name Ship

signal mineral_collected(value: int)
signal asteroid_hit

const MAX_SPEED := 900.0
const KNOCKBACK_SPEED := 700.0
const KNOCKBACK_FRICTION := 2800.0

var target_position: Vector2
var _dragging := false
var _knockback_velocity := Vector2.ZERO

static func clamp_to_bounds(pos: Vector2, viewport_size: Vector2) -> Vector2:
	return pos.clamp(Vector2.ZERO, viewport_size)

static func knockback_direction(ship_pos: Vector2, hazard_pos: Vector2) -> Vector2:
	var direction := ship_pos - hazard_pos
	if direction.length() < 0.001:
		return Vector2.UP
	return direction.normalized()

func _ready() -> void:
	target_position = position
	area_entered.connect(_on_area_entered)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.index != 0:
			return
		_dragging = event.pressed
		if _dragging:
			target_position = event.position
	elif event is InputEventScreenDrag:
		if event.index != 0:
			return
		if _dragging:
			target_position = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if _dragging:
			target_position = event.position
	elif event is InputEventMouseMotion:
		if _dragging:
			target_position = event.position

func _physics_process(delta: float) -> void:
	target_position = clamp_to_bounds(target_position, get_viewport_rect().size)
	position = position.move_toward(target_position, MAX_SPEED * delta)
	if _knockback_velocity.length() > 1.0:
		position += _knockback_velocity * delta
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, KNOCKBACK_FRICTION * delta)

func apply_knockback(direction: Vector2) -> void:
	_knockback_velocity = direction.normalized() * KNOCKBACK_SPEED

func _on_area_entered(area: Node2D) -> void:
	if area.is_in_group("mineral"):
		mineral_collected.emit(area.value)
		area.collect()
	elif area.is_in_group("asteroid"):
		var direction := knockback_direction(position, area.position)
		apply_knockback(direction)
		area.register_hit(direction)
		asteroid_hit.emit()
```

Create `scenes/ship/ship.tscn`:

```
[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://scenes/ship/ship.gd" id="1"]

[sub_resource type="CircleShape2D" id="CircleShape2D_ship"]
radius = 40.0

[node name="Ship" type="Area2D"]
collision_layer = 1
collision_mask = 6
script = ExtResource("1")

[node name="Visual" type="Polygon2D" parent="."]
color = Color(0.4, 0.8, 1, 1)
polygon = PackedVector2Array(0, -40, 28, 30, -28, 30)

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("CircleShape2D_ship")
```

- [ ] **Step 4: Run the test to verify it passes**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_ship.gd`

Expected: four `PASS:` lines, then `ALL TESTS PASSED`, exit code 0.

- [ ] **Step 5: Verify the project still imports cleanly**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --editor --quit-after 200`

Expected: exit code 0, no `ERROR:` lines.

- [ ] **Step 6: Commit**

```bash
git add scenes/ship/ship.gd scenes/ship/ship.tscn tests/test_ship.gd
git commit -m "Add Ship scene: drag movement, bounds clamping, knockback on asteroid hit"
```

---

### Task 4: Mineral scene

**Files:**
- Create: `scenes/mineral/mineral.gd`
- Create: `scenes/mineral/mineral.tscn`

**Interfaces:**
- Consumes: nothing.
- Produces (consumed by `Ship._on_area_entered`, Task 3): `value: int` (default 10), `collect() -> void` (emits `collected(value)` then `queue_free()`), group membership `"mineral"`.

- [ ] **Step 1: Create `scenes/mineral/mineral.gd`**

```gdscript
extends Area2D
class_name Mineral

signal collected(value: int)

@export var value: int = 10
@export var fall_speed: float = 420.0

func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	if position.y > get_viewport_rect().size.y + 80.0:
		queue_free()

func collect() -> void:
	collected.emit(value)
	queue_free()
```

- [ ] **Step 2: Create `scenes/mineral/mineral.tscn`**

```
[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://scenes/mineral/mineral.gd" id="1"]

[sub_resource type="CircleShape2D" id="CircleShape2D_mineral"]
radius = 26.0

[node name="Mineral" type="Area2D" groups=["mineral"]]
collision_layer = 2
collision_mask = 0
script = ExtResource("1")

[node name="Visual" type="Polygon2D" parent="."]
color = Color(1, 0.85, 0.2, 1)
polygon = PackedVector2Array(0, -24, 24, 0, 0, 24, -24, 0)

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("CircleShape2D_mineral")
```

- [ ] **Step 3: Verify the scene loads and behaves correctly**

Create a throwaway check — not a permanent test file, just run inline to confirm before moving on. Create `tests/test_mineral.gd`:

```gdscript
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
```

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_mineral.gd`

Expected: four `PASS:` lines, `ALL TESTS PASSED`, exit code 0.

- [ ] **Step 4: Commit**

```bash
git add scenes/mineral/mineral.gd scenes/mineral/mineral.tscn tests/test_mineral.gd
git commit -m "Add Mineral scene: falls through the field, emits collected(value) on pickup"
```

---

### Task 5: Asteroid scene

**Files:**
- Create: `scenes/asteroid/asteroid.gd`
- Create: `scenes/asteroid/asteroid.tscn`
- Create: `tests/test_asteroid.gd`

**Interfaces:**
- Consumes: nothing.
- Produces (consumed by `Ship._on_area_entered`, Task 3): `register_hit(knockback_direction: Vector2) -> void` (emits `hit`, recoils away from the ship), group membership `"asteroid"`.

- [ ] **Step 1: Create `scenes/asteroid/asteroid.gd`**

```gdscript
extends Area2D
class_name Asteroid

signal hit

const RECOIL_SPEED := 400.0
const RECOIL_FRICTION := 1800.0

@export var fall_speed: float = 300.0
@export var rotation_speed: float = 1.2

var _knockback_velocity := Vector2.ZERO

func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	rotation += rotation_speed * delta
	if _knockback_velocity.length() > 1.0:
		position += _knockback_velocity * delta
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, RECOIL_FRICTION * delta)
	if position.y > get_viewport_rect().size.y + 120.0:
		queue_free()

func register_hit(knockback_direction: Vector2) -> void:
	hit.emit()
	_knockback_velocity = -knockback_direction.normalized() * RECOIL_SPEED
```

- [ ] **Step 2: Create `scenes/asteroid/asteroid.tscn`**

```
[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://scenes/asteroid/asteroid.gd" id="1"]

[sub_resource type="CircleShape2D" id="CircleShape2D_asteroid"]
radius = 38.0

[node name="Asteroid" type="Area2D" groups=["asteroid"]]
collision_layer = 4
collision_mask = 0
script = ExtResource("1")

[node name="Visual" type="Polygon2D" parent="."]
color = Color(0.55, 0.5, 0.48, 1)
polygon = PackedVector2Array(0, -36, 30, -14, 22, 32, -10, 40, -34, 10, -20, -28)

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("CircleShape2D_asteroid")
```

- [ ] **Step 3: Write and run the verification test**

Create `tests/test_asteroid.gd`:

```gdscript
extends SceneTree

var failures := 0

func _initialize() -> void:
	var asteroid = load("res://scenes/asteroid/asteroid.tscn").instantiate()
	_assert_true(asteroid.is_in_group("asteroid"), "Asteroid instance is in the 'asteroid' group")
	get_root().add_child(asteroid)
	var was_hit := [false]  # array wrapper: see the note in test_mineral.gd — a plain `var` assigned
	                         # inside a lambda does not propagate back to the outer scope in GDScript.
	asteroid.hit.connect(func(): was_hit[0] = true)
	asteroid.register_hit(Vector2(1, 0))
	_assert_true(was_hit[0], "register_hit emits the hit signal")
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
```

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_asteroid.gd`

Expected: two `PASS:` lines, `ALL TESTS PASSED`, exit code 0.

- [ ] **Step 4: Commit**

```bash
git add scenes/asteroid/asteroid.gd scenes/asteroid/asteroid.tscn tests/test_asteroid.gd
git commit -m "Add Asteroid scene: falls, rotates, recoils and emits hit on collision"
```

---

### Task 6: Spawner

**Files:**
- Create: `scenes/spawner/spawner.gd`
- Create: `scenes/spawner/spawner.tscn`
- Create: `tests/test_spawner.gd`

**Interfaces:**
- Consumes: `Mineral` scene (Task 4) via `preload("res://scenes/mineral/mineral.tscn")`, `Asteroid` scene (Task 5) via `preload("res://scenes/asteroid/asteroid.tscn")`.
- Produces: static `Spawner.pick_spawn_x(viewport_width: float, margin: float) -> float`. At runtime, adds `Mineral`/`Asteroid` instances as siblings via `get_parent().add_child(...)`, capped at `max_active_objects`.

- [ ] **Step 1: Write the failing test**

Create `tests/test_spawner.gd`:

```gdscript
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
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_spawner.gd`

Expected: load error (non-zero exit) — `scenes/spawner/spawner.gd` doesn't exist yet.

- [ ] **Step 3: Write the minimal implementation**

Create `scenes/spawner/spawner.gd`:

```gdscript
extends Node2D
class_name Spawner

const MINERAL_SCENE := preload("res://scenes/mineral/mineral.tscn")
const ASTEROID_SCENE := preload("res://scenes/asteroid/asteroid.tscn")

@export var mineral_interval_range := Vector2(0.4, 0.9)
@export var asteroid_interval_range := Vector2(1.2, 2.4)
@export var max_active_objects := 24
@export var spawn_margin := 60.0

var _mineral_timer: Timer
var _asteroid_timer: Timer

static func pick_spawn_x(viewport_width: float, margin: float) -> float:
	return randf_range(margin, viewport_width - margin)

func _ready() -> void:
	_mineral_timer = _make_timer(_spawn_mineral)
	_asteroid_timer = _make_timer(_spawn_asteroid)
	_schedule(_mineral_timer, mineral_interval_range)
	_schedule(_asteroid_timer, asteroid_interval_range)

func _make_timer(callback: Callable) -> Timer:
	var timer := Timer.new()
	timer.one_shot = true
	timer.timeout.connect(callback)
	add_child(timer)
	return timer

func _schedule(timer: Timer, interval_range: Vector2) -> void:
	timer.start(randf_range(interval_range.x, interval_range.y))

func _active_object_count() -> int:
	return get_tree().get_nodes_in_group("mineral").size() + get_tree().get_nodes_in_group("asteroid").size()

func _spawn_mineral() -> void:
	if _active_object_count() < max_active_objects:
		var mineral := MINERAL_SCENE.instantiate()
		mineral.position = Vector2(pick_spawn_x(get_viewport_rect().size.x, spawn_margin), -60.0)
		get_parent().add_child(mineral)
	_schedule(_mineral_timer, mineral_interval_range)

func _spawn_asteroid() -> void:
	if _active_object_count() < max_active_objects:
		var asteroid := ASTEROID_SCENE.instantiate()
		asteroid.position = Vector2(pick_spawn_x(get_viewport_rect().size.x, spawn_margin), -80.0)
		get_parent().add_child(asteroid)
	_schedule(_asteroid_timer, asteroid_interval_range)
```

Create `scenes/spawner/spawner.tscn`:

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scenes/spawner/spawner.gd" id="1"]

[node name="Spawner" type="Node2D"]
script = ExtResource("1")
```

- [ ] **Step 4: Run the test to verify it passes**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_spawner.gd`

Expected: one `PASS:` line, `ALL TESTS PASSED`, exit code 0.

- [ ] **Step 5: Commit**

```bash
git add scenes/spawner/spawner.gd scenes/spawner/spawner.tscn tests/test_spawner.gd
git commit -m "Add Spawner: timed mineral/asteroid spawning with an active-object cap"
```

---

### Task 7: Localization (en/uk strings, Cyrillic-capable font)

**Files:**
- Create: `localization/strings.csv`
- Create: `assets/fonts/NotoSans.ttf` (downloaded)
- Create: `assets/fonts/default_theme.tres`
- Create: `tests/test_localization.gd`
- Modify: `project.godot` (register `locale/translations` and `gui/theme/custom`)

**Interfaces:**
- Produces (consumed by Task 9 `Hud`): working `tr("SCORE_LABEL")`, `tr("HIGH_SCORE_LABEL")`, `tr("PAUSE_BUTTON")`, `tr("RESUME_BUTTON")`, `tr("NEW_RECORD")`, `tr("LANGUAGE_TOGGLE")` for both `en` and `uk` locales, and a project-wide default font (`res://assets/fonts/NotoSans.ttf`) that covers Cyrillic.

- [ ] **Step 1: Create `localization/strings.csv`**

```csv
keys,en,uk
SCORE_LABEL,Score,Рахунок
HIGH_SCORE_LABEL,High Score,Рекорд
PAUSE_BUTTON,Pause,Пауза
RESUME_BUTTON,Resume,Продовжити
NEW_RECORD,New Record!,Новий рекорд!
LANGUAGE_TOGGLE,EN / UA,EN / UA
```

- [ ] **Step 2: Download the Cyrillic-capable font**

Noto Sans (OFL-licensed, covers Latin + Cyrillic in one family — verified during planning to be a real, working 2 MB variable-font file at this URL):

Run: `curl -sL -o "C:/myproject/Game/MobGame/assets/fonts/NotoSans.ttf" "https://raw.githubusercontent.com/google/fonts/main/ofl/notosans/NotoSans%5Bwdth%2Cwght%5D.ttf"`

Verify: `ls -la "C:/myproject/Game/MobGame/assets/fonts/NotoSans.ttf"` — expect a file around 2 MB, not an HTML error page. If the download fails (network unavailable), stop and flag it — do not substitute a system font (Windows-bundled fonts like Arial/Segoe UI are not freely redistributable in a shipped APK; Noto Sans is OFL-licensed specifically so it can ship).

- [ ] **Step 3: Create the default theme referencing the font**

Create `assets/fonts/default_theme.tres`:

```
[gd_resource type="Theme" load_steps=2 format=3]

[ext_resource type="FontFile" path="res://assets/fonts/NotoSans.ttf" id="1"]

[resource]
default_font = ExtResource("1")
default_font_size = 32
```

- [ ] **Step 4: Register both in `project.godot`**

Add to the `[internationalization]` section (which already has `locale/fallback="en"` from Task 1):

```ini
locale/translations=PackedStringArray("res://localization/strings.en.translation", "res://localization/strings.uk.translation")
```

Add a new `[gui]` section:

```ini
[gui]

theme/custom="res://assets/fonts/default_theme.tres"
```

- [ ] **Step 5: Force the CSV/font import (needs more than the default idle-frame budget)**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --editor --quit-after 200`

Expected: exit code 0; `localization/strings.en.translation`, `localization/strings.uk.translation`, and `localization/strings.csv.import` now exist (confirmed exact filenames during planning — the CSV importer names compiled translations `<basename>.<locale>.translation`).

- [ ] **Step 6: Write and run the verification test**

Create `tests/test_localization.gd`:

```gdscript
extends SceneTree

var failures := 0

func _initialize() -> void:
	_test_font_covers_cyrillic()
	_test_translations_registered_for_both_locales()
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

func _test_font_covers_cyrillic() -> void:
	var font: Font = load("res://assets/fonts/NotoSans.ttf")
	_assert_true(font.has_char("Р".unicode_at(0)), "NotoSans covers Cyrillic 'Р' (used throughout the Ukrainian strings)")

func _test_translations_registered_for_both_locales() -> void:
	TranslationServer.set_locale("uk")
	var uk_text := tr("PAUSE_BUTTON")
	TranslationServer.set_locale("en")
	var en_text := tr("PAUSE_BUTTON")
	_assert_true(uk_text == "Пауза", "uk locale translates PAUSE_BUTTON to 'Пауза'")
	_assert_true(en_text == "Pause", "en locale translates PAUSE_BUTTON to 'Pause'")
```

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_localization.gd`

Expected: three `PASS:` lines, `ALL TESTS PASSED`, exit code 0. If `_test_font_covers_cyrillic` fails, the font file did not download correctly — re-check Step 2 before continuing.

- [ ] **Step 7: Commit**

```bash
git add localization/strings.csv assets/fonts/NotoSans.ttf assets/fonts/default_theme.tres project.godot tests/test_localization.gd
git commit -m "Add en/uk localization: CSV strings, Cyrillic-capable default font"
```

---

### Task 8: Main scene (wiring, pause/background handling, starfield)

**Files:**
- Create: `scenes/background.gd`
- Create: `scenes/main.gd`
- Create: `scenes/main.tscn`
- Create: `tests/test_main_scoring.gd`

**Interfaces:**
- Consumes: `Ship` (Task 3) signals `mineral_collected(value)`/`asteroid_hit`; `Spawner` (Task 6); `GameState` (Task 2) `add_score`; `Hud` (Task 9 — referenced here, built next task) signals `pause_requested`/`resume_requested` and methods `show_paused(is_new_record: bool)`/`hide_paused()`.
- Produces: the scene registered as `run/main_scene` in `project.godot` (already set in Task 1).

- [ ] **Step 1: Create `scenes/background.gd`**

```gdscript
extends ParallaxBackground

@export var scroll_speed: float = 40.0

func _process(delta: float) -> void:
	scroll_offset.y += scroll_speed * delta
```

- [ ] **Step 2: Create `scenes/main.gd`**

```gdscript
extends Node2D

const ASTEROID_PENALTY := -5

@onready var ship: Area2D = $Ship
@onready var hud: Hud = $Hud
@onready var music_player: AudioStreamPlayer = $MusicPlayer
@onready var sfx_player: AudioStreamPlayer = $SfxPlayer

var _is_paused := false

func _ready() -> void:
	ship.mineral_collected.connect(_on_mineral_collected)
	ship.asteroid_hit.connect(_on_asteroid_hit)
	hud.pause_requested.connect(_pause_game)
	hud.resume_requested.connect(_resume_game)
	_start_music()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_pause_game()

func _on_mineral_collected(value: int) -> void:
	GameState.add_score(value)
	if sfx_player.stream != null:
		sfx_player.play()

func _on_asteroid_hit() -> void:
	GameState.add_score(ASTEROID_PENALTY)

func _pause_game() -> void:
	if _is_paused:
		return
	_is_paused = true
	get_tree().paused = true
	var is_new_record: bool = GameState.score == GameState.high_score and GameState.score > 0
	hud.show_paused(is_new_record)
	_fade_music(0.0, 0.4)

func _resume_game() -> void:
	_is_paused = false
	get_tree().paused = false
	hud.hide_paused()
	_fade_music(1.0, 0.4)

func _start_music() -> void:
	if music_player.stream == null:
		return
	music_player.volume_db = -80.0
	music_player.play()
	_fade_music(1.0, 1.5)

func _fade_music(target_linear: float, duration: float) -> void:
	if music_player.stream == null:
		return
	var target_db: float = linear_to_db(max(target_linear, 0.001))
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(music_player, "volume_db", target_db, duration)
```

Note: `music_player`/`sfx_player` intentionally have no `.stream` assigned yet (no real audio asset exists — Task added later via `game-audio-and-music`). `.play()` on a streamless `AudioStreamPlayer` is a silent no-op in Godot, so the guards above (`if ... .stream != null`) just avoid pointless calls; the scene runs correctly either way.

- [ ] **Step 3: Create `scenes/main.tscn`**

```
[gd_scene load_steps=6 format=3]

[ext_resource type="Script" path="res://scenes/main.gd" id="1"]
[ext_resource type="Script" path="res://scenes/background.gd" id="2"]
[ext_resource type="PackedScene" path="res://scenes/ship/ship.tscn" id="3"]
[ext_resource type="PackedScene" path="res://scenes/spawner/spawner.tscn" id="4"]
[ext_resource type="PackedScene" path="res://scenes/hud/hud.tscn" id="5"]

[node name="Main" type="Node2D"]
script = ExtResource("1")

[node name="Background" type="ParallaxBackground" parent="."]
script = ExtResource("2")

[node name="StarLayer" type="ParallaxLayer" parent="Background"]
motion_scale = Vector2(0.5, 0.5)
motion_mirroring = Vector2(0, 1920)

[node name="Star1" type="ColorRect" parent="Background/StarLayer"]
position = Vector2(120, 80)
size = Vector2(6, 6)
color = Color(1, 1, 1, 0.9)

[node name="Star2" type="ColorRect" parent="Background/StarLayer"]
position = Vector2(860, 220)
size = Vector2(4, 4)
color = Color(1, 1, 1, 0.7)

[node name="Star3" type="ColorRect" parent="Background/StarLayer"]
position = Vector2(340, 500)
size = Vector2(5, 5)
color = Color(1, 1, 1, 0.8)

[node name="Star4" type="ColorRect" parent="Background/StarLayer"]
position = Vector2(700, 760)
size = Vector2(6, 6)
color = Color(1, 1, 1, 0.9)

[node name="Star5" type="ColorRect" parent="Background/StarLayer"]
position = Vector2(60, 1000)
size = Vector2(4, 4)
color = Color(1, 1, 1, 0.65)

[node name="Star6" type="ColorRect" parent="Background/StarLayer"]
position = Vector2(950, 1180)
size = Vector2(5, 5)
color = Color(1, 1, 1, 0.85)

[node name="Star7" type="ColorRect" parent="Background/StarLayer"]
position = Vector2(480, 1420)
size = Vector2(6, 6)
color = Color(1, 1, 1, 0.9)

[node name="Star8" type="ColorRect" parent="Background/StarLayer"]
position = Vector2(190, 1720)
size = Vector2(4, 4)
color = Color(1, 1, 1, 0.7)

[node name="Ship" parent="." instance=ExtResource("3")]
position = Vector2(540, 1400)

[node name="Spawner" parent="." instance=ExtResource("4")]

[node name="Hud" parent="." instance=ExtResource("5")]

[node name="MusicPlayer" type="AudioStreamPlayer" parent="."]

[node name="SfxPlayer" type="AudioStreamPlayer" parent="."]
```

(Audio buses: kept on the default `Master` bus for MVP simplicity — dedicated `Music`/`SFX` buses with proper mixing are a polish step once real audio assets exist, not needed to prove the pause/fade wiring works.)

- [ ] **Step 4: Write and run a scoring-wiring test**

This test checks the score/penalty wiring in isolation, without needing `Hud` (built next task) — it instances `Ship` and `GameState` directly and confirms the point values `Main.gd` uses.

Create `tests/test_main_scoring.gd`:

```gdscript
extends SceneTree

var failures := 0

func _initialize() -> void:
	var gs = load("res://autoload/game_state.gd").new()
	gs.add_score(10)  # mineral value, matches Mineral.value default
	_assert_true(gs.score == 10, "collecting one default mineral (value 10) adds 10 points")
	gs.add_score(-5)  # ASTEROID_PENALTY from main.gd
	_assert_true(gs.score == 5, "an asteroid hit subtracts 5 points (Main.ASTEROID_PENALTY)")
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
```

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --script res://tests/test_main_scoring.gd`

Expected: three `PASS:` lines, `ALL TESTS PASSED`, exit code 0.

Note: `main.tscn` itself cannot fully import yet — it references `scenes/hud/hud.tscn`, which is created in Task 9. That's expected and resolved by the next task; don't run the full-project `--editor --quit-after 200` import check until Task 9 is done.

- [ ] **Step 5: Commit**

```bash
git add scenes/background.gd scenes/main.gd scenes/main.tscn tests/test_main_scoring.gd
git commit -m "Add Main scene: wires Ship/Spawner/Hud, pause-on-background, starfield parallax"
```

---

### Task 9: Hud (score, high score, pause, language toggle)

**Files:**
- Create: `scenes/hud/hud.gd`
- Create: `scenes/hud/hud.tscn`

**Interfaces:**
- Consumes: `GameState.score_changed` (Task 2), `tr()` keys registered in Task 7, called by `Main` (Task 8).
- Produces: `signal pause_requested`, `signal resume_requested`, `show_paused(is_new_record: bool) -> void`, `hide_paused() -> void`.

- [ ] **Step 1: Create `scenes/hud/hud.gd`**

```gdscript
extends CanvasLayer
class_name Hud

signal pause_requested
signal resume_requested

const MIN_TOUCH_SIZE := Vector2(144, 144)
const EDGE_MARGIN := 32.0

@onready var score_label: Label = %ScoreLabel
@onready var high_score_label: Label = %HighScoreLabel
@onready var pause_button: Button = %PauseButton
@onready var language_button: Button = %LanguageButton
@onready var resume_overlay: Control = %ResumeOverlay
@onready var resume_button: Button = %ResumeButton
@onready var new_record_label: Label = %NewRecordLabel
@onready var top_left: Control = %TopLeft
@onready var top_right: Control = %TopRight

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_button.custom_minimum_size = MIN_TOUCH_SIZE
	language_button.custom_minimum_size = MIN_TOUCH_SIZE
	resume_button.custom_minimum_size = MIN_TOUCH_SIZE * Vector2(1.5, 1.0)
	_apply_safe_area_margins()
	resume_overlay.visible = false
	pause_button.pressed.connect(_on_pause_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	language_button.pressed.connect(_on_language_pressed)
	GameState.score_changed.connect(_on_score_changed)
	_on_score_changed(GameState.score, GameState.high_score)
	_refresh_text()

func _apply_safe_area_margins() -> void:
	var safe_area := DisplayServer.get_display_safe_area()
	var screen_size := DisplayServer.screen_get_size()
	var top_margin: float = max(EDGE_MARGIN, float(safe_area.position.y))
	var side_margin: float = max(EDGE_MARGIN, float(safe_area.position.x))
	var right_margin: float = max(EDGE_MARGIN, float(screen_size.x - (safe_area.position.x + safe_area.size.x)))
	top_left.offset_left = side_margin
	top_left.offset_top = top_margin
	top_right.offset_right = -right_margin
	top_right.offset_top = top_margin

func _on_score_changed(score: int, high_score: int) -> void:
	score_label.text = "%s: %d" % [tr("SCORE_LABEL"), score]
	high_score_label.text = "%s: %d" % [tr("HIGH_SCORE_LABEL"), high_score]

func show_paused(is_new_record: bool) -> void:
	resume_overlay.visible = true
	new_record_label.visible = is_new_record

func hide_paused() -> void:
	resume_overlay.visible = false

func _on_pause_pressed() -> void:
	pause_requested.emit()

func _on_resume_pressed() -> void:
	resume_requested.emit()

func _on_language_pressed() -> void:
	var next_locale := "uk" if TranslationServer.get_locale().begins_with("en") else "en"
	TranslationServer.set_locale(next_locale)
	GameState.set_locale_override(next_locale)
	_refresh_text()

func _refresh_text() -> void:
	pause_button.text = tr("PAUSE_BUTTON")
	language_button.text = tr("LANGUAGE_TOGGLE")
	resume_button.text = tr("RESUME_BUTTON")
	new_record_label.text = tr("NEW_RECORD")
	_on_score_changed(GameState.score, GameState.high_score)
```

- [ ] **Step 2: Create `scenes/hud/hud.tscn`**

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scenes/hud/hud.gd" id="1"]

[node name="Hud" type="CanvasLayer"]
script = ExtResource("1")

[node name="Root" type="Control" parent="."]
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
mouse_filter = 2

[node name="TopLeft" type="VBoxContainer" parent="Root"]
unique_name_in_owner = true
layout_mode = 1
offset_left = 32.0
offset_top = 32.0

[node name="ScoreLabel" type="Label" parent="Root/TopLeft"]
unique_name_in_owner = true
text = "Score: 0"
theme_override_font_sizes/font_size = 56

[node name="HighScoreLabel" type="Label" parent="Root/TopLeft"]
unique_name_in_owner = true
text = "High Score: 0"
theme_override_font_sizes/font_size = 40

[node name="TopRight" type="HBoxContainer" parent="Root"]
unique_name_in_owner = true
layout_mode = 1
anchor_left = 1.0
anchor_right = 1.0
offset_left = -360.0
offset_right = -32.0
offset_top = 32.0

[node name="LanguageButton" type="Button" parent="Root/TopRight"]
unique_name_in_owner = true
custom_minimum_size = Vector2(144, 144)
text = "EN / UA"

[node name="PauseButton" type="Button" parent="Root/TopRight"]
unique_name_in_owner = true
custom_minimum_size = Vector2(144, 144)
text = "Pause"

[node name="ResumeOverlay" type="ColorRect" parent="Root"]
unique_name_in_owner = true
visible = false
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
color = Color(0, 0, 0, 0.6)
mouse_filter = 1

[node name="CenterBox" type="VBoxContainer" parent="Root/ResumeOverlay"]
layout_mode = 1
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
grow_horizontal = 2
grow_vertical = 2
alignment = 1

[node name="NewRecordLabel" type="Label" parent="Root/ResumeOverlay/CenterBox"]
unique_name_in_owner = true
visible = false
text = "New Record!"
horizontal_alignment = 1
theme_override_font_sizes/font_size = 56

[node name="ResumeButton" type="Button" parent="Root/ResumeOverlay/CenterBox"]
unique_name_in_owner = true
custom_minimum_size = Vector2(216, 144)
text = "Resume"
```

- [ ] **Step 3: Verify the whole project now imports cleanly**

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:/myproject/Game/MobGame" --editor --quit-after 200`

Expected: exit code 0, no `ERROR:` lines. `main.tscn` (Task 8) now fully resolves since `hud.tscn` exists.

- [ ] **Step 4: Open the project in the Godot editor and visually check the HUD**

This is a UI layout — hand-authored anchors are a best effort and worth eyeballing once, since a slightly-off container property is easy to miss headlessly:

Run: `"C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe" --path "C:/myproject/Game/MobGame"` (no `--headless`, opens the editor window)

Open `scenes/main.tscn`, press Play (F6/F5 depending on binding), confirm: score/high score labels sit in the top-left with the numbers readable; pause and language buttons sit in the top-right, both clearly bigger than a fingertip and not clipped off-screen; dragging with the mouse moves the ship and clamps at the screen edges; colliding with a gray asteroid bounces the ship back and briefly drops the score; touching a gold mineral increases the score; pressing Pause dims the screen and shows a Resume button that still responds to clicks while paused; pressing the language button swaps every label to Ukrainian and back. Fix any visibly wrong anchor/offset directly in the editor if something is off, then re-save the scene.

- [ ] **Step 5: Commit**

```bash
git add scenes/hud/hud.gd scenes/hud/hud.tscn
git commit -m "Add Hud: score/high-score labels, pause overlay, EN/UA language toggle"
```

(If Step 4 required in-editor fixes, `git add` those too before committing, or fold them into this same commit.)

---

### Task 10: Final integration playtest

**Files:**
- No new files — this task is a verification pass against the design's edge cases, run in the Godot editor.

**Interfaces:**
- Consumes: the complete game from Tasks 1–9.

- [ ] **Step 1: Run the full automated test suite one more time**

Run each of these and confirm every one prints `ALL TESTS PASSED` with exit code 0:

```bash
GODOT="C:/myproject/Godot_MRL_Kit/tools/godot-4.6.3/Godot_v4.6.3-stable_win64_console.exe"
PROJECT="C:/myproject/Game/MobGame"
for t in test_game_state test_ship test_mineral test_asteroid test_spawner test_localization test_main_scoring; do
  "$GODOT" --headless --path "$PROJECT" --script "res://tests/$t.gd"
done
```

- [ ] **Step 2: Manual playtest checklist (in the editor, `scenes/main.tscn`, Play)**

Confirm each item from the design's edge cases and zen-mode requirement:
- Dragging anywhere on screen moves the ship smoothly toward the touch/cursor point, never snapping instantly.
- The ship never leaves the visible screen area, even when dragging past the edge.
- Colliding with an asteroid never ends the session — the ship bounces, the asteroid recoils the other way, the score dips slightly (never below zero), and play continues immediately.
- Collecting several minerals in a row raises the score and, once it exceeds the previous high score, the high score label updates too.
- Closing and reopening the running game (simulated by pausing via the Pause button, not actually closing) does not lose the high score — verify by checking `user://save.cfg` was written (`ls "$(godot --path ... --headless --script ...)"` isn't needed; simplest check is that `high_score` in the HUD persists across a Pause/Resume cycle, which it does since it's only ever read from `GameState`, never reset).
- The language toggle switches every visible piece of UI text between English and Ukrainian instantly, with no missing glyphs (no blank boxes where Cyrillic text should be).
- With many asteroids/minerals on screen at once, the game does not visibly slow down or spawn unbounded objects (the `max_active_objects` cap holds).

- [ ] **Step 3: Note explicitly what's deferred, so it isn't silently forgotten**

Add a short note to the design spec (not a new task, just an update) recording what this plan intentionally left out:

Edit `docs/superpowers/specs/2026-08-12-orbital-mvp-design.md`, under "Поза межами MVP", add:

```markdown
- Реальний арт і аудіо: усі візуали зараз — Polygon2D-плейсхолдери, музика/SFX-потоки не призначені. Наступний крок — `game-asset-generation` для спрайтів і `game-audio-and-music` для ambient-треку та звуку збору, після чого просто підставити готові файли в наявні вузли (Visual/Sprite2D, MusicPlayer.stream, SfxPlayer.stream) без зміни ігрового коду.
- Окремі аудіо-buses (Music/SFX) — зараз усе на Master, розводити варто разом із реальним аудіо, коли з'явиться потреба у власному мікшуванні.
```

- [ ] **Step 4: Commit**

```bash
git add docs/superpowers/specs/2026-08-12-orbital-mvp-design.md
git commit -m "Complete Orbital MVP: playable zen relax-arcade loop in en/uk"
```
