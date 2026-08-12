extends Node

signal score_changed(score: int, high_score: int)

const SPEED_LEVEL_SCORE_STEP := 100
const SPEED_LEVEL_BONUS := 0.08
const SPEED_MULTIPLIER_CAP := 2.0

var save_path: String = "user://save.cfg"
var score: int = 0
var high_score: int = 0

static func speed_multiplier_for_score(current_score: int) -> float:
	var level: int = current_score / SPEED_LEVEL_SCORE_STEP
	var multiplier: float = 1.0 + level * SPEED_LEVEL_BONUS
	return min(multiplier, SPEED_MULTIPLIER_CAP)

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

func lose_minerals(percent: float) -> int:
	var lost := int(ceil(score * clampf(percent, 0.0, 1.0)))
	add_score(-lost)
	return lost

func speed_multiplier() -> float:
	return speed_multiplier_for_score(score)

func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "high_score", high_score)
	cfg.save(save_path)

func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return
	high_score = cfg.get_value("progress", "high_score", 0)
