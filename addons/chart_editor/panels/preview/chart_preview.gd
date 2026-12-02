@tool class_name ChartPreview extends Control

const NOTE_SCROLL_SPEED: float = 50.0
const LANE_SCALE: float = 0.01

var last_step: float = -1
var diagonal: float

func _process(_delta: float) -> void:
	if ChartEditor.current_chart == null or not visible:
		return

	PreviewTools.diagonal = GameplayDraw.get_diagonal(size)

	PreviewTools.detect_hits(ChartEditor.current_chart, last_step, ChartEditor.current_global_step)
	last_step = ChartEditor.current_global_step

	queue_redraw()


func _draw() -> void:
	if ChartEditor.current_chart == null:
		return

	for layer: Layer in ChartEditor.current_chart.layers:
		draw_layer(layer, ChartEditor.current_global_step)


func draw_layer(layer: Layer, step: float) -> void:
	var current_segment: Segment = layer.get_current_segment(step)

	if current_segment != null:
		draw_segment(current_segment, step)

	var current_segment_idx: int = layer.get_segment_idx(step) + 1

	while current_segment_idx != layer.segments.size():
		var segment: Segment = layer.segments.get(current_segment_idx)

		if segment.start_step > step + 32:
			break

		var pattern: Pattern = segment.pattern

		if pattern == null:
			return

		var local_step: float = step - segment.start_step

		draw_pattern(pattern, local_step, true)

		var repeat: int = local_step / pattern.length

		while not repeat == segment.repeat:
			local_step -= pattern.length
			repeat += 1

			draw_pattern(pattern, local_step, true)

		current_segment_idx += 1

func draw_segment(segment: Segment, step: float, notes_only: bool = false) -> void:
	var pattern: Pattern = segment.pattern

	if pattern == null:
		return

	var local_step: float = step - segment.start_step

	var repeat_local_step: float = fmod(local_step, pattern.length)

	var repeat: int = local_step / pattern.length

	draw_pattern(pattern, repeat_local_step, notes_only)

	while not repeat == segment.repeat:
		repeat_local_step -= pattern.length
		repeat += 1

		draw_pattern(pattern, repeat_local_step, true)

func draw_pattern(pattern: Pattern, step: float, notes_only: bool = false) -> void:
	for lane: LaneData in pattern.lanes:
		if lane == null:
			continue

		_draw_lane(lane, step, notes_only)


func _draw_lane(lane: LaneData, step: float, notes_only: bool = false) -> void:
	var lane_position: Vector2 = (lane.get_position(step) * 0.01) * size
	var lane_rotation: float = deg_to_rad(lane.get_rotation(step))

	draw_set_transform(lane_position, lane_rotation)

	if not notes_only:
		PreviewTools.draw_lane_track(self, lane, step)

	PreviewTools.draw_lane_notes(self, lane, step, notes_only)

	if not notes_only:
		PreviewTools.draw_lane_target(self, lane, step)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
