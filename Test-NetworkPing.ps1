<#
.SYNOPSIS
    Performs a ping test to check network connectivity.
.DESCRIPTION
    This script pings a specified host or default gateway.
.PARAMETER Target
    The target host to ping.
.EXAMPLE
    .\Test-NetworkPing.ps1 -Target google.com
#

. ".\Common.ps1"

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$Target,

    [Parameter(Mandatory = $false)]
    [int]$Count
)

$config = Get-Config
if (-not $Target) {
    $Target = $config.'Test-NetworkPing'.PingTarget
}
if (-not $Count) {
    $Count = $config.'Test-NetworkPing'.PingCount
}

try {
    Write-Log -Message "Testing network ping to $Target with $Count attempts" -Level Information

    $pingResult = Test-Connection -ComputerName $Target -Count $Count -Quiet
    if ($pingResult) {
        Write-Log -Message "Ping to $Target successful" -Level Information
        Write-Information "Ping to $Target successful." -InformationAction Continue
    } else {
        Write-Log -Message "Ping to $Target failed" -Level Warning
        Write-Warning "Ping to $Target failed."
    }

    Write-Log -Message "Network ping test completed" -Level Information
} catch {
    Write-Log -Message "An error occurred during ping test: $_" -Level Error
    Write-Error "An error occurred during ping test: $_"
}