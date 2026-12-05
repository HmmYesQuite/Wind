extends Node


signal changed

@export var devItems: bool
var pockets: Dictionary[String, ItemContainer] = {}
var cursor := ItemContainer.new(1)
var foundUniques: Array[ItemData] = []
var workbenchRange := 24.0


const WORKBENCH := preload("res://Items/Placeable/Workbench/Workbench.tres")
var workbenchUnlocked := false


func _ready() -> void:
	
	
	var left := ItemContainer.new(4)
	var right := ItemContainer.new(4)
	
	
	# For testing only
	pockets["LeftPocket"] = left
	pockets["RightPocket"] = right
	
	
	
	left.changed.connect(changed.emit)
	right.changed.connect(changed.emit)
	
	give_starting_items()
	
	add_to_group("persist")


func all_containers() -> Array[ItemContainer]:
	var list: Array[ItemContainer] = [Hotbar.container]
	
	list.append_array(pockets.values())
	return list

func add_item(item: ItemData) -> bool:
	for container in all_containers():
		if container.stack_item(item):
			return true
	
	
	
	
	
	for container in all_containers():
		if container.place_item(item):
			return true
	return false

func count_of(item: ItemData) -> int:
	var total := 0
	for container in all_containers():
		total += container.count_of(item)
	return total

func remove_item(item: ItemData, amount: int) -> bool:
	if count_of(item) < amount:
		return false
	
	for container in all_containers():
		var take := mini(container.count_of(item), amount)
		if take > 0:
			container.remove_item(item, take)
			amount -= take
		if amount <= 0:
			break
	
	return true

func return_cursor(extra: ItemContainer) -> void:
	var item := cursor.slots[0]
	var count := cursor.counts[0]
	if item == null:
		return
	
	
	for n in count:
		if add_item(item) or (extra != null and extra.add_item(item)):
			cursor.remove_item(item, 1)
		else:
			break
	
	
	

func can_craft(recipe: Recipe) -> bool:
	if recipe.needsWorkbench and not near_workbench():
		return false
	
	for item in recipe.ingredients:
		var needed := recipe.ingredients[item]
		if count_of(item) < needed:
			return false
	return true

func craft(recipe: Recipe) -> void:
	if not can_craft(recipe):
		return
	for item in recipe.ingredients:
		remove_item(item, recipe.ingredients[item])
	
	if recipe.result == WORKBENCH:
		workbenchUnlocked = true
	
	for n in recipe.resultCount:
		add_item(recipe.result)
	
	SaveManager.request_save()


func near_workbench() -> bool:
	var player: DynamicProp = get_tree().get_first_node_in_group("player")
	for bench: Node2D in get_tree().get_nodes_in_group("workbenches"):
		if bench.global_position.distance_to(player.visual.global_position) <= workbenchRange:
			return true
	return false


func give_starting_items() -> void:
	
	Hotbar.add_item(preload("res://Items/FishingRod/fishing_rod.tres"))
	
	#test stuff
	if devItems:
		Hotbar.add_item(preload("res://Items/Placeable/Blueprint Table/BlueprintTable.tres"))
		Hotbar.add_item(preload("res://Items/Placeable/Propeller/Propeller.tres"))
		Hotbar.add_item(preload("res://Items/Placeable/Hotair Burner/HotairBurner.tres"))
		Inventory.add_item(preload("res://Items/Tools/Knifes/StoneKnife.tres"))
		Hotbar.add_item(preload("res://Items/Placeable/Storage Chest/StorageChest.tres"))
		
		Inventory.add_item(preload("res://Items/Placeable/Workbench/Workbench.tres"))

		Inventory.add_item(preload("res://Items/Tools/StoneAxe.tres"))
		for i in 4:
			Inventory.add_item(preload("res://Items/Placeable/Lantern/Lantern.tres"))
		
		for i in 8:
			Inventory.add_item(preload("res://Items/Placeable/Rope/RopeBridge.tres"))
			Inventory.add_item(preload("res://Items/Placeable/Rope/Rope.tres"))
			Inventory.add_item(preload("res://Items/Blocks/WoodFrame.tres"))
			Inventory.add_item(preload("res://Items/Blocks/WoodPlatform.tres"))
			Inventory.add_item(preload("res://Items/Resources/Wood Plank.tres"))
		workbenchUnlocked = true


func reset() -> void:
	for container in all_containers():
		container.clear()
	cursor.clear()
	foundUniques.clear()
	workbenchUnlocked = false
	Hotbar.select(0)
	give_starting_items()

func can_add(item: ItemData) -> bool:
	
	for c in all_containers():
		if c.can_add(item):
			return true
	return false

func save_key() -> String:
	return "inventory"
func to_save() -> Dictionary:
	var pocketData := {}
	for pocketName in pockets:
		pocketData[pocketName] = pockets[pocketName].to_save()
	
	var uniques: Array[String] = []
	for item in foundUniques:
		uniques.append(item.resource_path)
	
	return {
		"pockets": pocketData,
		"cursor": cursor.to_save(),
		"workbench": workbenchUnlocked,
		"foundUniques": uniques,
	}

func load_save(data: Dictionary) -> void:
	
	for pocketName in data["pockets"]:
		if pockets.has(pocketName):
			pockets[pocketName].load_save(data["pockets"][pocketName])
	
	cursor.load_save(data["cursor"])
	
	workbenchUnlocked = data["workbench"]
	foundUniques.clear()
	for path in data["foundUniques"]:
		foundUniques.append(load(path))
	
