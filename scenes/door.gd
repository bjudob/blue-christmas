class_name Door
extends Interactable



func enable():
	model.visible = true
	collider.disabled = false

func disable():
	model.visible = false
	collider.disabled = true
	
