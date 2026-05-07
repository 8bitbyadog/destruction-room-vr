extends XRController3D

@export var hand_mesh: MeshInstance3D
@export var grab_area: Area3D
@export var grab_point: Node3D

var held_object: RigidBody3D = null
var grabbable_objects: Array[RigidBody3D] = []
var previous_position: Vector3
var previous_rotation: Basis
var velocity: Vector3 = Vector3.ZERO
var angular_velocity: Vector3 = Vector3.ZERO
var _grip_was_pressed: bool = false

const GRIP_ACTION = "grip"
const THROW_MULTIPLIER = 1.5

func _ready() -> void:
	if not grab_area:
		grab_area = Area3D.new()
		add_child(grab_area)
		var collision_shape = CollisionShape3D.new()
		var sphere = SphereShape3D.new()
		sphere.radius = 0.15
		collision_shape.shape = sphere
		grab_area.add_child(collision_shape)

	if not grab_point:
		grab_point = Node3D.new()
		grab_point.position = Vector3(0, 0, -0.1)
		add_child(grab_point)

	grab_area.body_entered.connect(_on_body_entered)
	grab_area.body_exited.connect(_on_body_exited)

	previous_position = global_position
	previous_rotation = global_transform.basis

func _physics_process(delta: float) -> void:
	if delta > 0:
		velocity = (global_position - previous_position) / delta
		var current_rotation = global_transform.basis
		angular_velocity = _calc_angular_velocity(previous_rotation, current_rotation, delta)
		previous_position = global_position
		previous_rotation = current_rotation

	var grip_pressed = get_float(GRIP_ACTION) > 0.5

	if grip_pressed and not _grip_was_pressed:
		if held_object == null:
			try_grab_object()
	elif not grip_pressed and _grip_was_pressed:
		if held_object != null:
			release_object()

	_grip_was_pressed = grip_pressed

	if held_object:
		_update_held_object()

func try_grab_object() -> void:
	if grabbable_objects.is_empty():
		return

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
	do_haptic_pulse(0.5, 0.1)

func release_object() -> void:
	if not held_object:
		return

	held_object.freeze = false
	held_object.linear_velocity = velocity * THROW_MULTIPLIER
	held_object.angular_velocity = angular_velocity * THROW_MULTIPLIER
	do_haptic_pulse(0.3, 0.05)
	held_object = null

func _update_held_object() -> void:
	if held_object and is_instance_valid(held_object):
		held_object.global_transform = Transform3D(grab_point.global_basis, grab_point.global_position)

func _calc_angular_velocity(prev_basis: Basis, current_basis: Basis, delta: float) -> Vector3:
	var rotation_diff = prev_basis.inverse() * current_basis
	var q = rotation_diff.get_rotation_quaternion()
	return q.get_axis() * (q.get_angle() / delta)

func do_haptic_pulse(amplitude: float, duration: float) -> void:
	trigger_haptic_pulse("haptic", 0.0, clamp(amplitude, 0.0, 1.0), duration, 0.0)

func _on_body_entered(body: Node3D) -> void:
	if body is RigidBody3D and body.has_meta("grabbable"):
		grabbable_objects.append(body as RigidBody3D)

func _on_body_exited(body: Node3D) -> void:
	if body is RigidBody3D:
		grabbable_objects.erase(body as RigidBody3D)
