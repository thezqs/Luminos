@tool class_name LaneTrack extends FoldableContainer

@export var tracks: Dictionary[StringName, KeyframeTrack] = {}

# @onready var notes: NotePanel = $VBoxContainer/Notes

var data: LaneData:
	set(new):
		if data != null:
			data.changed.disconnect(_on_data_changed)

		data = new

		if data != null:
			data.changed.connect(_on_data_changed)

		if is_node_ready():
			_on_data_changed()


func _ready() -> void:
	_on_data_changed()


func _on_data_changed() -> void:
	if data == null:
		return

	for prop_track: StringName in tracks:
		var track: KeyframeTrack = tracks[prop_track]

		var keyframes = data.get(prop_track) as Array[Keyframe]

		if keyframes == null:
			printerr("la propiedad ", prop_track, " no existe")
			continue

		if not keyframes is Array[Keyframe]:
			printerr("la propiedad ", prop_track, " no es un Array[Keyframe]")
			continue

		track.set_data(keyframes)

	# notes.set_data(data.notes)
