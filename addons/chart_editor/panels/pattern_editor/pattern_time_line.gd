@tool class_name PatternTimeLine extends ScrollContainer

@onready var margin_container: MarginContainer = %MarginContainer


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_LEFT:
			scroll_horizontal -= ChartEditor.PX_PER_STEP
			accept_event()
		elif event.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
			scroll_horizontal += ChartEditor.PX_PER_STEP
			accept_event()


func _on_resized() -> void:
	if not is_node_ready():
		return

	margin_container.add_theme_constant_override(
		&"margin_left", size.x * 0.5
	)
	margin_container.add_theme_constant_override(
		&"margin_right", size.x * 0.5
	)
