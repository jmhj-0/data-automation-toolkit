<#
.SYNOPSIS
    Exports running processes to a CSV file.
.DESCRIPTION
    This script retrieves running processes and exports them to a CSV file for data analysis.
.PARAMETER OutputPath
    Path to the output CSV file. Default is 'Processes.csv' in the script directory.
.PARAMETER Top
    Number of top processes to export. Default is 50.
.EXAMPLE
    .\Export-ProcessesToCSV.ps1
.EXAMPLE
    .\Export-ProcessesToCSV.ps1 -OutputPath 'C:\Reports\Processes.csv' -Top 100
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$OutputPath = ".\Processes.csv",

    [Parameter(Mandatory = $false)]
    [int]$Top = 50
)

. ".\Common.ps1"

try {
    Write-Log -Message "Starting process export to CSV" -Level Information

    $processes = Get-Process | Sort-Object -Property CPU -Descending | Select-Object -First $Top -Property Name, Id, CPU, @{Name="MemoryMB"; Expression={[math]::Round($_.WorkingSet / 1MB, 2)}}, @{Name="StartTime"; Expression={$_.StartTime}}, @{Name="UserName"; Expression={try { $_.UserName } catch { "N/A" }}}

    $processes | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8

    Write-Log -Message "Exported $Top processes to $OutputPath" -Level Information
    Write-Information "Processes exported to $OutputPath" -InformationAction Continue

    Write-Log -Message "Process export completed" -Level Information
} catch {
    Write-Log -Message "An error occurred while exporting processes: $_" -Level Error
}