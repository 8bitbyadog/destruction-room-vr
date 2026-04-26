extends Node3D
## Manages spawning of destructible objects in the room

@export var spawn_points: Array[Node3D] = []
@export var object_scenes: Array[PackedScene] = []
@export var auto_spawn_on_ready: bool = true
@export var respawn_delay: float = 5.0  # Time before respawning objects

var spawned_objects: Dictionary = {}  # Track spawned objects by spawn point

func _ready() -> void:
	# Collect spawn points if not manually assigned
	if spawn_points.is_empty():
		for child in get_children():
			if child is Node3D and child.has_meta("spawn_point"):
				spawn_points.append(child)
	
	if auto_spawn_on_ready:
		spawn_all_objects()

func spawn_all_objects() -> void:
	for i in range(spawn_points.size()):
		if i < object_scenes.size():
			spawn_object_at_point(i, object_scenes[i])

func spawn_object_at_point(point_index: int, scene: PackedScene) -> void:
	if point_index >= spawn_points.size():
		return
	
	var spawn_point = spawn_points[point_index]
	var instance = scene.instantiate()
	
	add_child(instance)
	instance.global_position = spawn_point.global_position
	instance.global_rotation = spawn_point.global_rotation
	
	# Track the spawned object
	spawned_objects[point_index] = instance
	
	# Connect to object's tree_exiting signal for respawning
	if instance.has_signal("tree_exiting"):
		instance.tree_exiting.connect(_on_object_destroyed.bind(point_index, scene))

func _on_object_destroyed(point_index: int, scene: PackedScene) -> void:
	# Remove from tracking
	spawned_objects.erase(point_index)
	
	# Respawn after delay
	if respawn_delay > 0:
		await get_tree().create_timer(respawn_delay).timeout
		spawn_object_at_point(point_index, scene)

func spawn_random_object() -> void:
	if object_scenes.is_empty() or spawn_points.is_empty():
		return
	
	var random_scene = object_scenes[randi() % object_scenes.size()]
	var random_point = randi() % spawn_points.size()
	
	spawn_object_at_point(random_point, random_scene)

func clear_all_objects() -> void:
	for obj in spawned_objects.values():
		if is_instance_valid(obj):
			obj.queue_free()
	spawned_objects.clear()
