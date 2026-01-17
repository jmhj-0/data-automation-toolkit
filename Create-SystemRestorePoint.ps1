<#
.SYNOPSIS
    Creates a system restore point.
.DESCRIPTION
    This script creates a system restore point for easy rollback in case of issues.
.PARAMETER Description
    The description for the restore point. Default is "Manual Restore Point".
.EXAMPLE
    .\Create-SystemRestorePoint.ps1
    Creates a restore point with default description.
.EXAMPLE
    .\Create-SystemRestorePoint.ps1 -Description "Before software install"
    Creates a restore point with custom description.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$Description = "Manual Restore Point"
)

try {
    # Check if System Restore is enabled
    $systemRestore = Get-ComputerRestorePoint -ErrorAction SilentlyContinue
    if (-not $systemRestore) {
        throw "System Restore is not enabled on this system."
    }

    Write-Information "Creating system restore point: $Description" -InformationAction Continue

    Checkpoint-Computer -Description $Description -RestorePointType "MODIFY_SETTINGS"

    Write-Information "System restore point created successfully." -InformationAction Continue
} catch {
    Write-Error "An error occurred while creating system restore point: $_"
}