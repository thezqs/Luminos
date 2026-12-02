@tool class_name NotePanel extends Panel

var is_mouse_entered: bool = false

var data: Array[NoteData]:
	set = set_data

func _process(_delta: float) -> void:
	if not visible:
		return

	queue_redraw()

func _draw() -> void:
	for note: NoteData in data:
		var px: float = note.step * ChartEditor.PX_PER_STEP
		var note_position := Vector2(px, size.y * 0.5)
		var radius := size.y * 0.4

		match note.type:
			NoteData.Types.TAP:
				_draw_tap(note_position)
			NoteData.Types.CATCH:
				draw_circle(note_position, radius, Color.YELLOW, true, -1, true)
			NoteData.Types.HOLD:
				var note_end_position := Vector2(note.end_step * ChartEditor.PX_PER_STEP, size.y * 0.5)

				draw_circle(note_end_position, radius, Color.WHITE, true, -1, true)
				draw_line(note_position, note_end_position, Color.WHITE, radius * 2, true)

				draw_circle(note_position, radius, Color.WHITE, true, -1, true)

	if is_mouse_entered:
		var note_pos := Vector2(snappedf(get_local_mouse_position().x, ChartEditor.PX_PER_STEP), size.y * 0.5)
		_draw_tap(note_pos, 0.5)


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return

	var mb: InputEventMouseButton = event

	match mb.button_index:
		MOUSE_BUTTON_LEFT:
			var step: float = mb.position.x / ChartEditor.PX_PER_STEP
			var idx: int = AnimTools.get_nearest_idx(data, step)

			if idx >= 0 and idx < data.size():
				var keyframe: NoteData = data[idx]
				if absf(keyframe.step - step) < 0.5:
					EditorInterface.inspect_object(keyframe)
					return

			var keyframe: NoteData = NoteData.new()
			keyframe.step = snappedf(step, 1)
			add_note(keyframe)
			EditorInterface.inspect_object(keyframe)
		MOUSE_BUTTON_RIGHT:
			var step: float = mb.position.x / ChartEditor.PX_PER_STEP
			var idx: int = AnimTools.get_nearest_idx(data, step)

			if idx >= 0 and idx < data.size():
				var keyframe: NoteData = data[idx]
				if absf(keyframe.step - step) < 0.5:
					data.remove_at(idx)
		_:
			return

	queue_redraw()

func set_data(new: Array[NoteData]) -> void:
	data = new
	queue_redraw()

func add_note(note: NoteData) -> void:
	data.insert(AnimTools.get_interval_idx(data, note.step), note)

func _on_mouse_exited() -> void:
	is_mouse_entered = false
	queue_redraw()

func _on_mouse_entered() -> void:
	is_mouse_entered = true

func _draw_tap(note_position: Vector2, multiplicer: float = 1) -> void:
	var radius: float = size.y * 0.4

	draw_circle(note_position, radius, Color.WHITE * multiplicer, true, -1, true)
