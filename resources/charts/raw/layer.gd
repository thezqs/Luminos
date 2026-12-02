@tool class_name Layer extends Resource

## Los segmentos estan ordenados por tiempo de inicio de menor a mayor.
@export var segments: Array[Segment] = []


func get_current_segment(step: float) -> Segment:
	var idx: float = get_segment_idx(step)

	if idx < 0 or idx >= segments.size():
		return null

	var segment: Segment = segments[idx]

	if segment == null:
		return null

	if step >= segment.get_end_step() or step < segment.start_step:
		return null

	return segment


func get_segment_idx(step: float) -> int:
	var best_idx: int = -1

	for i: int in segments.size():
		var segment: Segment = segments[i]

		if segment == null:
			continue

		if segment.start_step <= step:
			best_idx = i
		else:
			break

	return best_idx
