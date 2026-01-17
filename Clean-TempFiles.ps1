<#
.SYNOPSIS
    Cleans temporary files and folders.
.DESCRIPTION
    This script removes temporary files from common locations to reclaim disk space.
.EXAMPLE
    .\Clean-TempFiles.ps1
#>

. "$PSScriptRoot\Common.ps1"

[CmdletBinding()]
param()

try {
    Write-Log -Message "Starting temporary files cleanup" -Level Information

    $tempPaths = @(
        $env:TEMP,
        "$env:USERPROFILE\AppData\Local\Temp",
        "$env:windir\Temp"
    )

    foreach ($path in $tempPaths) {
        if (Test-Path $path) {
            Write-Log -Message "Cleaning $path" -Level Information
            Get-ChildItem -Path $path -Recurse -Force | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
        }
    }

    Write-Log -Message "Temporary files cleaned successfully." -Level Information
} catch {
    Write-Log -Message "An error occurred while cleaning temporary files: $_" -Level Error
}