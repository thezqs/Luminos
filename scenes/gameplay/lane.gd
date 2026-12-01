class_name Lane extends Node2D

signal exit(lane: Lane)

var game: Game

var notes: Array[Note] = []

func _init(game_p: Game) -> void:
	game = game_p

func _process(delta: float) -> void:
	if not is_instance_valid(game):
		printerr("La propiedad game no es valida. No se ejecutara _process en el carril")
		return

	for note: Note in notes:
		pass
