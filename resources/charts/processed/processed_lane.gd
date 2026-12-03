class_name ProcessedLane extends RefCounted

signal particles(to_position: Vector2, judgament: Game.Judgament)

var start_step: float
var end_step: float

var animatable := AnimatableProperties.new()

var notes: Array[ProcessedNote] = []
var min_note_idx: int = 0

var position: Vector2
var rotation: float
var target_color: Color
var track_color: Color
var scroll_velocity: float


func update() -> void:
	position = animatable.get_property(&"position", Vector2.ZERO)

	@warning_ignore("unsafe_call_argument")
	rotation = deg_to_rad(animatable.get_property(&"rotation", 0.0))
	track_color = animatable.get_property(&"track_color", Color.WHITE)
	scroll_velocity = animatable.get_property(&"scroll_velocity", 1)

	var action: StringName
	var is_just_pressed: bool = Input.is_action_just_pressed(action)
	var is_pressed: bool = Input.is_action_pressed(action)
	var is_just_released: bool = Input.is_action_just_released(action)

	var total: int = max(notes.size() - min_note_idx, 0)
	var current_min_note_idx: int = min_note_idx

	for note_local_idx in total:
		var note_idx: int = note_local_idx + current_min_note_idx

		if note_idx >= notes.size():
			break

		var note: ProcessedNote = notes.get(note_idx)

		if is_just_pressed and note.handle_just_pressed():
			note.just_pressed()
		if is_just_released and note.handle_just_released():
			note.just_released()
		if is_pressed and note.handle_pressed():
			note.pressed()
		if not is_pressed and note.handle_released():
			note.released()

		if note.should_continue():
			min_note_idx += 1

			if not note.is_cosmetic:
				Game.score_state.add(note.get_judgment())

		if note_idx + 1 < notes.size():
			var next_note: ProcessedNote = notes.get(note_idx + 1)

			if next_note.step > Game.current_step:
				break


func draw(canvas: CanvasItem, size: Vector2, only_notes: bool = false) -> void:
	canvas.draw_set_transform(position * size, rotation)
	if not only_notes:
		GameplayDraw.draw_line(canvas, track_color, Game.diagonal)

	var total: int = max(notes.size() - min_note_idx, 0)

	for note_local_idx in total:
		var note_idx: int = note_local_idx + min_note_idx
		var note: ProcessedNote = notes.get(note_idx)

		# only_notes solo se usa cuando el carril aun no esta
		# Y las notas con is_cosmetic o is_static se ven raras
		# Antes de que el carril aparesca
		# Asi que mejor es evitar dibujarlas si estan marcadas con esas flag
		if (note.is_cosmetic or note.is_static) and only_notes:
			continue

		note.draw(canvas, (Game.diagonal * scroll_velocity) / 100)

	if not only_notes:
		var target_color: Color
		# GameplayDraw.draw_target(canvas, target_color)


func emit_particles(judgament: Game.Judgament) -> void:
	particles.emit(position, judgament)
