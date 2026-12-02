class_name ProcessedLayer extends RefCounted

const MARGIN: float = 32.0

var lanes: Array[ProcessedLane]
var min_lane_idx: int = 0

func update() -> void:
	while min_lane_idx < lanes.size():
		var min_lane: ProcessedLane = lanes[min_lane_idx]
		if min_lane.end_step + MARGIN < Game.current_step:
			min_lane_idx += 1
		else:
			break

	var total_lanes: int = lanes.size() - min_lane_idx

	for local_idx: int in total_lanes:
		var lane_idx: int = local_idx + min_lane_idx
		var lane: ProcessedLane = lanes[lane_idx]

		if lane.start_step - MARGIN > Game.current_step:
			break

		if lane.end_step + MARGIN < Game.current_step:
			continue

		lane.update()

func draw(canvas: CanvasItem, size: Vector2) -> void:
	var total_lanes: int = lanes.size() - min_lane_idx

	for local_idx: int in total_lanes:
		var lane_idx: int = local_idx + min_lane_idx
		var lane: ProcessedLane = lanes[lane_idx]

		if lane.start_step - MARGIN > Game.current_step:
			break

		if lane.end_step + MARGIN < Game.current_step:
			continue

		var only_notes: bool = (
			Game.current_step < lane.start_step or
			Game.current_step > lane.end_step
		)

		lane.draw(canvas, size, only_notes)
