extends Node

@export_storage var seenTips := {}

func _ready() -> void:
	add_to_group("persist")

func save_key() -> String:
	return "progress"

func has_seen(tip: String) -> bool:
	return seenTips.has(tip)

func mark_seen(tip: String) -> void:
	if has_seen(tip):
		return
	
	seenTips[tip] = true
	SaveManager.request_save()

func reset() -> void:
	seenTips.clear()
