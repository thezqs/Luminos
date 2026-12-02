class_name MergeWindow extends Window

const LAYER: PackedScene = preload("uid://b8aqh730wa8i4")

@onready var layers: VBoxContainer = $PanelContainer/VBoxContainer/ScrollContainer/Layers
@onready var size_spinbox: SpinBox = $PanelContainer/VBoxContainer/Size

var layer_resource := Layer.new()


func show_merge() -> void:
	pass


func _on_visibility_changed() -> void:
	if visible == false:
		clear()


func clear() -> void:
	for layer: LayerPanel in layers.get_children():
		layer.queue_free()




func _on_add_layer_pressed() -> void:
	pass # Replace with function body.
