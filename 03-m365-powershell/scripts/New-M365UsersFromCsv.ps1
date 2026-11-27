<#
.SYNOPSIS
    Bulk-creates Microsoft 365 (Entra ID) users from a CSV and assigns a licence.

.PARAMETER CsvPath
    CSV with columns FirstName, LastName, Department, JobTitle.

.PARAMETER Domain
    Your tenant domain, e.g. yourname.onmicrosoft.com

.PARAMETER SkuPartNumber
    Licence to assign. Run Get-MgSubscribedSku to see yours. Business Premium = SPB.

.EXAMPLE
    .\New-M365UsersFromCsv.ps1 -CsvPath .\m365-users.csv -Domain yourname.onmicrosoft.com
#>
param(
    [string]$CsvPath = (Join-Path $PSScriptRoot 'm365-users.csv'),
    [Parameter(Mandatory)][string]$Domain,
    [string]$SkuPartNumber = 'SPB',
    [string]$UsageLocation = 'CA'
)

$ErrorActionPreference = 'Stop'

Connect-MgGraph -Scopes 'User.ReadWrite.All', 'Organization.Read.All' -NoWelcome

$sku = Get-MgSubscribedSku | Where-Object SkuPartNumber -eq $SkuPartNumber
if (-not $sku) {
    Write-Host 'Licence not found. Available SKUs in this tenant:' -ForegroundColor Yellow
    Get-MgSubscribedSku | Select-Object SkuPartNumber, ConsumedUnits, @{ n = 'Total'; e = { $_.PrepaidUnits.Enabled } } | Format-Table
    return
}

$available = $sku.PrepaidUnits.Enabled - $sku.ConsumedUnits
Write-Host "$SkuPartNumber licences available: $available" -ForegroundColor Cyan

$results = @()
foreach ($row in Import-Csv $CsvPath) {
    $alias = ($row.FirstName.Substring(0,1) + $row.LastName).ToLower() -replace '[^a-z0-9]', ''
    $upn   = "$alias@$Domain"

    if (Get-MgUser -Filter "userPrincipalName eq '$upn'" -ErrorAction SilentlyContinue) {
        Write-Warning "$upn already exists - skipped"
        continue
    }

    # Random 16-character temporary password; user must change it at first sign-in
    $tempPassword = -join ((48..57) + (65..90) + (97..122) + 33, 35, 64 | Get-Random -Count 16 | ForEach-Object { [char]$_ })

    $user = New-MgUser `
        -DisplayName       "$($row.FirstName) $($row.LastName)" `
        -GivenName         $row.FirstName `
        -Surname           $row.LastName `
        -UserPrincipalName $upn `
        -MailNickname      $alias `
        -Department        $row.Department `
        -JobTitle          $row.JobTitle `
        -UsageLocation     $UsageLocation `
        -AccountEnabled `
        -PasswordProfile   @{ Password = $tempPassword; ForceChangePasswordNextSignIn = $true }

    if ($available -gt 0) {
        # UsageLocation must be set before a licence can be assigned
        Set-MgUserLicense -UserId $user.Id -AddLicenses @(@{ SkuId = $sku.SkuId }) -RemoveLicenses @() | Out-Null
        $available--
        $licensed = $true
    } else {
        Write-Warning "No licences left - $upn created without one"
        $licensed = $false
    }

    Write-Host "Created $upn (licensed: $licensed)" -ForegroundColor Green
    $results += [pscustomobject]@{ UPN = $upn; Department = $row.Department; Licensed = $licensed; TempPassword = $tempPassword }
}

# Lab only: in a real company temporary passwords are sent to the manager securely, never saved to a file
$out = Join-Path $PSScriptRoot 'm365-new-users-LAB-ONLY.csv'
$results | Export-Csv $out -NoTypeInformation
Write-Host "`nDone. $($results.Count) users created. Details in $out" -ForegroundColor Cyan
