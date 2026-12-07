extends Node2D
class_name Propeller

@onready var interactable: Interactable = $Interactable
@onready var pivot: Node2D = $Pivot
@onready var blade: Sprite2D = $Pivot/Blade

@export var strenght := 60.0 #total strength without mass calc
@export var maxSpin := 20.0
@export var spinUp := 1.0 # speed/time to reach full power. Should be kept low on early tech

@export_storage var facing := 1.0: set = set_facing
@export_storage var on := false: set = set_on


var vessel: Vessel
var spin := 0.0 # 0 = stop 1 = full
var spinFrame := 0.0

func _ready() -> void:
	add_to_group("propellers")
	
	vessel = get_vessel()
	interactable.interacted.connect(_on_interacted)
	set_facing(facing)
	set_on(on)


func _physics_process(delta: float) -> void:
	spin = move_toward(spin, 1.0 if on else 0.0, spinUp * delta)
	
	spinFrame += spin * maxSpin * delta
	blade.frame = int(spinFrame) % blade.hframes

func _on_interacted(_interactor: Node) -> void:
	on = not on #toggle
	
	SaveManager.request_save()

func get_push() -> float:
	return spin * strenght * facing


func get_vessel() -> Vessel:
	var search := get_parent()
	
	#should reuse this function on other things like this
	#unless change it so first parent is allways the ship
	while search != null:
		if search is Vessel:
			return search
		search = search.get_parent()
		
	return null

func set_facing(value: float) -> void:
	facing = value
	if not is_node_ready():
		return
	pivot.scale.x = facing


func set_on(value: bool) -> void:
	on = value
	if not is_node_ready():
		return
	# need to show to the player how to stop using.
