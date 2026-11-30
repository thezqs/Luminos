@tool
extends EditorPlugin

class ConvertContextMenu extends EditorContextMenuPlugin:
	func _popup_menu(paths: PackedStringArray) -> void:
		for path: String in paths:
			if not (path.ends_with(".mp3") or path.ends_with(".ogg")):
				return

		add_context_menu_item("Convertir a WAV", _on_menu_item_pressed)

	func _on_menu_item_pressed(paths: PackedStringArray) -> void:
		for path: String in paths:
			if not (path.ends_with(".mp3") or path.ends_with(".ogg")):
				continue

			var final_path: String = path
			final_path = final_path.get_basename() + ".wav"

			extract_audio_to_wav(path, final_path)

	func extract_audio_to_wav(input_path: String, output_path: String) -> bool:
		var real_input := ProjectSettings.globalize_path(input_path)
		var real_output := ProjectSettings.globalize_path(output_path)

		var arguments := [
			"-i", real_input,
			"-vn",
			"-c:a", "pcm_s16le",
			"-y",
			real_output
		]
		var console_output := []
		var exit_code := OS.execute("ffmpeg", arguments, console_output, true, true)

		if exit_code != 0:
			printerr("Error extrayendo el audio: ")
			for output: String in console_output:
				printerr(output)
			return false

		var fs := EditorInterface.get_resource_filesystem()
		fs.scan()

		return true

var _context_menu_plugin: ConvertContextMenu

func _enable_plugin() -> void:
	# Add autoloads here.
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass

func _enter_tree() -> void:
	_context_menu_plugin = ConvertContextMenu.new()

	add_context_menu_plugin(EditorContextMenuPlugin.CONTEXT_SLOT_FILESYSTEM, _context_menu_plugin)

func _exit_tree() -> void:
	if _context_menu_plugin:
		remove_context_menu_plugin(_context_menu_plugin)
