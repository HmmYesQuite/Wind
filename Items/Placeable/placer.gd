extends Node2D
class_name Placer


@export var gridRadius: int = 3
@onready var ghost: Sprite2D = $Ghost
@export var placeRange: int = 4
@export var placeDelay: float = 0.05
@export var breakTime: float = 0.5
@export var hitCount: int = 3
@export var tilePerHit: float = 4.0
@export var shakeStrength: float = 1.0
@export var settleSpeed: float = 10.0


var buildLayer: TileMapLayer
var mouseCell: Vector2i #2i is integer
var item: ItemData
var size: Vector2i
var topLeft: Vector2i
var canPlace: bool = false
var vessel: Vessel
var placeTimer: float = 0.0
var player: DynamicProp

var breakProgress: float
var breakCell: Vector2i
var breakingThing: Node2D

var lastHits: int
var shake: float

func _ready() -> void:
	top_level = true
	item = Hotbar.get_selected_item()
	if not item.breaksTiles:
		ghost.texture = item.worldSpaceTexture
	else:
		ghost.centered = true
		ghost.modulate = Color(1, 1, 1,) #test color
		ghost.visible = false
	visible = false

func allows_break(builder) -> bool:
	if not builder.placed.has(mouseCell):
		return true #check to see if its a tile instead of an object
	
	var object = builder.placed[mouseCell]
	return not object.has_method("can_break") or object.can_break()


func _physics_process(delta: float) -> void:
	player = get_tree().get_first_node_in_group("player")
	vessel = player.vessel
	var targetHull: TileMapLayer
	if vessel != null:
		targetHull = vessel.buildLayer
	else:
		targetHull = get_tree().get_first_node_in_group("terrain")
		if targetHull == null:
			visible = false
			stop_breaking()
			return
	var justAppeared := not visible
	visible = true
	
	if buildLayer != targetHull:
		stop_breaking()
	
	buildLayer = targetHull
	global_transform = buildLayer.global_transform
	
	
	mouseCell = buildLayer.local_to_map(buildLayer.to_local(GameInput.get_mouse_position(self)))
	
	if not item.breaksTiles:
		var tileSize := buildLayer.tile_set.tile_size
		size = Vector2i(ghost.texture.get_size()) / tileSize
		@warning_ignore("integer_division")
		topLeft = Vector2i(mouseCell.x - (size.x / 2), mouseCell.y - size.y + 1)
		ghost.position = Vector2(topLeft * tileSize)
		
		ghost.flip_h = item.directional and get_place_facing() < 0.0
	
		canPlace = can_place()
		if canPlace:
			ghost.modulate = Color(1,1,1,0.5)
		else:
			ghost.modulate = Color(1,0.3,0.3,0.5)
	
		placeTimer -= delta
		if not GameInput.is_action_pressed("use_item"):
			placeTimer = 0
		if canPlace and GameInput.is_action_pressed("use_item") and placeTimer <= 0:
			place()
			placeTimer = placeDelay
	else:
		
		var builder
		if vessel != null:
			builder = vessel
		else:
			builder = buildLayer
		
		var holding := GameInput.is_action_pressed("use_item")
		var target : ItemData = builder.item_at(mouseCell)
		var canBreak := range_check() and target != null and Inventory.can_add(target) and allows_break(builder)
		
		if not holding or not canBreak or mouseCell != breakCell:
			stop_breaking()
		
		
		breakCell = mouseCell
		
		if holding and canBreak:
			breakProgress += delta / breakTime
			
			var ghostAppeared := not ghost.visible
			
			if builder.placed.has(mouseCell):
				
				var object = builder.placed[mouseCell]
				ghost.texture = object.get_meta("item").worldSpaceTexture
				ghost.flip_h = "facing" in object and object.facing < 0.0
				ghost.position = object.position + (ghost.texture.get_size() / 2)
				ghost.visible = true
				object.visible = false
				breakingThing = object
			else:
				ghost.texture = builder.builtCell[mouseCell].worldSpaceTexture
				ghost.flip_h = false
				ghost.position = buildLayer.map_to_local(mouseCell)
				ghost.visible = true
				buildLayer.hide_cell(mouseCell)
			
			var hits := int(breakProgress * hitCount)
			if hits > lastHits:
				shake = shakeStrength
				ghost.rotation_degrees = hits * tilePerHit * [-1,1].pick_random()
			lastHits = hits
			
			shake = move_toward(shake, 0, settleSpeed * delta)
			ghost.position += Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
			
			if ghostAppeared:
				ghost.reset_physics_interpolation()
		
		if breakProgress >= 1:
			
			var broken = breakingThing
			var gotItem: ItemData = builder.break_at(mouseCell)
			breakProgress = 0
			breakingThing = null
			ghost.visible = false
			if gotItem != null:
				Inventory.add_item(gotItem)
				
				if broken != null and broken.has_method("on_broken"):
					broken.on_broken()
				
				SaveManager.request_save()
		
		
	
	
	if justAppeared:
		reset_physics_interpolation()
	
	queue_redraw()


