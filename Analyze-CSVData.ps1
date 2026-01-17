<#
.SYNOPSIS
    Analyzes data in a CSV file and provides statistics.
.DESCRIPTION
    This script imports a CSV file and performs basic statistical analysis on numeric columns.
.PARAMETER CsvPath
    Path to the CSV file to analyze.
.PARAMETER Column
    Name of the column to analyze. If not specified, analyzes all numeric columns.
.EXAMPLE
    .\Analyze-CSVData.ps1 -CsvPath 'Processes.csv' -Column 'CPU'
.EXAMPLE
    .\Analyze-CSVData.ps1 -CsvPath 'SystemLogs.csv'
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$CsvPath,

    [Parameter(Mandatory = $false)]
    [string]$Column
)

. ".\Common.ps1"

try {
    Write-Log -Message "Starting CSV data analysis for $CsvPath" -Level Information

    if (-not (Test-Path $CsvPath)) {
        throw "CSV file not found: $CsvPath"
    }

    $data = Import-Csv -Path $CsvPath

    if ($data.Count -eq 0) {
        Write-Log -Message "CSV file is empty" -Level Warning
        return
    }

    Write-Log -Message "Analyzing $($data.Count) rows from $CsvPath" -Level Information

    $columnsToAnalyze = if ($Column) {
        if ($data[0].PSObject.Properties.Name -contains $Column) {
            @($Column)
        } else {
            throw "Column '$Column' not found in CSV"
        }
    } else {
        $data[0].PSObject.Properties.Name | Where-Object {
            $col = $_
            $sample = $data | Select-Object -First 10 | ForEach-Object { $_.$col }
            $sample | Where-Object { $_ -and $_ -match '^\d+(\.\d+)?$' } | Measure-Object | Select-Object -ExpandProperty Count
        } | Where-Object { $_ -gt 0 }
    }

    foreach ($col in $columnsToAnalyze) {
        $values = $data | ForEach-Object {
            $val = $_.$col
            if ($val -and $val -match '^\d+(\.\d+)?$') {
                [double]$val
            }
        } | Where-Object { $_ -ne $null }

        if ($values.Count -eq 0) {
            Write-Log -Message "No numeric values found in column '$col'" -Level Warning
            continue
        }

        $stats = $values | Measure-Object -Average -Maximum -Minimum -Sum

        Write-Log -Message "Statistics for column '$col':" -Level Information
        Write-Information "Column: $col" -InformationAction Continue
        Write-Information "Count: $($stats.Count)" -InformationAction Continue
        Write-Information "Average: $([math]::Round($stats.Average, 2))" -InformationAction Continue
        Write-Information "Minimum: $([math]::Round($stats.Minimum, 2))" -InformationAction Continue
        Write-Information "Maximum: $([math]::Round($stats.Maximum, 2))" -InformationAction Continue
        Write-Information "Sum: $([math]::Round($stats.Sum, 2))" -InformationAction Continue
        Write-Information "" -InformationAction Continue
    }

    Write-Log -Message "CSV data analysis completed" -Level Information
} catch {
    Write-Log -Message "An error occurred while analyzing CSV data: $_" -Level Error
}