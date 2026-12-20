extends TileMapLayer
class_name HullLayer

var hiddenCell: Vector2i
var hiding: bool = false

var mapQueued: bool = false

@export var backLayer: TileMapLayer

func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return hiding and coords == hiddenCell

func queue_opaque_map() -> void:
	if mapQueued:
		return
	mapQueued = true
	make_opaque_map.call_deferred()
	
	

func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData) -> void:
	tile_data.modulate.a = 0

func hide_cell(cell: Vector2i) -> void:
	if hiding and hiddenCell == cell:
		return
	
	hiding = true
	hiddenCell = cell
	notify_runtime_tile_data_update()

func show_cells() -> void:
	
	
	if not hiding:
		return
	hiding = false
	var source := get_cell_source_id(hiddenCell)
	var coords := get_cell_atlas_coords(hiddenCell)
	var alt := get_cell_alternative_tile(hiddenCell)
	erase_cell(hiddenCell)
	set_cell(hiddenCell, source, coords, alt)

func make_opaque_map() -> void:
	if material == null:
		return
	
	mapQueued = false
	var rect = get_used_rect()
	if backLayer != null:
		rect = rect.merge(backLayer.get_used_rect())
	rect = rect.grow(2)
	
	var image = Image.create_empty(rect.size.x, rect.size.y, false, Image.FORMAT_L8)
	
	if backLayer != null:
		for spot in backLayer.get_used_cells():
			
			image.set_pixelv(spot - rect.position, Color(0.5,0.5,0.5))
	
	
	for spot in get_used_cells():
		var data := get_cell_tile_data(spot)
		
		if data.get_collision_polygons_count(0) == 0:
			continue
		
		image.set_pixelv(spot - rect.position, Color.WHITE)
	
	
	#image.save_png("user://rock_map.png") #dev testing
	
	var texture = ImageTexture.create_from_image(image)
	material.set_shader_parameter("opaqueMap", texture)
	material.set_shader_parameter("mapCorner", Vector2(rect.position))

func _process(delta: float) -> void:
	if material == null:
		return
	
	var toGrid : Transform2D = get_global_transform().affine_inverse()
	material.set_shader_parameter("gridTurn", toGrid)
	material.set_shader_parameter("gridShift", toGrid.origin)
	
	
