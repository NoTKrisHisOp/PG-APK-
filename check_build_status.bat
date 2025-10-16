@echo off
echo Checking Flutter APK build status...
echo.

REM Add Flutter to PATH for this session
set PATH=%PATH%;C:\Users\krish\flutter\bin

echo Checking if build directory exists...
if exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo.
    echo ✅ SUCCESS! APK built successfully!
    echo.
    echo Your APK file is located at:
    echo build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo File size:
    dir "build\app\outputs\flutter-apk\app-release.apk" | findstr "app-release.apk"
    echo.
    echo You can now install this APK on any Android device.
) else (
    echo Build directory not found yet. The build might still be in progress.
    echo.
    echo To check build status manually, run:
    echo flutter build apk --release
)

echo.
pause

