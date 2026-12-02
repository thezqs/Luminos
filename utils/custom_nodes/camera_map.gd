class_name CameraMap extends Camera2D
## Una camara especial para los mapas que requieran arrastre.
## Para que funcione en pantallas taciles asegurate de tener la opcion de
## "Dispositivos de entrada" > "Puntero" > "Emular raton con toque" Activada.

## Se emite cuando se inicia el arrastre
signal drag_entered
## Se emite cuando se termina el arrastre
signal drag_exited

@export_group("Limit")
## Limita la posicion maxima que se puede arrastrar
@export var max_position: Vector2 = Vector2.INF
## Limita la posicion minima que se puede arrastrar
@export var min_position: Vector2 = -Vector2.INF

## Flag para saber si esta presionando o no
var is_pressed: bool = false
## Flag para saber si se arrastrando o no
var is_dragging: bool = false

## La ultima posicion del arrastre
var last_drag_position: Vector2 = Vector2.ZERO
var velocity: float = 1

var target_zoom: Vector2 = Vector2.ONE


func _process(delta: float) -> void:
	zoom = lerp(zoom, target_zoom, delta * 10)
	velocity = 1.0 / target_zoom.x


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var event_mouse: InputEventMouseButton = event

		if event_mouse.button_index == MOUSE_BUTTON_WHEEL_UP:
			target_zoom = clamp(target_zoom + Vector2.ONE * 0.05, Vector2(0.5, 0.5), Vector2.ONE)
		elif event_mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			target_zoom = clamp(target_zoom - Vector2.ONE * 0.05, Vector2(0.5, 0.5), Vector2.ONE)

		elif is_pressed != event.is_pressed():
			is_pressed = event.is_pressed()
			last_drag_position = event_mouse.position

			if is_dragging:
				is_dragging = false
				drag_exited.emit()

	elif is_pressed and event is InputEventMouseMotion:
		if not is_dragging:
			is_dragging = true
			drag_entered.emit()

		var event_mouse: InputEventMouseMotion = event

		position += (last_drag_position - event_mouse.position) * velocity
		last_drag_position = event_mouse.position

		# Limitar X
		if is_finite(max_position.x):
			position.x = min(position.x, max_position.x)
		if is_finite(min_position.x):
			position.x = max(position.x, min_position.x)

		# Limitar Y
		if is_finite(max_position.y):
			position.y = min(position.y, max_position.y)
		if is_finite(min_position.y):
			position.y = max(position.y, min_position.y)
