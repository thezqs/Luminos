class_name PackageSelector extends SmoothPanel

signal pack_selected(pack: Pack)

const MAIN_PACKAGES_DIR = "res://assets/packages/main/"
const EXTRA_PACKAGES_DIR = "res://assets/packages/extras/"

const PACK_BUTTON = preload("uid://bxem5uo3wcd42")

@onready var main: HFlowContainer = %Main
@onready var extra: HFlowContainer = %Extra


func _ready() -> void:
	var main_packages_path: Array[String] = find_packages(MAIN_PACKAGES_DIR)
	var extra_packages_path: Array[String] = find_packages(EXTRA_PACKAGES_DIR)

	load_packs(main_packages_path, main)
	load_packs(extra_packages_path, extra)


func load_packs(packages_paths: Array[String], to: Control) -> void:
	for pack_path: String in packages_paths:
		var pack := load(pack_path) as Pack

		if not is_instance_valid(pack):
			continue

		var pack_button: PackButton = PACK_BUTTON.instantiate()
		pack_button.pack = pack

		pack_button.pressed.connect(_on_pack_pressed)
		to.add_child(pack_button)


func find_packages(directory: String) -> Array[String]:
	var results: Array[String] = []
	var dir := DirAccess.open(directory)

	if dir == null:
		printerr("No se pudo abrir el directorio: ", directory)
		return results

	dir.list_dir_begin()
	var file_name := dir.get_next()

	while file_name != "":
		if file_name.begins_with("."):
			file_name = dir.get_next()
			continue

		if dir.current_is_dir():
			var full_path := directory.path_join(file_name)
			results.append_array(find_packages(full_path))
		else:

			if file_name.to_lower() == "pack.tres":
				var file_path := directory.path_join(file_name)
				results.append(file_path)

		file_name = dir.get_next()

	dir.list_dir_end()
	return results


func _on_pack_pressed(pack: Pack) -> void:
	smooth_hide()
	pack_selected.emit(pack)
