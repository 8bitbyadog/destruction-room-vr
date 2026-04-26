extends Node3D
class_name EnvironmentManager

## Manages the destruction room environment including lighting, zones, and ambience

enum Zone {
	LOBBY,
	SAFETY_BRIEFING,
	DESTRUCTION_BAY,
	AX_THROWING,
	SKEET_SHOOTING
}

@export var current_zone: Zone = Zone.LOBBY
@export var ambient_sound: AudioStream
@export var destruction_bay_lights_energy: float = 1.5
@export var ambient_lights_energy: float = 0.6

@onready var destruction_bay_lights = $Lighting/DestructionBayLights
@onready var ambient_string_lights = $Lighting/AmbientStringLights
@onready var ambience_player = $AudioPlayers/AmbiencePlayer

func _ready():
	setup_environment()
	if ambient_sound:
		ambience_player.stream = ambient_sound
		ambience_player.play()

func setup_environment():
	"""Initialize environment based on current zone"""
	match current_zone:
		Zone.LOBBY:
			set_lobby_lighting()
		Zone.SAFETY_BRIEFING:
			set_briefing_lighting()
		Zone.DESTRUCTION_BAY:
			set_destruction_lighting()
		Zone.AX_THROWING:
			set_ax_throwing_lighting()
		Zone.SKEET_SHOOTING:
			set_skeet_lighting()

func change_zone(new_zone: Zone):
	"""Transition to a different zone with appropriate lighting"""
	current_zone = new_zone
	setup_environment()

func set_lobby_lighting():
	"""Warm, welcoming ambient lighting"""
	for light in ambient_string_lights.get_children():
		if light is OmniLight3D:
			light.light_energy = ambient_lights_energy
	
	for light in destruction_bay_lights.get_children():
		if light is SpotLight3D:
			light.light_energy = 0.3

func set_briefing_lighting():
	"""Clear, instructional lighting"""
	for light in destruction_bay_lights.get_children():
		if light is SpotLight3D:
			light.light_energy = 1.0
	
	for light in ambient_string_lights.get_children():
		if light is OmniLight3D:
			light.light_energy = 0.4

func set_destruction_lighting():
	"""Bright, energetic lighting for destruction bay"""
	for light in destruction_bay_lights.get_children():
		if light is SpotLight3D:
			light.light_energy = destruction_bay_lights_energy
	
	for light in ambient_string_lights.get_children():
		if light is OmniLight3D:
			light.light_energy = ambient_lights_energy

func set_ax_throwing_lighting():
	"""Focused lighting on targets"""
	for light in destruction_bay_lights.get_children():
		if light is SpotLight3D:
			light.light_energy = 1.2
	
	for light in ambient_string_lights.get_children():
		if light is OmniLight3D:
			light.light_energy = 0.5

func set_skeet_lighting():
	"""Bright, even lighting for tracking flying objects"""
	for light in destruction_bay_lights.get_children():
		if light is SpotLight3D:
			light.light_energy = 1.8
	
	for light in ambient_string_lights.get_children():
		if light is OmniLight3D:
			light.light_energy = 0.3

func get_zone_name() -> String:
	"""Returns human-readable zone name"""
	match current_zone:
		Zone.LOBBY:
			return "Lobby"
		Zone.SAFETY_BRIEFING:
			return "Safety Briefing"
		Zone.DESTRUCTION_BAY:
			return "Destruction Bay"
		Zone.AX_THROWING:
			return "Ax Throwing Lanes"
		Zone.SKEET_SHOOTING:
			return "Skeet Shooting Range"
		_:
			return "Unknown"
