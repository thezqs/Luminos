class_name SmoothPanel extends PanelContainer

var visible_tween: Tween


func _init() -> void:
	offset_transform_enabled = true
	modulate = Color.TRANSPARENT
	offset_transform_position_ratio = Vector2(0, 0.5)


func toggle_visible(toggle_on: bool) -> void:
	if toggle_on:
		smooth_show()
	else:
		smooth_hide()


func smooth_show() -> void:
	show()

	if is_instance_valid(visible_tween) and visible_tween.is_valid():
		visible_tween.kill()

	visible_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	visible_tween.set_parallel()

	visible_tween.tween_property(self, ^"modulate", Color.WHITE, 0.5)
	visible_tween.tween_property(self, ^"offset_transform_position_ratio", Vector2.ZERO, 0.5)


func smooth_hide() -> void:
	if is_instance_valid(visible_tween) and visible_tween.is_valid():
		visible_tween.kill()

	visible_tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	visible_tween.set_parallel()

	visible_tween.tween_property(self, ^"modulate", Color.TRANSPARENT, 0.5)
	visible_tween.tween_property(self, ^"offset_transform_position_ratio", Vector2(0, 0.5), 0.5)

	await visible_tween.finished
	hide()
