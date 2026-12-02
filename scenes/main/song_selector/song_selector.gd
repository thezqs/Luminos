class_name SongSelector extends SmoothPanel

signal exit

var current_chart: ChartMetadata

@onready var song_credits: Label = %Song
@onready var illustration_credits: Label = %Illustration
@onready var chart_credits: Label = %Chart

@onready var name_chart: Label = %NameChart
@onready var cover: TextureRect = %Cover
@onready var panel: Panel = $Panel

@onready var popup_url: PopupURL = %PopupURL

@onready var df_buttons: Dictionary[Game.Difficulty, Button] = {
	Game.Difficulty.SD : %SdButton,
	Game.Difficulty.HD : %HdButton,
	Game.Difficulty.FHD : %FhdButton,
	Game.Difficulty.UHD : %UhdButton,
}


func select(chart: ChartMetadata) -> void:
	panel.add_theme_stylebox_override(&"panel", ThemeManager.theme_stylebox)
	smooth_show()

	current_chart = chart
	cover.texture = chart.cover

	song_credits.text = chart.song_credits
	illustration_credits.text = chart.illustration_credits
	chart_credits.text = chart.chart_credits

	name_chart.text = chart.name

	var selected_button: bool = false

	for df: int in range(Game.Difficulty.size()):
		var state := SaveManager.get_progress(chart.chart_id, df as Game.Difficulty)

		var df_string: String = Game.Difficulty.keys().get(df)
		var button: Button = df_buttons.get(df)

		if not is_instance_valid(button) or button == null:
			printerr("No se encontro el boton para ", df_string)
			return

		var lvl: String = str(chart.charts_lvl.get(df, 0))

		button.text = "LVL " + lvl + " " + df_string

		if state != null and is_instance_valid(state):
			var grade: String = state.grade_string()
			var accuracy: String = str(int(state.accuracy() * 100)) + "%"

			button.text += " · " + grade + " " + accuracy

		button.visible = chart.charts_path.has(df)

		if button.visible and not selected_button:
			Game.current_difficulty = df as Game.Difficulty
			button.button_pressed = true
			selected_button = true

	var stylebox_button: StyleBoxFlat = df_buttons[Game.Difficulty.SD].get_theme_stylebox(&"pressed")
	stylebox_button.bg_color = ThemeManager.principal_color


func _on_play_pressed() -> void:
	LoadScreen.chart_metadata = current_chart

	Effects.load_effect(true, LuminosCore.change_scene.bind(LuminosCore.load_screen))


func _on_exit_pressed() -> void:
	exit.emit()
	smooth_hide()


func _on_definition_button_pressed(difficulty: int) -> void:
	Game.current_difficulty = difficulty as Game.Difficulty


func _on_name_chart_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb_event: InputEventMouseButton = event

		if mb_event.button_index == MOUSE_BUTTON_LEFT:
			if not current_chart.song_link.is_empty():
				popup_url.popup_url(current_chart.song_link)
