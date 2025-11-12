extends Camera3D

# Movement settings
@export var move_speed = 2.0
@export var sprint_multiplier = 2.0
@export var smooth_speed = 10.0

# Mouse look settings
@export var mouse_sensitivity = 0.3
@export var max_pitch = 90.0

# Internal variables
var velocity = Vector3.ZERO
var pitch = 0.0
var yaw = 0.0

func _ready():
	# Capture the mouse cursor
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
	# Handle mouse look
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, -max_pitch, max_pitch)
	
	# Toggle mouse capture with Escape
	if event.is_action_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _process(delta):
	# Apply rotation
	rotation_degrees = Vector3(pitch, yaw, 0)
	
	# Get input direction
	var input_dir = Vector3.ZERO
	
	# Arrow keys / WASD for movement
	if Input.is_action_pressed("ui_up"):
		input_dir -= transform.basis.z
	if Input.is_action_pressed("ui_down"):
		input_dir += transform.basis.z
	if Input.is_action_pressed("ui_left"):
		input_dir -= transform.basis.x
	if Input.is_action_pressed("ui_right"):
		input_dir += transform.basis.x
	
	# Q and E for up/down (optional)
	if Input.is_key_pressed(KEY_Q):
		input_dir.y -= 1
	if Input.is_key_pressed(KEY_E):
		input_dir.y += 1
	
	# Normalize to prevent faster diagonal movement
	input_dir = input_dir.normalized()
	
	# Apply sprint
	var current_speed = move_speed
	if Input.is_action_pressed("ui_sprint") or Input.is_key_pressed(KEY_SHIFT):
		current_speed *= sprint_multiplier
	
	# Smooth movement
	velocity = velocity.lerp(input_dir * current_speed, smooth_speed * delta)
	
	position += velocity * delta
