class_name Pack extends Resource

enum TransitionMode {
	CUT, ## corte brusco al siguiente ambiente
	CROSSFADE ## el actual hace fade out mientras el siguiente hace fade in
	}

@export var name: String
@export var songs: Array[ChartMetadata] = []
@export var color: Color = Color.CYAN

## La musica de ambiente del pack.
## La musica de ambiente debe durar 60 segundos.
@export var ambient_music: AudioStream
@export var ambient_transition_mode: TransitionMode = TransitionMode.CROSSFADE

static func transition_cut(player_a: SmoothAudioStreamPlayer, _player_b: SmoothAudioStreamPlayer, \
		pack_a: Pack) -> void:
	var audio_position: float = player_a.get_playback_position()

	player_a.stream = pack_a.ambient_music

	player_a.stop()
	player_a.play(audio_position)


static func transition_fade(player_a: SmoothAudioStreamPlayer, _player_b: SmoothAudioStreamPlayer, \
		pack_a: Pack) -> void:
	var audio_position: float = player_a.get_playback_position()
	player_a.stream = pack_a.ambient_music

	await player_a.smooth_stop()
	player_a.smooth_play(audio_position)


static func transition_crossfade(player_a: SmoothAudioStreamPlayer, player_b: SmoothAudioStreamPlayer, \
		pack_a: Pack) -> void:
	var audio_position: float = player_a.get_playback_position()

	player_b.stream = player_a.stream
	player_a.stream = pack_a.ambient_music

	player_b.volume_db = 0
	player_b.play(audio_position)
	player_b.smooth_stop()

	player_a.stop()

	player_a.volume_db = -80
	player_a.smooth_play(audio_position)
