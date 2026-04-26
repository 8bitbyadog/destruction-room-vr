# Models Directory

This directory is for 3D models and assets.

## Model Formats

Godot 4 supports:
- **glTF 2.0** (.gltf, .glb) - **Recommended**
- Collada (.dae)
- FBX (via import)
- OBJ (basic support)

## Creating Custom Models

### In Blender
1. Model your object
2. UV unwrap for textures
3. Export as glTF 2.0 Binary (.glb)
4. Place in this directory

### For Destructible Objects
1. Create the intact model
2. Create a fractured version using Cell Fracture addon
3. Export both versions
4. See [BLENDER_FRACTURE_GUIDE.md](../BLENDER_FRACTURE_GUIDE.md) for details

## Recommended Objects to Add

### Easy to Model
- 🍾 Bottles (various shapes)
- 🍽️ Plates and bowls
- 🏺 Vases and pottery
- 📦 Boxes and crates
- 🪟 Windows and mirrors

### Medium Complexity
- 🪑 Furniture (chairs, tables)
- 📺 Electronics (TVs, monitors)
- 🚪 Doors
- 🧱 Brick walls
- 🏮 Lamps

### Advanced
- 🚗 Vehicles
- 🏠 Building sections
- 🎸 Musical instruments
- 🖼️ Picture frames with glass

## Free 3D Model Resources

- [Poly Pizza](https://poly.pizza/) - Free low-poly models
- [Sketchfab](https://sketchfab.com/features/free-3d-models) - Many free models
- [OpenGameArt](https://opengameart.org/art-search-advanced?keys=&field_art_type_tid%5B%5D=9) - Free game models
- [Kenney Assets](https://kenney.nl/assets) - Free game assets

## Model Guidelines

### For VR Performance
- Keep polygon count reasonable (< 5000 tris per object)
- Use simple collision shapes
- Optimize textures (1024x1024 or smaller)
- Remove unnecessary details

### For Destruction
- Clean topology (no overlapping faces)
- Single mesh object
- Proper scale (1 unit = 1 meter in Godot)
- Origin at center of mass
