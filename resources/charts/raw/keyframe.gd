@tool class_name Keyframe extends Resource

@export var step: float = 0.0:
	set(new):
		step = new
		emit_changed()

@export var easing: float = 1
@export var value: Variant
