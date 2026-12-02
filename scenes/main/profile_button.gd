class_name PorfileButton extends PanelContainer

func _ready() -> void:
	pass

func _gui_input(event: InputEvent) -> void:
	if event.is_released() and event is InputEventMouseButton:
		var event_mb: InputEventMouseButton = event

		if not event_mb.button_index == MOUSE_BUTTON_LEFT:
			return
