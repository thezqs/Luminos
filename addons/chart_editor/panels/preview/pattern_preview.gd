@tool class_name PatternPreview extends Control

const NOTE_SCROLL_SPEED: float = 50.0
const LANE_SCALE: float = 0.01

var last_step: float = -1
var diagonal: float


func _process(_delta: float) -> void:
	if ChartEditor.current_pattern == null or not visible:
		return

	PreviewTools.diagonal = GameplayDraw.get_diagonal(size)
	PreviewTools.detect_pattern_hits(ChartEditor.current_pattern, last_step, ChartEditor.current_pattern_step)
	last_step = ChartEditor.current_pattern_step
	queue_redraw()


func _draw() -> void:
	if ChartEditor.current_pattern == null:
		return

	for lane: LaneData in ChartEditor.current_pattern.lanes:
		if lane == null:
			continue
		_draw_lane(lane, ChartEditor.current_pattern_step)


func _draw_lane(lane: LaneData, step: float) -> void:
	var lane_position: Vector2 = (lane.get_position(step) * 0.01) * size
	var lane_rotation: float = deg_to_rad(lane.get_rotation(step))

	draw_set_transform(lane_position, lane_rotation)

	PreviewTools.draw_lane_track(self, lane, step)
	PreviewTools.draw_lane_notes(self, lane, step, false)
	PreviewTools.draw_lane_target(self, lane, step)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
