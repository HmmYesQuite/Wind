extends Node2D
class_name StorageChest


@export var slotCount := 8 #default size, fits nicely in the UI so try to use

@onready var interactable: Interactable = $Interactable

var container: ItemContainer

func _ready() -> void:
	container = ItemContainer.new(slotCount)
	
	interactable.interacted.connect(_interactor)


func _interactor(interactor: Node) -> void:
	
	var ui: InventoryUI = get_tree().get_first_node_in_group("inventory_ui")
	ui.open_chest(self)


func cat_break() -> bool:
	return container.is_empty()

func to_save() -> Dictionary:
	return { "slots": container.to_save() }

func load_save(data: Dictionary) -> void:
	container.load_save(data["slots"])
