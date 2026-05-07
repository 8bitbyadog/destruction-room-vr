extends Node
class_name AudioManager

## Central audio management system for material-based impact sounds

# Audio pools for performance
var audio_player_pool: Array[AudioStreamPlayer3D] = []
var pool_size: int = 20
var active_sounds: int = 0
var max_simultaneous_sounds: int = 15

# Audio libraries (will be populated with actual audio files)
var metal_impact_sounds: Dictionary = {}
var glass_impact_sounds: Dictionary = {}
var ceramic_impact_sounds: Dictionary = {}
var wood_impact_sounds: Dictionary = {}
var plastic_impact_sounds: Dictionary = {}
var weapon_sounds: Dictionary = {}

# Volume settings
@export var master_volume: float = 1.0
@export var impact_volume: float = 0.8
@export var break_volume: float = 1.0
@export var weapon_volume: float = 0.7

func _ready():
	# Initialize audio player pool
	initialize_audio_pool()
	
	# Load audio libraries
	load_audio_libraries()

func initialize_audio_pool():
	"""Create a pool of reusable audio players for performance"""
	for i in range(pool_size):
		var player = AudioStreamPlayer3D.new()
		player.max_distance = 30.0
		player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(player)
		audio_player_pool.append(player)
		# Connect finished signal once per player at pool creation time
		player.finished.connect(_on_sound_finished)

func get_available_player() -> AudioStreamPlayer3D:
	"""Get an available audio player from the pool"""
	for player in audio_player_pool:
		if not player.playing:
			return player
	# All busy — find the one that started playing longest ago (first in pool)
	return audio_player_pool[0]

func load_audio_libraries():
	"""Load all audio files into categorized dictionaries"""
	# Metal sounds
	metal_impact_sounds = {
		"light": load_sound_variations("res://audio/metal/metal_impact_light", 5),
		"heavy": load_sound_variations("res://audio/metal/metal_impact_heavy", 5),
		"scrape": load_sound_variations("res://audio/metal/metal_scrape", 3),
		"clang": load_sound_variations("res://audio/metal/metal_clang", 5),
		"break": load_sound_variations("res://audio/metal/metal_break", 3)
	}
	
	# Glass sounds
	glass_impact_sounds = {
		"crack": load_sound_variations("res://audio/glass/glass_crack", 3),
		"shatter": load_sound_variations("res://audio/glass/glass_shatter", 5),
		"tinkle": load_sound_variations("res://audio/glass/glass_tinkle", 3),
		"break": load_sound_variations("res://audio/glass/glass_shatter", 5)
	}
	
	# Ceramic sounds
	ceramic_impact_sounds = {
		"break": load_sound_variations("res://audio/ceramic/ceramic_break", 5),
		"chip": load_sound_variations("res://audio/ceramic/ceramic_chip", 3)
	}
	
	# Wood sounds
	wood_impact_sounds = {
		"splinter": load_sound_variations("res://audio/wood/wood_splinter", 5),
		"crack": load_sound_variations("res://audio/wood/wood_crack", 3),
		"thud": load_sound_variations("res://audio/wood/wood_thud", 5),
		"break": load_sound_variations("res://audio/wood/wood_splinter", 5)
	}
	
	# Plastic sounds
	plastic_impact_sounds = {
		"crack": load_sound_variations("res://audio/plastic/plastic_crack", 3),
		"break": load_sound_variations("res://audio/plastic/plastic_break", 3)
	}
	
	# Weapon sounds
	weapon_sounds = {
		"sledgehammer_swing": load_sound_variations("res://audio/weapon/sledgehammer_swing", 3),
		"bat_swing": load_sound_variations("res://audio/weapon/bat_swing", 3),
		"axe_throw": load_sound_variations("res://audio/weapon/axe_throw", 3),
		"shuriken_whistle": load_sound_variations("res://audio/weapon/shuriken_whistle", 2),
		"weapon_stick": load_sound_variations("res://audio/weapon/weapon_stick", 3)
	}

