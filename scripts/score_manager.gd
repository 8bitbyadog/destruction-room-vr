extends Node
class_name ScoreManager

signal score_changed(new_score: int)
signal combo_updated(combo: int, multiplier: int)

var score: int = 0
var combo: int = 0
var _combo_timer: float = 0.0

const COMBO_TIMEOUT := 2.0
const MAX_COMBO_MULTIPLIER := 5

const BASE_POINTS := {
	MaterialType.Type.GLASS: 100,
	MaterialType.Type.CERAMIC: 80,
	MaterialType.Type.METAL: 150,
	MaterialType.Type.WOOD: 50,
	MaterialType.Type.PLASTIC: 60,
	MaterialType.Type.STONE: 200,
	MaterialType.Type.RUBBER: 30,
	MaterialType.Type.FABRIC: 20,
}

func _process(delta: float) -> void:
	if combo > 0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			combo = 0
			combo_updated.emit(0, 1)

func add_destruction_score(material: MaterialType.Type) -> void:
	combo += 1
	_combo_timer = COMBO_TIMEOUT

	var multiplier := mini(combo, MAX_COMBO_MULTIPLIER)
	var base := BASE_POINTS.get(material, 50) as int
	var earned := base * multiplier

	score += earned
	score_changed.emit(score)
	combo_updated.emit(combo, multiplier)

func reset() -> void:
	score = 0
	combo = 0
	_combo_timer = 0.0
	score_changed.emit(0)
	combo_updated.emit(0, 1)

func get_grade() -> String:
	if score >= 10000: return "S"
	if score >= 7500:  return "A"
	if score >= 5000:  return "B"
	if score >= 2500:  return "C"
	return "D"
