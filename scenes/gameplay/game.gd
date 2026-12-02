class_name Game extends Control

enum Grade {F, C, B, A, S, FULL, PERFECT}
enum Judgament {MISS, BAD, GOOD, PERFECT}
enum Difficulty {SD, HD, FHD, UHD}

const WINDOW: float = 0.2
const GOOD_WINDOW: float = 0.1
const PERFECT_WINDOW: float = 0.05

const ENUM_COLOR_TO_COLOR: Dictionary[LaneData.LaneColor, Color] = {
	LaneData.LaneColor.CYAN : Color.CYAN,
	LaneData.LaneColor.GREEN : Color.GREEN,
	LaneData.LaneColor.PURPLE : Color.PURPLE,
	LaneData.LaneColor.YELLOW : Color.YELLOW
}

const COLOR_TO_ACTION: Dictionary[LaneData.LaneColor, StringName] = {
	LaneData.LaneColor.CYAN : &"cyan",
	LaneData.LaneColor.GREEN : &"green",
	LaneData.LaneColor.PURPLE : &"purple",
	LaneData.LaneColor.YELLOW : &"yellow"
}

static var current_step: float
static var bpm: float
static var steps_per_beat: int

static var ticks: float = 0.15

static var score_state: ScoreState
static var diagonal: float

static var chart: ProcessedChart:
	set(new):
		chart = new

		if chart == null:
			return

		bpm = chart.bpm
		steps_per_beat = chart.steps_per_beat
		current_step = 0

		score_state = ScoreState.new()

static var chart_metadata: ChartMetadata
static var lvl: int
static var current_difficulty: Difficulty = Difficulty.HD

@export var song_player: SongPlayer

var particles: Array[Particle] = []
var particles_pool: Array[Particle] = []

var last_time: float = 0

@onready var pause_panel: PanelContainer = $Pause
@onready var metadata: Label = %Metadata
@onready var progress_bar: ProgressBar = %ProgressBar
@onready var indicator: PanelContainer = %Indicator


static func to_seconds(steps: float) -> float:
	return GameplayTools.to_seconds(steps, bpm, steps_per_beat)


static func to_steps(seconds: float) -> float:
	return GameplayTools.to_steps(seconds, bpm, steps_per_beat)



func _ready() -> void:
	if chart == null or chart_metadata == null:
		return

	progress_bar.self_modulate = ThemeManager.principal_color

	await get_tree().create_timer(2).timeout

	chart.particles.connect(emit_particles)
	song_player.stream = chart.audio
	song_player.play_song()

	diagonal = size.length() * 2

	var lvl_str: String = str(chart_metadata.charts_lvl.get(current_difficulty, 0))

	metadata.text = chart_metadata.song_credits + " - " + chart_metadata.name +\
	" Lvl. " + lvl_str + " " +\
	Difficulty.keys()[current_difficulty]

	progress_bar.max_value = chart.audio.get_length()


func _process(delta: float) -> void:
	if not song_player.playing:
		if Input.is_action_just_pressed(&"pause"):
			_on_resume_pressed()
		return

	var current_seg: float = song_player.get_position() - SettingsManager.settings.offset_ms / 1000.0
	current_step = GameplayTools.to_steps(current_seg, bpm, steps_per_beat)

	ticks -= delta

	for layer: ProcessedLayer in chart.layers:
		layer.update()

	for particle: Particle in particles:
		particle.update(delta)

	queue_redraw()

	if ticks <= 0:
		ticks = 0.15

	progress_bar.value = current_seg
	indicator.offset_transform_position.x = (current_seg / chart.audio.get_length()) * size.x

	if Input.is_action_just_pressed(&"pause"):
		pause()


func _draw() -> void:
	if chart == null:
		return

	for layer: ProcessedLayer in chart.layers:
		layer.draw(self, size)

	for particle: Particle in particles:
		particle.draw(self)


func _exit_tree() -> void:
	chart.particles.disconnect(emit_particles)
	chart = null


func pause() -> void:
	last_time = song_player.get_playback_position()
	song_player.pause_song()
	pause_panel.show()



func emit_particles(point: Vector2, judgament: Game.Judgament) -> void:
	point *= size

	var particle: Particle

	if particles_pool.size() == 0:
		particle = Particle.new()
		particles.append(particle)
		particle.delete.connect(delete_particle)
	else:
		particle = particles_pool.pop_back()
		particles.append(particle)

	match judgament:
		Game.Judgament.GOOD:
			particle.color = Color.GREEN
		Game.Judgament.PERFECT:
			particle.color = Color.CYAN
		_:
			return

	particle.position = point


func delete_particle(particle: Particle) -> void:
	particle.reset()
	particles_pool.append(particles.pop_at(particles.find(particle)))



func _on_song_player_finished() -> void:
	get_tree().change_scene_to_packed(LuminosCore.score_screen)



func _on_resume_pressed() -> void:
	song_player.resume_song()
	pause_panel.hide()


func _on_replay_pressed() -> void:
	var change_scene := LuminosCore.change_scene.bind(LuminosCore.load_screen)
	Effects.load_effect(true, change_scene)


func _on_exit_pressed() -> void:
	var change_scene := LuminosCore.change_scene.bind(LuminosCore.main)
	await Effects.load_effect(true, change_scene)
