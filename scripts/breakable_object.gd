extends RigidBody3D
class_name BreakableObject

@export var material_type: MaterialType.Type = MaterialType.Type.WOOD
@export var fractured_scene: PackedScene
@export var break_particles: PackedScene
@export var health: float = 100.0
@export var break_threshold: float = 20.0  # Min impact force to register damage

enum DamageState { PRISTINE, DAMAGED, HEAVILY_DAMAGED, DESTROYED }

var current_damage_state: DamageState = DamageState.PRISTINE
var current_health: float
var is_broken: bool = false
var material_properties: MaterialType.MaterialProperties

var dent_positions: Array[Vector3] = []
var max_dents: int = 5

func _ready() -> void:
	material_properties = MaterialType.get_properties(material_type)
	current_health = health

	set_meta("grabbable", true)
	set_meta("material_type", material_type)

	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_on_body_entered)

	apply_material_physics()

func apply_material_physics() -> void:
	var volume = _estimate_volume()
	mass = material_properties.density * volume / 1000.0
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.bounce = material_properties.elasticity

func _estimate_volume() -> float:
	for child in get_children():
		if child is CollisionShape3D and child.shape is BoxShape3D:
			var box := child.shape as BoxShape3D
			return box.size.x * box.size.y * box.size.z
	return 0.001

func _on_body_entered(body: Node) -> void:
	if is_broken:
		return

	var impact_velocity = linear_velocity.length()
	var damage = MaterialType.calculate_impact_damage(material_type, impact_velocity)

	# Skip negligible impacts
	if damage * 500.0 < break_threshold:
		return

	var other_material = MaterialType.Type.WOOD
	if body.has_meta("material_type"):
		other_material = body.get_meta("material_type")

	take_damage(damage, global_position)

	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager:
		audio_manager.play_impact_sound(material_type, other_material, impact_velocity, global_position)

func take_damage(amount: float, impact_position: Vector3) -> void:
	current_health -= amount * 500.0
	current_health = max(current_health, 0.0)

	var damage_ratio = 1.0 - (current_health / health)
	_set_damage_ratio(damage_ratio)
	apply_visual_damage(impact_position)

	if current_health <= 0 and not is_broken:
		break_object()

func _set_damage_ratio(ratio: float) -> void:
	var previous_state = current_damage_state

	if ratio < 0.3:
		current_damage_state = DamageState.PRISTINE
	elif ratio < 0.6:
		current_damage_state = DamageState.DAMAGED
	elif ratio < 0.9:
		current_damage_state = DamageState.HEAVILY_DAMAGED
	else:
		current_damage_state = DamageState.DESTROYED

	if previous_state != current_damage_state:
		_on_damage_state_changed()

func _on_damage_state_changed() -> void:
	match current_damage_state:
		DamageState.DAMAGED:
			_apply_damaged_appearance()
		DamageState.HEAVILY_DAMAGED:
			_apply_heavily_damaged_appearance()

func _apply_damaged_appearance() -> void:
	pass  # Override in subclasses or use shader parameters

func _apply_heavily_damaged_appearance() -> void:
	pass

func apply_visual_damage(impact_position: Vector3) -> void:
	match material_type:
		MaterialType.Type.METAL:
			apply_dent(impact_position)
		MaterialType.Type.GLASS, MaterialType.Type.CERAMIC:
			apply_crack(impact_position)

func apply_dent(impact_position: Vector3) -> void:
	if dent_positions.size() < max_dents:
		dent_positions.append(to_local(impact_position))

func apply_crack(_impact_position: Vector3) -> void:
	pass  # Extend with shader-based crack decals

func break_object() -> void:
	is_broken = true
	current_damage_state = DamageState.DESTROYED

	var score_manager = get_node_or_null("/root/ScoreManager")
	if score_manager:
		score_manager.add_destruction_score(material_type)

	if fractured_scene:
		spawn_fractured_pieces()

	if break_particles:
		_spawn_break_particles_deferred()

	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager:
		audio_manager.play_break_sound(material_type, global_position)

	queue_free()

func spawn_fractured_pieces() -> void:
	var fractured_instance = fractured_scene.instantiate()
	get_parent().add_child(fractured_instance)
	fractured_instance.global_position = global_position
	fractured_instance.global_rotation = global_rotation
	if fractured_instance.has_method("apply_explosion"):
		fractured_instance.apply_explosion(global_position, linear_velocity)

func _spawn_break_particles_deferred() -> void:
	# Use call_deferred so we're not inside a physics callback when adding nodes
	# We also avoid await-after-queue_free by connecting to the timer signal directly
	var particles_instance = break_particles.instantiate()
	get_parent().add_child(particles_instance)
	particles_instance.global_position = global_position

	if particles_instance is GPUParticles3D:
		particles_instance.one_shot = true
		particles_instance.emitting = true
		var timer = get_tree().create_timer(particles_instance.lifetime + 1.0)
		timer.timeout.connect(particles_instance.queue_free)

func get_damage_percentage() -> float:
	return (1.0 - current_health / health) * 100.0

func get_material_name() -> String:
	return MaterialType.get_type_name(material_type)
