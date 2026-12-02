class_name LaneData extends RefCounted

#region Propiedades animables

## La posicion
var position: Array[Keyframe] = []

## La rotacion
var rotation: Array[Keyframe] = []

## El color de la ruta
var color: Array[Keyframe] = []

## El tiempo de reaccion
var reaction_time: Array[Keyframe] = []

## Define si el Target es visible
var target_visible: Array[Keyframe] = []

## Define si la ruta es visible
var path_visible: Array[Keyframe] = []

## Define el ancho de la ruta
var path_width: Array[Keyframe] = []

## El inicio de la ruta
## El va arriba del Target
var init_path: Array[Keyframe] = []

## El centro de la ruta
## Va junto al Target
var center_path: Array[Keyframe] = []

## El final de la ruta
## Va abajo del Target
var end_path: Array[Keyframe] = []

#endregion

## Las notas del carril
var notes: Array[NoteData] = []

## Los carriles hijos.
## Deben estar ordenados por tiempo de aparicion
var children: Array[LaneData] = []

## En milisegundos
var enter: float = 0

## En milisegundos
var exit: float = 0


## Devuelve la posicion.
func get_position(time: float) -> Vector2:
	return AnimTools.get_value(position, time, Vector2.ZERO)


## Devuelve la rotacion.
func get_rotation(time: float) -> float:
	return AnimTools.get_value(rotation, time, 0)


## Devuelve el color de la ruta.
func get_color(time: float) -> Color:
	return AnimTools.get_value(color, time, Color.WHITE)


## Devuelve el tiempo de reaccion
func get_reaction_time(time: float) -> float:
	return AnimTools.get_value(reaction_time, time, 0.5)


## Retorna la visibilidad del Target
func get_target_visible(time: float) -> bool:
	return AnimTools.get_value(target_visible, time, true)


## Retorna la visibilidad de la ruta
func get_path_visible(time: float) -> bool:
	return AnimTools.get_value(path_visible, time, true)

## Retorna el ancho de la ruta
func get_path_width(time: float) -> float:
	return AnimTools.get_value(path_width, time, 5)


## Retorna el inicio de la ruta
func get_init_path(time: float) -> Vector2:
	return AnimTools.get_value(init_path, time, Vector2(0, -1))


## Retorna el centro de la ruta
func get_center_path(time: float) -> Vector2:
	return AnimTools.get_value(center_path, time, Vector2(0, 0))


## Retorna el final de la ruta
func get_end_path(time: float) -> Vector2:
	return AnimTools.get_value(end_path, time, Vector2(0, 1))
