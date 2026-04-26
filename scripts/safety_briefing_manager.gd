extends Node3D
class_name SafetyBriefingManager

## Manages the safety briefing sequence with voiceover and visual demonstrations

signal briefing_completed
signal briefing_skipped

@export var voiceover_audio: AudioStream
@export var briefing_duration: float = 90.0
@export var can_skip: bool = true

@onready var voiceover_player = $AudioPlayers/VoiceoverPlayer
@onready var hologram_display = $HolographicDisplay/ProjectionArea

var briefing_active: bool = false
var time_elapsed: float = 0.0
var hologram_animation_time: float = 0.0

func _ready():
	if voiceover_audio:
		voiceover_player.stream = voiceover_audio

func _process(delta):
	if briefing_active:
		time_elapsed += delta
		hologram_animation_time += delta
		
		# Animate holographic display
		animate_hologram(delta)
		
		# Check if briefing is complete
		if time_elapsed >= briefing_duration:
			complete_briefing()

func start_briefing():
	"""Begin the safety briefing sequence"""
	briefing_active = true
	time_elapsed = 0.0
	hologram_animation_time = 0.0
	
	if voiceover_player.stream:
		voiceover_player.play()
	
	print("Safety briefing started. Duration: ", briefing_duration, " seconds")

func skip_briefing():
	"""Skip the briefing (for returning users)"""
	if can_skip:
		briefing_active = false
		voiceover_player.stop()
		briefing_skipped.emit()
		print("Safety briefing skipped")

func complete_briefing():
	"""Complete the briefing normally"""
	briefing_active = false
	briefing_completed.emit()
	print("Safety briefing completed")

func animate_hologram(delta: float):
	"""Animate the holographic safety demonstration"""
	# Pulsing effect
	var pulse = 1.0 + sin(hologram_animation_time * 3.0) * 0.1
	hologram_display.scale = Vector3(pulse, pulse, 1.0)
	
	# Rotation for visual interest
	hologram_display.rotation.y += delta * 0.5

func get_briefing_progress() -> float:
	"""Returns progress from 0.0 to 1.0"""
	return clamp(time_elapsed / briefing_duration, 0.0, 1.0)

## Key safety points covered in briefing:
## 1. Proper tool handling (grip, swing technique)
## 2. Safety zone boundaries (stay within designated areas)
## 3. Prohibited actions (no throwing at walls/ceiling, no aiming at people)
## 4. Emergency stop procedures
## 5. Protective gear importance (even in VR for immersion)
