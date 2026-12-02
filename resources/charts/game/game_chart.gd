class_name GameChart extends RefCounted

var background_color: Array[Keyframe] = []

## Los carriles.
## Deben estar ordenados por tiempo de aparicion.
var lanes: Array[Lane] = []
