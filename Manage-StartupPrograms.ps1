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

. ".\Common.ps1"

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("List", "Disable")]
    [string]$Action,

    [Parameter(Mandatory = $false)]
    [string]$ProgramName
)

try {
    Write-Log -Message "Managing startup programs - Action: $Action" -Level Information

    if ($Action -eq "List") {
        $startupPrograms = Get-CimInstance -ClassName Win32_StartupCommand
        Write-Log -Message "Found $($startupPrograms.Count) startup programs" -Level Information
        if ($startupPrograms) {
            Write-Information "Startup Programs:" -InformationAction Continue
            $startupPrograms | Select-Object Name, Command, Location | Format-Table -AutoSize
        } else {
            Write-Log -Message "No startup programs found" -Level Information
            Write-Information "No startup programs found." -InformationAction Continue
        }
    } elseif ($Action -eq "Disable") {
        if (-not $ProgramName) {
            Write-Log -Message "ProgramName is required for Disable action" -Level Error
            throw "ProgramName is required for Disable action."
        }

        $program = Get-CimInstance -ClassName Win32_StartupCommand | Where-Object { $_.Name -eq $ProgramName }
        if ($program) {
            $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
            if (Test-Path $regPath) {
                Remove-ItemProperty -Path $regPath -Name $ProgramName -ErrorAction SilentlyContinue
            }
            Write-Log -Message "Disabled startup program: $ProgramName" -Level Information
            Write-Information "Disabled startup program: $ProgramName" -InformationAction Continue
        } else {
            Write-Log -Message "Startup program '$ProgramName' not found" -Level Warning
            Write-Warning "Startup program '$ProgramName' not found."
        }
    }

    Write-Log -Message "Startup programs management completed" -Level Information
} catch {
    Write-Log -Message "An error occurred while managing startup programs: $_" -Level Error
    Write-Error "An error occurred while managing startup programs: $_"
}