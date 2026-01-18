<#
.SYNOPSIS
    Creates a simple backup of specified directories.
.DESCRIPTION
    This script copies files from source directories to a backup location.
.PARAMETER SourcePaths
    Array of source directory paths.
.PARAMETER DestinationPath
    The destination backup directory.
.EXAMPLE
    .\Backup-Files.ps1 -SourcePaths @("C:\Documents", "C:\Pictures") -DestinationPath "D:\Backup"
#

. "$PSScriptRoot\Common.ps1">

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string[]]$SourcePaths,

    [Parameter(Mandatory = $true)]
    [string]$DestinationPath
)

$config = Get-Config
if (-not $SourcePaths) {
    $SourcePaths = $config.'Backup-Files'.BackupPaths
}

try {
    if (-not (Test-Path $DestinationPath)) {
        New-Item -ItemType Directory -Path $DestinationPath | Out-Null
    }

    foreach ($source in $SourcePaths) {
        if (Test-Path $source) {
            $destination = Join-Path $DestinationPath (Split-Path $source -Leaf)
            Write-Verbose "Backing up $source to $destination"
            Copy-Item -Path $source -Destination $destination -Recurse -Force
        } else {
            Write-Warning "Source path $source does not exist."
        }
    }

    Write-Information "Backup completed successfully." -InformationAction Continue
} catch {
    Write-Error "An error occurred during backup: $_"
}