@tool @abstract class_name GameplayDraw extends Node

## Cuantos pixeles se avanza por step
const SCROLL_VELOCITY = 2

static var circle_polygons: PackedVector2Array = calculate_circle()
static var rhombus_polygons: PackedVector2Array = calculate_rhombus()

static var transform_polygons: PackedVector2Array = []


static func calculate_circle(points_count: int = 32) -> PackedVector2Array:
	var polygons := PackedVector2Array()

	for i in range(points_count):
		# Calcula el ángulo actual para este punto
		var angle: float = (float(i) / points_count) * TAU
		# Con radio 1, x = cos(angle) y y = sin(angle)
		var point := Vector2(cos(angle), sin(angle))
		polygons.append(point)

	return polygons


static func calculate_rhombus() -> PackedVector2Array:
	var polygons := PackedVector2Array([
		Vector2(0, -0.8), # Superior
		Vector2(0.8, 0),  # Derecho
		Vector2(0, 0.8),  # Inferior
		Vector2(-0.8, 0)  # Izquierdo
	])
	return polygons

## Dibuja una nota del tipo [enum NoteData.Types].HOLD
static func draw_hold_note(canvas: CanvasItem, y: float, length: float, \
		diagonal: float, modulate: Color = Color.WHITE) -> void:

	transform_polygons.clear()

	for v: int in circle_polygons.size():
		transform_polygons.append((circle_polygons[v]* diagonal * 0.008) + Vector2(0, y - length))

	canvas.draw_polygon(transform_polygons, [modulate])

	var x_size: float = (diagonal * 0.008)

	canvas.draw_rect(Rect2(-x_size, y - length, x_size * 2, length), modulate, true, -1 ,true)

	# Dibujar la cabeza
	transform_polygons.clear()

	for v: int in circle_polygons.size():
		transform_polygons.append((circle_polygons[v]* diagonal * 0.008) + Vector2(0, y))

	canvas.draw_polygon(transform_polygons, [modulate])


## Dibuja una nota del tipo [enum NoteData.Types].TAP
static func draw_tap_note(canvas: CanvasItem, y: float, modulate: Color, diagonal: float,) -> void:
	transform_polygons.clear()

	for v: int in circle_polygons.size():
		transform_polygons.append((circle_polygons[v]* diagonal * 0.008) + Vector2(0, y))

	canvas.draw_polygon(transform_polygons, [modulate])


## Dibuja una nota del tipo [enum NoteData.Types].CATCH
static func draw_catch_note(canvas: CanvasItem, y: float, modulate: Color, diagonal: float,) -> void:
	transform_polygons.clear()

	for v: int in rhombus_polygons.size():
		transform_polygons.append((rhombus_polygons[v]* diagonal * 0.008) + Vector2(0, y))

	canvas.draw_polygon(transform_polygons, [modulate])


static func draw_line(canvas: CanvasItem, color: Color, diagonal: float, width: float = 5) -> void:
	width *= diagonal * 0.0005
	canvas.draw_line(Vector2(0, -diagonal), Vector2(0, diagonal), color, width, true)


static func draw_target(canvas: CanvasItem, color: Color, diagonal: float) -> void:
	canvas.draw_circle(Vector2.ZERO, diagonal * 0.008, color, false, diagonal * 0.002, true)


static func get_diagonal(size: Vector2) -> float:
	return size.length() * 2


static func draw_particle(canvas: CanvasItem, modulate: Color, diagonal: float) -> void:
	canvas.draw_circle(Vector2.ZERO, diagonal * 0.008, modulate, false, diagonal * 0.0005, true)


static func draw_sub_particle(canvas: CanvasItem, position: Vector2, modulate: Color, diagonal: float) -> void:
	canvas.draw_circle(position, diagonal * 0.005, modulate, true, -1, true)
