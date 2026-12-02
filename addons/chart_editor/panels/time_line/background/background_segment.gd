@tool class_name BackgroundSegment extends PanelContainer

signal deleted(panel: BackgroundSegment)

enum DRAG_MODE { NONE, MOVE, RESIZE_LEFT, RESIZE_RIGHT }

const EDGE_GRAB_PX := 15
const MIN_SIZE_PX := 4.0

var data: ChartBackground:
	set(new):
		if data != null:
			data.changed.disconnect(_on_data_changed)

		data = new

		if data != null:
			data.changed.connect(_on_data_changed)

		if is_node_ready():
			_on_data_changed()

@onready var popup_menu: PopupMenu = $PopupMenu
@onready var uniforms: VBoxContainer = %Uniforms


var _drag_mode: DRAG_MODE = DRAG_MODE.NONE
var _drag_start_mouse_x: float = 0.0
var _drag_start_pos_x: float = 0.0
var _drag_start_size_x: float = 0.0


func _ready() -> void:
	_on_data_changed()


func _on_data_changed() -> void:
	if data == null:
		return

	position.x = data.start * ChartEditor.PX_PER_STEP
	size.x = abs(data.end - data.start) * ChartEditor.PX_PER_STEP




func _get_drag_data(at_position: Vector2) -> Variant:
	if at_position.y > 15:
		return

	var preview := Panel.new()

	preview.custom_minimum_size.y = size.y
	preview.custom_minimum_size.x = size.x

	var label := Label.new()
	label.text = data.pattern.name

	preview.add_child(label)
	set_drag_preview(preview)

	return data

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		if is_drag_successful():
			deleted.emit(self)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event

		if mb.button_index == MOUSE_BUTTON_RIGHT:
			popup_menu.popup_on_parent(Rect2(mb.global_position, Vector2.ZERO))
			accept_event()

		if mb.button_index != MOUSE_BUTTON_LEFT:
			return

		if mb.is_pressed():
			_begin_drag(mb.position.x, mb.global_position.x)
		else:
			_end_drag()

		accept_event()
	elif event is InputEventMouseMotion and _drag_mode != DRAG_MODE.NONE:
		_update_drag(event.global_position.x)
		accept_event()


func _on_popup_menu_index_pressed(index: int) -> void:
	deleted.emit(self)


func _begin_drag(local_x: float, global_x: float) -> void:
	_drag_start_mouse_x = global_x
	_drag_start_pos_x = position.x
	_drag_start_size_x = size.x

	if local_x < EDGE_GRAB_PX:
		_drag_mode = DRAG_MODE.RESIZE_LEFT
	elif local_x > size.x - EDGE_GRAB_PX:
		_drag_mode = DRAG_MODE.RESIZE_RIGHT
	else:
		_drag_mode = DRAG_MODE.MOVE


func _update_drag(global_x: float) -> void:
	var delta: float = global_x - _drag_start_mouse_x

	match _drag_mode:
		DRAG_MODE.MOVE:
			position.x = maxf(0.0, _drag_start_pos_x + delta)

		DRAG_MODE.RESIZE_LEFT:
			var new_start_pos: float = _drag_start_pos_x + delta

			var new_pos: float = clampf(new_start_pos, 0.0,
			_drag_start_pos_x + _drag_start_size_x - MIN_SIZE_PX
			)

			position.x = new_pos
			size.x = _drag_start_size_x + (_drag_start_pos_x - new_pos)

		DRAG_MODE.RESIZE_RIGHT:
			size.x = maxf(_drag_start_size_x + delta, MIN_SIZE_PX)


func _end_drag() -> void:
	if data == null or data.pattern == null:
		return

	_drag_mode = DRAG_MODE.NONE

	var start_step: float = snappedf(position.x / ChartEditor.PX_PER_STEP, 1.0)
	var end_step: float = snappedf((position.x + size.x) / ChartEditor.PX_PER_STEP, 1.0)

	if end_step <= start_step:
		end_step = start_step + 1.0

	data.end = end_step
	data.start = start_step

	position.x = data.start * ChartEditor.PX_PER_STEP
	size.x = abs(data.end - data.start) * ChartEditor.PX_PER_STEP
