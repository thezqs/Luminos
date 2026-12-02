@tool @abstract class_name PreviewTools extends Object

static var diagonal: float


## Dibuja una nota.
static func draw_note(canvas: CanvasItem, note: NoteData, note_y: float, step: float, \
		velocity: float, note_color: Color) -> void:

	match note.type:
		NoteData.Types.TAP:
			GameplayDraw.draw_tap_note(canvas, note_y, note_color, diagonal)

		NoteData.Types.CATCH:
			GameplayDraw.draw_catch_note(canvas, note_y, note_color, diagonal)

		NoteData.Types.HOLD:
			var length: float = note.get_length(step) * velocity
			GameplayDraw.draw_hold_note(canvas, note_y, length, diagonal, note_color)


## Dibuja todas las notas de un carril.
static func draw_lane_notes(canvas: CanvasItem, lane: LaneData, step: float, no_static: bool) -> void:
	var min_note_idx: float = AnimTools.get_interval_idx(lane.notes, step)
	var note_color: Color = lane.get_notes_color(step)

	if min_note_idx > 0:
		var min_note: NoteData = lane.notes[min_note_idx - 1]

		if min_note.type == NoteData.Types.HOLD and min_note.end_step > step:
			min_note_idx -= 1

	for note_idx: int in range(min_note_idx, lane.notes.size()):
		var note: NoteData = lane.notes[note_idx]

		var velocity: float = (diagonal * lane.get_scroll_velocity(step)) / 100
		var note_y: float = (step - note.step) * velocity
		note_y = min(note_y, 0.0)

		if note.is_static:
			if no_static:
				continue

			note_y = 0.0

		if -note_y > diagonal:
			break

		PreviewTools.draw_note(canvas, note, note_y, step, velocity, note_color)


## Dibuja el Track de un carril
static func draw_lane_track(canvas: CanvasItem, lane: LaneData, step: float) -> void:
	var track_color: Color = lane.get_path_color(step)

	if is_zero_approx(track_color.a):
		return

	var track_width: float = lane.get_path_width(step)

	if track_width < 0 or is_zero_approx(track_width):
		return

	GameplayDraw.draw_line(canvas, track_color, diagonal, track_width)


## Dibuja el Target de un carril
static func draw_lane_target(canvas: CanvasItem, lane: LaneData, step: float) -> void:
	var target_color: Color = lane.get_target_color(step)

	if is_zero_approx(target_color.a):
		return

	GameplayDraw.draw_target(canvas, target_color, diagonal)


static func detect_hits(chart: Chart, from_step: float, to_step: float) -> void:
	for layer: Layer in chart.layers:

		var seg_idx: int = layer.get_segment_idx(from_step)
		if seg_idx < 0:
			seg_idx = 0

		while seg_idx < layer.segments.size():
			var segment: Segment = layer.segments[seg_idx]

			if segment.start_step > to_step:
				break

			_detect_segment_hits(segment, from_step, to_step)
			seg_idx += 1


static func detect_pattern_hits(pattern: Pattern, from_step: float, to_step: float) -> void:
	if pattern == null:
		return

	for lane: LaneData in pattern.lanes:
		if lane == null:
			continue
		var idx: int = AnimTools.get_interval_idx(lane.notes, from_step)
		if idx < 0:
			idx = 0
		while idx < lane.notes.size():
			var note: NoteData = lane.notes[idx]
			if note.step > to_step:
				break
			if note.step > from_step:
				_play_note_sfx(note)
			idx += 1


static func _detect_segment_hits(segment: Segment, from_step: float, to_step: float) -> void:
	var pattern: Pattern = segment.pattern
	if pattern == null:
		return

	var pat_len: float = pattern.length
	if pat_len <= 0.0:
		return

	var first_rep: int = max(0, int((from_step - segment.start_step) / pat_len) - 1)
	var last_rep: int  = min(segment.repeat, int((to_step - segment.start_step) / pat_len) + 1)

	for rep: int in range(first_rep, last_rep + 1):
		var rep_start: float = segment.start_step + rep * pat_len
		detect_pattern_hits(pattern, from_step - rep_start, to_step - rep_start)


static func _play_note_sfx(note: NoteData) -> void:
	if note.is_cosmetic:
		return

	match note.type:
		NoteData.Types.TAP:
			ChartEditor.play_sfx(SfxManager.SfxType.NOTE_TAP)
		NoteData.Types.CATCH:
			ChartEditor.play_sfx(SfxManager.SfxType.NOTE_CACTH)
		NoteData.Types.HOLD:
			ChartEditor.play_sfx(SfxManager.SfxType.NOTE_TAP)
