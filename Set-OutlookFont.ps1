<#
.SYNOPSIS
    Sets the default font settings for Outlook compose windows.
.DESCRIPTION
    This script configures the font name, size, and color for both plain text and HTML emails
    in Microsoft Outlook by modifying the registry settings.
.PARAMETER FontName
    The name of the font to set. Default is 'Arial'.
.PARAMETER FontSize
    The size of the font in points. Default is 12.
.PARAMETER FontColor
    The color of the font as an integer (0 = Black). Default is 0.
.PARAMETER OfficeVersion
    The Office version number (e.g., 16.0 for Office 2016/2019/365). Default is 16.0.
.EXAMPLE
    .\Set-OutlookFont.ps1
    Sets the default Arial 12pt black font.
.EXAMPLE
    .\Set-OutlookFont.ps1 -FontName "Calibri" -FontSize 11 -FontColor 1
    Sets Calibri 11pt with color 1.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$FontName = "Arial",

    [Parameter(Mandatory = $false)]
    [ValidateRange(8, 72)]
    [int]$FontSize = 12,

    [Parameter(Mandatory = $false)]
    [ValidateRange(0, 16)]
    [int]$FontColor = 0,

    [Parameter(Mandatory = $false)]
    [ValidatePattern('^\d+\.\d+)]
    [string]$OfficeVersion = "16.0"
)

try {
    $regPath = "HKCU:\Software\Microsoft\Office\$OfficeVersion\Outlook\Options\Mail"

    Write-Verbose "Using registry path: $regPath"

    # Ensure the registry path exists
    if (-not (Test-Path $regPath)) {
        Write-Verbose "Creating registry path: $regPath"
        New-Item -Path $regPath -Force | Out-Null
    }

    # Set font for plain text emails
    Write-Verbose "Setting plain text font properties"
    Set-ItemProperty -Path $regPath -Name "ComposeFontName" -Value $FontName -Type String -Force
    Set-ItemProperty -Path $regPath -Name "ComposeFontSize" -Value $FontSize -Type DWord -Force
    Set-ItemProperty -Path $regPath -Name "ComposeFontColor" -Value $FontColor -Type DWord -Force

    # Set font for HTML emails
    Write-Verbose "Setting HTML font properties"
    Set-ItemProperty -Path $regPath -Name "ComposeFontHTMLName" -Value $FontName -Type String -Force
    Set-ItemProperty -Path $regPath -Name "ComposeFontHTMLSize" -Value $FontSize -Type DWord -Force
    Set-ItemProperty -Path $regPath -Name "ComposeFontHTMLColor" -Value $FontColor -Type DWord -Force

    Write-Information "Outlook font settings updated successfully. Font: $FontName, Size: $FontSize, Color: $FontColor" -InformationAction Continue
    Write-Information "Note: Restart Outlook if necessary for changes to take effect." -InformationAction Continue
} catch {
    Write-Error "An error occurred while setting Outlook font: $_"
}