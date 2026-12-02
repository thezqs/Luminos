@tool class_name NoteData extends Resource

enum Types {TAP, CATCH, HOLD}

@export var type: Types = Types.TAP

@export var step: float = 0.0:
	set(new):
		step = new
		emit_changed()

@export var end_step: float = 0
@export var is_static: bool = false
@export var is_cosmetic: bool = false


func get_length(target_step: float) -> float:
	if type != Types.HOLD:
		return -1.0

	return max(end_step - maxf(target_step, step), 0)


func get_y_position(target_step: float, scroll_velocity: float) -> float:
	if is_static:
		return 0.0

	return (target_step - step) * scroll_velocity
