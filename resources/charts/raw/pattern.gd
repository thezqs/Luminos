@tool class_name Pattern extends Resource

@export var name: String:
	set(new):
		name = new
		emit_changed()

@export var lanes: Array[LaneData] = []

@export var length: float = 0:
	set(new):
		length = new
		emit_changed()
