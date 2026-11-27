<#
.SYNOPSIS
    Prepares a fresh Windows Server 2022 VM and promotes it to the first
    domain controller for lab.local.

.DESCRIPTION
    Run twice as Administrator:
      Pass 1 - sets a static IP, points DNS at itself, renames to DC01, reboots.
      Pass 2 - installs AD DS + DNS and creates the forest lab.local, reboots.
#>

$ErrorActionPreference = 'Stop'

$DomainName    = 'lab.local'
$NetbiosName   = 'LAB'
$ServerName    = 'DC01'
$IPAddress     = '192.168.50.10'
$PrefixLength  = 24
$Gateway       = '192.168.50.1'

if ($env:COMPUTERNAME -ne $ServerName) {
    Write-Host "Pass 1: configuring network and renaming to $ServerName" -ForegroundColor Cyan

    $adapter = Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1

    # Remove any DHCP address before setting the static one
    Set-NetIPInterface -InterfaceIndex $adapter.ifIndex -Dhcp Disabled
    Get-NetIPAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Remove-NetIPAddress -Confirm:$false
    Get-NetRoute -InterfaceIndex $adapter.ifIndex -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
        Remove-NetRoute -Confirm:$false

    New-NetIPAddress -InterfaceIndex $adapter.ifIndex -IPAddress $IPAddress `
        -PrefixLength $PrefixLength -DefaultGateway $Gateway | Out-Null
    Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ServerAddresses '127.0.0.1'

    Rename-Computer -NewName $ServerName -Force
    Write-Host 'Rebooting. Run this script again after you log back in.' -ForegroundColor Yellow
    Start-Sleep -Seconds 5
    Restart-Computer -Force
    return
}

if ((Get-WmiObject Win32_ComputerSystem).PartOfDomain) {
    Write-Host "$ServerName is already a domain controller for $((Get-ADDomain).DNSRoot). Nothing to do." -ForegroundColor Green
    return
}

Write-Host 'Pass 2: installing AD DS and creating the forest' -ForegroundColor Cyan
Install-WindowsFeature AD-Domain-Services, DNS -IncludeManagementTools | Out-Null

$dsrm = Read-Host 'Enter a Directory Services Restore Mode (DSRM) password' -AsSecureString

Install-ADDSForest `
    -DomainName $DomainName `
    -DomainNetbiosName $NetbiosName `
    -InstallDns `
    -SafeModeAdministratorPassword $dsrm `
    -Force
# The server reboots automatically when this finishes.
