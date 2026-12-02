extends CanvasLayer

@onready var load_effect_v: ColorRect = $LoadEffectV
@onready var load_effect_h: ColorRect = $LoadEffectH

@onready var load_effect_shader_v: ShaderMaterial = load_effect_v.material
@onready var load_effect_shader_h: ShaderMaterial = load_effect_h.material

func load_effect(vertical: bool = true, show_fn: Callable = Callable()) -> void:
	var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC)

	var node: ColorRect
	var shader: ShaderMaterial

	if vertical:
		node = load_effect_v
		shader = load_effect_shader_v
	else:
		node = load_effect_h
		shader = load_effect_shader_h

	tween.tween_callback(show)
	shader.set_shader_parameter(&"flash_color", Color.WHITE.lerp(ThemeManager.principal_color, 0.5))
	shader.set_shader_parameter(&"progress", -1.0)

	tween.tween_property(shader, ^"shader_parameter/progress", 0.5, 0.4).from(-1).set_ease(Tween.EASE_IN)

	await tween.finished

	if show_fn.is_valid():
		await show_fn.call()

	tween = create_tween().set_trans(Tween.TRANS_CUBIC)

	tween.tween_property(shader, ^"shader_parameter/progress", 2, 0.3).from(0.5).set_ease(Tween.EASE_OUT)
	tween.tween_callback(hide)
