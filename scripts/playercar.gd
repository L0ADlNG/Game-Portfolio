extends CharacterBody3D

# --- How fast the car can go ---
@export var max_speed: float = 10.0
# --- How fast it gets to max_speed ---
@export var acceleration: float = 8.0
# --- How fast it rotates (in radians per second) ---
@export var steer_speed: float = 3.0
# --- How fast it stops (natural drag) ---
@export var friction: float = 3.0
# --- How fast the brake/handbrake stops the car ---
@export var brake_force: float = 15.0

# Get the default gravity from the project settings
@export var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _physics_process(delta: float) -> void:
	# 1. Apply Gravity
	# This pulls the character down if it's not on the floor.
	if not is_on_floor():
		velocity.y -= gravity * delta

	# 2. Get Input
	var steer_input = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	var acceleration_input = Input.get_action_strength("ui_up") - Input.get_action_strength("ui_down")

	# 3. Handle Steering (Rotation)
	# We rotate the entire character body around its Y-axis.
	# We only apply steering if the car is moving.
	if velocity.length() > 0.1:
		rotate_y(steer_input * steer_speed * delta)

	# 4. Handle Acceleration/Deceleration (Velocity)
	
	# Get the "forward" direction of the character
	# -basis.z is the local "forward" vector
	var direction = -basis.z * acceleration_input

	if acceleration_input != 0:
		# If accelerating, move velocity towards the max speed in our direction
		velocity.x = lerp(velocity.x, direction.x * max_speed, acceleration * delta)
		velocity.z = lerp(velocity.z, direction.z * max_speed, acceleration * delta)
	else:
		# If no input, apply friction (slow down)
		velocity.x = lerp(velocity.x, 0.0, friction * delta)
		velocity.z = lerp(velocity.z, 0.0, friction * delta)
		
	# 5. Handle Braking
	# "ui_down" is already used for reverse. Let's use the "handbrake"
	# you had in your original script.
	if Input.is_action_pressed("handbrake"):
		velocity.x = lerp(velocity.x, 0.0, brake_force * delta)
		velocity.z = lerp(velocity.z, 0.0, brake_force * delta)

	# 6. Apply the movement
	# This is the most important line!
	move_and_slide()
