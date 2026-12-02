@tool extends EditorPlugin

const TIME_LINE = preload("uid://bullux3jw3f5i")
const PREVIEW = preload("uid://4q70wxpnkm26")
const PATTERN_LIBRARY = preload("uid://d02h1snoef1cf")
const PATTERN_EDITOR = preload("uid://7ux05idv0tfy")

var preview: Control
var time_line: TimeLine
var pattern_library: PatternLibrary
var pattern_editor: PatternEditor

func _enable_plugin() -> void:
	add_autoload_singleton("ChartEditor", "res://addons/chart_editor/chart_editor.gd")

func _disable_plugin() -> void:
	remove_autoload_singleton("ChartEditor")

func _enter_tree() -> void:
	await get_tree().process_frame

	preview = PREVIEW.instantiate()
	time_line = TIME_LINE.instantiate()
	pattern_library = PATTERN_LIBRARY.instantiate()
	pattern_editor = PATTERN_EDITOR.instantiate()


	EditorInterface.get_editor_main_screen().add_child(preview)
	add_dock(time_line)
	add_dock(pattern_library)
	add_dock(pattern_editor)

	_make_visible(false)

func _exit_tree() -> void:
	remove_dock(time_line)
	remove_dock(pattern_library)
	remove_dock(pattern_editor)

	time_line.queue_free()
	pattern_library.queue_free()
	pattern_editor.queue_free()

	preview.queue_free()

func _get_plugin_name() -> String:
	return "Chart"

func _handles(object: Object) -> bool:
	return object is Chart

func _edit(object: Object) -> void:
	if object == null:
		return

	var chart_editor = get_node_or_null("/root/ChartEditor")

	if chart_editor:
		chart_editor.current_chart = object
	else:
		push_warning("El autoload ChartEditor no disponible todavía.")

func _make_visible(visible: bool) -> void:
	preview.visible = visible

func _has_main_screen() -> bool:
	return true
