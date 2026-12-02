@tool class_name LaneContainer extends VBoxContainer

const LANE = preload("uid://d1vtc8wdg1t4x")
const LANE_HEAD = preload("uid://dlsn24yijj6j4")

@onready var lane_track_header_container: VBoxContainer = %LaneTrackHeaderContainer

var lane_count: int = 0

func update() -> void:
	for lane: LaneTrack in get_children():
		lane.queue_free()

	for lane_head: LaneTrackHead in lane_track_header_container.get_children():
		lane_head.queue_free()

	if ChartEditor.current_pattern == null or ChartEditor.current_chart == null:
		return

	custom_minimum_size.x = (
		ChartEditor.current_pattern.length * ChartEditor.PX_PER_STEP
	)

	lane_count = 0

	for lane: LaneData in ChartEditor.current_pattern.lanes:
		add_lane(lane)


func add_lane(lane: LaneData = null) -> void:
	if ChartEditor.current_pattern == null:
		return

	if lane == null:
		lane = LaneData.new()
		ChartEditor.current_pattern.lanes.append(lane)

	var lane_track: LaneTrack = LANE.instantiate()
	var lane_track_head: LaneTrackHead = LANE_HEAD.instantiate()

	lane_track.data = lane
	lane_track_head.lane_track = lane_track

	add_child(lane_track)
	lane_track_header_container.add_child(lane_track_head)

	lane_count += 1
	lane_track_head.title = "Lane " + str(lane_count)


func _on_lane_deleted(lane_panel: LaneTrack) -> void:
	ChartEditor.current_pattern.lanes.erase(lane_panel.data)
	lane_panel.queue_free()
