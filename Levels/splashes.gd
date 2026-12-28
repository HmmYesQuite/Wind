extends CPUParticles2D

var points: PackedVector2Array

func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	
	if camera == null:
		return
	
	var center := camera.get_screen_center_position()
	
	for i in 4:
		var x := center.x + randf_range(-130, 130)
		var top: Vector2 = Vector2(x, center.y - 80)
		var bottom: Vector2 = Vector2(x, center.y + 120)
		
		points.append(find_ground(top, bottom))
	
	
	while points.size() > 40:
		points.remove_at(0)
	
	emission_points = points
	modulate.a = Weather.weather
	emitting = true if Weather.weather > 0 else false

func find_ground(top: Vector2, bottom: Vector2) -> Vector2:
	
	var query := PhysicsRayQueryParameters2D.create(top, bottom, 3)
	
	query.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	
	
	if hit.is_empty() or hit.normal.y >= -0.5:
		return bottom
	else:
		
		var terrain: TerrainGenerator = get_tree().get_first_node_in_group("terrain")
		var cell := terrain.backLayer.local_to_map(terrain.backLayer.to_local(hit.position + Vector2(0, -4)))
		
		if terrain.backLayer.get_cell_source_id(cell) != -1:
			return bottom
		return hit.position
