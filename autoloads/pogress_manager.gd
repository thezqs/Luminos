extends Node

var progress: GameProgress


func _enter_tree() -> void:
	progress = GameProgress.load_progress()

	if progress == null:
		progress = GameProgress.new()


func _exit_tree() -> void:
	progress.save_progress()


func record_progress(song_id: String, difficulty: Game.Difficulty, new_progress: ScoreState) -> void:
	if progress.has(song_id):
		var song: Dictionary = progress.get_song(song_id)

		if not song.has(difficulty):
			song[difficulty] = new_progress
			return

		var old_state: ScoreState = song.get(difficulty)

		if old_state.accuracy() > new_progress.accuracy():
			return

		song[difficulty] = new_progress
	else:
		progress.add(song_id, difficulty, new_progress)


func get_progress(song_id: String, difficulty: Game.Difficulty) -> ScoreState:
	if progress.has(song_id):
		var song: Dictionary = progress.get_song(song_id)

		if song.has(difficulty):
			return song[difficulty]

	return null


func has_progress(song_id: String, difficulty: Game.Difficulty) -> bool:
	if progress.has(song_id):
		var song: Dictionary = progress.get_song(song_id)

		if song.has(difficulty):
			return true

	return false


func is_completed(song_id: String) -> bool:
	if progress.has(song_id):
		var song: Dictionary = progress.get_song(song_id)

		for difficulty: Game.Difficulty in song:
			var state: ScoreState = song[difficulty]

			if state.accuracy() > 0.5:
				return true

	return false
