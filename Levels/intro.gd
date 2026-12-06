extends Node

@export var player: Player
@export var camera: CameraFollow
@export var card: ChapterCard

@export var sleepTime := 2.5
@export var sleepZoom := Vector2(2, 2)
@export var lookDelay := 1.5
@export var chapterTitle := "Introduction"

@export var hotbarUi: CanvasLayer

func play() -> void:
	if card.shownChapter >= 1:
		return
	
	var sprite: PlayerSprite = player.visual.get_node("Sprite2D")
	var hand: Node2D = player.visual.get_node("Hand") # just incase the player is holding something when the animation starts
	
	#player asleep
	hand.visible = false
	hotbarUi.cutsceneHidden = true
	GameInput.blocked = true
	player.cutscene = true
	sprite.play("sleep")
	camera.targetZoom = sleepZoom
	await get_tree().create_timer(sleepTime, false).timeout
	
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
	
