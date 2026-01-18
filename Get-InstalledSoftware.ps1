<#
.SYNOPSIS
    Lists installed software.
.DESCRIPTION
    This script retrieves and displays a list of installed software from the Windows registry.
.EXAMPLE
    .\Get-InstalledSoftware.ps1
    Lists all installed software.
#>

. ".\Common.ps1"

try {
    Write-Log -Message "Retrieving installed software" -Level Information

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

    Write-Log -Message "Found $($installedSoftware.Count) installed software entries" -Level Information

    if ($installedSoftware.Count -gt 0) {
        Write-Information "Installed Software:" -InformationAction Continue
        $installedSoftware | Sort-Object Name | Format-Table -AutoSize
    } else {
        Write-Log -Message "No installed software found" -Level Information
        Write-Information "No installed software found." -InformationAction Continue
    }

    Write-Log -Message "Installed software retrieval completed" -Level Information
} catch {
    Write-Log -Message "An error occurred while retrieving installed software: $_" -Level Error
    Write-Error "An error occurred while retrieving installed software: $_"
}