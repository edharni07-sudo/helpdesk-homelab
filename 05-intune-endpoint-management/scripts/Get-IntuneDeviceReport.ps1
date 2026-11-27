<#
.SYNOPSIS
    Lists every Intune-managed device with owner, OS, compliance state and last
    sync time. Flags devices that are non-compliant or haven't synced recently.

.EXAMPLE
    .\Get-IntuneDeviceReport.ps1
    .\Get-IntuneDeviceReport.ps1 -StaleDays 14
#>
param(
    [int]$StaleDays = 7,
    [string]$OutFile = (Join-Path $PSScriptRoot "Intune-Devices-$(Get-Date -Format yyyy-MM-dd).csv")
)

Connect-MgGraph -Scopes 'DeviceManagementManagedDevices.Read.All' -NoWelcome

$devices = Get-MgDeviceManagementManagedDevice -All |
    Select-Object DeviceName, UserPrincipalName, OperatingSystem, OsVersion,
        ComplianceState, IsEncrypted, LastSyncDateTime, SerialNumber,
        @{ n = 'DaysSinceSync'; e = { [int]((Get-Date) - $_.LastSyncDateTime).TotalDays } }

$devices | Sort-Object ComplianceState, DeviceName | Format-Table DeviceName, UserPrincipalName, ComplianceState, IsEncrypted, DaysSinceSync -AutoSize
$devices | Export-Csv $OutFile -NoTypeInformation

$nonCompliant = $devices | Where-Object ComplianceState -ne 'compliant'
$stale        = $devices | Where-Object DaysSinceSync -ge $StaleDays

if ($nonCompliant) {
    Write-Host "`nNon-compliant devices (follow up with the user):" -ForegroundColor Yellow
    $nonCompliant | Format-Table DeviceName, UserPrincipalName, ComplianceState -AutoSize
}
if ($stale) {
    Write-Host "Devices not synced in $StaleDays+ days (offline, lost, or leaver?):" -ForegroundColor Yellow
    $stale | Format-Table DeviceName, UserPrincipalName, DaysSinceSync -AutoSize
}

Write-Host "Report saved to $OutFile" -ForegroundColor Cyan
