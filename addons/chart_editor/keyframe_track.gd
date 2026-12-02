@tool class_name KeyframeTrack extends Panel

@export var type: Variant.Type

var data: Array[Keyframe]:
	set = set_data


func _draw() -> void:
	for keyframe: Keyframe in data:
		var px: float = keyframe.step * ChartEditor.PX_PER_STEP

		draw_circle(Vector2(px, size.y * 0.5), size.y / 3, Color.WHITE, true, -1, true)


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return

	var mb: InputEventMouseButton = event

	match mb.button_index:
		MOUSE_BUTTON_LEFT:
			var step: float = mb.position.x / ChartEditor.PX_PER_STEP
			var idx: int = AnimTools.get_nearest_idx(data, step)

			if idx >= 0 and idx < data.size():
				var keyframe: Keyframe = data[idx]
				if absf(keyframe.step - step) < 0.5:
					EditorInterface.inspect_object(keyframe)
					return

			var keyframe: Keyframe = Keyframe.new()
			keyframe.step = snappedf(step, 1)

			if data.is_empty():
				keyframe.value = type_convert(null, type)
			else:
				keyframe.value = data[-1].value
				keyframe.easing = data[-1].easing

			add_keyframe(keyframe)
			EditorInterface.inspect_object(keyframe)
		MOUSE_BUTTON_RIGHT:
			var step: float = mb.position.x / ChartEditor.PX_PER_STEP
			var idx: int = AnimTools.get_nearest_idx(data, step)

			if idx >= 0 and idx < data.size():
				var keyframe: Keyframe = data[idx]
				if absf(keyframe.step - step) < 0.5:
					data.remove_at(idx)
		_:
			return

	queue_redraw()


func add_keyframe(keyframe: Keyframe) -> void:
	data.insert(AnimTools.get_interval_idx(data, keyframe.step), keyframe)


func set_data(new: Array[Keyframe]) -> void:
	data = new
	queue_redraw()
