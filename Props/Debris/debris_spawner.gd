extends Node2D
class_name DebrisSpawner

@export var debrisScene: PackedScene = preload("res://Props/Debris/debris.tscn")
@export var items: Dictionary[ItemData, float] = {}
@export var maxDebris: int = 8
@export var spawnIntervalMin: float = 2.0
@export var spawnIntervalMax: float = 5.0
@export var driftSpeedMin: float = 4.0
@export var driftSpeedMax: float = 12.0
@export var windResponse: float = 1.0
@export var despawnDistance: float = 500.0

@export var depthMin: float = 6.0
@export var depthMax: float = 30.0


@export var activeRange: float = 300.0

var spawned: Array[Debris] = []
var timer: float = 1.0


func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null or items.is_empty():
		return
	var camPos := camera.get_screen_center_position()
	var halfView := get_viewport_rect().size.x / camera.zoom.x / 2.0
	
	
	for i in range(spawned.size() - 1, -1, -1):
		var debris := spawned[i]
		if not is_instance_valid(debris):
			spawned.remove_at(i)
		elif not debris.hooked and (absf(debris.global_position.x - camPos.x) > despawnDistance or absf(debris.global_position.y - camPos.y) > despawnDistance):
			debris.queue_free()
			spawned.remove_at(i)
	
	
	timer -= delta
	if timer > 0.0 or spawned.size() >= maxDebris:
		return
	timer = randf_range(spawnIntervalMin, spawnIntervalMax)
	spawn(camPos, halfView)


func layer_at(x: float, camY: float) -> CloudLayer:
	var best: CloudLayer = null
	var bestDistance := activeRange #Best is used to find which one is closest or the most ideal one to render/ update
	
	for node in get_tree().get_nodes_in_group("cloudLayers"):
		var candidate := node as CloudLayer
		
		if candidate == null or not candidate.covers_x(x):
			continue
		
		var distance := absf(candidate.global_position.y - camY)
		if distance < bestDistance:
			best = candidate
			bestDistance = distance
	
	return best

func spawn(campPos: Vector2, halfView: float) -> void:
	
	var side := -1.0 if randf() < 0.6 else 1.0
	var x := campPos.x + side * (halfView + 16.0)
	var layer := layer_at(x, campPos.y)
	if layer == null:
		return
	var item := pick_item()
	if item == null:
		return
	var debris := debrisScene.instantiate() as Debris
	debris.itemData = item
	debris.velocityX = -side * randf_range(driftSpeedMin, driftSpeedMax)
	debris.windDrift = windResponse
	
	debris.floatHeight = -randf_range(depthMin, depthMax)
	
	debris.position = to_local(Vector2(x, layer.get_surface_y(x) - 8.0))
	add_child(debris)
	spawned.append(debris)


func pick_item() -> ItemData:
	var total := 0.0
	for item in items:
		if not can_spawn(item):
			continue
		total += items[item]
	var roll := randf() * total
	for item in items:
		if not can_spawn(item):
			continue
		if roll < items[item]:
			return item
		roll -= items[item]
	return null

func unique_floating() -> bool:
	for debris in spawned:
		if is_instance_valid(debris) and debris.itemData.unique:
			return true
	return false

func can_spawn(item: ItemData) -> bool:
	if not item.unique:
		return true
	
	if Inventory.foundUniques.has(item):
		return false
	return not unique_floating()
