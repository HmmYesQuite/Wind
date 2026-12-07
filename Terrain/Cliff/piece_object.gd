@tool
extends Node2D
class_name PieceObject

@export var item: ItemData:
	set(value):
		item = value
		queue_redraw()

@export_range(0.0, 1.0) var chance := 1.0 #might have a seperate system for "broken-nes" where things are missing

@export var settings: Dictionary[String, Variant] = {}

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		position = position.snapped(Vector2(8, 8))


func _draw() -> void:
	if item == null or item.worldSpaceTexture == null:
		draw_rect(Rect2(0,0,8,8), Color(1,0,1,0.5)) # pink means no set item
		return
	var tint := Color(1,1,1, 0.25 + chance * 0.5) # transparent when it probably wont spawn
	
	if settings.get("facing", 1.0) < 0.0:
		var width := item.worldSpaceTexture.get_width()
		draw_set_transform(Vector2(width, 0), 0.0, Vector2(-1, 1))
		
	
	draw_texture(item.worldSpaceTexture, Vector2.ZERO, tint)
