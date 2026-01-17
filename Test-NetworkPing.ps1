<#
.SYNOPSIS
    Performs a ping test to check network connectivity.
.DESCRIPTION
    This script pings a specified host or default gateway.
.PARAMETER Target
    The target host to ping.
.EXAMPLE
    .\Test-NetworkPing.ps1 -Target google.com
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$Target = "8.8.8.8"
)

try {
    $pingResult = Test-Connection -ComputerName $Target -Count 4 -Quiet
    if ($pingResult) {
        Write-Information "Ping to $Target successful." -InformationAction Continue
    } else {
        Write-Warning "Ping to $Target failed."
    }
} catch {
    Write-Error "An error occurred during ping test: $_"
}