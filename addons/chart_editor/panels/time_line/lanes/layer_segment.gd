@tool class_name LayerSegment extends Panel

signal deleted(panel: LayerSegment)

enum DRAG_MODE { NONE, MOVE, RESIZE_LEFT, RESIZE_RIGHT }

const EDGE_GRAB_PX := 15
const MIN_SIZE_PX := 4.0

var data: Segment:
	set(new):
		if data != null:
			data.changed.disconnect(_on_data_changed)

		data = new

		if data != null:
			data.changed.connect(_on_data_changed)

		if is_node_ready():
			_on_data_changed()

@onready var popup_menu: PopupMenu = $PopupMenu
@onready var label_name: Label = $LabelName

var _drag_mode: DRAG_MODE = DRAG_MODE.NONE
var _drag_start_mouse_x: float = 0.0
var _drag_start_pos_x: float = 0.0
var _drag_start_size_x: float = 0.0

var is_drag_data: bool = false

func _ready() -> void:
	_on_data_changed()
	queue_redraw()


func _on_data_changed() -> void:
	if data == null:
		return

	position.x = data.start_step * ChartEditor.PX_PER_STEP
	size.x = abs(data.get_end_step() - data.start_step) * ChartEditor.PX_PER_STEP

	label_name.text = data.pattern.name

	queue_redraw()


func _draw() -> void:
	if data == null:
		return

	var pattern_px: float = data.pattern.length * ChartEditor.PX_PER_STEP
	if pattern_px <= 0.0:
		return

	if size.x > pattern_px:
		var rect := Rect2(Vector2(pattern_px, 0), Vector2(size.x - pattern_px, size.y))
		draw_rect(rect, Color(0, 0, 0, 0.5), true, -1, false)

		var extra_patterns: int = int(snappedf(size.x - pattern_px, 1) / pattern_px)
		for i: int in range(extra_patterns + 1):
			var x: float = pattern_px + i * pattern_px
			draw_line(Vector2(x, 0), Vector2(x, size.y), Color(1,1,1,0.5), 3, true)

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

	is_drag_data = true

	return data

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and is_drag_data:
		if is_drag_successful():
			deleted.emit(self)

		is_drag_data = false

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

	queue_redraw()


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

	queue_redraw()


func _end_drag() -> void:
	if data == null or data.pattern == null:
		return

	_drag_mode = DRAG_MODE.NONE

	var start_step: float = snappedf(position.x / ChartEditor.PX_PER_STEP, 1.0)
	var end_step: float = snappedf((position.x + size.x) / ChartEditor.PX_PER_STEP, 1.0)

	if end_step <= start_step:
		end_step = start_step + 1.0

	# ancho = abs(inicio - final)
	# plays = ancho / pattern.length.
	var plays: float = absf(start_step - end_step) / data.pattern.length
	data.repeat = max(0, snappedi(plays, 1) - 1)
	data.start_step = start_step

	queue_redraw()
