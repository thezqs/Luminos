@tool class_name PatternLibrary extends EditorDock

@onready var list: ItemList = %List
@onready var popup_menu: PopupMenu = %PopupMenu

@onready var rename_window: Window = $RenameWindow
@onready var pattern_rename_line_edit: LineEdit = %PatternRenameLineEdit

@onready var add_window: Window = $AddWindow
@onready var pattern_name_line_edit: LineEdit = %PatternNameLineEdit

var pattern_cliked: Pattern

func update_pattern_list() -> void:
	list.clear()

	for pattern: Pattern in ChartEditor.current_chart.patterns:
		list.add_item(pattern.name)

func _ready() -> void:
	ChartEditor.current_chart_changed.connect(_on_current_chart_changed)
	_on_current_chart_changed()

func _on_current_chart_changed() -> void:
	list.clear()

	if ChartEditor.current_chart == null:
		return

	update_pattern_list()

# Luego implementare la búsqueda
func _on_search_text_changed(new_text: String) -> void:
	pass

func _on_list_item_clicked(index: int, at_position: Vector2, mouse_button_index: int) -> void:
	pattern_cliked = ChartEditor.current_chart.patterns.get(index)

	if pattern_cliked == null:
		push_error("El patron seleccionado es null")
		return

	if mouse_button_index == MOUSE_BUTTON_RIGHT:
		popup_menu.popup_on_parent(Rect2i(get_global_mouse_position(), Vector2.ZERO))
	elif mouse_button_index == MOUSE_BUTTON_LEFT:
		ChartEditor.set_current_pattern(pattern_cliked)
		EditorInterface.inspect_object(pattern_cliked)
		list.select(index)


func _on_popup_menu_id_pressed(id: int) -> void:
	match id:
		0:
			ChartEditor.current_chart.patterns.append(pattern_cliked.duplicate(true))
		1:
			rename_window.popup_centered()
		2:
			ChartEditor.current_chart.patterns.erase(pattern_cliked)
			if ChartEditor.current_pattern == pattern_cliked:
				ChartEditor.set_current_pattern(null)

	update_pattern_list()

func crate_pattern(pattern_name: String = "") -> void:
	if pattern_name.is_empty():
		pattern_name = pattern_name_line_edit.text

	var pattern := Pattern.new()
	pattern.name = pattern_name
	pattern.length = ChartEditor.current_chart.steps_per_beat
	pattern.lanes.append(LaneData.new())
	ChartEditor.current_chart.patterns.append(pattern)
	ChartEditor.set_current_pattern(pattern)

	update_pattern_list()
	add_window.hide()

func rename_pattern(new_pattern_name: String = "") -> void:
	if new_pattern_name.is_empty():
		new_pattern_name= pattern_rename_line_edit.text

	pattern_cliked.name = new_pattern_name
	update_pattern_list()
	rename_window.hide()
