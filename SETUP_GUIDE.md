# 🚀 Flutter Setup & APK Building Guide

## Prerequisites Installation

### 1. Install Flutter SDK
1. **Download Flutter:**
   - Visit: https://flutter.dev/docs/get-started/install/windows
   - Download the latest stable release
   - Extract to `C:\flutter` (or any location you prefer)

2. **Add Flutter to PATH:**
   - Open System Properties → Environment Variables
   - Edit System Variables → PATH
   - Add: `C:\flutter\bin`
   - Restart Command Prompt/PowerShell

3. **Verify Installation:**
   ```bash
   flutter --version
   flutter doctor
   ```

### 2. Install Android Studio
1. **Download Android Studio:**
   - Visit: https://developer.android.com/studio
   - Download and install

2. **Configure Android SDK:**
   - Open Android Studio
   - Go to File → Settings → Appearance & Behavior → System Settings → Android SDK
   - Install Android SDK Platform 33+ and Build-Tools

3. **Set up Emulator (Optional):**
   - Tools → AVD Manager → Create Virtual Device
   - Choose a device and Android version

## Testing Your App

### Method 1: Using Android Emulator
```bash
# Start emulator from Android Studio first, then:
flutter run
```

### Method 2: Using Physical Android Device
1. **Enable Developer Options:**
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Go back to Settings → Developer Options
   - Enable "USB Debugging"

2. **Connect Device:**
   ```bash
   flutter devices
   flutter run -d <device-id>
   ```

### Method 3: Using Chrome (Web Testing)
```bash
flutter run -d chrome
```

## Building APK Files

### Quick Build (Using Batch Script)
1. Double-click `build_apk.bat` in your project folder
2. Wait for the build to complete
3. Find your APK at: `build\app\outputs\flutter-apk\app-release.apk`

### Manual Build Commands
```bash
# Install dependencies
flutter pub get

# Build debug APK (for testing)
flutter build apk --debug

# Build release APK (for distribution)
flutter build apk --release

# Build app bundle (for Play Store)
flutter build appbundle --release
```

## APK File Locations

After building, your APK files will be at:

- **Debug APK:** `build\app\outputs\flutter-apk\app-debug.apk`
- **Release APK:** `build\app\outputs\flutter-apk\app-release.apk`
- **App Bundle:** `build\app\outputs\bundle\release\app-release.aab`

## Installing APK on Android Device

### Method 1: Direct Installation
1. Copy APK to your Android device
2. Enable "Install from Unknown Sources" in Settings
3. Tap the APK file to install

### Method 2: ADB Installation
```bash
adb install build\app\outputs\flutter-apk\app-release.apk
```

## Troubleshooting

### Common Issues:

1. **"flutter not recognized"**
   - Flutter not added to PATH
   - Restart command prompt after adding to PATH

2. **"No connected devices"**
   - Enable USB Debugging on Android device
   - Install proper USB drivers
   - Check `flutter devices` command

3. **Build errors**
   - Run `flutter clean`
   - Run `flutter pub get`
   - Check `flutter doctor` for issues

4. **Gradle build errors**
   - Update Android Studio
   - Update Gradle version
   - Clear Gradle cache

### Useful Commands:
```bash
# Check Flutter installation
flutter doctor -v

# Clean build cache
flutter clean

# Get dependencies
flutter pub get

# List connected devices
flutter devices

# Check for updates
flutter upgrade
```

## App Features Overview

Your Shared Accommodation Manager app includes:

- 🏠 **Dashboard** - Visual summary of all activities
- 💰 **Rent Tracker** - Monthly rent management
- 📄 **Bills Manager** - Split bills among roommates
- ✅ **Chores Manager** - Task assignment and tracking
- 🔧 **Maintenance Log** - Issue reporting with priorities
- 📝 **Notes Board** - Pinned reminders and notes

All data is stored locally (offline) using Hive database.

## Next Steps

1. Install Flutter SDK
2. Install Android Studio
3. Run `flutter doctor` to verify setup
4. Test the app with `flutter run`
5. Build APK with `build_apk.bat` or manual commands
6. Install APK on your Android device

Happy coding! 🎉

