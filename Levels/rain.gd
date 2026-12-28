extends CPUParticles2D

@export var rainSlant := 0.4
@export var startsAt := 0.0 

@onready var dayNight : DayNight = get_tree().get_first_node_in_group("day_night")



func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	
	if camera == null:
		return
	
	var center := camera.get_screen_center_position()
	var lean := clampf((Wind.get_wind_at(center).x * rainSlant), -0.8, 0.8) # so rain that is tilted is adjusted ofscreen, so the corners dont look strange
	
	global_position = center + Vector2(-lean * 80, -80)
	
	
	modulate.a = smoothstep(startsAt, startsAt + 0.5, Weather.weather)
	emitting = true if Weather.weather > startsAt else false
	direction = Vector2(lean, 1)
	self_modulate = Color(0.5, 0.55, 0.7).lerp(Color.WHITE, dayNight.sunHeight)
	
