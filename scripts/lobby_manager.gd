extends Node3D
class_name LobbyManager

## Manages the lobby environment including music, decorations, and transitions

@export var lobby_music: AudioStream
@export var transition_duration: float = 1.0

@onready var music_player = $AudioPlayers/LobbyMusicPlayer
@onready var neon_sign = $Lighting/NeonSign

var neon_pulse_time: float = 0.0

func _ready():
	if lobby_music:
		music_player.stream = lobby_music
		music_player.play()
	
	# Start neon sign pulsing animation
	set_process(true)

func _process(delta):
	# Pulse neon sign
	neon_pulse_time += delta
	var pulse = 1.0 + sin(neon_pulse_time * 2.0) * 0.2
	neon_sign.light_energy = 1.2 * pulse

func fade_out_music(duration: float = 1.0):
	"""Fade out lobby music for transition"""
	var tween = create_tween()
	tween.tween_property(music_player, "volume_db", -80.0, duration)
	await tween.finished
	music_player.stop()

func fade_in_music(duration: float = 1.0):
	"""Fade in lobby music"""
	music_player.volume_db = -80.0
	music_player.play()
	var tween = create_tween()
	tween.tween_property(music_player, "volume_db", -10.0, duration)
