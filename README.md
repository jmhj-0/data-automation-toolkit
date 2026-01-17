# PowerShell Data Automation Toolkit

A comprehensive collection of PowerShell scripts for personal computer administration, system monitoring, maintenance, and automation. This toolkit adheres to PowerShell best practices and provides a modular, configurable, and extensible solution for Windows system management.

## Features

- **System Monitoring**: Get system info, monitor disk usage, check processes
- **Maintenance**: Clean temp files, check updates, optimize performance
- **Security**: Scan for malware, manage startup programs
- **Backup & Recovery**: Backup user data, create restore points
- **Networking**: Test connectivity, get network info
- **Automation**: Scheduled tasks, Outlook configuration
- **Data Export**: Export system logs and processes to CSV
- **Data Analysis**: Analyze CSV data with statistics
- **Centralized Logging**: All actions logged to a file
- **Configuration**: JSON-based config for customization
- **Interactive Menu**: Easy-to-use menu interface
- **Graphical User Interface**: Windows Forms GUI for script selection
- **Modular Design**: Functions can be imported as a module

## Installation

1. Clone or download the scripts to a folder, e.g., `C:\Scripts\AutomationToolkit`
2. Ensure PowerShell execution policy allows script running: `Set-ExecutionPolicy RemoteSigned`
3. Run `.\Run-Toolkit.ps1` for the interactive menu

## Usage

### Interactive Menu
Run `.\Run-Toolkit.ps1` to access the menu and select scripts to run.

### Graphical User Interface
Run `.\GUI-Toolkit.ps1` for a user-friendly graphical interface to select and run scripts. Features include:
- Direct script execution with output display in scrollable text boxes
- Save script output to timestamped TXT files
- Granular scheduling with calendar date/time picker (daily, weekly, once)
- Log viewing and clearing with confirmation
- No command-line knowledge required

### Individual Scripts
Each script can be run independently:

```powershell
.\Get-SystemInfo.ps1
.\Monitor-DiskUsage.ps1 -ThresholdGB 5
```

### As a Module
Import the toolkit as a module (once modularized):

```powershell
Import-Module .\AutomationToolkit.psm1
Get-SystemInfo
```

## Scripts Included

1. **Get-SystemInfo.ps1**: Retrieves OS, CPU, memory, and disk info
2. **Clean-TempFiles.ps1**: Cleans temporary files and folders
3. **Check-WindowsUpdates.ps1**: Checks for available Windows updates
4. **Test-NetworkPing.ps1**: Performs ping tests for connectivity
5. **Get-RunningProcesses.ps1**: Lists top processes by CPU usage
6. **Monitor-DiskUsage.ps1**: Monitors disk space and warns if low
7. **Scan-SystemForMalware.ps1**: Runs Windows Defender scans
8. **Backup-UserData.ps1**: Backs up user directories
9. **Get-NetworkInfo.ps1**: Displays network adapter details
10. **Manage-StartupPrograms.ps1**: Lists or disables startup programs
11. **Create-SystemRestorePoint.ps1**: Creates system restore points
12. **Get-InstalledSoftware.ps1**: Lists installed software
13. **Optimize-WindowsPerformance.ps1**: Optimizes Windows settings
14. **Set-OutlookFont.ps1**: Sets Outlook font settings
15. **Create-OutlookFontTask.ps1**: Schedules Outlook font setup
16. **Export-ProcessesToCSV.ps1**: Exports running processes to CSV
17. **Export-SystemLogsToCSV.ps1**: Exports system event logs to CSV
18. **Analyze-CSVData.ps1**: Analyzes CSV data and provides statistics
19. **GUI-Toolkit.ps1**: Graphical user interface for running scripts

## Configuration

Edit `config.json` to customize default values:

```json
{
  "DiskThresholdGB": 10,
  "BackupPaths": ["C:\\Users\\Documents", "C:\\Users\\Pictures"],
  "LogLevel": "Information",
  "ScanType": "Quick",
  "OfficeVersion": "16.0",
  "DelayMinutes": 10,
  "TaskName": "SetOutlookFontOnLogon",
  "FontName": "Arial",
  "FontSize": 12,
  "FontColor": 0,
  "PingTarget": "8.8.8.8",
  "PingCount": 4,
  "OutputFolder": "Outputs",
  "OutputFileFormat": "{ScriptName}_{DateTime}.txt",
  "TaskNameTemplate": "{ScriptName}_{Frequency}"
}
```

### Configuration Parameters

| Parameter | Description |
|-----------|-------------|
| DiskThresholdGB | Threshold in GB for disk usage warnings |
| BackupPaths | Array of paths to backup |
| LogLevel | Logging level (Information, Warning, Error) |
| ScanType | Windows Defender scan type |
| OfficeVersion | Office version for font settings |
| DelayMinutes | Delay in minutes for Outlook font task |
| TaskName | Default task name for Outlook font setup |
| FontName | Font name for Outlook |
| FontSize | Font size for Outlook |
| FontColor | Font color for Outlook |
| PingTarget | Target for ping tests |
| PingCount | Number of ping attempts |
| OutputFolder | Folder for saved script outputs |
| OutputFileFormat | Format for output filenames (supports {ScriptName}, {DateTime}) |
| TaskNameTemplate | Template for scheduled task names (supports {ScriptName}, {Frequency}) |

## Logging

All scripts log to `Logs\AutomationToolkit.log`. Logs include timestamps and levels (Information, Warning, Error).

## Requirements

- Windows 10/11
- PowerShell 5.1 or PowerShell Core 7+
- Administrator privileges for some scripts

## Best Practices

- Test scripts in a safe environment
- Review logs for errors
- Backup important data before running maintenance scripts
- Use configuration to avoid hardcoding values

## Contributing

### Adding New Scripts

To add a new script to the toolkit:

1. **Create the Script**: Follow established patterns:
   - Comment-based help with SYNOPSIS, DESCRIPTION, EXAMPLE
   - `[CmdletBinding()]` and `param()` blocks
   - Try-catch error handling
   - Use `Write-Log` for logging (dot-source `.\Common.ps1`)

2. **Add to GUI**: Update the `$scripts` array in `GUI-Toolkit.ps1` to include your new script name (without .ps1 extension)

3. **Update Documentation**: Add the script to the "Scripts Included" list in this README

4. **Test**: Ensure the script works standalone and through the GUI

## License

This toolkit is provided as-is for educational and personal use.