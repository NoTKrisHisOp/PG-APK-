@echo off
echo Setting up Flutter SDK...
echo.

REM Add Flutter to PATH for this session
set PATH=%PATH%;C:\Users\krish\flutter\bin

echo Testing Flutter installation...
flutter --version
if %errorlevel% neq 0 (
    echo.
    echo ERROR: Flutter is not working properly.
    echo Please check the following:
    echo 1. Flutter SDK is extracted to C:\Users\krish\flutter
    echo 2. No antivirus is blocking Flutter
    echo 3. Try running as Administrator
    echo.
    pause
    exit /b 1
)

echo.
echo Flutter is working! Now testing your app...
echo.

echo Step 1: Getting dependencies...
flutter pub get
if %errorlevel% neq 0 (
    echo Error: Failed to get dependencies
    pause
    exit /b 1
)

echo.
echo Step 2: Checking for issues...
flutter doctor
echo.

echo Step 3: Building APK...
flutter build apk --release
if %errorlevel% neq 0 (
    echo Error: Failed to build APK
    echo This might be due to missing Android SDK
    echo Please install Android Studio first
    pause
    exit /b 1
)

echo.
echo ✅ SUCCESS! APK built successfully!
echo.
echo Your APK file is located at:
echo build\app\outputs\flutter-apk\app-release.apk
echo.
echo You can now install this APK on any Android device.
echo.
pause
