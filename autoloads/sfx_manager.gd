@tool class_name SfxPoolManager extends Node

enum SfxType {NOTE_TAP, NOTE_CACTH}

const TYPE_TO_AUDIO: Dictionary = {
	SfxType.NOTE_TAP : preload("uid://onxfd7arib3o"),
	SfxType.NOTE_CACTH : preload("uid://cpllb4jmorokg")
}

var pool: Array[AudioStreamPlayer]

func play_sfx(type: SfxType) -> void:
	if not TYPE_TO_AUDIO.has(type):
		return

	var player: AudioStreamPlayer

	if pool.is_empty():
		player = AudioStreamPlayer.new()
		player.bus = &"Sfx"
		add_child(player)
	else:
		player = pool.pop_back()

	player.stream = TYPE_TO_AUDIO[type]
	player.play()
	await player.finished
	pool.append(player)
