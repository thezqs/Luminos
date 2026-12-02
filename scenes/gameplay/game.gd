class_name Game extends Control

enum NoteType {TAP, CATCH, HOLD}

## La ventana de tiempo para good (en ms)
const WINDOW_TIME_HIT = 50

## La ventana de tiempo para bad (en ms)
const WINDOW_TIME = 80

## El pool de carriles
var lanes_pool: Array[Lane] = []

## El pool de notas
var notes_pool: Array[Note] = []

var current_time: float

var diagonal: float


func _ready() -> void:
	diagonal = size.length()


## Devuelve un carril del pool de carriles.
func get_lane() -> Lane:
	var lane: Lane = lanes_pool.pop_back()

	if lane == null:
		lane = Lane.new()
		lane.game = self

	return lane


## Devuelve una nota del pool de notas.
func get_note() -> Note:
	var lane: Note = lanes_pool.pop_back()

	if lane == null:
		lane = Note.new()

	return lane


## Devuelve una nota al pool de notas.
func return_note(note: Note) -> void:
	if note in notes_pool:
		printerr("No se pudo devolver la nota ", note.name, " al pool. La nota ya esta en el pool")
		return

	if note.is_inside_tree():
		printerr("No se pudo devolver la nota ", note.name, " al pool. La nota sigue en el arbol de nodos")
		return

	notes_pool.append(note)


## Devuelve un carril al pool de carriles.
func return_lane(lane: Lane) -> void:
	if lane in notes_pool:
		printerr("No se pudo devolver el carril ", lane.name, " al pool. El carril ya esta en el pool")
		return

	if lane.is_inside_tree():
		printerr("No se pudo devolver el carril ", lane.name, " al pool. El carril sigue en el arbol de nodos")
		return

	lanes_pool.append(lane)


## Devuelve la posicion real en la pantalla
func to_screen(pos: Vector2) -> Vector2:
	return pos * size


func _on_resized() -> void:
	diagonal = size.length()