func _draw() -> void:
	if buildLayer == null:
		return
	var tileSize := Vector2(buildLayer.tile_set.tile_size)
	var left := mouseCell.x - gridRadius
	var right := mouseCell.x + gridRadius + 1
	var top := mouseCell.y - gridRadius
	var bottom := mouseCell.y + gridRadius + 1
	for x in range(left, right + 1):
		draw_line(Vector2(x, top) * tileSize, Vector2(x, bottom) * tileSize, Color(1,1,1, 0.25), 0.5)
	for y in range(top, bottom + 1):
		draw_line(Vector2(left, y) * tileSize, Vector2(right, y) * tileSize, Color(1,1,1, 0.25), 0.5)

func can_place() -> bool:
	
	if not range_check():
		return false
	
	if not place_requirements():
		return false
	
	
	
	if not item.placesTiles:
		
		var connectedY := topLeft.y + size.y
		if item.placeConnectedTo != 1:
			connectedY = topLeft.y - 1
		
		
		for x in range(topLeft.x, topLeft.x + size.x):
			var data := buildLayer.get_cell_tile_data(Vector2i(x, connectedY))
			if data == null or data.get_collision_polygons_count(0) == 0:
				return false
	
	
	if item.placesTiles:
		var body: CollisionShape2D = player.get_node("CollisionShape2D")
		var playerRect: Rect2 = body.shape.get_rect()
		if vessel == null:
			playerRect.position += buildLayer.to_local(player.global_position) + body.position
		else:
			playerRect.position += player.position + body.position
		var tileSize := buildLayer.tile_set.tile_size
		var tileRect := Rect2(Vector2(mouseCell * tileSize), Vector2(tileSize))
		if playerRect.intersects(tileRect):
			return false
		for dx in range(-1,2):
			for dy in range(-1, 2):
				if dx == 0 and dy == 0:
					continue #skip center
				var data := buildLayer.get_cell_tile_data(mouseCell + Vector2i(dx, dy))
				if data != null and data.get_collision_polygons_count(0) > 0:
					return true
		return false
	
	return true

func place_requirements() -> bool:
	
	var placedCells: Dictionary
	if vessel != null:
		placedCells = vessel.placed
	else:
		placedCells = (buildLayer as TerrainGenerator).placed
	
	
	for x in range(topLeft.x, topLeft.x + size.x):
		for y in range(topLeft.y, topLeft.y + size.y):
			var cell := Vector2i(x, y)
			if buildLayer.get_cell_source_id(cell) != -1 or placedCells.has(cell):
				return false
	
	#only for normal placing of objects
	
	return true

func range_check() -> bool:
	var playerCell := buildLayer.local_to_map(buildLayer.to_local(get_parent().global_position))
	if absi(mouseCell.x - playerCell.x) > placeRange or absi(mouseCell.y - playerCell.y) > placeRange:
		return false
	return true


func place() -> void:
	var thing = null
	
	
	
	if vessel == null:
		var terrain := buildLayer as TerrainGenerator
		if item.placesTiles:
			terrain.add_tile(mouseCell, item)
		else:
			thing = terrain.place_object(item, topLeft)
		#for now only things that we place can be broken, for sure want to change
		#in future but this is simpler for now.
		
	elif item.placesTiles:
		vessel.add_tile(mouseCell, item)
	else:
		thing = vessel.place_object(item, topLeft)
	
	
	if thing != null and thing.has_method("set_facing"):
		thing.set_facing(get_place_facing())
	
	Inventory.remove_item(item, 1)
	SaveManager.request_save()


func get_place_facing() -> float:
	return -(player as Player).facing


func stop_breaking() -> void:
	if item.breaksTiles:
		breakProgress = 0
		
		ghost.rotation = 0
		shake = 0
		lastHits = -1
		
		if breakingThing != null:
			breakingThing.visible = true
			breakingThing = null
		ghost.visible = false
		
		if is_instance_valid(buildLayer) and buildLayer is HullLayer:
			buildLayer.show_cells()

func _exit_tree() -> void:
	stop_breaking()
