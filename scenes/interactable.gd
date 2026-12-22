class_name Interactable
extends StaticBody3D

@onready var collider = $CollisionShape3D
@onready var model = $Model
const OUTLINE_MATERIAL = preload("res://materials/outline.tres")
var mesh

func _ready() -> void:
	# find MeshInstance of model
	for child in model.get_children():
		if child is not MeshInstance3D:
			continue
		mesh = child
		break
	
func interact():
	pass

func focus():
	mesh.material_overlay = OUTLINE_MATERIAL

func unfocus():
	if mesh == null:
		return
	mesh.material_overlay = null

func enable():
	visible = true
	collider.disabled = false
	
func disable():
	visible = false
	collider.disabled = true
	
