extends CPUParticles2D

@export var rainSlant := 0.04


func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	
	if camera == null:
		return
	
	var center := camera.get_screen_center_position()
	global_position = center + Vector2(0, -80)
	
	
	modulate.a = Weather.weather
	emitting = true if Weather.weather > 0 else false
	direction = Vector2(Wind.get_wind_at(center).x * rainSlant, 1)
	
