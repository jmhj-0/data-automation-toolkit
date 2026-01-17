<#
.SYNOPSIS
    Lists running processes with resource usage.
.DESCRIPTION
    This script displays top processes by CPU and memory usage.
.EXAMPLE
    .\Get-RunningProcesses.ps1
#>

. "$PSScriptRoot\Common.ps1"

[CmdletBinding()]
param()

try {
    Write-Log -Message "Retrieving running processes" -Level Information

    $processes = Get-Process | Sort-Object -Property CPU -Descending | Select-Object -First 10 -Property Name, Id, CPU, @{Name="Memory (MB)"; Expression={[math]::Round($_.WorkingSet / 1MB, 2)}}

    Write-Log -Message "Top 10 processes by CPU usage:" -Level Information
    $processes | Format-Table -AutoSize

    Write-Log -Message "Process retrieval completed" -Level Information
} catch {
    Write-Log -Message "An error occurred while retrieving processes: $_" -Level Error
}