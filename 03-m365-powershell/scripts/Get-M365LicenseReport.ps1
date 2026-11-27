<#
.SYNOPSIS
    Reports every Microsoft 365 user with their licences and whether sign-in is
    enabled. Useful for licence audits and finding leavers still holding a licence.

.EXAMPLE
    .\Get-M365LicenseReport.ps1
#>
param(
    [string]$OutFile = (Join-Path $PSScriptRoot "M365-License-Report-$(Get-Date -Format yyyy-MM-dd).csv")
)

Connect-MgGraph -Scopes 'User.Read.All', 'Organization.Read.All' -NoWelcome

# Map licence IDs to readable names
$skuNames = @{}
Get-MgSubscribedSku | ForEach-Object { $skuNames[$_.SkuId] = $_.SkuPartNumber }

$report = Get-MgUser -All -Property DisplayName, UserPrincipalName, Department, AccountEnabled, AssignedLicenses, CreatedDateTime |
    ForEach-Object {
        [pscustomobject]@{
            Name        = $_.DisplayName
            UPN         = $_.UserPrincipalName
            Department  = $_.Department
            SignInAllowed = $_.AccountEnabled
            Licences    = ($_.AssignedLicenses | ForEach-Object { $skuNames[$_.SkuId] }) -join '; '
            Created     = $_.CreatedDateTime
        }
    }

$report | Sort-Object Department, Name | Format-Table -AutoSize
$report | Export-Csv $OutFile -NoTypeInformation

$wasted = $report | Where-Object { -not $_.SignInAllowed -and $_.Licences }
if ($wasted) {
    Write-Host "`nBlocked users still holding a licence (reclaim these):" -ForegroundColor Yellow
    $wasted | Select-Object Name, UPN, Licences | Format-Table -AutoSize
}

Write-Host "Report saved to $OutFile" -ForegroundColor Cyan
