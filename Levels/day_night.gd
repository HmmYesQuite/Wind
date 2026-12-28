extends CanvasModulate
class_name DayNight

@export var dayLength: float = 300.0
@export var colors: Gradient
@export var debugTimeSpeed: float = 1.0
@export var sunOffset : float = 0.15
var sunAngle : float
var sunHeight : float

@export_storage var time: float = 0.0
#exports now are what get saved, so have to remake all needed vars


func _process(delta: float) -> void:
	time += delta / dayLength * debugTimeSpeed
	
	if GameInput.is_action_just_pressed("debug_time"):
		time += 0.25
	
	if time >= 1.0:
		time -= 1.0
	
	sunAngle = time * TAU + sunOffset
	sunHeight = (sin(sunAngle) + 1.0) / 2.0
	color = colors.sample(sunHeight) * Color.WHITE.lerp(Color(0.7, 0.75, 0.85), Weather.weather * sunHeight)

func _ready() -> void:
	add_to_group("persist")
