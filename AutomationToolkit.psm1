# AutomationToolkit Module

. "$PSScriptRoot\Common.ps1"

function Get-SystemInfo {
    <#
    .SYNOPSIS
        Retrieves basic system information.
    .DESCRIPTION
        This function gathers and displays key system details for diagnostic purposes.
    .EXAMPLE
        Get-SystemInfo
    #>

    [CmdletBinding()]
    param()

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
}

function Get-RunningProcesses {
    <#
    .SYNOPSIS
        Lists running processes with resource usage.
    .DESCRIPTION
        This function displays top processes by CPU and memory usage.
    .PARAMETER Top
        Number of top processes to display. Default is 10.
    .EXAMPLE
        Get-RunningProcesses
    .EXAMPLE
        Get-RunningProcesses -Top 5
    #>

    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [int]$Top = 10
    )

    try {
        Write-Log -Message "Retrieving top $Top running processes" -Level Information

        $processes = Get-Process | Sort-Object -Property CPU -Descending | Select-Object -First $Top -Property Name, Id, CPU, @{Name="Memory (MB)"; Expression={[math]::Round($_.WorkingSet / 1MB, 2)}}

        Write-Log -Message "Top $Top processes by CPU usage:" -Level Information
        $processes | Format-Table -AutoSize

        Write-Log -Message "Process retrieval completed" -Level Information
    } catch {
        Write-Log -Message "An error occurred while retrieving processes: $_" -Level Error
    }
}

function Check-WindowsUpdates {
    <#
    .SYNOPSIS
        Checks for available Windows updates.
    .DESCRIPTION
        This function queries Windows Update for available updates.
    .EXAMPLE
        Check-WindowsUpdates
    #>

    [CmdletBinding()]
    param()

    try {
        Write-Log -Message "Checking for Windows updates" -Level Information

        $updateSession = New-Object -ComObject Microsoft.Update.Session
        $updateSearcher = $updateSession.CreateUpdateSearcher()
        $searchResult = $updateSearcher.Search("IsInstalled=0")

        if ($searchResult.Updates.Count -eq 0) {
            Write-Log -Message "No updates available." -Level Information
        } else {
            Write-Log -Message "Available updates: $($searchResult.Updates.Count)" -Level Information
            foreach ($update in $searchResult.Updates) {
                Write-Log -Message "- $($update.Title)" -Level Information
            }
        }

        Write-Log -Message "Windows update check completed" -Level Information
    } catch {
        Write-Log -Message "An error occurred while checking for updates: $_" -Level Error
    }
}

# Export functions
Export-ModuleMember -Function Get-SystemInfo, Get-RunningProcesses, Check-WindowsUpdates