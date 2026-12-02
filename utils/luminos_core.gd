extends Node

var game: PackedScene
var main: PackedScene
var score_screen: PackedScene
var load_screen: PackedScene

var change_scene: Callable = func(packed: PackedScene) -> void:
	get_tree().change_scene_to_packed(packed)
	await get_tree().process_frame

func _ready() -> void:
	game = load("res://scenes/gameplay/game.tscn")
	main = load("res://scenes/main/main.tscn")
	score_screen = load("res://scenes/score_screen/score_screen.tscn")
	load_screen = load("res://scenes/load_screen/load_screen.tscn")
