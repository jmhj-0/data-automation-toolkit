<#
.SYNOPSIS
    Retrieves network configuration information.
.DESCRIPTION
    This script displays detailed network adapter information including IP addresses,
    DNS servers, gateways, and adapter status.
.EXAMPLE
    .\Get-NetworkInfo.ps1
    Displays network information for all adapters.
#>

. ".\Common.ps1"

try {
    Write-Log -Message "Retrieving network information" -Level Information

    $adapters = Get-NetAdapter | Where-Object { $_.Status -eq "Up" }

    if ($adapters.Count -eq 0) {
        Write-Log -Message "No active network adapters found" -Level Information
        Write-Information "No active network adapters found." -InformationAction Continue
        return
    }

    Write-Log -Message "Found $($adapters.Count) active network adapters" -Level Information

    foreach ($adapter in $adapters) {
        Write-Log -Message "Adapter: $($adapter.Name) - Status: $($adapter.Status)" -Level Information
        Write-Information "Adapter: $($adapter.Name) ($($adapter.InterfaceDescription))" -InformationAction Continue
        Write-Information "Status: $($adapter.Status)" -InformationAction Continue
        Write-Information "MAC Address: $($adapter.MacAddress)" -InformationAction Continue

        $ipConfig = Get-NetIPAddress -InterfaceIndex $adapter.InterfaceIndex -AddressFamily IPv4
        if ($ipConfig) {
            Write-Information "IPv4 Address: $($ipConfig.IPAddress)/$($ipConfig.PrefixLength)" -InformationAction Continue
        }

        $dnsServers = Get-DnsClientServerAddress -InterfaceIndex $adapter.InterfaceIndex -AddressFamily IPv4
        if ($dnsServers.ServerAddresses) {
            Write-Information "DNS Servers: $($dnsServers.ServerAddresses -join ', ')" -InformationAction Continue
        }

        $gateway = Get-NetRoute -InterfaceIndex $adapter.InterfaceIndex -DestinationPrefix "0.0.0.0/0"
        if ($gateway) {
            Write-Information "Default Gateway: $($gateway.NextHop)" -InformationAction Continue
        }

        Write-Information "" -InformationAction Continue
    }

    Write-Log -Message "Network information retrieval completed" -Level Information
} catch {
    Write-Log -Message "An error occurred while retrieving network information: $_" -Level Error
    Write-Error "An error occurred while retrieving network information: $_"
}