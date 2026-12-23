extends Node3D

@export var is_start_room = false

@onready var hole_down = $Walls/HoleDown
@onready var hole_up = $Walls/HoleUp
@onready var hole_left = $Walls/HoleLeft
@onready var hole_right = $Walls/HoleRight

@onready var door_down = $DoorDown
@onready var door_up = $DoorUp
@onready var door_left = $DoorLeft
@onready var door_right = $DoorRight

func _ready() -> void:
	if is_start_room:
		door_down.disable()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
