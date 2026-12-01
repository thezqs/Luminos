class_name LaneData extends RefCounted

#region Propiedades animables

## La posicion
var position: Array[Keyframe] = []

## La rotacion
var rotation: Array[Keyframe] = []

## El color de la ruta
var path_color: Array[Keyframe] = []

## El color del objetivo
var target_color: Array[Keyframe] = []

## El color de las notas
var note_color: Array[Keyframe] = []

## La velocidad de las notas
var velocity: Array[Keyframe] = []

## Las notas del carril
var notes: Array[NoteData] = []

#endregion

## El padre del carril
var parent: LaneData


func get_position(time: float) -> Vector2:
	return Vector2.ZERO

func get_rotation(time: float) -> float:
	return 0.0

func get_path_color(time: float) -> Color:
	return Color.WHITE

func get_target_color(time: float) -> Color:
	return Color.WHITE

func get_note_color(time: float) -> Color:
	return Color.WHITE

func get_velocity(time: float) -> float:
	return 0.0
