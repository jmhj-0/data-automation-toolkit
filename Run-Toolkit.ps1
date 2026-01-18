<#
.SYNOPSIS
    Master menu script for the Automation Toolkit.
.DESCRIPTION
    Provides an interactive menu to run various automation scripts.
.EXAMPLE
    .\Run-Toolkit.ps1
#>

. "$PSScriptRoot\Common.ps1"

function Show-Menu {
    Write-Host "=== PowerShell Automation Toolkit ===" -ForegroundColor Cyan
    Write-Host "1. Get System Information"
    Write-Host "2. Clean Temporary Files"
    Write-Host "3. Check Windows Updates"
    Write-Host "4. Test Network Ping"
    Write-Host "5. Get Running Processes"
    Write-Host "6. Monitor Disk Usage"
    Write-Host "7. Scan for Malware"
    Write-Host "8. Backup User Data"
    Write-Host "9. Get Network Info"
    Write-Host "10. Manage Startup Programs"
    Write-Host "11. Create System Restore Point"
    Write-Host "12. Get Installed Software"
    Write-Host "13. Optimize Windows Performance"
    Write-Host "14. Set Outlook Font"
    Write-Host "15. Create Outlook Font Task"
    Write-Host "0. Exit"
    Write-Host ""
}

do {
    Show-Menu
    $choice = Read-Host "Enter your choice"

    switch ($choice) {
        1 { & "$PSScriptRoot\Get-SystemInfo.ps1" }
        2 { & "$PSScriptRoot\Clean-TempFiles.ps1" }
        3 { & "$PSScriptRoot\Check-WindowsUpdates.ps1" }
        4 { & "$PSScriptRoot\Test-NetworkPing.ps1" }
        5 { & "$PSScriptRoot\Get-RunningProcesses.ps1" }
        6 { & "$PSScriptRoot\Monitor-DiskUsage.ps1" }
        7 { & "$PSScriptRoot\Scan-SystemForMalware.ps1" }
        8 { & "$PSScriptRoot\Backup-UserData.ps1" -SourcePaths (Get-Config).'Backup-UserData'.BackupPaths -DestinationPath (Get-Config).Global.DefaultBackupDestination }
        9 { & "$PSScriptRoot\Get-NetworkInfo.ps1" }
        10 { & "$PSScriptRoot\Manage-StartupPrograms.ps1" -Action List }
        11 { & "$PSScriptRoot\Create-SystemRestorePoint.ps1" }
        12 { & "$PSScriptRoot\Get-InstalledSoftware.ps1" }
        13 { & "$PSScriptRoot\Optimize-WindowsPerformance.ps1" }
        14 { & "$PSScriptRoot\Set-OutlookFont.ps1" }
        15 { & "$PSScriptRoot\Create-OutlookFontTask.ps1" }
        0 { Write-Log -Message "Exiting toolkit" -Level Information; break }
        default { Write-Host "Invalid choice. Try again." -ForegroundColor Red }
    }

    if ($choice -ne 0) {
        Read-Host "Press Enter to continue"
    }
} while ($choice -ne 0)