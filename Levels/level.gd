extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	var start := Time.get_ticks_msec()
	SaveManager.load_game()
	print("load save ", Time.get_ticks_msec() - start)
	$Camera2D.snap()
	$Intro.play()
