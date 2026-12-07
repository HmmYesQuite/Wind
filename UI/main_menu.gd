extends Control

@onready var continueButton: Button = $Center/Buttons/Continue
@onready var newGameButton: Button = $Center/Buttons/NewGameRow/NewGame
@onready var devItemsSwitch: CheckBox = $Center/Buttons/NewGameRow/DevItems
@onready var quitButton: Button = $Center/Buttons/Quit


func _ready() -> void:
	get_tree().paused = false
	GameInput.blocked = false
	
	continueButton.disabled = not SaveManager.has_save() #continue only works if there is allready a save
	continueButton.pressed.connect(continue_game)
	newGameButton.pressed.connect(SaveManager.new_game)
	quitButton.pressed.connect(get_tree().quit)
	if OS.has_feature("web"):
		quitButton.visible = false
	
	
	devItemsSwitch.button_pressed = Inventory.devItems
	devItemsSwitch.toggled.connect(set_dev_items)
	
	if continueButton.disabled:
		newGameButton.grab_focus()
	else:
		continueButton.grab_focus()
	
	ResourceLoader.load_threaded_request(SaveManager.LEVEL_PATH)


func continue_game() -> void:
	var level: PackedScene = ResourceLoader.load_threaded_get(SaveManager.LEVEL_PATH)
	get_tree().change_scene_to_packed(level)
	
func set_dev_items(on: bool) -> void:
	Inventory.devItems = on
