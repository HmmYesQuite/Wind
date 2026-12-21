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
		
		var top := layer.get_node_or_null("Top") as Marker2D
		var bottom := layer.get_node_or_null("Bottom") as Marker2D
		
		var rect := layer.get_used_rect()
		piece.pattern = layer.get_pattern(cells)
		piece.offset = rect.position
		
		var back := layer.get_node_or_null("Back") as TileMapLayer
		if back != null:
			var backRect := back.get_used_rect()
			piece.backPattern = back.get_pattern(back.get_used_cells())
			piece.backOffset = backRect.position - rect.position
			
		else:
			piece.backPattern = null
		
		var clouds := layer.get_node_or_null("Clouds") as Marker2D
		piece.hasClouds = clouds != null
		
		if clouds != null:
			piece.cloudRow = layer.local_to_map(clouds.position).y - rect.position.y
		
		if top != null:
			piece.topAnchor = layer.local_to_map(top.position) - rect.position
		else:
			piece.topAnchor = Vector2i(first_x_in_row(cells, rect.position.y) - rect.position.x, 0)
			
		if bottom != null:
			piece.bottomAnchor = layer.local_to_map(bottom.position) - rect.position
		else:
			piece.bottomAnchor = Vector2i(first_x_in_row(cells, rect.end.y - 1) - rect.position.x, rect.size.y)
		
		
		
		var objects: Array[Dictionary] = []
		var vessels: Array[Dictionary] = []
		
		for marker in layer.get_children():
			
			var ship := marker as PieceVessel
			if ship != null:
				vessels.append({
					"scene": ship.scene, 
					"cell": layer.local_to_map(ship.position) - rect.position, 
					"chance": ship.chance,
					})
				continue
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
		piece.vessels = vessels
		
		ResourceSaver.save(piece, fileName)
		
		


func first_x_in_row(cells: Array[Vector2i], row: int) -> int:
	var nearest := 10000
	for cell in cells:
		if cell.x <= nearest and cell.y == row:
			nearest = cell.x
			
	
	return nearest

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
