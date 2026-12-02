class_name SongNode extends Node2D

signal pressed(metadata: ChartMetadata)

@onready var texture_rect: TextureRect = $PanelContainer/TextureRect
@onready var line: Node2D = $DrawLine
@onready var lock_panel: PanelContainer = $PanelContainer/LockPanel

var metadata: ChartMetadata

func _ready() -> void:
	if metadata == null:
		return

	position = metadata.position
	texture_rect.texture = metadata.cover

	line.to = Vector2.INF

	if metadata.previous != null:
		if SaveManager.is_completed(metadata.previous.chart_id):
			line.to = metadata.previous.position
		else:
			lock_panel.show()

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not event is InputEventMouseButton:
		return

	event = event as InputEventMouseButton

	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	get_viewport().set_input_as_handled()

	if event.is_released():
		if metadata.previous != null:
			if not SaveManager.is_completed(metadata.previous.chart_id):
				return

		pressed.emit(metadata)
