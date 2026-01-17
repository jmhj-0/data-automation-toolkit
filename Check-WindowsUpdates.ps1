<#
.SYNOPSIS
    Checks for available Windows updates.
.DESCRIPTION
    This script queries Windows Update for available updates.
.EXAMPLE
    .\Check-WindowsUpdates.ps1
#>

[CmdletBinding()]
param()

try {
    $updateSession = New-Object -ComObject Microsoft.Update.Session
    $updateSearcher = $updateSession.CreateUpdateSearcher()
    $searchResult = $updateSearcher.Search("IsInstalled=0")

    if ($searchResult.Updates.Count -eq 0) {
        Write-Information "No updates available." -InformationAction Continue
    } else {
        Write-Information "Available updates: $($searchResult.Updates.Count)" -InformationAction Continue
        foreach ($update in $searchResult.Updates) {
            Write-Information "- $($update.Title)" -InformationAction Continue
        }
    }
} catch {
    Write-Error "An error occurred while checking for updates: $_"
}