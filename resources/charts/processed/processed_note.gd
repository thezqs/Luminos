@abstract class_name ProcessedNote extends RefCounted

@warning_ignore("unused_signal")
signal emit_particles(judgament: Game.Judgament)

var judgment: Game.Judgament = Game.Judgament.MISS

var step: float = 0.0

var is_static: bool = false
var is_cosmetic: bool = false
var y: float = 0.0

@abstract func draw(canvas: CanvasItem, scroll_velocity: float) -> void

func handle_just_pressed() -> bool: return false
func just_pressed() -> void: pass

func handle_pressed() -> bool: return false
func pressed() -> void: pass

func handle_just_released() -> bool: return false
func just_released() -> void: pass

func handle_released() -> bool: return false
func released() -> void: pass

@abstract func should_continue() -> bool

func get_judgment() -> Game.Judgament:
	return judgment

func get_y_position(scroll_velocity: float) -> float:
	if is_static:
		return 0.0

	return (Game.current_step - step) * scroll_velocity

func judge() -> Game.Judgament:
	var diff: float = get_abs_diff()

	if diff < Game.PERFECT_WINDOW:
		return Game.Judgament.PERFECT
	elif diff < Game.GOOD_WINDOW:
		return Game.Judgament.GOOD
	return Game.Judgament.BAD

func get_diff() -> float:
	var current_step: float = Game.current_step
	return Game.to_seconds(current_step - step)

func get_abs_diff() -> float:
	return absf(get_diff())
