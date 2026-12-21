extends HullLayer
class_name TerrainGenerator

@export var pieces: Array[CliffPiece] = []
@export var chapterPieces: Array[int] = []
@export var transitions: Array[CliffPiece] = []
@export var bottomRow: int = 16
@export var fillSource: int = 0
@export var fillTile := Vector2i(8, 1)
@onready var buildLayer: HullLayer = self

@export var cloudScene: PackedScene
@export var cloudParent: Node2D
@export var vesselParent: Node2D

var placed: Dictionary[Vector2i, Node2D] = {}
var builtCell: Dictionary[Vector2i, ItemData] = {}
var vesselCount := 0

func _ready() -> void:
	
	
	add_to_group("terrain")
	add_to_group("persist")
	
	var start := Time.get_ticks_msec()
	generate(1)
	print("terrain ", Time.get_ticks_msec() - start)


func generate(genSeed: int) -> void:
	clear()
	backLayer.clear()
	
	var rng := RandomNumberGenerator.new()
	rng.seed = genSeed
	var objectRng := RandomNumberGenerator.new() #separate so markers dont mess with the layout
	objectRng.seed = genSeed + 1 
	
	var point := Vector2i(0, bottomRow)
	var below: CliffPiece = null
	
	for chapter in chapterPieces.size():
		for i in chapterPieces[chapter]:
			
			var piece := choose_piece(below, rng)
			if piece == null or piece.pattern == null:
				break
		
			point = place_pieces(piece, point, objectRng)
			below = piece #goes bottom to top so juse use last built piece. Change if switching to nonlinear
		if chapter < transitions.size():
			point = place_pieces(transitions[chapter], point, objectRng)
			below = transitions[chapter]
	
	make_opaque_map()


func place_pieces(piece: CliffPiece, point: Vector2i, rng: RandomNumberGenerator) -> Vector2i:
	var topLeft := point - piece.bottomAnchor
	
	set_pattern(topLeft, piece.pattern)
	if piece.backPattern != null:
		backLayer.set_pattern(topLeft + piece.backOffset, piece.backPattern)
	fill_right(piece, topLeft)
	spawn_objects(piece,topLeft, rng)
	spawn_vessels(piece, topLeft, rng)
	if piece.hasClouds:
		spawn_clouds(topLeft.y + piece.cloudRow)
	return topLeft + piece.topAnchor


func spawn_clouds(row: int) -> void:
	var clouds := cloudScene.instantiate() as CloudLayer
	
	clouds.position = Vector2(0, row * tile_set.tile_size.y)
	cloudParent.add_child(clouds)


func spawn_objects(piece: CliffPiece, topLeft: Vector2i, rng: RandomNumberGenerator) -> void:
	for object in piece.objects:
		if rng.randf() > object["chance"]:
			continue
		
		var thing := place_object(object["item"], topLeft + object["cell"])
		var settings: Dictionary = object.get("settings", {})
		
		SaveManager.apply(thing, settings)


func spawn_vessels(piece: CliffPiece, topLeft: Vector2i, rng: RandomNumberGenerator) -> void:
	
	for entry in piece.vessels:
		if rng.randf() > entry["chance"]:
			continue
		
		var vessel := entry["scene"].instantiate() as Vessel
		vesselCount += 1
		vessel.name = "PieceVessel" + str(vesselCount)
		vesselParent.add_child(vessel)
		
		var cell: Vector2i =  topLeft + entry["cell"]
		
		vessel.global_position = to_global(Vector2(cell * tile_set.tile_size))
		vessel.reset_physics_interpolation()


func fill_right(piece: CliffPiece, topLeft: Vector2i) -> void:
	var size := piece.pattern.get_size()
	var rowEnd: Dictionary[int, int] = {}
	
	for cell in piece.pattern.get_used_cells():
		var end: int = rowEnd.get(cell.y, 0)
		rowEnd[cell.y] = maxi(end, cell.x + 1)
	
	for y in size.y:
		var start:int = rowEnd.get(y, size.x)
		
		for x in piece.fillRight:
			set_cell(topLeft + Vector2i(start + x, y), fillSource, fillTile)


func choose_piece(below: CliffPiece, rng: RandomNumberGenerator) -> CliffPiece:
	return pick_weighted(pieces, rng) #could porbably be removed, old system is not needed


func pick_weighted(options: Array[CliffPiece], rng: RandomNumberGenerator) -> CliffPiece:
	var total := 0.0
	for p in options:
		total += p.pickWeight
	var roll := rng.randf() * total
	for p in options:
		roll -= p.pickWeight
		if roll <= 0.0:
			return p
	return options.back()


func break_at(cell: Vector2i) -> ItemData:
	
	if placed.has(cell):
		var object: Node2D = placed[cell]
		var item: ItemData = object.get_meta("item")
		for c in placed.keys():
			if placed[c] == object:
				placed.erase(c)
		object.queue_free()
		return item
	
	if builtCell.has(cell):
		var item: ItemData = builtCell[cell]
		erase_cell(cell)
		queue_opaque_map()
		
		builtCell.erase(cell)
		
		return item
	
	return null


func item_at(cell: Vector2i) -> ItemData:
	
	if placed.has(cell):
		var object: Node2D = placed[cell]
		var item: ItemData = object.get_meta("item")
		
		return item
	if builtCell.has(cell):
		return builtCell[cell]
	return null


func add_tile(cell: Vector2i, item: ItemData) -> void:
	set_cell(cell, 0, item.tileCoords)
	queue_opaque_map()
	builtCell[cell] = item


func place_object(item: ItemData, topLeft: Vector2i) -> Node2D:
	var thing: Node2D = item.placeScene.instantiate()
	$Props.add_child(thing)
	thing.position = Vector2(topLeft * tile_set.tile_size)
	thing.reset_physics_interpolation()
	thing.set_meta("item", item)
	var size := Vector2i(item.worldSpaceTexture.get_size()) / tile_set.tile_size
	
	for x in range(topLeft.x, topLeft.x + size.x):
		for y in range(topLeft.y, topLeft.y + size.y):
			placed[Vector2i(x, y)] = thing
	
	return thing


func save_key() -> String:
	return "terrain"
func to_save() -> Dictionary:
	var built := []
	for cell in builtCell:
		built.append({ "item": builtCell[cell].resource_path, "cell": cell })
	
	var objects := []
	for thing in $Props.get_children():
		if thing.has_meta("item"):
			var item: ItemData = thing.get_meta("item")
			var cell := Vector2i(thing.position) / tile_set.tile_size
			
			objects.append({ "item": item.resource_path, "cell": cell, "data": SaveManager.collect(thing) })
	
	return { "built": built, "objects": objects }


func load_save(data: Dictionary) -> void:
	
	for thing in $Props.get_children():
		if thing.has_meta("item"):
			thing.queue_free()
	placed.clear()
	
	for b in data["built"]:
		add_tile(b["cell"], load(b["item"]))
	
	for o in data["objects"]:
		var thing := place_object(load(o["item"]), o["cell"])
		if o.has("data"):
			SaveManager.apply(thing, o["data"])
