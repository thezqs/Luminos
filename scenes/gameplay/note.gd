class_name Note extends Node2D


## Define el radio la nota.
const NOTE_RADIUS = 50

func _draw() -> void:
	# El color se define cambiando la propiedad modulate de la nota,
	# por el color se deja en blanco.
	draw_circle(Vector2.ZERO, NOTE_RADIUS, Color.WHITE, true, -1, true)
