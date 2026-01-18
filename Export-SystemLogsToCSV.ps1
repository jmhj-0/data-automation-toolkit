<#
.SYNOPSIS
    Exports system event logs to a CSV file.
.DESCRIPTION
    This script retrieves system event logs and exports them to a CSV file for data analysis.
.PARAMETER LogName
    Name of the event log to export. Default is 'System'.
.PARAMETER OutputPath
    Path to the output CSV file. Default is 'SystemLogs.csv' in the script directory.
.PARAMETER MaxEvents
    Maximum number of events to export. Default is 1000.
.EXAMPLE
    .\Export-SystemLogsToCSV.ps1
.EXAMPLE
    .\Export-SystemLogsToCSV.ps1 -LogName 'Application' -OutputPath 'C:\Reports\AppLogs.csv' -MaxEvents 500
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$LogName = 'System',

    [Parameter(Mandatory = $false)]
    [string]$OutputPath,

    [Parameter(Mandatory = $false)]
    [int]$MaxEvents = 1000
)

if (-not $OutputPath) {
    $OutputPath = Join-Path $PSScriptRoot "SystemLogs.csv"
}

try {
    Write-Log -Message "Starting system logs export to CSV for log: $LogName" -Level Information

    $events = Get-EventLog -LogName $LogName -Newest $MaxEvents | Select-Object -Property TimeGenerated, EntryType, Source, EventID, Message

    $events | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8

    Write-Log -Message "Exported $($events.Count) events from $LogName log to $OutputPath" -Level Information
    Write-Information "System logs exported to $OutputPath" -InformationAction Continue

    Write-Log -Message "System logs export completed" -Level Information
} catch {
    Write-Log -Message "An error occurred while exporting system logs: $_" -Level Error
}