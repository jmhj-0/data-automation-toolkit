<#
.SYNOPSIS
    Optimizes Windows settings for better performance.
.DESCRIPTION
    This script applies various optimizations like disabling visual effects,
    clearing caches, and adjusting system settings for improved performance.
.EXAMPLE
    .\Optimize-WindowsPerformance.ps1
    Applies performance optimizations.
#>

[CmdletBinding()]
param()

try {
    Write-Information "Starting Windows performance optimization..." -InformationAction Continue

    # Disable visual effects
    Write-Verbose "Disabling visual effects"
    $visualEffectsPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    if (-not (Test-Path $visualEffectsPath)) {
        New-Item -Path $visualEffectsPath -Force | Out-Null
    }
    Set-ItemProperty -Path $visualEffectsPath -Name "VisualFXSetting" -Value 2 -Type DWord -Force

    # Clear icon cache
    Write-Verbose "Clearing icon cache"
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:LOCALAPPDATA\IconCache.db" -Force -ErrorAction SilentlyContinue
    Start-Process explorer

    # Clear Windows temp files
    Write-Verbose "Clearing Windows temp files"
    Get-ChildItem -Path $env:TEMP -Force | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue

    # Disable Windows tips
    Write-Verbose "Disabling Windows tips"
    $tipsPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
    Set-ItemProperty -Path $tipsPath -Name "SoftLandingEnabled" -Value 0 -Type DWord -Force

    # Disable background apps
    Write-Verbose "Disabling background apps"
    $backgroundPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications"
    Set-ItemProperty -Path $backgroundPath -Name "GlobalUserDisabled" -Value 1 -Type DWord -Force

    Write-Information "Windows performance optimization completed. A restart may be required for some changes." -InformationAction Continue
} catch {
    Write-Error "An error occurred during optimization: $_"
}