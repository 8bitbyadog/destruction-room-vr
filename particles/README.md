# Particles Directory

This directory is for particle effect scenes.

## Creating Particle Effects in Godot

### Glass Break Particles
```
GlassBreakParticles (GPUParticles3D)
├── Amount: 30-50
├── Lifetime: 1.0-2.0 seconds
├── One Shot: true
├── Explosiveness: 0.8
└── Process Material:
    ├── Direction: Random
    ├── Spread: 180
    ├── Initial Velocity: 3-5
    ├── Gravity: (0, -9.8, 0)
    └── Scale: 0.01-0.05
```

### Ceramic Break Particles
```
CeramicBreakParticles (GPUParticles3D)
├── Amount: 20-40
├── Lifetime: 1.5-2.5 seconds
├── Color: Beige/White
└── Larger scale than glass
```

### Wood Break Particles
```
WoodBreakParticles (GPUParticles3D)
├── Amount: 15-30
├── Lifetime: 2.0-3.0 seconds
├── Color: Brown
└── Splinter-like shapes
```

### Dust Cloud
```
DustCloud (GPUParticles3D)
├── Amount: 50-100
├── Lifetime: 2.0-4.0 seconds
├── Color: Gray/White with transparency
├── Scale: Larger (0.1-0.3)
└── Slow velocity
```

## Particle Best Practices

### Performance
- Use GPUParticles3D (hardware accelerated)
- Keep particle count reasonable (< 100 per effect)
- Set `one_shot = true` for destruction effects
- Use simple particle meshes (quads or simple shapes)

### Visual Quality
- Match particle color to object material
- Add slight randomness to size and velocity
- Use gravity for realistic falling debris
- Add rotation for more dynamic movement

### Optimization
- Auto-cleanup after emission completes
- Pool and reuse particle systems
- Disable particles when far from player
- Use simpler effects on lower-end hardware

## Creating Particle Scenes

1. Create new scene in Godot
2. Add `GPUParticles3D` as root node
3. Configure particle properties
4. Create `ParticleProcessMaterial`
5. Set emission shape, velocity, gravity, etc.
6. Save as `.tscn` in this directory
7. Assign to `break_particles` in breakable objects

## Particle Resources

- [Godot Particles Tutorial](https://docs.godotengine.org/en/stable/tutorials/3d/particles/index.html)
- [Particle Effects Examples](https://godotengine.org/asset-library/asset?category=10&godot_version=4.0)

## Example Usage

```gdscript
# In breakable_object.gd
@export var break_particles: PackedScene = preload("res://particles/glass_break.tscn")

func spawn_break_particles() -> void:
    var particles = break_particles.instantiate()
    get_parent().add_child(particles)
    particles.global_position = global_position
    particles.emitting = true
```

## Recommended Particle Effects

- ✨ `glass_break.tscn` - Sharp, glittery shards
- 💨 `ceramic_break.tscn` - Dusty ceramic chunks
- 🪵 `wood_break.tscn` - Wooden splinters
- 💥 `impact_spark.tscn` - Impact flash/sparks
- 🌫️ `dust_cloud.tscn` - General dust/debris
- ⚡ `explosion.tscn` - Larger destruction effect
