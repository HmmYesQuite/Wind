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

func on_broken() -> void:
	
	for i in container.slots.size():
		var item := container.slots[i]
		
		if item == null: #right now only the items that will fit in the inventory will fill it in. The others just get deleted. This will be changed soon
			continue
		
		for n in container.counts[i]:
			Inventory.add_item(item)
	
	container.clear()


func to_save() -> Dictionary:
	return { "slots": container.to_save() }

func load_save(data: Dictionary) -> void:
	container.load_save(data["slots"])
