extends Camera2D
class_name CameraFollow

@export var target: Node2D
@export var zoomSpeed: float = 2.5
@export var panSpeed := 0.25

var holdPoint := Vector2.ZERO
var holding := false
var followSpeed := 5.0

var targetZoom := Vector2.ONE
var targetOffset := Vector2.ZERO

func _ready() -> void:
	followSpeed = position_smoothing_speed

func _process(delta: float) -> void:
	var t := 1.0 - exp(-zoomSpeed * delta)
	zoom = zoom.lerp(targetZoom /1.5, t)
	offset = offset.lerp(targetOffset, t)
	
	if not holding:
		position_smoothing_speed = move_toward(position_smoothing_speed, followSpeed, delta)

func _physics_process(delta: float) -> void:
	
	if holding:
		global_position = holdPoint
	else:
		global_position = target.global_position

func hold_at(point: Vector2) -> void:
	holdPoint = point
	holding = true
	position_smoothing_speed = panSpeed

func follow() -> void:
	holding = false


func snap() -> void:
	global_position = target.global_position
	reset_smoothing()
	reset_physics_interpolation()
