<#
.SYNOPSIS
    Monitors disk usage and warns if free space is below a threshold.
.DESCRIPTION
    This script checks the free disk space on specified drives and generates warnings
    if the available space falls below the specified threshold.
.PARAMETER Drives
    Array of drive letters to check. Default is all local drives.
.PARAMETER ThresholdGB
    The minimum free space threshold in GB. Default is from config.
.EXAMPLE
    .\Monitor-DiskUsage.ps1
    Checks all drives with config threshold.
.EXAMPLE
    .\Monitor-DiskUsage.ps1 -Drives @("C", "D") -ThresholdGB 5
    Checks C and D drives with 5 GB threshold.
#>

. ".\Common.ps1"

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string[]]$Drives,

    [Parameter(Mandatory = $false)]
    [ValidateRange(1, 1000)]
    [double]$ThresholdGB
)

$config = Get-Config
if (-not $ThresholdGB) {
    $ThresholdGB = $config.'Monitor-DiskUsage'.DiskThresholdGB
}

try {
    if (-not $Drives) {
        # Get all local drives
        $Drives = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" | Select-Object -ExpandProperty DeviceID | ForEach-Object { $_.TrimEnd(':') }
    }

    $warnings = @()

    foreach ($drive in $Drives) {
        $disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='$drive`:'"
        if ($disk) {
            $freeGB = [math]::Round($disk.FreeSpace / 1GB, 2)
            $totalGB = [math]::Round($disk.Size / 1GB, 2)
            $usedPercent = [math]::Round((1 - ($disk.FreeSpace / $disk.Size)) * 100, 2)

            Write-Verbose "Drive $drive`: Free: $freeGB GB, Total: $totalGB GB, Used: $usedPercent%"

            if ($freeGB -lt $ThresholdGB) {
                $warnings += "Drive $drive`: Only $freeGB GB free (threshold: $ThresholdGB GB)"
            }
        } else {
            Write-Warning "Drive $drive`: Not found or not accessible."
        }
    }

    if ($warnings.Count -eq 0) {
        Write-Information "All checked drives have sufficient free space." -InformationAction Continue
    } else {
        foreach ($warning in $warnings) {
            Write-Warning $warning
        }
    }
} catch {
    Write-Log -Message "An error occurred while monitoring disk usage: $_" -Level Error
    Write-Error "An error occurred while monitoring disk usage: $_"
}