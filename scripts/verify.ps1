param(
    [switch]$FullAndroid
)

$ErrorActionPreference = 'Stop'

$totalSteps = if ($FullAndroid) { 5 } else { 3 }

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "Running NoteKar Local CI Verification Suite..." -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan

# 0. Windows Isar Native Binary Check
if ($env:OS -eq 'Windows_NT') {
    if (-not (Test-Path "isar.dll")) {
        Write-Host "[FAIL] isar.dll not found in repository root. Isar unit tests require isar.dll on Windows." -ForegroundColor Red
        Write-Host "       Download libisar_windows_x64.dll (v3.1.0+1) to .\isar.dll and re-run." -ForegroundColor Yellow
        exit 1
    }
    Write-Host "[OK] isar.dll present." -ForegroundColor Green
}

# 1. Code Formatting
Write-Host "`n(1/$totalSteps) Checking code formatting..." -ForegroundColor Yellow
dart format --output=none --set-exit-if-changed lib/ test/
if ($LASTEXITCODE -ne 0) {
    Write-Host "[FAIL] Formatting check failed! Run 'dart format lib/ test/' to fix." -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Code formatting is clean." -ForegroundColor Green

# 2. Static Analysis
Write-Host "`n(2/$totalSteps) Running static analysis (flutter analyze --fatal-infos --fatal-warnings)..." -ForegroundColor Yellow
flutter analyze --fatal-infos --fatal-warnings
if ($LASTEXITCODE -ne 0) {
    Write-Host "[FAIL] Static analysis failed! Please fix analyzer warnings/errors." -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Static analysis passed with 0 issues." -ForegroundColor Green

# 3. Test Suite
Write-Host "`n(3/$totalSteps) Running test suite (flutter test)..." -ForegroundColor Yellow
flutter test
if ($LASTEXITCODE -ne 0) {
    Write-Host "[FAIL] Automated tests failed! Please resolve failing tests before pushing." -ForegroundColor Red
    exit 1
}
Write-Host "[OK] All tests passed successfully!" -ForegroundColor Green

if ($FullAndroid) {
    # 4. Android Kotlin Compilation
    Write-Host "`n(4/$totalSteps) Verifying Android Kotlin compilation..." -ForegroundColor Yellow
    .\android\gradlew.bat -p android :app:compileDebugKotlin --no-daemon
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] Android Kotlin compilation failed!" -ForegroundColor Red
        exit 1
    }
    Write-Host "[OK] Android Kotlin compilation passed." -ForegroundColor Green

    # 5. Android Debug APK Build
    Write-Host "`n(5/$totalSteps) Verifying Android debug APK build..." -ForegroundColor Yellow
    flutter build apk --debug --no-pub --android-skip-build-dependency-validation
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] Android debug APK build failed!" -ForegroundColor Red
        exit 1
    }
    Write-Host "[OK] Android debug APK build passed." -ForegroundColor Green
}

Write-Host "`n==================================================" -ForegroundColor Cyan
Write-Host "[PASS] ALL CHECKS PASSED: Ready for Git Push!" -ForegroundColor Green
Write-Host "==================================================" -ForegroundColor Cyan
