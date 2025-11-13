# ------------------------------------------------------
# Flutter Build Fix Script
# Resolves "Daemon compilation failed" and cache issues
# ------------------------------------------------------

Write-Host "🧹 Cleaning Flutter and Gradle caches..."

# Move to project root (update path if needed)
Set-Location "D:\mobileApps\breathing_coach"

# Flutter clean and re-fetch
flutter clean
flutter pub get

# Delete Gradle build cache folders
Write-Host "🗑 Removing Gradle and Pub caches..."
Remove-Item -Recurse -Force ".gradle" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "build" -ErrorAction SilentlyContinue

$gradleUserCache = "$env:USERPROFILE\.gradle\caches"
$pubCache = "$env:LOCALAPPDATA\Pub\Cache"
if (Test-Path $gradleUserCache) { Remove-Item -Recurse -Force $gradleUserCache -ErrorAction SilentlyContinue }
if (Test-Path $pubCache) { Remove-Item -Recurse -Force $pubCache -ErrorAction SilentlyContinue }

# Disable Kotlin incremental compilation
$gradleProps = "android\gradle.properties"
Write-Host "⚙️ Disabling Kotlin incremental compilation..."
if (-not (Select-String -Path $gradleProps -Pattern "kotlin.incremental=false" -Quiet)) {
    Add-Content $gradleProps "`nkotlin.incremental=false"
}

# Clean Gradle build cache
Write-Host "🧱 Cleaning Gradle build cache..."
.\gradlew cleanBuildCache

# Build APK
Write-Host "🚀 Building APK..."
flutter build apk --release

Write-Host "✅ Build completed successfully!"
Write-Host "You can now re-enable incremental builds by removing 'kotlin.incremental=false' from android/gradle.properties."
