@tool class_name PackButton extends PanelContainer

signal pressed(pack: Pack)

@export var cover: Texture2D:
	set(new):
		if is_node_ready():
			texture_rect.texture = new

		cover = new

@export var pack: Pack

@onready var panel_container: PanelContainer = $PanelContainer
@onready var texture_rect: TextureRect = $TextureRect

func _ready() -> void:
	texture_rect.texture = cover

func _gui_input(event: InputEvent) -> void:
	if event.is_released() and event is InputEventMouseButton:
		var mb: InputEventMouseButton = event

		if mb.button_index == MOUSE_BUTTON_LEFT:
			pressed.emit(pack)
