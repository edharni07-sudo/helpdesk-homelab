<#
.SYNOPSIS
    Bulk-creates Active Directory users from a CSV file - the same task a
    helpdesk does when a batch of new hires starts on Monday.

.PARAMETER CsvPath
    CSV with columns FirstName, LastName, Department, Title.

.EXAMPLE
    .\03-Bulk-Create-Users.ps1 -CsvPath .\users.csv
#>
param(
    [string]$CsvPath = (Join-Path $PSScriptRoot 'users.csv')
)

$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$domain   = Get-ADDomain
$labDN    = "OU=_LAB,$($domain.DistinguishedName)"
$upnSuffix = $domain.DNSRoot
$report   = @()

function New-StarterPassword {
    # 14 characters: upper, lower, digit, symbol - meets the lab password policy
    $upper  = 'ABCDEFGHJKLMNPQRSTUVWXYZ'.ToCharArray()
    $lower  = 'abcdefghijkmnopqrstuvwxyz'.ToCharArray()
    $digits = '23456789'.ToCharArray()
    $symbol = '!@#$%*?'.ToCharArray()
    $chars  = @()
    $chars += Get-Random -InputObject $upper  -Count 3
    $chars += Get-Random -InputObject $lower  -Count 7
    $chars += Get-Random -InputObject $digits -Count 3
    $chars += Get-Random -InputObject $symbol -Count 1
    -join ($chars | Sort-Object { Get-Random })
}

foreach ($row in Import-Csv $CsvPath) {
    # Username convention: first initial + last name, lowercase (jsmith)
    $baseSam = ($row.FirstName.Substring(0,1) + $row.LastName).ToLower() -replace '[^a-z0-9]', ''
    $sam = $baseSam
    $n = 2
    while (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        $sam = "$baseSam$n"; $n++
    }

    $password = New-StarterPassword
    $ouPath   = "OU=$($row.Department),OU=Users,$labDN"

    try {
        New-ADUser `
            -Name              "$($row.FirstName) $($row.LastName)" `
            -GivenName         $row.FirstName `
            -Surname           $row.LastName `
            -DisplayName       "$($row.FirstName) $($row.LastName)" `
            -SamAccountName    $sam `
            -UserPrincipalName "$sam@$upnSuffix" `
            -Department        $row.Department `
            -Title             $row.Title `
            -Path              $ouPath `
            -AccountPassword   (ConvertTo-SecureString $password -AsPlainText -Force) `
            -ChangePasswordAtLogon $true `
            -Enabled           $true

        Add-ADGroupMember -Identity "SG-$($row.Department)" -Members $sam
        if ($row.Department -eq 'IT') { Add-ADGroupMember -Identity 'SG-Helpdesk' -Members $sam }

        Write-Host "Created $sam ($($row.Title), $($row.Department))" -ForegroundColor Green
        $report += [pscustomobject]@{ Username = $sam; Name = "$($row.FirstName) $($row.LastName)"; Department = $row.Department; StarterPassword = $password }
    }
    catch {
        Write-Warning "Could not create $sam : $($_.Exception.Message)"
    }
}

# Lab only: in a real company starter passwords go to the manager through a secure channel, never a file
$out = Join-Path $PSScriptRoot 'new-users-LAB-ONLY.csv'
$report | Export-Csv $out -NoTypeInformation
Write-Host "`n$($report.Count) users created. Starter passwords saved to $out (lab use only)." -ForegroundColor Cyan
