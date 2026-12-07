extends Resource
class_name CliffPiece


@export var pattern: TileMapPattern
@export var topType: StringName = &"rock" #these two might not be needed anymore
@export var bottomType: StringName = &"rock" #
@export var pickWeight: float = 1.0
@export var offset: Vector2i = Vector2i.ZERO
@export var centerTile: bool = false
@export var fillRight: int = 16
@export var objects: Array[Dictionary] = []
