# Destruction Room VR — Claude Code Guide

## Project
Godot 4.3 VR physics-based destruction room for Meta Quest 3 (OpenXR, GL Compatibility renderer, JoltPhysics3D).

## Architecture
- `scripts/xr_manager.gd` — OpenXR init; calls `xr_interface.initialize()` (not `is_initialized()`)
- `scripts/hand_controller.gd` — extends XRController3D; grip + throw in `_physics_process`
- `scripts/breakable_object.gd` — base class for all destructible RigidBody3D objects; uses `current_health` HP system driven by `@export var health`
- `scripts/material_type.gd` — static material properties (density, hardness, brittleness); used by breakable_object and audio_manager
- `scripts/score_manager.gd` — autoload singleton at `/root/ScoreManager`; tracks score + combo
- `scripts/audio/audio_manager.gd` — autoload singleton at `/root/AudioManager`; 20-player pool; expects WAV files under `audio/` (see README)
- `scripts/fractured_object.gd` — Node3D container for pre-fractured pieces; call `apply_explosion(center, vel)` after instantiating
- `scripts/object_spawner.gd` — spawns and respawns breakable objects at spawn point nodes
- `scripts/customer_journey_manager.gd` — Bronze/Silver/Gold package flow; not an autoload
- `scripts/hud.gd` — world-space HUD that lazily follows XRCamera3D

## Autoloads
`AudioManager` and `ScoreManager` are autoloads registered in `project.godot`.
Access them with `get_node_or_null("/root/AudioManager")` / `"/root/ScoreManager"`.

## Key conventions
- Haptic feedback: call `do_haptic_pulse(amplitude, duration)` on HandController (wraps the inherited `XRController3D.trigger_haptic_pulse`). Do NOT define a method named `trigger_haptic_pulse` — it shadows the parent.
- Particles: use `_spawn_break_particles_deferred()` pattern (timer signal, not `await`) because `break_object()` calls `queue_free()` on self immediately after.
- Room geometry: 6×6 m floor, 3 m walls; origin at centre-floor.

## Export config
`export_presets.cfg` — Android, arm64-v8a, min SDK 24, OpenXR + hand tracking enabled.

## Asset gaps (not blocking runtime)
- `audio/` — directories exist but WAV files must be sourced separately (see `audio/README.md`)
- `models/` — basic geometric meshes only; see `models/README.md`
- Fractured object scenes must be created per-object in Blender (see `BLENDER_FRACTURE_GUIDE.md`)
