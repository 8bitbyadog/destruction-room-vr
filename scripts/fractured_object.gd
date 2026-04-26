extends Node3D
## Container for fractured object pieces with explosion effect

@export var explosion_force: float = 5.0
@export var cleanup_time: float = 10.0  # Time before pieces are removed

var pieces: Array[RigidBody3D] = []

func _ready() -> void:
	# Collect all RigidBody3D children as pieces
	for child in get_children():
		if child is RigidBody3D:
			pieces.append(child)
	
	# Start cleanup timer
	await get_tree().create_timer(cleanup_time).timeout
	cleanup_pieces()

func apply_explosion(center: Vector3, initial_velocity: Vector3) -> void:
	for piece in pieces:
		if not is_instance_valid(piece):
			continue
		
		# Calculate direction from center to piece
		var direction = (piece.global_position - center).normalized()
		
		# Add some randomness
		direction += Vector3(
			randf_range(-0.3, 0.3),
			randf_range(-0.3, 0.3),
			randf_range(-0.3, 0.3)
		)
		direction = direction.normalized()
		
		# Apply impulse
		var impulse = direction * explosion_force
		piece.apply_central_impulse(impulse)
		
		# Inherit some of the original velocity
		piece.linear_velocity += initial_velocity * 0.5
		
		# Add random angular velocity for spinning
		piece.angular_velocity = Vector3(
			randf_range(-5, 5),
			randf_range(-5, 5),
			randf_range(-5, 5)
		)

func cleanup_pieces() -> void:
	# Fade out and remove pieces
	for piece in pieces:
		if is_instance_valid(piece):
			piece.queue_free()
	
	queue_free()
