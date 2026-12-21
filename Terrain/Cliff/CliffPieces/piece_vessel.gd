@tool
extends Node2D
class_name PieceVessel

@export var scene: PackedScene
@export_range(0.0, 1.0) var chance := 1.0

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		position = position.snapped(Vector2(8, 8))
		#for tile snapping


func _draw() -> void:
	
	draw_rect(Rect2(0,0,8,8), Color.BLUE) #change color for tempoary
	
	
	
