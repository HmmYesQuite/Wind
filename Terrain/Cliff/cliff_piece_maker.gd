@tool
extends Node2D

@export var fileLoc := "res://Terrain/Cliff/CliffPieces/" #in case location needs changing
@export_tool_button("Bake") var bakeButton = bake



func bake() -> void:
	for child in get_children():
		var layer := child as TileMapLayer
		
		if layer == null:
			continue
		
		var cells := layer.get_used_cells()
		if cells.is_empty():
			continue
		
		
		var fileName := fileLoc + String(layer.name) + ".tres"
		var piece: CliffPiece = load(fileName) if ResourceLoader.exists(fileName) else CliffPiece.new()
		#check for if allready is baked 
		
		var rect := layer.get_used_rect()
		piece.pattern = layer.get_pattern(cells)
		piece.offset = rect.position
		
		var objects: Array[Dictionary] = []
		for marker in layer.get_children():
			var object := marker as PieceObject
			
			if object == null or object.item == null:
				continue
			
			var settings = object.get("settings")
			if settings == null:
				settings = {}
			
			objects.append({
				"item": object.item,
				"cell": layer.local_to_map(object.position) - rect.position,
				"chance": object.chance,
				"settings": settings.duplicate(),
			})
		piece.objects = objects
		
		ResourceSaver.save(piece, fileName)
		
		


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	for child in get_children():
		var layer := child as TileMapLayer
		
		if layer == null or layer.tile_set == null:
			continue
		
		var rect := layer.get_used_rect()
		var tile := layer.tile_set.tile_size.y
		var top := layer.position.y + rect.position.y * tile
		var bottom := layer.position.y + rect.end.y * tile
		
		draw_line(Vector2(layer.position.x, top - 8), Vector2(layer.position.x, bottom + 8), Color(1,0,0,0.5), 1.0)