func load_sound_variations(base_path: String, count: int) -> Array[AudioStream]:
	"""Load numbered sound variations (e.g., sound_01.wav, sound_02.wav)"""
	var sounds: Array[AudioStream] = []
	for i in range(1, count + 1):
		var path = "%s_%02d.wav" % [base_path, i]
		if ResourceLoader.exists(path):
			var sound = load(path)
			if sound:
				sounds.append(sound)
	return sounds

func play_impact_sound(material1: MaterialType.Type, material2: MaterialType.Type, velocity: float, position: Vector3):
	"""Play impact sound based on materials and velocity"""
	# Recount playing sounds before checking limit
	active_sounds = audio_player_pool.filter(func(p): return p.playing).size()
	if active_sounds >= max_simultaneous_sounds:
		return
	
	# Determine which material sound to use (prioritize harder material)
	var props1 = MaterialType.get_properties(material1)
	var props2 = MaterialType.get_properties(material2)
	var primary_material = material1 if props1.hardness > props2.hardness else material2
	
	# Get appropriate sound based on velocity
	var sound_type = "light" if velocity < 3.0 else "heavy"
	var sound = get_material_impact_sound(primary_material, sound_type)
	
	if sound:
		play_sound_3d(sound, position, velocity_to_volume(velocity) * impact_volume)

func play_break_sound(material: MaterialType.Type, position: Vector3):
	"""Play destruction sound for material"""
	var sound = get_material_break_sound(material)
	if sound:
		play_sound_3d(sound, position, break_volume)

func play_weapon_sound(weapon_type: String, position: Vector3, volume_multiplier: float = 1.0):
	"""Play weapon-specific sound (swing, throw, etc.)"""
	if weapon_sounds.has(weapon_type):
		var sounds = weapon_sounds[weapon_type]
		if sounds.size() > 0:
			var sound = sounds[randi() % sounds.size()]
			play_sound_3d(sound, position, weapon_volume * volume_multiplier)

func get_material_impact_sound(material: MaterialType.Type, intensity: String) -> AudioStream:
	"""Get impact sound for material type"""
	var sound_dict = get_material_sound_dict(material)
	if sound_dict.has(intensity):
		var sounds = sound_dict[intensity]
		if sounds.size() > 0:
			return sounds[randi() % sounds.size()]
	return null

func get_material_break_sound(material: MaterialType.Type) -> AudioStream:
	"""Get break sound for material type"""
	var sound_dict = get_material_sound_dict(material)
	if sound_dict.has("break"):
		var sounds = sound_dict["break"]
		if sounds.size() > 0:
			return sounds[randi() % sounds.size()]
	return null

func get_material_sound_dict(material: MaterialType.Type) -> Dictionary:
	"""Get sound dictionary for material type"""
	match material:
		MaterialType.Type.METAL:
			return metal_impact_sounds
		MaterialType.Type.GLASS:
			return glass_impact_sounds
		MaterialType.Type.CERAMIC:
			return ceramic_impact_sounds
		MaterialType.Type.WOOD:
			return wood_impact_sounds
		MaterialType.Type.PLASTIC:
			return plastic_impact_sounds
		_:
			return wood_impact_sounds  # Default

func play_sound_3d(sound: AudioStream, position: Vector3, volume: float):
	"""Play a 3D positioned sound"""
	var player = get_available_player()
	player.stream = sound
	player.global_position = position
	player.volume_db = linear_to_db(volume * master_volume)
	player.pitch_scale = randf_range(0.95, 1.05)
	player.play()

func _on_sound_finished():
	# active_sounds is now derived directly to stay accurate
	active_sounds = 0
	for player in audio_player_pool:
		if player.playing:
			active_sounds += 1

func velocity_to_volume(velocity: float) -> float:
	"""Convert impact velocity to volume (0.0 - 1.0)"""
	# Map velocity range 0-10 to volume 0.2-1.0
	var normalized = clamp(velocity / 10.0, 0.0, 1.0)
	return 0.2 + (normalized * 0.8)

func linear_to_db(linear: float) -> float:
	"""Convert linear volume to decibels"""
	if linear <= 0.0:
		return -80.0
	return 20.0 * log(linear) / log(10.0)
