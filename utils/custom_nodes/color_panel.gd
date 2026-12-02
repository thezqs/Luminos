class_name ColorPanel extends PanelContainer

func _ready() -> void:
	ThemeManager.principal_color_changed.connect(update_color)
	update_color()

func update_color() -> void:
	self_modulate = ThemeManager.principal_color
