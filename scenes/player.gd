extends CharacterBody3D

var move_lock = false
@export var can_move : bool = true

@export_group("Speeds")
@export var look_speed : float = 0.002
@export var base_speed : float = 7
@export var sprint_speed : float = 10.0

@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var head: Node3D = $Head
@onready var raycast = $Head/RayCast3D

var mouse_captured : bool = false
var look_rotation : Vector2
var move_speed : float = 0.0
var freeflying : bool = false


func _ready() -> void:
	look_rotation.y = rotation.y
	look_rotation.x = head.rotation.x
	capture_mouse()

func _unhandled_input(event: InputEvent) -> void:
	if mouse_captured and event is InputEventMouseMotion:
		rotate_look(event.relative)

	if move_lock:
		return

	if event.is_action_pressed("interact") and not event.is_echo():
		if raycast.is_colliding():
			var target = raycast.get_collider()

			if is_instance_of(target, Interactable):
				target.interact()

func _handle_raycast():
	if !raycast.is_colliding():
		_unfocus(-1)
		return

	var target = raycast.get_collider()

	if !is_instance_of(target, Interactable):
		_unfocus(-1)
		return

	_unfocus(target.get_instance_id())
	target.focus()

func _unfocus(skip: int):
	var interactables = get_tree().get_nodes_in_group("interactable")
	for interactable in interactables:
		if interactable.get_instance_id() == skip:
			continue
		interactable.unfocus()

func _physics_process(delta: float) -> void:
	if move_lock:
		return
		
	# raycast
	_handle_raycast()
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Modify speed based on sprinting
	if Input.is_action_pressed("sprint"):
			move_speed = sprint_speed
	else:
		move_speed = base_speed

	# Apply desired movement to velocity
	if can_move:
		var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if move_dir:
			velocity.x = move_dir.x * move_speed
			velocity.z = move_dir.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			velocity.z = move_toward(velocity.z, 0, move_speed)
	else:
		velocity.x = 0
		velocity.y = 0
	
	# Use velocity to actually move
	move_and_slide()

func rotate_look(rot_input : Vector2):
	look_rotation.x -= rot_input.y * look_speed
	look_rotation.x = clamp(look_rotation.x, deg_to_rad(-85), deg_to_rad(85))
	look_rotation.y -= rot_input.x * look_speed
	transform.basis = Basis()
	rotate_y(look_rotation.y)
	head.transform.basis = Basis()
	head.rotate_x(look_rotation.x)

func capture_mouse():
	mouse_captured = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func release_mouse():
	mouse_captured = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func lock_move():
	move_lock = true
	release_mouse()
	
func unlock_move():
	move_lock = false
	capture_mouse()
