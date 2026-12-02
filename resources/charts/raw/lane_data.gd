@tool class_name LaneData extends Resource

@export var position: Array[Keyframe] = []
@export var rotation: Array[Keyframe] = []

@export var path_color: Array[Keyframe] = []
@export var path_width: Array[Keyframe] = []

@export var target_color: Array[Keyframe] = []

@export var scroll_velocity: Array[Keyframe] = []
@export var notes_color: Array[Keyframe] = []

@export var notes: Array[NoteData] = []


func get_target_color(time: float) -> Color:
	return AnimTools.get_value(target_color, time, Color.WHITE)


func get_position(time: float) -> Vector2:
	return AnimTools.get_value(position, time, Vector2.ZERO)


func get_rotation(time: float) -> float:
	return AnimTools.get_value(rotation, time, 0)


func get_path_color(time: float) -> Color:
	return AnimTools.get_value(path_color, time, Color.WHITE)


func get_path_width(time: float) -> float:
	return AnimTools.get_value(path_width, time, 5)


func get_scroll_velocity(time: float) -> float:
	return AnimTools.get_value(scroll_velocity, time, 2)


func get_notes_color(time: float) -> Color:
	return AnimTools.get_value(notes_color, time, Color.WHITE)
