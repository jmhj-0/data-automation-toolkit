<#
.SYNOPSIS
    Retrieves basic system information.
.DESCRIPTION
    This script gathers and displays key system details for diagnostic purposes.
.EXAMPLE
    .\Get-SystemInfo.ps1
#>

[CmdletBinding()]
param()

. ".\Common.ps1"

try {
    Write-Log -Message "Starting system information retrieval" -Level Information

    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    $cpu = Get-CimInstance -ClassName Win32_Processor
    $memory = Get-CimInstance -ClassName Win32_ComputerSystem
    $disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='C:'"

    Write-Log -Message "System Information:" -Level Information
    Write-Log -Message "OS: $($os.Caption) $($os.Version)" -Level Information
    Write-Log -Message "CPU: $($cpu.Name)" -Level Information
    Write-Log -Message "Total Memory: $([math]::Round($memory.TotalPhysicalMemory / 1GB, 2)) GB" -Level Information
    Write-Log -Message "Free Disk Space (C:): $([math]::Round($disk.FreeSpace / 1GB, 2)) GB" -Level Information

    Write-Log -Message "System information retrieval completed" -Level Information
} catch {
    Write-Log -Message "An error occurred while retrieving system information: $_" -Level Error
}