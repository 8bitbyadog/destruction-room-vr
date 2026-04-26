extends RigidBody3D
class_name BreakableObject
## Enhanced base class for all destructible objects with material-based destruction

@export var material_type: MaterialType.Type = MaterialType.Type.WOOD
@export var fractured_scene: PackedScene  # Pre-fractured version of this object
@export var break_particles: PackedScene  # Particle effect on destruction

## Damage states
enum DamageState {
	PRISTINE,
	DAMAGED,
	HEAVILY_DAMAGED,
	DESTROYED
}

var current_damage_state: DamageState = DamageState.PRISTINE
var accumulated_damage: float = 0.0  # 0.0 to 1.0
var is_broken: bool = false
var material_properties: MaterialType.MaterialProperties

# Visual damage tracking for metals (denting)
var dent_positions: Array[Vector3] = []
var max_dents: int = 5

func _ready() -> void:
	# Get material properties
	material_properties = MaterialType.get_properties(material_type)
	
	# Mark as grabbable for hand controllers
	set_meta("grabbable", true)
	set_meta("material_type", material_type)
	
	# Connect collision signal
	body_entered.connect(_on_body_entered)
	
	# Set up physics properties based on material
	contact_monitor = true
	max_contacts_reported = 4
	
	# Apply material-based physics properties
	apply_material_physics()

func apply_material_physics():
	"""Apply physics properties based on material type"""
	# Adjust mass based on density (assuming 1m³ volume, scale as needed)
	var volume = estimate_volume()
	mass = material_properties.density * volume / 1000.0  # Convert to reasonable VR scale
	
	# Set bounce based on elasticity
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.bounce = material_properties.elasticity

func estimate_volume() -> float:
	"""Estimate object volume from collision shapes"""
	var volume = 0.001  # Default small volume
	for child in get_children():
		if child is CollisionShape3D and child.shape is BoxShape3D:
			var box = child.shape as BoxShape3D
			volume = box.size.x * box.size.y * box.size.z
			break
	return volume

func _on_body_entered(body: Node) -> void:
	if is_broken:
		return
	
	# Calculate impact velocity and damage
	var impact_velocity = linear_velocity.length()
	
	# Get other object's material if it has one
	var other_material = MaterialType.Type.WOOD
	if body.has_meta("material_type"):
		other_material = body.get_meta("material_type")
	
	# Calculate damage based on material properties
	var damage = MaterialType.calculate_impact_damage(material_type, impact_velocity)
	
	# Apply damage
	if damage > 0.01:  # Minimum threshold
		take_damage(damage, global_position)
		
		# Notify audio system of impact
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("play_impact_sound"):
			audio_manager.play_impact_sound(material_type, other_material, impact_velocity, global_position)

func take_damage(amount: float, impact_position: Vector3) -> void:
	accumulated_damage += amount
	accumulated_damage = clamp(accumulated_damage, 0.0, 1.0)
	
	# Update damage state
	update_damage_state()
	
	# Apply visual damage effects
	apply_visual_damage(impact_position)
	
	# Check if object should break
	if MaterialType.should_break(material_type, accumulated_damage) and not is_broken:
		break_object()

func update_damage_state():
	"""Update damage state based on accumulated damage"""
	var previous_state = current_damage_state
	
	if accumulated_damage < 0.3:
		current_damage_state = DamageState.PRISTINE
	elif accumulated_damage < 0.6:
		current_damage_state = DamageState.DAMAGED
	elif accumulated_damage < 0.9:
		current_damage_state = DamageState.HEAVILY_DAMAGED
	else:
		current_damage_state = DamageState.DESTROYED
	
	# Trigger visual changes if state changed
	if previous_state != current_damage_state:
		on_damage_state_changed()

func on_damage_state_changed():
	"""Called when damage state changes - override for custom visuals"""
	match current_damage_state:
		DamageState.DAMAGED:
			apply_damaged_appearance()
		DamageState.HEAVILY_DAMAGED:
			apply_heavily_damaged_appearance()

func apply_damaged_appearance():
	"""Apply visual changes for damaged state"""
	# For glass/ceramic: show cracks
	if material_type in [MaterialType.Type.GLASS, MaterialType.Type.CERAMIC]:
		# Would apply crack decals/shaders here
		pass
	
	# For metal: show dents
	elif material_type == MaterialType.Type.METAL:
		# Denting handled in apply_visual_damage
		pass

func apply_heavily_damaged_appearance():
	"""Apply visual changes for heavily damaged state"""
	# More severe cracks, deeper dents, etc.
	pass

func apply_visual_damage(impact_position: Vector3):
	"""Apply visual damage effects based on material type"""
	match material_type:
		MaterialType.Type.METAL:
			apply_dent(impact_position)
		MaterialType.Type.GLASS, MaterialType.Type.CERAMIC:
			apply_crack(impact_position)

func apply_dent(impact_position: Vector3):
	"""Apply dent to metal surface"""
	if dent_positions.size() < max_dents:
		dent_positions.append(to_local(impact_position))
		# In a full implementation, this would deform the mesh or apply a shader effect

func apply_crack(impact_position: Vector3):
	"""Apply crack to glass/ceramic surface"""
	# In a full implementation, this would add crack decals or modify shader
	pass

func break_object() -> void:
	is_broken = true
	current_damage_state = DamageState.DESTROYED
	
	print("Breaking: ", name, " (", MaterialType.get_type_name(material_type), ")")
	
	# Spawn fractured pieces
	if fractured_scene:
		spawn_fractured_pieces()
	
	# Spawn particles
	if break_particles:
		spawn_break_particles()
	
	# Play break sound through audio manager
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager and audio_manager.has_method("play_break_sound"):
		audio_manager.play_break_sound(material_type, global_position)
	
	# Remove original object
	queue_free()

func spawn_fractured_pieces() -> void:
	var fractured_instance = fractured_scene.instantiate()
	get_parent().add_child(fractured_instance)
	
	# Match position and rotation
	fractured_instance.global_position = global_position
	fractured_instance.global_rotation = global_rotation
	
	# Apply explosion force to pieces
	if fractured_instance.has_method("apply_explosion"):
		fractured_instance.apply_explosion(global_position, linear_velocity)

func spawn_break_particles() -> void:
	var particles_instance = break_particles.instantiate()
	get_parent().add_child(particles_instance)
	particles_instance.global_position = global_position
	
	# Auto-cleanup particles after emission
	if particles_instance is GPUParticles3D:
		particles_instance.one_shot = true
		particles_instance.emitting = true
		# Queue free after lifetime
		await get_tree().create_timer(particles_instance.lifetime + 1.0).timeout
		particles_instance.queue_free()

func get_damage_percentage() -> float:
	"""Returns damage as percentage (0-100)"""
	return accumulated_damage * 100.0

func get_material_name() -> String:
	"""Returns human-readable material name"""
	return MaterialType.get_type_name(material_type)
