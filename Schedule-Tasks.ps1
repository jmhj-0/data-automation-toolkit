<#
.SYNOPSIS
    Schedules automation tasks.
.DESCRIPTION
    This script creates scheduled tasks for running toolkit scripts at specified times.
.PARAMETER TaskName
    Name of the task to schedule.
.PARAMETER ScriptName
    Name of the script to run (without .ps1).
.PARAMETER Time
    Time to run the task (HH:mm format).
.PARAMETER Date
    Date to run the task (yyyy-MM-dd format). Required for Once scheduling.
.PARAMETER Daily
    If set, runs daily.
.PARAMETER Weekly
    If set, runs weekly.
.PARAMETER Once
    If set, runs once (default).
.EXAMPLE
    .\Schedule-Tasks.ps1 -TaskName "DailyBackup" -ScriptName "Backup-UserData" -Time "02:00" -Daily
.EXAMPLE
    .\Schedule-Tasks.ps1 -TaskName "WeeklyReport" -ScriptName "Export-ProcessesToCSV" -Time "09:00" -Weekly
#>

. "$PSScriptRoot\Common.ps1"

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$TaskName,

    [Parameter(Mandatory = $true)]
    [string]$ScriptName,

    [Parameter(Mandatory = $true)]
    [string]$Time,

    [Parameter(Mandatory = $false)]
    [string]$Date,

    [Parameter(Mandatory = $false)]
    [switch]$Daily,

    [Parameter(Mandatory = $false)]
    [switch]$Weekly,

    [Parameter(Mandatory = $false)]
    [switch]$Once
)

try {
    $scriptPath = Join-Path $PSScriptRoot "$ScriptName.ps1"
    if (-not (Test-Path $scriptPath)) {
        throw "Script $scriptPath not found."
    }

    $action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-ExecutionPolicy Bypass -File `"$scriptPath`""

    if ($Daily) {
        $trigger = New-ScheduledTaskTrigger -Daily -At $Time
    } elseif ($Weekly) {
        $trigger = New-ScheduledTaskTrigger -Weekly -At $Time -DaysOfWeek Monday
    } else {
        if ($Date) {
            $dateTime = [DateTime]::Parse("$Date $Time")
            $trigger = New-ScheduledTaskTrigger -Once -At $dateTime
        } else {
            $trigger = New-ScheduledTaskTrigger -Once -At $Time
        }
    }

    $principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType InteractiveToken -RunLevel Highest

    Register-ScheduledTask -TaskName $TaskName -Trigger $trigger -Action $action -Principal $principal -Description "Automated $ScriptName task"

    Write-Log -Message "Scheduled task '$TaskName' created successfully" -Level Information
} catch {
    Write-Log -Message "An error occurred while scheduling task: $_" -Level Error
}