@tool class_name LaneTrackHead extends PanelContainer

@onready var foldable_container: FoldableContainer = %FoldableContainer

var lane_track: LaneTrack
var title: String:
	set(new):
		if not is_node_ready():
			return

		foldable_container.title = new
