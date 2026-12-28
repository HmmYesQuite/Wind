extends ColorRect

@onready var shaderMaterial : ShaderMaterial = self.material as ShaderMaterial
var timeCycle : DayNight


@export var topColors : Gradient
@export var horizonColors : Gradient
@export var horizonY : float = 75
@export var glowColors : Gradient
@export var cloudLightColors : Gradient
@export var cloudShadeColors : Gradient

@export var weatherTint := Color(0.62,0.68,0.78)

func _ready() -> void:
	
	shaderMaterial.set_shader_parameter("rectSize", size)
	shaderMaterial.set_shader_parameter("horizonY", horizonY)
	
	timeCycle = get_tree().get_first_node_in_group("day_night")

func _process(_delta: float) -> void:
	var sunPos : Vector2
	sunPos.x = (size.x / 2) - cos(timeCycle.sunAngle) * 80
	sunPos.y = horizonY - sin(timeCycle.sunAngle) * 60
	
	shaderMaterial.set_shader_parameter("topColor", tintWeather(topColors.sample(timeCycle.sunHeight)))
	shaderMaterial.set_shader_parameter("horizonColor", tintWeather(horizonColors.sample(timeCycle.sunHeight)))
	shaderMaterial.set_shader_parameter("glowColor", tintWeather(glowColors.sample(timeCycle.sunHeight)))

	
	shaderMaterial.set_shader_parameter("sunPos", sunPos)
	
	RenderingServer.global_shader_parameter_set("cloudLight", tintWeather(cloudLightColors.sample(timeCycle.sunHeight)))
	RenderingServer.global_shader_parameter_set("cloudShade", tintWeather(cloudShadeColors.sample(timeCycle.sunHeight)))
	RenderingServer.global_shader_parameter_set("cloudHaze", tintWeather(horizonColors.sample(timeCycle.sunHeight)))
	
	var rim := glowColors.sample(timeCycle.sunHeight)
	rim.a = smoothstep(0.35, 0.5, timeCycle.sunHeight) * (1.0 - Weather.weather)
	RenderingServer.global_shader_parameter_set("cloudRim", rim)
	
	var toSun := Vector2(-cos(timeCycle.sunAngle), -sin(timeCycle.sunAngle))
	RenderingServer.global_shader_parameter_set("sunDir", toSun)
	
	shaderMaterial.set_shader_parameter("sunColor", tintWeather(Color(1,1,0.8)))
	shaderMaterial.set_shader_parameter("starAmount", 0.006 * (1.0 - Weather.weather))
	shaderMaterial.set_shader_parameter("bigStarAmount", 0.0005 * (1.0 - Weather.weather))
	
	
func tintWeather(tint: Color) -> Color:
	var tinted : Color = tint.get_luminance() * weatherTint
	tinted.a = tint.a
	
	return tint.lerp(tinted, Weather.weather)
