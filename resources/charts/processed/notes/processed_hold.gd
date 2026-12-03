class_name ProcessedHold extends ProcessedNote

var end_step: float = 0


func get_length() -> float:
	return maxf(end_step - maxf(Game.current_step, step), 0)


func draw(canvas: CanvasItem, scroll_velocity: float) -> void:
	if not is_static:
		y = min(get_y_position(scroll_velocity), 0)

	var length: float = get_length() * scroll_velocity
	var modulate: Color = Color.WHITE

	if judgment == Game.Judgament.BAD:
		modulate = Color.DIM_GRAY

	# GameplayDraw.draw_hold_note(canvas, y, length, modulate)


func handle_just_pressed() -> bool:
	return get_abs_diff() < Game.WINDOW and not is_cosmetic

func just_pressed() -> void:
	if judgment == Game.Judgament.MISS:
		judgment = judge()
		if judgment != Game.Judgament.BAD:
			emit_particles.emit(judgment)

			if SettingsManager.settings.enable_hit_sounds:
				SfxManager.play_sfx(SfxManager.SfxType.NOTE_TAP)


func handle_pressed() -> bool:
	return judgment != Game.Judgament.BAD and not is_cosmetic


func pressed() -> void:
	if judgment != Game.Judgament.MISS:
		if Game.ticks <= 0:
				emit_particles.emit(judgment)
	elif get_diff() > Game.GOOD_WINDOW:
		judgment = Game.Judgament.BAD


func handle_just_released() -> bool:
	return step < Game.current_step and not is_cosmetic


func just_released() -> void:
	if Game.to_seconds(absf(end_step - Game.current_step)) > Game.WINDOW:
		judgment = Game.Judgament.BAD


func handle_released() -> bool:
	return get_diff() > Game.GOOD_WINDOW and not is_cosmetic


func released() -> void:
	if judgment == Game.Judgament.MISS:
		judgment = Game.Judgament.BAD

func should_continue() -> bool:
	return get_length() == 0
