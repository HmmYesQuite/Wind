extends ColorRect

@onready var shaderMaterial : ShaderMaterial = self.material as ShaderMaterial
var timeCycle : DayNight


@export var topColors : Gradient
@export var horizonColors : Gradient
@export var horizonY : float = 75


func _ready() -> void:
	
	shaderMaterial.set_shader_parameter("rectSize", size)
	shaderMaterial.set_shader_parameter("horizonY", horizonY)
	
	timeCycle = get_tree().get_first_node_in_group("day_night")

func _process(_delta: float) -> void:
	var sunPos : Vector2
	sunPos.x = (size.x / 2) - cos(timeCycle.sunAngle) * 80
	sunPos.y = horizonY - sin(timeCycle.sunAngle) * 60
	
	shaderMaterial.set_shader_parameter("topColor", topColors.sample(timeCycle.sunHeight))
	shaderMaterial.set_shader_parameter("horizonColor", horizonColors.sample(timeCycle.sunHeight))
	
	shaderMaterial.set_shader_parameter("sunPos", sunPos)
