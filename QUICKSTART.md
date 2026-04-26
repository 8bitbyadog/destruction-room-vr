# Quick Start Guide - Destruction Room VR

Get up and running with the Destruction Room VR project in minutes!

## 🚀 Fast Track Setup

### 1. Install Godot
- Download [Godot 4.2+](https://godotengine.org/download)
- Extract and run

### 2. Open Project
- Launch Godot
- Click **Import**
- Navigate to this project folder
- Click **Import & Edit**

### 3. Install OpenXR Plugin
- In Godot, click **AssetLib** tab
- Search: `Godot XR Android OpenXR loaders`
- Download and Install
- Enable in **Project > Project Settings > Plugins**

### 4. Test in Editor (Limited VR)
- Press **F5** to run the project
- You'll see the scene but without VR tracking
- This is normal - full VR only works on Quest 3

## 📱 Deploy to Quest 3

### Prerequisites
- Quest 3 in Developer Mode ([How to enable](SETUP_GUIDE.md#enable-developer-mode))
- Android SDK installed ([Setup guide](SETUP_GUIDE.md#step-2-install-android-development-tools))
- USB-C cable

### Quick Deploy Steps

1. **Configure Android Export** (one-time setup)
   - **Editor > Editor Settings > Export > Android**
   - Set Android SDK path
   - Set debug keystore path

2. **Install Android Build Template**
   - **Project > Install Android Build Template**

3. **Export APK**
   - **Project > Export**
   - Select **Android** preset
   - Click **Export Project**
   - Save as `DestructionRoomVR.apk`

4. **Install on Quest 3**
   ```bash
   adb install -r DestructionRoomVR.apk
   ```

5. **Launch**
   - Put on Quest 3
   - Go to **Apps > Unknown Sources**
   - Launch **Destruction Room VR**

## 🎮 Controls

| Action | Control |
|--------|---------|
| Grab Object | Squeeze **Grip** button when hand is near object |
| Release/Throw | Release **Grip** button |
| Move Hand | Physical hand movement (tracked automatically) |

## 🎯 What You Can Do

1. **Grab objects** - Bottles, plates, crates
2. **Throw them** - The faster you move, the harder they fly
3. **Smash them** - Against walls, floor, or each other
4. **Watch them break** - Physics-based destruction with flying pieces

## 🛠️ Customization Quick Tips

### Add More Objects
1. Create new scene in `scenes/objects/`
2. Inherit from `BreakableObject` script
3. Set health and break_threshold values
4. Create fractured version in `scenes/objects/fractured/`

### Change Room Size
Edit `scenes/main.tscn` and adjust wall positions

### Modify Physics
Edit values in `scripts/breakable_object.gd`:
- `health` - How much damage before breaking
- `break_threshold` - Minimum impact force needed

## ❓ Troubleshooting

### "OpenXR not available"
- This message is normal when running in editor
- VR only works on actual Quest 3 hardware

### Can't grab objects
- Make sure objects have `grabbable` meta set
- Check that hand controllers have GrabArea nodes
- Verify collision shapes are present

### Objects don't break
- Increase throw speed
- Lower `break_threshold` value
- Check that `fractured_scene` is assigned

### Quest 3 not detected
```bash
adb devices
```
If empty:
- Enable Developer Mode
- Allow USB debugging in headset
- Try different USB cable/port

## 📚 Full Documentation

- [Complete Setup Guide](SETUP_GUIDE.md) - Detailed installation instructions
- [README](README.md) - Full project documentation
- [Blender Fracture Guide](BLENDER_FRACTURE_GUIDE.md) - Create custom fractured objects

## 🎨 Next Steps

1. ✅ Get it running on Quest 3
2. 🎨 Create custom 3D models in Blender
3. 💥 Add fractured versions using Cell Fracture
4. 🔊 Add sound effects (place in `audio/` folder)
5. ✨ Add particle effects for more visual impact
6. 🏗️ Design custom room layouts
7. 🎯 Add gameplay mechanics (scoring, targets, etc.)

## 💡 Pro Tips

- **Throw harder** - Move your hand faster when releasing
- **Break combos** - Throw one object into others
- **Wall smash** - Throw directly at walls for satisfying breaks
- **Experiment** - Try different throw angles and speeds

## 🆘 Need Help?

1. Check the [SETUP_GUIDE.md](SETUP_GUIDE.md) for detailed instructions
2. Review [Godot XR Docs](https://docs.godotengine.org/en/stable/tutorials/xr/index.html)
3. Check [Meta Quest Developer Docs](https://developer.oculus.com/documentation/)

---

**Ready to smash things? Put on your Quest 3 and let's go! 🥽💥**
