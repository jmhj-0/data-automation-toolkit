<#
.SYNOPSIS
    Common functions for the Automation Toolkit.
#>

function Write-Log {
    <#
    .SYNOPSIS
        Writes a message to the log file and console.
    .PARAMETER Message
        The message to log.
    .PARAMETER Level
        The log level (Information, Warning, Error).
    #>
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message,

        [Parameter(Mandatory = $false)]
        [ValidateSet("Information", "Warning", "Error")]
        [string]$Level = "Information"
    )

    $config = Get-Config
    $logDir = Join-Path $PSScriptRoot $config.Global.LogDirectory
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir | Out-Null
    }
    $logFile = Join-Path $logDir $config.Global.LogFileName

    $timestamp = Get-Date -Format $config.Global.LogDateFormat
    $logEntry = "[$timestamp] [$Level] $Message"

    Add-Content -Path $logFile -Value $logEntry

    switch ($Level) {
        "Information" { Write-Information $Message -InformationAction Continue }
        "Warning" { Write-Warning $Message }
        "Error" { Write-Error $Message }
    }
}

function Get-Config {
    <#
    .SYNOPSIS
        Loads the configuration from config.json.
    #>
    $configPath = Join-Path $PSScriptRoot "config.json"
    if (Test-Path $configPath) {
        Get-Content $configPath | ConvertFrom-Json
    } else {
        # Return default config
        @{
            Global = @{
                LogLevel = "Information"
                OutputFolder = "Outputs"
                OutputFileFormat = "{ScriptName}_{DateTime}.txt"
                LogDirectory = "Logs"
                LogFileName = "AutomationToolkit.log"
                LogDateFormat = "yyyy-MM-dd HH:mm:ss"
                DefaultBackupDestination = "C:\Backups"
                Scripts = @(
                    "Get-SystemInfo",
                    "Clean-TempFiles",
                    "Check-WindowsUpdates",
                    "Test-NetworkPing",
                    "Get-RunningProcesses",
                    "Monitor-DiskUsage",
                    "Scan-SystemForMalware",
                    "Backup-UserData",
                    "Get-NetworkInfo",
                    "Manage-StartupPrograms",
                    "Create-SystemRestorePoint",
                    "Get-InstalledSoftware",
                    "Optimize-WindowsPerformance",
                    "Set-OutlookFont",
                    "Create-OutlookFontTask",
                    "Export-ProcessesToCSV",
                    "Export-SystemLogsToCSV",
                    "Analyze-CSVData"
                )
            }
            'Monitor-DiskUsage' = @{
                DiskThresholdGB = 10
            }
            'Backup-Files' = @{
                BackupPaths = @("C:\Users\$env:USERNAME\Documents", "C:\Users\$env:USERNAME\Pictures")
            }
            'Backup-UserData' = @{
                BackupPaths = @("C:\Users\$env:USERNAME\Documents", "C:\Users\$env:USERNAME\Pictures")
            }
            'Scan-SystemForMalware' = @{
                ScanType = "Quick"
            }
            'Set-OutlookFont' = @{
                FontName = "Arial"
                FontSize = 12
                FontColor = 0
            }
            'Create-OutlookFontTask' = @{
                TaskName = "SetOutlookFontOnLogon"
                OfficeVersion = "16.0"
                DelayMinutes = 10
            }
            'Test-NetworkPing' = @{
                PingTarget = "8.8.8.8"
                PingCount = 4
            }
            'Schedule-Tasks' = @{
                TaskNameTemplate = "{ScriptName}_{Frequency}"
                DelayMinutes = 10
            }
        }
    }
}