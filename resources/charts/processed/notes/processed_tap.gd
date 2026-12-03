class_name ProcessedTap extends ProcessedNote

func draw(canvas: CanvasItem, scroll_velocity: float) -> void:
	if not is_static:
		y = get_y_position(scroll_velocity)

	var modulate: Color = Color.WHITE

	if judgment == Game.Judgament.BAD:
		modulate = Color.DIM_GRAY

	var diff: float = get_diff()
	if diff > 0:
		var alpha: float = remap(diff, 0, Game.WINDOW, 1, 0)
		modulate.a = alpha

	# GameplayDraw.draw_tap_note(canvas, y, modulate)

func handle_just_pressed() -> bool:
	return get_abs_diff() < Game.WINDOW and not is_cosmetic

func just_pressed() -> void:
	if judgment != Game.Judgament.MISS:
		return

	judgment = judge()

	if judgment != Game.Judgament.BAD:
		emit_particles.emit(judgment)

		if SettingsManager.settings.enable_hit_sounds:
			SfxManager.play_sfx(SfxManager.SfxType.NOTE_TAP)

func should_continue() -> bool:
	return (
		judgment == Game.Judgament.PERFECT
		or judgment == Game.Judgament.GOOD
		or get_diff() >= Game.WINDOW
	)
