extends Sprite2D
class_name PlayerSprite

signal finished(animName: String)

@export var frameWidth: int = 16
@export var fps: float = 8.0
@export var animations: Dictionary[String, Texture2D] = {}
@export var speeds: Dictionary[String, float] = {}
@export var playOnce: Array[String] = []
@export var frameWidths: Dictionary[String, int] = {}


var currentFps := 8.0
var current := ""
var frameTime := 0.0
var done := false


func play(animName: String) -> void:
	if animName == current or not animations.has(animName):
		return
	current = animName
	frame = 0
	done = false
	frameTime = 0.0
	texture = animations[animName]
	currentFps = speeds.get(animName, fps)
	hframes = texture.get_width() / frameWidths.get(animName, frameWidth)
	

func _process(delta: float) -> void:
	if hframes <= 1 or done:
		return
	frameTime += delta
	if frameTime >= 1.0 / currentFps:
		frameTime -= 1.0 / currentFps
		
		if frame == hframes - 1 and current in playOnce:
			done = true
			finished.emit(current)
			return
		
		frame = (frame + 1) % hframes
