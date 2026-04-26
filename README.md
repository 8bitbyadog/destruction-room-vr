# Destruction Room VR

A physics-based destruction room simulator built in Godot 4 for Meta Quest 3. Grab, throw, and smash various objects in an immersive VR environment!

## Features

- **Full VR Support**: Built with OpenXR for Meta Quest 3
- **Intuitive Controls**: Grab objects with grip buttons, throw with natural hand movements
- **Destructible Objects**: Multiple object types with realistic physics-based destruction
- **Haptic Feedback**: Controller vibration on grab, release, and impacts
- **Optimized Performance**: Smooth 72+ FPS on Quest 3

## Requirements

### Development
- **Godot Engine**: 4.2 or later
- **Android SDK**: For building Android APKs
- **Android NDK**: Version 23 recommended
- **OpenJDK**: For Android builds
- **SideQuest**: For deploying to Quest 3

### Hardware
- **Meta Quest 3**: With developer mode enabled
- **USB-C Cable**: For connecting Quest 3 to PC

## Setup Instructions

### 1. Enable Developer Mode on Quest 3

1. Download the Meta Quest mobile app
2. Create a Meta developer account at [developer.oculus.com](https://developer.oculus.com)
3. In the Meta Quest app, go to Menu > Devices > Select your Quest 3
4. Enable Developer Mode

### 2. Install Development Tools

#### Install Android Studio (Easiest Method)
1. Download [Android Studio](https://developer.android.com/studio)
2. During installation, make sure to install:
   - Android SDK
   - Android NDK (version 23)
   - OpenJDK

#### Install SideQuest
1. Download [SideQuest](https://sidequestvr.com/setup-howto)
2. Follow the setup wizard to install necessary drivers

### 3. Configure Godot

1. Open Godot and go to **Editor > Editor Settings**
2. Navigate to **Export > Android**
3. Set the following paths:
   - **Android SDK Path**: Point to your Android SDK location
     - Windows: `C:\Users\[YourName]\AppData\Local\Android\Sdk`
     - macOS: `~/Library/Android/sdk`
   - **Debug Keystore**: Create one using:
     ```bash
     keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore debug.keystore -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999
     ```

### 4. Install Godot Plugins

1. Open the project in Godot
2. Go to **AssetLib** tab
3. Search for and install: **"Godot XR Android OpenXR loaders"**
4. Enable the plugin in **Project > Project Settings > Plugins**
5. Go to **Project > Install Android Build Template**

### 5. Configure Project for VR

The project is already configured, but verify these settings:

1. **Project Settings > XR**:
   - ✅ OpenXR Enabled
   
2. **Project Settings > Rendering**:
   - Renderer: GL Compatibility
   - MSAA 3D: 2x or 4x

## Building and Deploying

### Build APK

1. In Godot, go to **Project > Export**
2. Select the **Android** preset
3. Click **Export Project**
4. Choose a location and filename (e.g., `DestructionRoomVR.apk`)

### Deploy to Quest 3

#### Method 1: Using SideQuest
1. Connect Quest 3 to PC via USB-C
2. Put on headset and allow USB debugging
3. Open SideQuest
4. Drag and drop the APK file into SideQuest
5. Launch from "Unknown Sources" in your Quest 3 library

#### Method 2: Using ADB
```bash
adb install -r DestructionRoomVR.apk
```

## Controls

- **Grip Button**: Grab/Release objects
- **Trigger**: (Reserved for future features)
- **Thumbstick**: (Reserved for future features)

## Gameplay

1. Put on your Quest 3 headset
2. Launch "Destruction Room VR" from Unknown Sources
3. Grab objects by squeezing the grip button when your hand is near them
4. Throw objects by releasing the grip button while moving your hand
5. Smash objects against walls, floor, or other objects to break them
6. Objects will respawn after being destroyed

## Project Structure

```
Destruction Room VR/
├── scenes/
│   ├── main.tscn                 # Main VR scene
│   ├── objects/                  # Destructible object scenes
│   │   ├── bottle.tscn
│   │   ├── plate.tscn
│   │   ├── vase.tscn
│   │   └── wooden_crate.tscn
│   └── objects/fractured/        # Pre-fractured versions
├── scripts/
│   ├── xr_manager.gd            # XR initialization
│   ├── hand_controller.gd       # Grab/throw mechanics
│   ├── breakable_object.gd      # Destruction system
│   ├── fractured_object.gd      # Fractured pieces handler
│   └── object_spawner.gd        # Object spawning
├── models/                       # 3D models
├── materials/                    # Materials
├── audio/                        # Sound effects
├── particles/                    # Particle effects
├── project.godot                # Project configuration
└── export_presets.cfg           # Export settings
```

## Customization

### Adding New Destructible Objects

1. Create a new scene inheriting from `BreakableObject`
2. Add a `MeshInstance3D` for the visual model
3. Add a `CollisionShape3D` for physics
4. Create a fractured version using Blender's Cell Fracture addon
5. Set the `fractured_scene` export variable to your fractured scene
6. Adjust `health` and `break_threshold` values

### Modifying Room Layout

Edit `scenes/main.tscn` and modify the Room node children to change wall positions, add decorations, or adjust lighting.

## Troubleshooting

### APK Won't Install
- Make sure Developer Mode is enabled on Quest 3
- Allow USB debugging when prompted in headset
- Try uninstalling previous version first

### VR Not Working
- Verify OpenXR plugin is installed and enabled
- Check that `use_xr` is set to true in viewport
- Ensure you're using Godot 4.2 or later

### Poor Performance
- Reduce MSAA in Project Settings
- Limit number of simultaneous fractured objects
- Reduce particle counts
- Use simpler collision shapes

### Controllers Not Tracking
- Make sure you're in a well-lit room
- Check Quest 3 controller batteries
- Verify controller tracking in Quest settings

## Performance Optimization Tips

- Keep fractured piece count under 20 per object
- Use simple convex collision shapes
- Enable object cleanup timers
- Limit active particle systems
- Use occlusion culling for complex scenes

## Future Enhancements

- [ ] More object types (electronics, furniture, vehicles)
- [ ] Different room environments
- [ ] Slow-motion mode
- [ ] Score system
- [ ] Multiplayer support
- [ ] Custom object placement mode
- [ ] Sound effects and music
- [ ] Particle effects polish

## Credits

Built with [Godot Engine](https://godotengine.org/) 4.x

## License

This project is provided as-is for educational and entertainment purposes.
