extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
@onready var color_rect_2: ColorRect = $ColorRect2

func _ready() -> void:
	ThemeManager.principal_color_changed.connect(_color_changed)

	_color_changed()

func _color_changed() -> void:
	var color := ThemeManager.principal_color

	var shader: ShaderMaterial = color_rect.material
	shader.set_shader_parameter(&"highlight_color", color)

	var other_color: Color = color
	other_color.v -= 0.5

	shader.set_shader_parameter(&"bg_color", other_color)
	shader = color_rect_2.material
	shader.set_shader_parameter(&"vignette_color", color)
