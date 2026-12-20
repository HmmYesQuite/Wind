extends Node

@export var player: Player
@export var camera: CameraFollow
@export var card: ChapterCard

@export var sleepTime := 2.5
@export var sleepZoom := Vector2(2, 2)
@export var lookDelay := 1.5
@export var chapterTitle := "Introduction"

@export var hotbarUi: CanvasLayer

@onready var sprite: PlayerSprite = player.visual.get_node("Sprite2D")
@onready var hand: Node2D = player.visual.get_node("Hand") # just incase the player is holding something when the animation starts

var cutsceneSkipped: bool = false


func play() -> void:
	if card.shownChapter >= 1:
		return
	
	
	#player asleep
	cutsceneSkipped = false
	hand.visible = false
	hotbarUi.cutsceneHidden = true
	GameInput.blocked = true
	player.cutscene = true
	sprite.play("sleep")
	camera.targetZoom = sleepZoom
	
	await get_tree().create_timer(sleepTime, false).timeout
	
	if cutsceneSkipped:
		return
	
	
	#wake up
	sprite.play("wake")
	await sprite.finished
	camera.targetZoom = Vector2.ONE
	
	#normal controls
	player.cutscene = false
	GameInput.blocked = false
	
	
	#pan to title card
	await get_tree().create_timer(lookDelay, false).timeout
	camera.hold_at(card.get_center())
	await card.show_chapter(1, chapterTitle)
	
	
	#normal gameplay
	Inventory.give_starting_items()
	hand.visible = true
	hotbarUi.reveal()
	camera.follow()
	

func _process(_delta: float) -> void:
	if player.cutscene == true:
		if Input.is_action_pressed("Skip"):
			cutsceneSkipped = true
			card.shownChapter = 1
			SaveManager.request_save()
			camera.targetZoom = Vector2.ONE
			player.cutscene = false
			GameInput.blocked = false
			Inventory.give_starting_items()
			hand.visible = true
			hotbarUi.reveal()
			camera.follow()
			
		
