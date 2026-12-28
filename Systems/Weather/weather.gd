extends Node

var weather := 0.0
var targetWeather := 0.0
var weatherFadeTime := 8.0

var noise := FastNoiseLite.new()
var weatherSeed := 1
@export_storage var time: float = 0.0 #Not sure if this is set to the actual game time, probably should sync it up just for simplicity
var rainStart := 0.2
var rainFull := 0.6 #both used so its not allways very slightly raining or raining super hard
var chanceBonus := 0.0 #for when other factors contribute to it raining, such as a part of the world that rains more than others.
var forceWeather: bool = false



func _ready() -> void:
	
	add_to_group("persist")
	
	noise.seed = weatherSeed
	
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	
	noise.frequency = 0.005
	noise.fractal_type = FastNoiseLite.FRACTAL_NONE # to limit small storms

func _process(delta: float) -> void:
	
	time += delta
	
	var weatherNoise := noise.get_noise_1d(time) + chanceBonus
	
	targetWeather = smoothstep(rainStart, rainFull, weatherNoise)
	
	if GameInput.is_action_just_pressed("debug_weather"):
		forceWeather = not forceWeather #invert script
	
	if forceWeather:
		targetWeather = 1
	
	
	weather = move_toward(weather, targetWeather, delta / weatherFadeTime)
	
	

func save_key() -> String:
	return String("weather")

func reset() -> void:
	time = 0
	weather = 0
