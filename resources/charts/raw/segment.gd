@tool class_name Segment extends Resource


@export var pattern: Pattern:
	set(new):
		if pattern != null:
			pattern.changed.disconnect(emit_changed)

		pattern = new

		if pattern != null:
			pattern.changed.connect(emit_changed)

		emit_changed()


@export var start_step: float = 0:
	set(new):
		start_step = max(0, new)
		emit_changed()


@export var repeat: int = 0:
	set(new):
		repeat = max(0, new)
		emit_changed()


func get_end_step() -> float:
	if pattern == null:
		return -1

	var total_length: float = pattern.length * (repeat + 1)
	return start_step + total_length
