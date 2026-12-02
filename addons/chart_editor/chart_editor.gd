@tool extends Node
## El autoload encargado de orquestar todo el editor de charts.

## Se emite cada vez que [member current_chart] actual cambia
signal current_chart_changed

## Se emite cada vez que [member current_pattern] cambia
signal current_pattern_changed

## Se emite cada vez que [member selected] cambia
signal selected_changed(new: Resource)

## Cuantos [code]pixeles[/code] representa un [code]step[/code]
const PX_PER_STEP: float = 25

const SFX_MANAGER = preload("uid://bf0fjw77owotr")

#region chart var

## El [Chart] actual.[br]
## [b]Nota[/b]: Cambiar esta variable emite [signal current_chart_changed].
var current_chart: Chart:
	set = set_current_chart

## El [code]step[/code] actual
var current_global_step: float = 0

#endregion

#region pattern vars

## El [Pattern] actual.
## [b]Nota[/b]: Cambiar esta variable emite [signal current_pattern_changed].
var current_pattern: Pattern:
	set = set_current_pattern

## El [code]step[/code] actual del [Pattern] actual
var current_pattern_step: float = 0

#endregion

## El [Resource] seleccionado actualmente.[br]
## [b]Nota[/b]: Cambiar esta variable emite [signal selected_changed].
var selected: Resource:
	set = set_selected

var copy_lane: LaneData

var sfx_manager: SfxPoolManager = SFX_MANAGER.new()

func _ready() -> void:
	add_child(sfx_manager)


func play_sfx(type: SfxManager.SfxType) -> void:
	sfx_manager.play_sfx(type)


func set_current_chart(new: Chart) -> void:
	if current_chart != null:
		current_chart.changed.disconnect(current_chart_changed.emit)

	current_chart = new
	current_chart_changed.emit()

	if current_chart != null:
		current_chart.changed.connect(current_chart_changed.emit)


func set_selected(new: Resource) -> void:
	if selected != null:
		selected.changed.disconnect(selected_changed.emit)

	selected = new
	selected_changed.emit()

	if selected != null:
		selected.changed.connect(selected_changed.emit)


func set_current_pattern(new: Pattern) -> void:
	if current_pattern != null:
		current_pattern.changed.disconnect(current_pattern_changed.emit)

	current_pattern = new
	current_pattern_changed.emit()

	if current_pattern != null:
		current_pattern.changed.connect(current_pattern_changed.emit)
