extends XRController3D
## Handles VR controller input, grabbing, and throwing mechanics

@export var hand_mesh: MeshInstance3D
@export var grab_area: Area3D
@export var grab_point: Node3D

var held_object: RigidBody3D = null
var grabbable_objects: Array[RigidBody3D] = []
var previous_position: Vector3
var previous_rotation: Basis
var velocity: Vector3 = Vector3.ZERO
var angular_velocity: Vector3 = Vector3.ZERO

# Controller action names
const GRIP_ACTION = "grip_click"
const TRIGGER_ACTION = "trigger_click"

func _ready() -> void:
	# Set up grab area if not assigned
	if not grab_area:
		grab_area = Area3D.new()
		add_child(grab_area)
		var collision_shape = CollisionShape3D.new()
		var sphere = SphereShape3D.new()
		sphere.radius = 0.15
		collision_shape.shape = sphere
		grab_area.add_child(collision_shape)
	
	# Set up grab point if not assigned
	if not grab_point:
		grab_point = Node3D.new()
		add_child(grab_point)
	
	# Connect signals
	grab_area.body_entered.connect(_on_body_entered)
	grab_area.body_exited.connect(_on_body_exited)
	
	# Store initial position and rotation
	previous_position = global_position
	previous_rotation = global_transform.basis

func _process(delta: float) -> void:
	# Calculate velocity for throwing
	if delta > 0:
		velocity = (global_position - previous_position) / delta
		var current_rotation = global_transform.basis
		angular_velocity = calculate_angular_velocity(previous_rotation, current_rotation, delta)
		
		previous_position = global_position
		previous_rotation = current_rotation
	
	# Check for grip button press/release
	var grip_pressed = get_float(GRIP_ACTION) > 0.5
	
	if grip_pressed and held_object == null:
		try_grab_object()
	elif not grip_pressed and held_object != null:
		release_object()
	
	# Update held object position
	if held_object:
		update_held_object()

func try_grab_object() -> void:
	if grabbable_objects.is_empty():
		return
	
	# Find closest grabbable object
	var closest_object: RigidBody3D = null
	var closest_distance: float = INF
	
	for obj in grabbable_objects:
		if obj and is_instance_valid(obj):
			var distance = global_position.distance_to(obj.global_position)
			if distance < closest_distance:
				closest_distance = distance
				closest_object = obj
	
	if closest_object:
		grab_object(closest_object)

func grab_object(obj: RigidBody3D) -> void:
	held_object = obj
	held_object.freeze = true
	
	# Haptic feedback
	trigger_haptic_pulse(0.3, 0.1)
	
	print("Grabbed: ", held_object.name)

func release_object() -> void:
	if not held_object:
		return
	
	held_object.freeze = false
	
	# Apply throwing velocity
	var throw_multiplier = 1.5  # Adjust for more/less throwing power
	held_object.linear_velocity = velocity * throw_multiplier
	held_object.angular_velocity = angular_velocity * throw_multiplier
	
	# Haptic feedback
	trigger_haptic_pulse(0.2, 0.05)
	
	print("Released: ", held_object.name, " with velocity: ", velocity)
	
	held_object = null

func update_held_object() -> void:
	if held_object and is_instance_valid(held_object):
		# Move object to grab point
		held_object.global_position = grab_point.global_position
		held_object.global_rotation = grab_point.global_rotation

func calculate_angular_velocity(prev_basis: Basis, current_basis: Basis, delta: float) -> Vector3:
	# Calculate rotation difference
	var rotation_diff = prev_basis.inverse() * current_basis
	var axis_angle = rotation_diff.get_rotation_quaternion().get_axis() * rotation_diff.get_rotation_quaternion().get_angle()
	return axis_angle / delta

func trigger_haptic_pulse(amplitude: float, duration: float) -> void:
	# Trigger haptic feedback on the controller
	# Note: Actual implementation depends on OpenXR haptics support
	pass

func _on_body_entered(body: Node3D) -> void:
	if body is RigidBody3D and body.has_meta("grabbable"):
		grabbable_objects.append(body)

func _on_body_exited(body: Node3D) -> void:
	if body is RigidBody3D:
		grabbable_objects.erase(body)
