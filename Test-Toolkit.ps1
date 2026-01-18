# Test-Toolkit.ps1 - Pester tests for Automation Toolkit

Import-Module Pester

Describe "Automation Toolkit Tests" {
    BeforeAll {
        . "$PSScriptRoot\Common.ps1"
        . "$PSScriptRoot\AutomationToolkit.psm1"
    }

    Context "Get-SystemInfo Function" {
        It "Should run without errors" {
            { Get-SystemInfo } | Should -Not -Throw
        }

        It "Should log start and end messages" {
            # Mock Write-Log to capture calls
            Mock Write-Log

            Get-SystemInfo

            Assert-MockCalled Write-Log -Times 6 -Exactly  # Start, 4 info, end
        }
    }

    Context "Get-Config Function" {
        It "Should return a hashtable" {
            $config = Get-Config
            $config | Should -BeOfType [hashtable]
        }

        It "Should have default values" {
            $config = Get-Config
            $config.'Monitor-DiskUsage'.DiskThresholdGB | Should -Be 10
        }
    }
}

# Run tests
Invoke-Pester -Script $MyInvocation.MyCommand.Path