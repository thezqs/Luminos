@tool class_name Chart extends Resource

@export var bpm: float:
	set(new):
		bpm = new
		emit_changed()

@export var patterns: Array[Pattern] = []

@export var background_color: Array[Keyframe] = []
@export var layers: Array[Layer] = []

@export var audio: AudioStream:
	set(new):
		audio = new
		emit_changed()

@export var steps_per_beat: int = 4:
	set(new):
		steps_per_beat = new
		emit_changed()
