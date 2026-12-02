class_name Lane extends Node2D

var game: Game
var data: LaneData

var min_note_idx: int = 0
var max_note_idx: int = 0

## Las notas actuales
var current_notes: Array[Note] = []

## Los carriles hijos
var children_lanes: Array[Lane] = []

## El inicio de la ruta
## El va arriba del Target
var init_path: Vector2 = Vector2.ZERO:
	set(new):
		if init_path.is_equal_approx(new):
			return

		init_path = new
		recalculate_path = true

## El centro de la ruta
## Va junto al Target
var center_path: Vector2 = Vector2.ZERO:
	set(new):
		if center_path.is_equal_approx(new):
			return

		center_path = new
		recalculate_path = true

## El final de la ruta
## Va abajo del Target
var end_path: Vector2 = Vector2.ZERO:
	set(new):
		if end_path.is_equal_approx(new):
			return

		end_path = new
		recalculate_path = true

## Define si la ruta es visible
var is_path_visible: bool = true:
	set(new):
		if is_path_visible == new:
			return

		is_path_visible = new

		queue_redraw()

## Define si el Target es visible
var is_target_visible: bool = true:
	set(new):
		if is_target_visible == new:
			return

		is_target_visible = new

		queue_redraw()

## La ruta que sigen las notas
var path: PackedVector2Array = []

## Bandera para recalcular la ruta en el sigueite frame
var recalculate_path: bool = false


func _init() -> void:
	path.resize(SettingsManager.save.path_detail)


func _process(_delta: float) -> void:
	if not is_instance_valid(game) or not is_instance_valid(data):
		return

	var time: float = game.current_time

	position = game.to_screen(data.get_position(time))
	rotation_degrees = data.get_rotation(time)
	modulate = data.get_color(time)

	is_path_visible = data.get_path_visible(time)
	is_target_visible = data.get_target_visible(time)

	init_path = data.get_init_path(time)
	center_path = data.get_center_path(time)
	end_path = data.get_end_path(time)

	if recalculate_path:
		_recalculate_path()
		recalculate_path = false

	_process_notes(time)

	if game.current_time > data.exit + Game.WINDOW_TIME_HIT:
		_exit()


func _draw() -> void:
	if is_path_visible and path.size() > 1:
		draw_polyline(path, Color.WHITE, 5, true)


func _exit() -> void:
	for note: Note in current_notes:
		remove_child(note)
		game.return_note(note)

	# Si quedan carriles hijos, los devolvemos.
	# Se supone que esto no deberia pasar,
	# pero es mejor prevenir que lamentar.
	for lane: Lane in children_lanes:
		remove_child(lane)
		game.return_lane(lane)

	get_parent().remove_child(self)
	game.return_lane(self)


func _recalculate_path() -> void:
	var total_points: int = path.size()
	if total_points <= 1:
		return

	for i in range(total_points):
		var progress: float = float(i) / float(total_points - 1)
		var inter_start: Vector2 = init_path.lerp(center_path, progress)
		var inter_end: Vector2 = center_path.lerp(end_path, progress)
		path[i] = inter_start.lerp(inter_end, progress)

	if is_path_visible:
		queue_redraw()

func _process_notes(time: float) -> void:
	var reaction_time_ms: float = data.get_reaction_time(time) * 1000.0

	while max_note_idx < data.notes.size():
		var next_note_data: NoteData = data.notes[max_note_idx]
		if time <= next_note_data.time - reaction_time_ms:
			break

		var next_note := game.get_note()
		add_child(next_note)
		current_notes.append(next_note)
		max_note_idx += 1

	for note_idx: int in current_notes.size():
		var note_data: NoteData = data.notes[note_idx + min_note_idx]
		var note: Note = current_notes[note_idx]

		var init_t: float = note_data.time - reaction_time_ms
		var end_t: float = note_data.time + Game.WINDOW_TIME_HIT

		var w: float = inverse_lerp(init_t, note_data.time, time)
		note.position = get_position_on_path(w)

		var fade: float = inverse_lerp(note_data.time, end_t, time)
		note.modulate.a = 1.0 - clampf(fade, 0.0, 1.0)

	while min_note_idx < data.notes.size() and not current_notes.is_empty():
		var end_note_data: NoteData = data.notes[min_note_idx]
		if time <= end_note_data.time + Game.WINDOW_TIME_HIT:
			break

		var old_note: Note = current_notes.pop_front()
		remove_child(old_note)
		game.return_note(old_note)
		min_note_idx += 1


func get_position_on_path(w: float) -> Vector2:
	if path.is_empty():
		return Vector2.ZERO
	if path.size() == 1:
		return path[0]

	var target: int = path.size() >> 1
	var last_idx: int = path.size() - 1

	var clamped_w: float = clampf(w, 0.0, 2.0)
	var float_index: float

	if clamped_w <= 1.0:
		float_index = clamped_w * float(target)
	else:
		float_index = float(target) + (clamped_w - 1.0) * float(last_idx - target)

	var max_idx: int = last_idx - 1
	var low_index: int = mini(int(float_index), max_idx)
	var fraction: float = float_index - float(low_index)

	return path[low_index].lerp(path[low_index + 1], fraction)
