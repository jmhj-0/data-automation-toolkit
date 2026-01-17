<#
.SYNOPSIS
    GUI wrapper for the PowerShell Data Automation Toolkit.
.DESCRIPTION
    This script provides a graphical user interface to easily run toolkit scripts.
.EXAMPLE
    .\GUI-Toolkit.ps1
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. ".\Common.ps1"

function Run-Script {
    param([string]$ScriptName)

    try {
        Write-Log -Message "Running script: $ScriptName" -Level Information
        $scriptPath = Join-Path $PSScriptRoot "$ScriptName.ps1"
        if (Test-Path $scriptPath) {
            $output = & powershell.exe -ExecutionPolicy Bypass -File $scriptPath 2>&1
            $outputText = $output -join "`n"
            Show-OutputDialog -ScriptName $ScriptName -OutputText $outputText
        } else {
            [System.Windows.Forms.MessageBox]::Show("Script $ScriptName not found!", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    } catch {
        Write-Log -Message "Error running script $ScriptName : $_" -Level Error
        [System.Windows.Forms.MessageBox]::Show("Error running script: $_", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    }
}

function Show-OutputDialog {
    param([string]$ScriptName, [string]$OutputText)

    # Load config
    $config = Get-Config

    # Store in script scope for event handlers
    $script:OutputDialogScriptName = $ScriptName
    $script:OutputDialogOutputText = $OutputText
    $script:OutputDialogConfig = $config

    $outputForm = New-Object System.Windows.Forms.Form
    $outputForm.Text = "Script Results: $ScriptName"
    $outputForm.Size = New-Object System.Drawing.Size(600, 400)
    $outputForm.StartPosition = "CenterScreen"

    $textBox = New-Object System.Windows.Forms.TextBox
    $textBox.Multiline = $true
    $textBox.ScrollBars = "Vertical"
    $textBox.ReadOnly = $true
    $textBox.Text = $OutputText
    $textBox.Location = New-Object System.Drawing.Point(10, 10)
    $textBox.Size = New-Object System.Drawing.Size(560, 300)
    $outputForm.Controls.Add($textBox)

    $okButton = New-Object System.Windows.Forms.Button
    $okButton.Text = "OK"
    $okButton.Location = New-Object System.Drawing.Point(400, 320)
    $okButton.Add_Click({ $outputForm.Close() })
    $outputForm.Controls.Add($okButton)

    $saveButton = New-Object System.Windows.Forms.Button
    $saveButton.Text = "Save to TXT File"
    $saveButton.Location = New-Object System.Drawing.Point(200, 320)
    $saveButton.Add_Click({
        $timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
        $fileName = $script:OutputDialogConfig.OutputFileFormat -replace "{ScriptName}", $script:OutputDialogScriptName -replace "{DateTime}", $timestamp
        $outputsDir = Join-Path $PSScriptRoot $script:OutputDialogConfig.OutputFolder
        if (-not (Test-Path $outputsDir)) {
            New-Item -ItemType Directory -Path $outputsDir | Out-Null
        }
        $filePath = Join-Path $outputsDir $fileName
        $script:OutputDialogOutputText | Out-File -FilePath $filePath -Encoding UTF8
        [System.Windows.Forms.MessageBox]::Show("Output saved to $($script:OutputDialogConfig.OutputFolder)\$fileName", "Saved", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    })
    $outputForm.Controls.Add($saveButton)

    $outputForm.ShowDialog()
}

function Clear-Log {
    try {
        $logPath = Join-Path $PSScriptRoot "Logs\AutomationToolkit.log"
        if (Test-Path $logPath) {
            Clear-Content -Path $logPath
            Write-Log -Message "Log file cleared by user" -Level Information
            [System.Windows.Forms.MessageBox]::Show("Log file cleared successfully!", "Success", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        } else {
            [System.Windows.Forms.MessageBox]::Show("Log file not found!", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Error clearing log: $_", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    }
}

# Create the main form
$form = New-Object System.Windows.Forms.Form
$form.Text = "PowerShell Data Automation Toolkit"
$form.Size = New-Object System.Drawing.Size(600, 500)
$form.StartPosition = "CenterScreen"

# Create a label
$label = New-Object System.Windows.Forms.Label
$label.Text = "Select a script to run:"
$label.Location = New-Object System.Drawing.Point(10, 10)
$label.Size = New-Object System.Drawing.Size(200, 20)
$form.Controls.Add($label)

# Create a list box for scripts
$listBox = New-Object System.Windows.Forms.ListBox
$listBox.Location = New-Object System.Drawing.Point(10, 40)
$listBox.Size = New-Object System.Drawing.Size(300, 350)

# Add script names to the list
$scripts = @(
    "Get-SystemInfo",
    "Clean-TempFiles",
    "Check-WindowsUpdates",
    "Test-NetworkPing",
    "Get-RunningProcesses",
    "Monitor-DiskUsage",
    "Scan-SystemForMalware",
    "Backup-UserData",
    "Get-NetworkInfo",
    "Manage-StartupPrograms",
    "Create-SystemRestorePoint",
    "Get-InstalledSoftware",
    "Optimize-WindowsPerformance",
    "Set-OutlookFont",
    "Create-OutlookFontTask",
    "Export-ProcessesToCSV",
    "Export-SystemLogsToCSV",
    "Analyze-CSVData"
)

foreach ($script in $scripts) {
    $listBox.Items.Add($script)
}

$form.Controls.Add($listBox)

# Create Run button
$runButton = New-Object System.Windows.Forms.Button
$runButton.Text = "Run Selected Script"
$runButton.Location = New-Object System.Drawing.Point(320, 40)
$runButton.Size = New-Object System.Drawing.Size(150, 30)
$runButton.Add_Click({
    if ($listBox.SelectedItem) {
        Run-Script -ScriptName $listBox.SelectedItem
    } else {
        [System.Windows.Forms.MessageBox]::Show("Please select a script first!", "Warning", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
    }
})
$form.Controls.Add($runButton)

# Create Schedule button
$scheduleButton = New-Object System.Windows.Forms.Button
$scheduleButton.Text = "Schedule Script"
$scheduleButton.Location = New-Object System.Drawing.Point(320, 80)
$scheduleButton.Size = New-Object System.Drawing.Size(150, 30)
$scheduleButton.Add_Click({
    if ($listBox.SelectedItem) {
        $scriptName = $listBox.SelectedItem

        # Create scheduling dialog
        $scheduleForm = New-Object System.Windows.Forms.Form
        $scheduleForm.Text = "Schedule $scriptName"
        $scheduleForm.Size = New-Object System.Drawing.Size(400, 450)
        $scheduleForm.StartPosition = "CenterParent"

        $dateTimePicker = New-Object System.Windows.Forms.DateTimePicker
        $dateTimePicker.Format = [System.Windows.Forms.DateTimePickerFormat]::Custom
        $dateTimePicker.CustomFormat = "yyyy-MM-dd HH:mm"
        $dateTimePicker.ShowUpDown = $false
        $dateTimePicker.Location = New-Object System.Drawing.Point(10, 20)
        $dateTimePicker.Size = New-Object System.Drawing.Size(200, 20)
        $dateTimePicker.Value = Get-Date
        $scheduleForm.Controls.Add($dateTimePicker)

        $dailyRadio = New-Object System.Windows.Forms.RadioButton
        $dailyRadio.Text = "Daily"
        $dailyRadio.Location = New-Object System.Drawing.Point(10, 60)
        $dailyRadio.Checked = $true
        $scheduleForm.Controls.Add($dailyRadio)

        $dailyLabel = New-Object System.Windows.Forms.Label
        $dailyLabel.Text = "Will run from the specified day at the chosen time, every day"
        $dailyLabel.Location = New-Object System.Drawing.Point(30, 80)
        $dailyLabel.Size = New-Object System.Drawing.Size(350, 20)
        $dailyLabel.Font = New-Object System.Drawing.Font("Arial", 8)
        $scheduleForm.Controls.Add($dailyLabel)

        $weeklyRadio = New-Object System.Windows.Forms.RadioButton
        $weeklyRadio.Text = "Weekly"
        $weeklyRadio.Location = New-Object System.Drawing.Point(10, 110)
        $scheduleForm.Controls.Add($weeklyRadio)

        $weeklyLabel = New-Object System.Windows.Forms.Label
        $weeklyLabel.Text = "Will run from the specified day at the chosen time, every week"
        $weeklyLabel.Location = New-Object System.Drawing.Point(30, 130)
        $weeklyLabel.Size = New-Object System.Drawing.Size(350, 20)
        $weeklyLabel.Font = New-Object System.Drawing.Font("Arial", 8)
        $scheduleForm.Controls.Add($weeklyLabel)

        $onceRadio = New-Object System.Windows.Forms.RadioButton
        $onceRadio.Text = "Once"
        $onceRadio.Location = New-Object System.Drawing.Point(10, 160)
        $scheduleForm.Controls.Add($onceRadio)

        $onceLabel = New-Object System.Windows.Forms.Label
        $onceLabel.Text = "Will run on the specified day at the chosen time, once"
        $onceLabel.Location = New-Object System.Drawing.Point(30, 180)
        $onceLabel.Size = New-Object System.Drawing.Size(350, 20)
        $onceLabel.Font = New-Object System.Drawing.Font("Arial", 8)
        $scheduleForm.Controls.Add($onceLabel)

        $okButton = New-Object System.Windows.Forms.Button
        $okButton.Text = "Schedule"
        $okButton.Location = New-Object System.Drawing.Point(100, 220)
        $okButton.Add_Click({
            $config = Get-Config
            $selectedDateTime = $dateTimePicker.Value
            $time = $selectedDateTime.ToString("HH:mm")
            $date = $selectedDateTime.ToString("yyyy-MM-dd")
            $frequency = if ($dailyRadio.Checked) { "Daily" } elseif ($weeklyRadio.Checked) { "Weekly" } else { "Once" }
            $trigger = if ($dailyRadio.Checked) { "-Daily" } elseif ($weeklyRadio.Checked) { "-Weekly" } else { "-Once -Date `"$date`"" }
            $taskName = $config.TaskNameTemplate -replace "{ScriptName}", $scriptName -replace "{Frequency}", $frequency
            $argList = "Schedule-Tasks -TaskName `"$taskName`" -ScriptName `"$scriptName`" -Time `"$time`" $trigger"
            Run-Script -ScriptName $argList
            $scheduleForm.Close()
        })
        $scheduleForm.Controls.Add($okButton)

        $cancelButton = New-Object System.Windows.Forms.Button
        $cancelButton.Text = "Cancel"
        $cancelButton.Location = New-Object System.Drawing.Point(200, 220)
        $cancelButton.Add_Click({ $scheduleForm.Close() })
        $scheduleForm.Controls.Add($cancelButton)

        $scheduleForm.ShowDialog()
    } else {
        [System.Windows.Forms.MessageBox]::Show("Please select a script first!", "Warning", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
    }
})
$form.Controls.Add($scheduleButton)

# Create View Logs button
$logsButton = New-Object System.Windows.Forms.Button
$logsButton.Text = "View Logs"
$logsButton.Location = New-Object System.Drawing.Point(320, 120)
$logsButton.Size = New-Object System.Drawing.Size(150, 30)
$logsButton.Add_Click({
    $logPath = Join-Path $PSScriptRoot "Logs\AutomationToolkit.log"
    if (Test-Path $logPath) {
        Start-Process notepad.exe -ArgumentList $logPath
    } else {
        [System.Windows.Forms.MessageBox]::Show("Log file not found!", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    }
})
$form.Controls.Add($logsButton)

# Create Clear Logs button
$clearLogsButton = New-Object System.Windows.Forms.Button
$clearLogsButton.Text = "Clear Logs"
$clearLogsButton.Location = New-Object System.Drawing.Point(320, 160)
$clearLogsButton.Size = New-Object System.Drawing.Size(150, 30)
$clearLogsButton.Add_Click({
    $result = [System.Windows.Forms.MessageBox]::Show("Are you sure you want to clear the log file?", "Confirm Clear Logs", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Warning)
    if ($result -eq [System.Windows.Forms.DialogResult]::Yes) {
        Clear-Log
    }
})
$form.Controls.Add($clearLogsButton)

# Create Exit button
$exitButton = New-Object System.Windows.Forms.Button
$exitButton.Text = "Exit"
$exitButton.Location = New-Object System.Drawing.Point(320, 200)
$exitButton.Size = New-Object System.Drawing.Size(150, 30)
$exitButton.Add_Click({ $form.Close() })
$form.Controls.Add($exitButton)

# Show the form
$form.ShowDialog()