@tool class_name LayerPanel extends FoldableContainer

@onready var popup_menu: PopupMenu = $PopupMenu
@onready var container: Container = %Container

const TRACK: PackedScene = preload("uid://dup3corgha55o")

var data: Layer

func _ready() -> void:
	if data == null:
		return

	for segment: Segment in data.segments:
		add_segment(segment)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var ms_event: InputEventMouseButton = event

		if ms_event.button_index == MOUSE_BUTTON_RIGHT:
			popup_menu.popup_on_parent(Rect2(ms_event.global_position, Vector2.ZERO))

func _on_popup_menu_index_pressed(index: int) -> void:
	match index:
		0:
			ChartEditor.current_chart.layers.erase(data)
			queue_free()

func add_segment(segment: Segment) -> void:
	var track_panel: LayerSegment = TRACK.instantiate()
	track_panel.data = segment
	track_panel.deleted.connect(_on_track_panel_deleted)
	container.add_child(track_panel)

func _on_track_panel_deleted(panel: LayerSegment) -> void:
	data.segments.erase(panel.data)
	panel.queue_free()

func _can_drop_data(at_position: Vector2, drop_data: Variant) -> bool:
	return drop_data is Pattern or drop_data is Segment

func _drop_data(at_position: Vector2, drop_data: Variant) -> void:
	if drop_data is Pattern:
		var segment := Segment.new()
		segment.pattern = drop_data

		var step: float = snappedf(at_position.x / ChartEditor.PX_PER_STEP, 1)
		segment.start_step = step

		add_segment(segment)
		data.segments.insert(data.get_segment_idx(segment.start_step) + 1, segment)

	elif drop_data is Segment:
		var step: float = snappedf(at_position.x / ChartEditor.PX_PER_STEP, 1)
		drop_data.start_step = step

		add_segment(drop_data)
		data.segments.insert(data.get_segment_idx(drop_data.start_step) + 1, drop_data)
