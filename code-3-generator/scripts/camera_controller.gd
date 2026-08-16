extends Node3D

# --- Constants ---
const MAX_LOOK_ANGLE := deg_to_rad(80)

# --- Exports (Configurable in Inspector) ---
@export_group("Movement")
@export var base_speed := 20.0
@export var boost_multiplier := 3.0

@export_group("Camera")
@export var mouse_sensitivity := 0.003

# --- References ---
@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	# Capture mouse to allow free-look camera movement
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	# Handle camera rotation with mouse movement
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_handle_camera_rotation(event.relative)
	
	# Exit game on ESC
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()

func _process(delta: float) -> void:
	# Calculate and apply movement
	var velocity := _get_movement_vector() * _get_current_speed()
	position += velocity * delta

func _get_current_speed() -> float:
	# Apply boost if the shift key is held
	return base_speed * (boost_multiplier if Input.is_key_pressed(KEY_SHIFT) else 1.0)

func _get_movement_vector() -> Vector3:
	var dir := Vector3.ZERO
	
	# Uses Input Map actions (Project -> Project Settings -> Input Map) for (WASD & EQ)
	if Input.is_action_pressed("move_forward"):  dir -= transform.basis.z
	if Input.is_action_pressed("move_backward"): dir += transform.basis.z
	if Input.is_action_pressed("move_left"):     dir -= transform.basis.x
	if Input.is_action_pressed("move_right"):    dir += transform.basis.x
	if Input.is_action_pressed("move_up"):       dir.y += 1.0
	if Input.is_action_pressed("move_down"):     dir.y -= 1.0
	
	return dir.normalized()

func _handle_camera_rotation(relative_motion: Vector2) -> void:
	# Rotate Y on the parent node (horizontal), X on camera (vertical)
	rotate_y(-relative_motion.x * mouse_sensitivity)
	camera.rotate_x(-relative_motion.y * mouse_sensitivity)
	
	# Clamp the vertical rotation to avoid flipping
	camera.rotation.x = clamp(camera.rotation.x, -MAX_LOOK_ANGLE, MAX_LOOK_ANGLE)
