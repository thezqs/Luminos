class_name GameProgress extends Resource

const SAVE_PATH = "user://game_save.res"

@export var songs: Dictionary[String, Dictionary] = {}
@export var last_pack: String = ""
@export var last_position: Vector2
@export var version: int = 0

func save_progress() -> void:
	ResourceSaver.save(self, SAVE_PATH)


static func load_progress() -> GameProgress:
	return ResourceLoader.load(SAVE_PATH)


func has(id: String) -> bool:
	return songs.has(id)


func get_song(id: String) -> Dictionary:
	return songs.get(id)


func add(id: String, difficulty: Game.Difficulty, state: ScoreState) -> void:
	songs[id] = {difficulty : state}
