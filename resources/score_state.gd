class_name ScoreState extends Resource

@export var miss: int = 0:
	set(new):
		miss = new
		emit_changed()

@export var good: int = 0:
	set(new):
		good = new
		emit_changed()

@export var perfect: int = 0:
	set(new):
		perfect = new
		emit_changed()

@export var bad: int = 0:
	set(new):
		bad = new
		emit_changed()


func reset() -> void:
	miss = 0
	bad = 0
	good = 0
	perfect = 0


func add(judgment: Game.Judgament) -> void:
	match judgment:
		Game.Judgament.GOOD:
			add_good()
		Game.Judgament.PERFECT:
			add_perfect()
		Game.Judgament.MISS:
			add_miss()
		Game.Judgament.BAD:
			add_bad()


func add_miss() -> void:
	miss += 1


func add_good() -> void:
	good += 1


func add_perfect() -> void:
	perfect += 1


func add_bad() -> void:
	bad += 1


func total() -> int:
	return miss + bad + good + perfect


func accuracy() -> float:
	if total() == 0: return 1.0
	return (perfect + good * 0.5) / total()


func grade_string() -> String:
	var a := accuracy()

	if bad == 0 and miss == 0 and good == 0:
		return "PERFECT"

	if bad == 0 and miss == 0:
		return "FULL"

	if a >= 0.75:
		return "S"

	if a >= 0.50:
		return "A"

	if a >= 0.33:
		return "B"

	if a >= 0.16:
		return "C"

	return "F"

func grade() -> Game.Grade:
	var a := accuracy()

	if bad == 0 and miss == 0 and good == 0:
		return Game.Grade.PERFECT

	if bad == 0 and miss == 0:
		return Game.Grade.FULL

	if a >= 0.75:
		return Game.Grade.S

	if a >= 0.50:
		return Game.Grade.A

	if a >= 0.33:
		return Game.Grade.B

	if a >= 0.16:
		return Game.Grade.C

	return Game.Grade.F
