<#
.SYNOPSIS
    Creates a backup of user data directories.
.DESCRIPTION
    This script backs up specified user data directories to a destination location.
    Creates a timestamped backup folder for versioning.
.PARAMETER SourcePaths
    Array of source directory paths to backup.
.PARAMETER DestinationPath
    The root destination directory for backups.
.PARAMETER IncludeSubdirs
    Whether to include subdirectories. Default is true.
.EXAMPLE
    .\Backup-UserData.ps1 -SourcePaths @("$env:USERPROFILE\Documents", "$env:USERPROFILE\Pictures") -DestinationPath "D:\Backups"
    Backs up Documents and Pictures to D:\Backups with timestamp.
#>

. ".\Common.ps1"

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string[]]$SourcePaths,

    [Parameter(Mandatory = $true)]
    [string]$DestinationPath,

    [Parameter(Mandatory = $false)]
    [bool]$IncludeSubdirs = $true
)

$config = Get-Config
if (-not $SourcePaths) {
    $SourcePaths = $config.'Backup-UserData'.BackupPaths
}

try {
    # Create timestamped backup folder
    $timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $backupFolder = Join-Path $DestinationPath "Backup_$timestamp"
    New-Item -ItemType Directory -Path $backupFolder -Force | Out-Null

    Write-Information "Starting backup to $backupFolder" -InformationAction Continue

    foreach ($source in $SourcePaths) {
        if (Test-Path $source) {
            $sourceName = Split-Path $source -Leaf
            $destination = Join-Path $backupFolder $sourceName

            Write-Verbose "Backing up $source to $destination"

            if ($IncludeSubdirs) {
                Copy-Item -Path $source -Destination $destination -Recurse -Force
            } else {
                Copy-Item -Path (Join-Path $source "*") -Destination $destination -Force
            }

            Write-Information "Backed up $source" -InformationAction Continue
        } else {
            Write-Warning "Source path $source does not exist."
        }
    }

    Write-Information "Backup completed successfully to $backupFolder" -InformationAction Continue
} catch {
    Write-Error "An error occurred during backup: $_"
}