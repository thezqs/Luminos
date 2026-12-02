extends Node

signal principal_color_changed

var principal_color: Color = Color.CYAN:
	set(new):
		principal_color = new
		secondary_color = Color.WHITE.lerp(new, 0.2)

		theme_stylebox.border_color = principal_color
		theme_stylebox.bg_color = secondary_color

		principal_color_changed.emit()

var secondary_color: Color = Color.WHITE

var theme_stylebox := StyleBoxFlat.new()

func _init() -> void:
	theme_stylebox.border_color = principal_color
	theme_stylebox.bg_color = Color.WHITE.lerp(principal_color, 0.2)

	theme_stylebox.border_width_bottom = 3
	theme_stylebox.border_width_left = 3
	theme_stylebox.border_width_right = 3
	theme_stylebox.border_width_top = 3

	theme_stylebox.corner_radius_bottom_left = 25
	theme_stylebox.corner_radius_bottom_right = 25
	theme_stylebox.corner_radius_top_left = 25
	theme_stylebox.corner_radius_top_right = 25

	theme_stylebox.content_margin_bottom = 10
	theme_stylebox.content_margin_right = 10
	theme_stylebox.content_margin_left = 10
	theme_stylebox.content_margin_top = 10
