Write-Host "Setting up Flutter SDK..." -ForegroundColor Green
Write-Host ""

# Add Flutter to PATH for this session
$env:PATH += ";C:\Users\krish\flutter\bin"

Write-Host "Testing Flutter installation..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version
    Write-Host "Flutter is working!" -ForegroundColor Green
    Write-Host $flutterVersion
} catch {
    Write-Host "ERROR: Flutter is not working properly." -ForegroundColor Red
    Write-Host "Please check the following:" -ForegroundColor Yellow
    Write-Host "1. Flutter SDK is extracted to C:\Users\krish\flutter" -ForegroundColor White
    Write-Host "2. No antivirus is blocking Flutter" -ForegroundColor White
    Write-Host "3. Try running as Administrator" -ForegroundColor White
    Write-Host ""
    Read-Host "Press Enter to continue"
    exit 1
}

Write-Host ""
Write-Host "Flutter is working! Now testing your app..." -ForegroundColor Green
Write-Host ""

Write-Host "Step 1: Getting dependencies..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Failed to get dependencies" -ForegroundColor Red
    Read-Host "Press Enter to continue"
    exit 1
}

Write-Host ""
Write-Host "Step 2: Checking Flutter doctor..." -ForegroundColor Yellow
flutter doctor

Write-Host ""
Write-Host "Step 3: Building APK..." -ForegroundColor Yellow
flutter build apk --release
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Failed to build APK" -ForegroundColor Red
    Write-Host "This might be due to missing Android SDK" -ForegroundColor Yellow
    Write-Host "Please install Android Studio first" -ForegroundColor Yellow
    Read-Host "Press Enter to continue"
    exit 1
}

Write-Host ""
Write-Host "✅ SUCCESS! APK built successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Your APK file is located at:" -ForegroundColor Cyan
Write-Host "build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor White
Write-Host ""
Write-Host "You can now install this APK on any Android device." -ForegroundColor Green
Write-Host ""
Read-Host "Press Enter to exit"

