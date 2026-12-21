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
@export var vessels: Array[Dictionary] = []
@export var topAnchor: Vector2i
@export var bottomAnchor: Vector2i
@export var backPattern: TileMapPattern
@export var backOffset: Vector2i
@export var hasClouds: bool
@export var cloudRow: int
