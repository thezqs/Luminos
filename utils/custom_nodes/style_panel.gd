class_name StylePanel extends PanelContainer

func _ready() -> void:
	add_theme_stylebox_override("panel", ThemeManager.theme_stylebox)
