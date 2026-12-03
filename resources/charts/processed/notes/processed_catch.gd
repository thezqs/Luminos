class_name ProcessedCatch extends ProcessedNote

func draw(canvas: CanvasItem, scroll_velocity: float) -> void:
	if not is_static:
		y = get_y_position(scroll_velocity)

	var modulate: Color = Color.WHITE

	var diff: float = get_diff()
	if diff > 0:
		var alpha: float = remap(diff, 0, Game.WINDOW, 1, 0)
		modulate.a = alpha

	# GameplayDraw.draw_catch_note(canvas, y, modulate)

func handle_pressed() -> bool:
	return get_abs_diff() < Game.WINDOW and not is_cosmetic and step < Game.current_step

func pressed() -> void:
	judgment = Game.Judgament.PERFECT

	if SettingsManager.settings.enable_hit_sounds:
		SfxManager.play_sfx(SfxManager.SfxType.NOTE_CACTH)
	emit_particles.emit(judgment)

func should_continue() -> bool:
	return judgment != Game.Judgament.MISS or get_diff() >= Game.WINDOW
