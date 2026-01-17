<#
.SYNOPSIS
    Lists installed software.
.DESCRIPTION
    This script retrieves and displays a list of installed software from the Windows registry.
.EXAMPLE
    .\Get-InstalledSoftware.ps1
    Lists all installed software.
#>

[CmdletBinding()]
param()

try {
    $installedSoftware = @()

    # Get from HKLM
    $uninstallKeys = Get-ItemProperty "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue
    foreach ($key in $uninstallKeys) {
        if ($key.DisplayName) {
            $installedSoftware += [PSCustomObject]@{
                Name = $key.DisplayName
                Version = $key.DisplayVersion
                Publisher = $key.Publisher
                InstallDate = $key.InstallDate
                Location = "HKLM"
            }
        }
    }

    # Get from HKCU
    $uninstallKeysCU = Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue
    foreach ($key in $uninstallKeysCU) {
        if ($key.DisplayName) {
            $installedSoftware += [PSCustomObject]@{
                Name = $key.DisplayName
                Version = $key.DisplayVersion
                Publisher = $key.Publisher
                InstallDate = $key.InstallDate
                Location = "HKCU"
            }
        }
    }

    if ($installedSoftware.Count -gt 0) {
        Write-Information "Installed Software:" -InformationAction Continue
        $installedSoftware | Sort-Object Name | Format-Table -AutoSize
    } else {
        Write-Information "No installed software found." -InformationAction Continue
    }
} catch {
    Write-Error "An error occurred while retrieving installed software: $_"
}