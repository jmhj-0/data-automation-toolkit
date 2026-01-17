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

    $logDir = Join-Path $PSScriptRoot "Logs"
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir | Out-Null
    }
    $logFile = Join-Path $logDir "AutomationToolkit.log"

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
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
        Write-Log -Message "Config file not found at $configPath" -Level Warning
        # Return default config
        @{
            DiskThresholdGB = 10
            BackupPaths = @("C:\Users\$env:USERNAME\Documents", "C:\Users\$env:USERNAME\Pictures")
            LogLevel = "Information"
            ScanType = "Quick"
            OfficeVersion = "16.0"
            DelayMinutes = 10
            TaskName = "SetOutlookFontOnLogon"
            FontName = "Arial"
            FontSize = 12
            FontColor = 0
            PingTarget = "8.8.8.8"
            PingCount = 4
        }
    }
}