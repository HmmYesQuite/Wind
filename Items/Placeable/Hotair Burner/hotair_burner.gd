extends Node2D
class_name hotair_burner

@onready var interactable: Interactable = $Interactable

var vessel: Vessel
@export_storage var fuelItem: ItemData
@export_storage var fuelCount: int = 0
@export_storage var burnLeft: float = 0.0
@export_storage var heat: float = 0.0

@export_storage var setting: float = 0.0
@export_storage var currentLift: float = 1.0

@export var climbRate: float = 0.25
@export var ventRate: float = 0.05 # venting is for when the player wants to go down. Might add an animation on the little pull thingy
@export var minLift: float = 0.0
@export var maxLift: float = 4.0


var rate: float = 0.0

@export var heatSpeed: float = 0.2



@onready var glow: PointLight2D = $Glow

func _ready() -> void:
	add_to_group("burners")
	vessel = get_vessel()
	interactable.interacted.connect(_on_interacted)

func _on_interacted(interactor: Node) -> void:
	if vessel == null:
		return
	#incase placed on land or smth
	var ui: HotairBurnerUI = get_tree().get_first_node_in_group("hotair_burner_ui")
	ui.open(self)

func get_vessel() -> Vessel:
	var search_vessel := get_parent()
	while search_vessel != null:
		if search_vessel is Vessel:
			return search_vessel
		search_vessel = search_vessel.get_parent()
	return null

func add_fuel(item: ItemData) -> bool:
	if fuelItem == null:
		fuelItem = item
		fuelCount = 1
		return true
	if fuelItem == item and fuelCount < item.maxStack:
		fuelCount += 1
		return true
	return false

func on_broken() -> void:
	if fuelItem == null:
		return
	
	for i in fuelCount:
		Inventory.add_item(fuelItem) # returns all the fuel items to the player, eventually set up a better way of this
	
	fuelCount = 0
	fuelItem = null


func _physics_process(delta: float) -> void:
	
	glow.energy = clampf(remap(heat, 0.5, 1.0, 0.0, 1.0), 0.0, 1.0) / 2
	if vessel == null:
		return
	
	var climbing := setting > 0.0
	
	if climbing and burnLeft <= 0.0 and fuelCount > 0:
		fuelCount -= 1
		burnLeft = fuelItem.burnTime
		if fuelCount == 0:
			fuelItem = null
	
	var targetHeat := 0.0
	if climbing and burnLeft > 0.0:
		targetHeat = setting
	
	heat = move_toward(heat, targetHeat, heatSpeed * delta)
	
	if setting < 0.0:
		rate = setting * ventRate * currentLift
	else:
		rate = heat * climbRate * currentLift * maxf(0.0, 1.0 - currentLift / maxLift)
		burnLeft = maxf(burnLeft - heat * delta, 0.0)
	
	currentLift = maxf(currentLift + rate * delta, minLift)
	

func change_setting(amount: float) -> void:
	setting = clampf(setting + amount, -1.0,  1.0)
	


func get_rate_display() -> float:
	if setting < 0.0:
		return setting
	return heat

func _exit_tree() -> void:
	
	var ui: HotairBurnerUI = get_tree().get_first_node_in_group("hotair_burner_ui")
	if ui != null and ui.burner == self:
		ui.close()
