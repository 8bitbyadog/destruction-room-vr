# Godot VR Setup Guide for Quest 3

This guide will walk you through setting up your development environment to build and deploy VR applications to Meta Quest 3.

## Step 1: Install Godot Engine

1. Download **Godot 4.2 or later** from [godotengine.org](https://godotengine.org/download)
2. Choose the **Standard** version (not .NET unless you need C# support)
3. Extract and run Godot

## Step 2: Install Android Development Tools

### Option A: Install via Android Studio (Recommended)

1. Download [Android Studio](https://developer.android.com/studio)
2. Run the installer
3. During setup, make sure these components are selected:
   - ✅ Android SDK
   - ✅ Android SDK Platform
   - ✅ Android Virtual Device
4. After installation, open Android Studio
5. Go to **Tools > SDK Manager**
6. In the **SDK Tools** tab, install:
   - ✅ Android SDK Build-Tools
   - ✅ NDK (Side by side) - Version 23.x recommended
   - ✅ Android SDK Command-line Tools
   - ✅ Android SDK Platform-Tools

### Option B: Manual Installation

If you don't want to install Android Studio:

1. Download the [Android SDK Command Line Tools](https://developer.android.com/studio#command-tools)
2. Extract to a permanent location (e.g., `~/Android/sdk` on Mac/Linux or `C:\Android\sdk` on Windows)
3. Use `sdkmanager` to install required components:
   ```bash
   sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0" "ndk;23.1.7779620"
   ```

## Step 3: Create Debug Keystore

You need a keystore to sign your Android builds:

```bash
keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android \
  -keystore debug.keystore -storepass android \
  -dname "CN=Android Debug,O=Android,C=US" -validity 9999
```

Save this file in a safe location (e.g., `~/.android/debug.keystore`)

## Step 4: Configure Godot for Android

1. Open Godot
2. Go to **Editor > Editor Settings**
3. Navigate to **Export > Android**
4. Configure these paths:

   **Android SDK Path**:
   - Windows: `C:\Users\[YourName]\AppData\Local\Android\Sdk`
   - macOS: `~/Library/Android/sdk`
   - Linux: `~/Android/Sdk`

   **Debug Keystore**:
   - Point to the `debug.keystore` file you created

   **Debug Keystore User**: `androiddebugkey`
   **Debug Keystore Pass**: `android`

## Step 5: Install Required Godot Plugin

1. Open your project in Godot
2. Click on the **AssetLib** tab (top of editor)
3. Search for: **"Godot XR Android OpenXR loaders"**
4. Click **Download** then **Install**
5. Enable the plugin:
   - Go to **Project > Project Settings**
   - Click on the **Plugins** tab
   - Check the box next to **Godot OpenXR Loaders**

## Step 6: Install Android Build Template

1. In Godot, go to **Project > Install Android Build Template**
2. Click **Install**
3. This creates an `android/` folder in your project

## Step 7: Set Up Meta Quest 3

### Enable Developer Mode

1. Download the **Meta Quest** mobile app on your phone
2. Sign in with your Meta account
3. Create a developer account at [developer.oculus.com](https://developer.oculus.com)
4. In the Meta Quest app:
   - Go to **Menu** (bottom right)
   - Select **Devices**
   - Choose your **Quest 3**
   - Scroll down to **Developer Mode**
   - Toggle it **ON**

### Enable USB Debugging

1. Put on your Quest 3
2. Connect it to your computer via USB-C cable
3. A prompt will appear in VR asking to **"Allow USB Debugging"**
4. Check **"Always allow from this computer"**
5. Click **OK**

## Step 8: Install SideQuest (Optional but Recommended)

SideQuest makes it easier to manage and install apps on your Quest:

1. Download [SideQuest](https://sidequestvr.com/setup-howto)
2. Install and run it
3. Connect your Quest 3 via USB
4. SideQuest should detect your device

## Step 9: Verify Setup

### Test ADB Connection

Open a terminal and run:
```bash
adb devices
```

You should see your Quest 3 listed. If not:
- Make sure USB debugging is enabled
- Try a different USB cable
- Restart both your computer and Quest 3

### Test Godot Export

1. In Godot, go to **Project > Export**
2. Click **Add...** and select **Android**
3. If you see no errors in the export template, you're good to go!

## Common Issues and Solutions

### "No Android SDK found"
- Double-check the SDK path in Editor Settings
- Make sure you installed the SDK correctly
- Try restarting Godot

### "Debug keystore not found"
- Verify the path to your keystore file
- Make sure the file exists and has correct permissions
- Try creating a new keystore

### Quest 3 not detected
- Enable Developer Mode in the Meta Quest app
- Allow USB debugging when prompted in VR
- Try a different USB port or cable
- Update Quest 3 firmware

### Build fails with NDK errors
- Make sure NDK version 23.x is installed
- Check that the NDK path is correct in Android Studio
- Try cleaning the project and rebuilding

### App crashes on launch
- Check Godot console for errors
- Verify OpenXR plugin is enabled
- Make sure you're using Godot 4.2+
- Try building in debug mode for more detailed logs

## Next Steps

Once your environment is set up:

1. Open the Destruction Room VR project in Godot
2. Test in editor (limited VR functionality)
3. Export as Android APK
4. Install on Quest 3 via SideQuest or ADB
5. Launch from "Unknown Sources" in Quest library

## Useful Commands

### Install APK via ADB
```bash
adb install -r YourApp.apk
```

### View logs from Quest
```bash
adb logcat -s Godot:* DEBUG:*
```

### Uninstall app
```bash
adb uninstall com.yourcompany.yourapp
```

### Take screenshot from Quest
```bash
adb shell screencap -p /sdcard/screenshot.png
adb pull /sdcard/screenshot.png
```

## Resources

- [Godot XR Documentation](https://docs.godotengine.org/en/stable/tutorials/xr/index.html)
- [Meta Quest Developer Center](https://developer.oculus.com/documentation/)
- [Godot Android Export Guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)
- [SideQuest Discord](https://discord.gg/sidequest) - Great community for help

Happy VR development! 🥽✨
