# Uninstall the app from a Google TV (Windows / PowerShell).
#
# Usage:
#   .\uninstall.ps1 192.168.1.42

param(
    [string]$TvIp
)

$ErrorActionPreference = "Stop"

# TODO: keep this in sync with applicationId in app/build.gradle.kts
$Pkg = "com.example.tvapp"

Set-Location -Path $PSScriptRoot

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) { Write-Error "adb not found on PATH."; exit 1 }

if ([string]::IsNullOrWhiteSpace($TvIp)) { $TvIp = Read-Host "Enter your Google TV IP address" }
if ([string]::IsNullOrWhiteSpace($TvIp)) { Write-Error "No IP given."; exit 1 }
$Target = if ($TvIp -like "*:*") { $TvIp } else { "${TvIp}:5555" }

Write-Host "==> Connecting to $Target"
adb connect $Target | Out-Null
$state = (adb -s $Target get-state) 2>$null
if ($LASTEXITCODE -ne 0 -or $state -notmatch "device") { Write-Error "Could not connect to $Target."; exit 1 }

Write-Host "==> Uninstalling $Pkg"
adb -s $Target uninstall $Pkg

Write-Host ""
Write-Host "Done - uninstalled from $Target." -ForegroundColor Green
