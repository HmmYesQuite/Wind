extends Node2D
class_name ChapterCard

@export var delay := 1
@export var fadeTime := 1.0
@export var holdTime := 2.5

@export_storage var shownChapter := 0

@onready var root: Control = $Root
@onready var chapterLabel: Label = $Root/Center/Box/Chapter
@onready var titleLabel: Label = $Root/Center/Box/Title

func _ready() -> void:
	add_to_group("persist")
	root.modulate.a = 0.0
	visible = true

func get_center() -> Vector2:
	return root.get_global_rect().get_center()

func show_chapter(number: int, title: String) -> void:
	if shownChapter >= number:
		return
	
	shownChapter = number
	SaveManager.request_save()
	
	chapterLabel.text = "CHAPTER %d" % number
	titleLabel.text = title
	
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_property(root, "modulate:a", 1.0, fadeTime)
	tween.tween_interval(holdTime)
	tween.tween_property(root, "modulate:a", 0.0, fadeTime)
	await tween.finished
