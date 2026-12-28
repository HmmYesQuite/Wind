extends Node

var weather := 0.0
var targetWeather := 0.0
var weatherFadeTime := 8.0


func _process(delta: float) -> void:
	if Input.is_action_pressed("debug_weather"):
		targetWeather = targetWeather * -1 + 1 #invert script
	
	weather = move_toward(weather, targetWeather, delta / weatherFadeTime)
	
	
