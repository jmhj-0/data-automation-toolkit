<#
.SYNOPSIS
    Manages startup programs.
.DESCRIPTION
    This script lists startup programs or disables specified ones by modifying the registry.
.PARAMETER Action
    The action to perform. Options: List, Disable.
.PARAMETER ProgramName
    The name of the program to disable (required for Disable action).
.EXAMPLE
    .\Manage-StartupPrograms.ps1 -Action List
    Lists all startup programs.
.EXAMPLE
    .\Manage-StartupPrograms.ps1 -Action Disable -ProgramName "OneDrive"
    Disables OneDrive from startup.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("List", "Disable")]
    [string]$Action,

    [Parameter(Mandatory = $false)]
    [string]$ProgramName
)

try {
    if ($Action -eq "List") {
        $startupPrograms = Get-CimInstance -ClassName Win32_StartupCommand
        if ($startupPrograms) {
            Write-Information "Startup Programs:" -InformationAction Continue
            $startupPrograms | Select-Object Name, Command, Location | Format-Table -AutoSize
        } else {
            Write-Information "No startup programs found." -InformationAction Continue
        }
    } elseif ($Action -eq "Disable") {
        if (-not $ProgramName) {
            throw "ProgramName is required for Disable action."
        }

        $program = Get-CimInstance -ClassName Win32_StartupCommand | Where-Object { $_.Name -eq $ProgramName }
        if ($program) {
            $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
            if (Test-Path $regPath) {
                Remove-ItemProperty -Path $regPath -Name $ProgramName -ErrorAction SilentlyContinue
            }
            Write-Information "Disabled startup program: $ProgramName" -InformationAction Continue
        } else {
            Write-Warning "Startup program '$ProgramName' not found."
        }
    }
} catch {
    Write-Error "An error occurred while managing startup programs: $_"
}