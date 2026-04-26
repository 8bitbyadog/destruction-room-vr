# Creating Fractured Objects in Blender

This guide shows you how to create realistic fractured/broken versions of your 3D models using Blender's Cell Fracture addon.

## Prerequisites

- Blender 3.0 or later
- Basic Blender knowledge
- A 3D model to fracture

## Step 1: Enable Cell Fracture Addon

1. Open Blender
2. Go to **Edit > Preferences**
3. Click on **Add-ons** tab
4. Search for **"Cell Fracture"**
5. Check the box to enable **Object: Cell Fracture**
6. Close preferences

## Step 2: Prepare Your Model

1. Import or create your 3D model
2. Make sure it's a single mesh object
3. **Important**: Clean up your mesh:
   - Select your object
   - Press `Tab` to enter Edit Mode
   - Press `A` to select all
   - Press `M` > **By Distance** to merge close vertices
   - Press `Tab` to exit Edit Mode

## Step 3: Fracture the Object

1. Select your object
2. Go to **Object** menu (top left)
3. Select **Quick Effects > Cell Fracture**
4. In the Cell Fracture panel that appears, adjust settings:

   **Recommended Settings**:
   - **Source Limit**: 20-50 (fewer = larger pieces, more = smaller pieces)
   - **Noise**: 0.5-1.0 (adds randomness to fracture pattern)
   - **Recursion**: 0 (unless you want pieces to break into smaller pieces)
   - **Margin**: 0.001 (small gap between pieces)
   - **Cell Scale**: 1.0
   
5. Click **OK**

## Step 4: Organize Fractured Pieces

After fracturing, you'll have many new objects:

1. The fractured pieces will be in a new collection
2. You can hide the original object (click the eye icon in the Outliner)
3. Select all fractured pieces:
   - Click on the collection in the Outliner
   - Press `A` to select all pieces

## Step 5: Optimize for Godot

### Set Origin Points
1. With all pieces selected
2. Press `Shift + Ctrl + Alt + C`
3. Choose **Origin to Center of Mass (Volume)**

### Create Convex Collision Shapes
For best performance in Godot, pieces should use convex collision:

1. Select all fractured pieces
2. Each piece should already be convex from Cell Fracture
3. If needed, you can simplify meshes:
   - Select a piece
   - Add **Decimate** modifier
   - Set ratio to 0.5-0.8
   - Apply modifier

## Step 6: Export for Godot

### Method 1: Export as glTF (Recommended)

1. Select all fractured pieces
2. Go to **File > Export > glTF 2.0 (.glb/.gltf)**
3. In export settings:
   - ✅ **Selected Objects** only
   - ✅ **Apply Modifiers**
   - Format: **glTF Binary (.glb)**
4. Name it `[object_name]_fractured.glb`
5. Save to your Godot project's `models/` folder

### Method 2: Export as Collada (.dae)

1. Select all fractured pieces
2. **File > Export > Collada (.dae)**
3. Check **Selection Only**
4. Export to Godot project

## Step 7: Import into Godot

1. Open Godot
2. The exported file should appear in your FileSystem
3. Create a new scene:
   - Right-click in FileSystem
   - **New Scene**
4. Set up the fractured scene:

```
FracturedObject (Node3D)
├── Piece1 (RigidBody3D)
│   ├── MeshInstance3D
│   └── CollisionShape3D
├── Piece2 (RigidBody3D)
│   ├── MeshInstance3D
│   └── CollisionShape3D
└── ... (more pieces)
```

## Step 8: Set Up in Godot Scene

1. Drag your imported model into the scene
2. For each piece:
   - Add as child of main Node3D
   - Change type to **RigidBody3D**
   - Add **CollisionShape3D** as child
   - Set collision shape to **Convex Polygon** (auto-generated from mesh)
   - Set mass (e.g., 0.1 for small pieces)

3. Attach the `fractured_object.gd` script to the root node

## Tips for Better Fractures

### For Glass Objects (Bottles, Windows)
- Use **more pieces** (40-80)
- Higher **noise** value (0.8-1.2)
- Smaller pieces look more realistic

### For Ceramic Objects (Plates, Vases)
- Medium piece count (20-40)
- Medium noise (0.5-0.8)
- Can add some larger pieces mixed with smaller

### For Wood Objects (Crates, Furniture)
- Fewer, larger pieces (10-25)
- Lower noise (0.3-0.6)
- Consider using **Splinter** pattern

### For Concrete/Stone
- Varied piece sizes
- High noise for irregular shapes
- Can use multiple fracture passes

## Performance Optimization

### Reduce Piece Count
- Fewer pieces = better performance
- 10-30 pieces is usually enough
- Only use 50+ for hero objects

### Simplify Geometry
- Use **Decimate** modifier on pieces
- Remove interior faces that won't be seen
- Use simple convex collision shapes

### Limit Active Pieces
- In Godot, set cleanup timer (10 seconds)
- Disable pieces that fall out of play area
- Pool and reuse fractured objects

## Advanced Techniques

### Colored Interior Faces
To show different material inside broken objects:

1. Before fracturing, add a second material slot
2. After fracturing, select all pieces
3. In Edit Mode, select interior faces
4. Assign interior material

### Partial Fracturing
To fracture only part of an object:

1. In Edit Mode, select faces to fracture
2. Press `P` > **Selection** to separate
3. Fracture only that piece
4. Rejoin with main object

### Custom Fracture Patterns
Instead of random:

1. Create a particle system where you want fractures
2. Use particles as fracture sources
3. Gives you control over break pattern

## Troubleshooting

### Pieces are too small/large
- Adjust **Source Limit** in Cell Fracture settings
- Lower number = larger pieces

### Pieces overlap
- Increase **Margin** value
- Clean up mesh before fracturing

### Export is huge
- Reduce polygon count with Decimate
- Remove unnecessary pieces
- Use simpler collision shapes

### Pieces don't collide properly in Godot
- Make sure each piece has a CollisionShape3D
- Use **Convex** collision shapes
- Check that RigidBody3D is enabled

### Fracture looks unrealistic
- Increase **Noise** for more randomness
- Try different **Source Limit** values
- Consider fracturing in multiple passes

## Example Workflow

Here's a complete workflow for a bottle:

1. Model bottle in Blender (or import)
2. Clean mesh (merge vertices by distance)
3. Cell Fracture: 40 pieces, noise 0.8
4. Delete original, keep fractured pieces
5. Set origins to center of mass
6. Export as .glb to Godot project
7. In Godot, create fractured scene
8. Add RigidBody3D for each piece
9. Add convex collision shapes
10. Attach fractured_object.gd script
11. Link to original bottle's breakable_object.gd

## Resources

- [Blender Cell Fracture Docs](https://docs.blender.org/manual/en/latest/addons/object/cell_fracture.html)
- [Godot 3D Import Guide](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/index.html)
- [RigidBody3D Documentation](https://docs.godotengine.org/en/stable/classes/class_rigidbody3d.html)

Happy fracturing! 💥
