# One-shot installer for an Android TV app (Windows / PowerShell).
# Connects to a Google TV over ADB, installs the debug APK (building it first if
# needed), and launches the app.
#
# Usage:
#   .\install.ps1 192.168.1.42
#   .\install.ps1 192.168.1.42:37041   # explicit port (e.g. wireless-debugging)
#   .\install.ps1                       # prompts for the IP

param(
    [string]$TvIp
)

$ErrorActionPreference = "Stop"

# TODO: keep this in sync with applicationId in app/build.gradle.kts
$Pkg = "com.example.tvapp"
$Apk = "app\build\outputs\apk\debug\app-debug.apk"

Set-Location -Path $PSScriptRoot

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    Write-Error "adb not found on PATH. Install Android platform-tools and try again."
    exit 1
}

if ([string]::IsNullOrWhiteSpace($TvIp)) { $TvIp = Read-Host "Enter your Google TV IP address" }
if ([string]::IsNullOrWhiteSpace($TvIp)) { Write-Error "No IP given."; exit 1 }
$Target = if ($TvIp -like "*:*") { $TvIp } else { "${TvIp}:5555" }

Write-Host "==> Connecting to $Target"
adb connect $Target | Out-Null
$state = (adb -s $Target get-state) 2>$null
if ($LASTEXITCODE -ne 0 -or $state -notmatch "device") {
    Write-Error @"
Could not connect to $Target.
  - Enable Developer options + USB/Network (or Wireless) debugging on the TV.
  - Newer Google TV uses Wireless debugging: pair first with
      adb pair <ip>:<pairPort> <code>
    then pass the connect port to this script.
"@
    exit 1
}

if (-not (Test-Path $Apk)) {
    Write-Host "==> APK not found - building debug APK"
    if (Test-Path ".\gradlew.bat") { .\gradlew.bat assembleDebug }
    elseif (Get-Command gradle -ErrorAction SilentlyContinue) { gradle assembleDebug }
    else { Write-Error "No gradlew.bat or gradle found. Build once in Android Studio, then re-run."; exit 1 }
}

Write-Host "==> Installing $Apk"
adb -s $Target install -r $Apk

Write-Host "==> Launching app"
adb -s $Target shell am start -n "$Pkg/.MainActivity" | Out-Null

Write-Host ""
Write-Host "Done - installed and launched on $Target." -ForegroundColor Green
