extends CPUParticles2D

@export var rainSlant := 0.04


func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	
	global_position.y = camera.y + 80
	modulate.a = Weather.weather
	emitting = true if Weather.weather > 0 else false
	direction = Vector2(Wind.x * rainSlant, 1)
