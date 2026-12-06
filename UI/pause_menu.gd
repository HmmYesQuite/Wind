extends CanvasLayer

@onready var root: Control = $Root
@onready var resumeButton: Button = $Root/Center/Buttons/Resume
@onready var restartButton: Button = $Root/Center/Buttons/Restart
@onready var quitButton: Button = $Root/Center/Buttons/Quit
@onready var newGameButton: Button = $Root/Center/Buttons/NewGameRow/NewGame
@onready var saveButton: Button = $Root/Center/Buttons/Save
@onready var devItemsSwitch: CheckBox = $Root/Center/Buttons/NewGameRow/DevItems
@onready var menuButton: Button = $Root/Center/Buttons/MainMenu


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = true
	root.visible = false
	resumeButton.pressed.connect(resume)
	restartButton.pressed.connect(restart)
	quitButton.pressed.connect(quit)
	newGameButton.pressed.connect(SaveManager.new_game)
	saveButton.pressed.connect(SaveManager.save_game)
	if OS.has_feature("web"):
		quitButton.visible = false
	devItemsSwitch.button_pressed = Inventory.devItems
	devItemsSwitch.toggled.connect(set_dev_items)
	menuButton.pressed.connect(to_main_menu)

func to_main_menu() -> void:
	SaveManager.save_game()
	
	get_tree().paused = false
	get_tree().change_scene_to_file(SaveManager.MENU_PATH)


func set_dev_items(on: bool) -> void:
	Inventory.devItems = on

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if get_tree().paused:
			resume()
		else:
			pause()
		get_viewport().set_input_as_handled()


func pause() -> void:
	get_tree().paused = true
	root.visible = true
	resumeButton.grab_focus()

func resume() -> void:
	get_tree().paused = false
	root.visible = false


func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func quit() -> void:
	SaveManager.save_game()
	get_tree().quit()
