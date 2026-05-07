extends Node3D

## World-space HUD that lazily follows the player's head.
## Attach as a child of XRCamera3D or XROrigin3D.

@export var follow_speed: float = 3.0
@export var distance_from_head: float = 1.2
@export var vertical_offset: float = -0.25

@onready var score_label: Label3D = $ScoreLabel
@onready var time_label: Label3D = $TimeLabel
@onready var combo_label: Label3D = $ComboLabel

var _target_transform: Transform3D
var _camera: XRCamera3D

func _ready() -> void:
	# Find the XR camera
	_camera = get_viewport().get_camera_3d() as XRCamera3D
	if not _camera:
		push_warning("HUD: Could not find XRCamera3D — falling back to parent")
		_camera = get_parent() as XRCamera3D

	var score_manager = get_node_or_null("/root/ScoreManager")
	if score_manager:
		score_manager.score_changed.connect(_on_score_changed)
		score_manager.combo_updated.connect(_on_combo_updated)

	combo_label.visible = false

func _process(delta: float) -> void:
	if not _camera:
		return

	# Target position: in front of and slightly below the camera
	var cam_t := _camera.global_transform
	var forward := -cam_t.basis.z
	var target_pos := cam_t.origin + forward * distance_from_head + Vector3(0, vertical_offset, 0)
	_target_transform = Transform3D(cam_t.basis, target_pos)

	# Lazy follow so the HUD doesn't snap aggressively
	global_transform = global_transform.interpolate_with(_target_transform, clamp(follow_speed * delta, 0.0, 1.0))

func update_time(seconds_remaining: float) -> void:
	if not time_label:
		return
	var mins := int(seconds_remaining) / 60
	var secs := int(seconds_remaining) % 60
	time_label.text = "%02d:%02d" % [mins, secs]

func _on_score_changed(new_score: int) -> void:
	if score_label:
		score_label.text = "Score\n%d" % new_score

func _on_combo_updated(combo: int, multiplier: int) -> void:
	if not combo_label:
		return
	if combo <= 1:
		combo_label.visible = false
		return
	combo_label.visible = true
	combo_label.text = "x%d COMBO" % multiplier
