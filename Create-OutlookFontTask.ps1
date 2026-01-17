<#
.SYNOPSIS
    Creates a scheduled task to run Set-OutlookFont.ps1 after user logon.
.DESCRIPTION
    This script creates or updates a scheduled task that executes the Set-OutlookFont.ps1 script
    a specified number of minutes after the user logs on. This ensures Outlook font settings
    are applied automatically.
.PARAMETER TaskName
    The name of the scheduled task. Default is 'SetOutlookFontOnLogon'.
.PARAMETER DelayMinutes
    The delay in minutes after logon before running the script. Default is 10.
.PARAMETER ScriptPath
    The path to the Set-OutlookFont.ps1 script. Default is 'Set-OutlookFont.ps1' in the same directory.
.EXAMPLE
    .\Create-OutlookFontTask.ps1
    Creates the default scheduled task.
.EXAMPLE
    .\Create-OutlookFontTask.ps1 -TaskName "MyOutlookTask" -DelayMinutes 5
    Creates a task named 'MyOutlookTask' with a 5-minute delay.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$TaskName = "SetOutlookFontOnLogon",

    [Parameter(Mandatory = $false)]
    [ValidateRange(1, 60)]
    [int]$DelayMinutes = 10,

    [Parameter(Mandatory = $false)]
    [string]$ScriptPath = (Join-Path $PSScriptRoot "Set-OutlookFont.ps1")
)

try {
    # Validate script path
    if (-not (Test-Path $ScriptPath)) {
        throw "Script path '$ScriptPath' does not exist."
    }

    Write-Verbose "Using script path: $ScriptPath"

    # Check if task already exists and remove it
    if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
        Write-Information "Task '$TaskName' already exists. Removing it first." -InformationAction Continue
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    }

    # Create trigger: At logon with specified delay
    $trigger = New-ScheduledTaskTrigger -AtLogOn -Delay (New-TimeSpan -Minutes $DelayMinutes)

    # Create action: Execute PowerShell with the script
    $action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-ExecutionPolicy Bypass -File `"$ScriptPath`""

    # Create principal: Run as current user with highest privileges
    $principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType InteractiveToken -RunLevel Highest

    # Register the scheduled task
    Register-ScheduledTask -TaskName $TaskName -Trigger $trigger -Action $action -Principal $principal -Description "Sets Outlook font settings $DelayMinutes minutes after user logon"

    Write-Information "Scheduled task '$TaskName' created successfully." -InformationAction Continue
} catch {
    Write-Error "An error occurred while creating the scheduled task: $_"
}