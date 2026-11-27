<#
.SYNOPSIS
    Everyday Tier 1 Active Directory tasks as reusable functions.

.USAGE
    . .\04-Helpdesk-Tasks.ps1          # dot-source to load the functions
    Find-LockedOutUsers
    Unlock-LabUser   -Username jsmith
    Reset-LabPassword -Username jsmith
    Get-LabUserInfo  -Username jsmith
    Add-LabUserToGroup -Username jsmith -Group SG-Finance
    Disable-LabLeaver -Username jsmith
#>

Import-Module ActiveDirectory

function Find-LockedOutUsers {
    Search-ADAccount -LockedOut -UsersOnly |
        Get-ADUser -Properties LockoutTime, Department, BadLogonCount |
        Select-Object SamAccountName, Name, Department, BadLogonCount,
            @{ n = 'LockedAt'; e = { [datetime]::FromFileTime($_.LockoutTime) } }
}

function Unlock-LabUser {
    param([Parameter(Mandatory)][string]$Username)
    Unlock-ADAccount -Identity $Username
    Write-Host "$Username unlocked." -ForegroundColor Green
}

function Reset-LabPassword {
    param([Parameter(Mandatory)][string]$Username)
    $new = Read-Host "New temporary password for $Username" -AsSecureString
    Set-ADAccountPassword -Identity $Username -Reset -NewPassword $new
    Set-ADUser -Identity $Username -ChangePasswordAtLogon $true
    Unlock-ADAccount -Identity $Username
    Write-Host "Password reset for $Username. They must change it at next sign-in." -ForegroundColor Green
}

function Get-LabUserInfo {
    # First thing to check on almost any account ticket
    param([Parameter(Mandatory)][string]$Username)
    Get-ADUser -Identity $Username -Properties * |
        Select-Object Name, SamAccountName, Enabled, LockedOut, PasswordExpired,
            PasswordLastSet, LastLogonDate, BadLogonCount, Department, Title,
            @{ n = 'Groups'; e = { ($_.MemberOf | ForEach-Object { ($_ -split ',')[0] -replace '^CN=' }) -join ', ' } }
}

function Add-LabUserToGroup {
    param(
        [Parameter(Mandatory)][string]$Username,
        [Parameter(Mandatory)][string]$Group
    )
    Add-ADGroupMember -Identity $Group -Members $Username
    Write-Host "$Username added to $Group. They need to sign out and back in for access to apply." -ForegroundColor Green
}

function Disable-LabLeaver {
    # Offboarding: disable, strip groups, move to Disabled Users, note the date
    param([Parameter(Mandatory)][string]$Username)
    $user = Get-ADUser -Identity $Username -Properties MemberOf
    $user.MemberOf | ForEach-Object { Remove-ADGroupMember -Identity $_ -Members $Username -Confirm:$false }
    Disable-ADAccount -Identity $Username
    Set-ADUser -Identity $Username -Description "Disabled $(Get-Date -Format yyyy-MM-dd) - leaver"
    $disabledOU = "OU=Disabled Users,OU=_LAB,$((Get-ADDomain).DistinguishedName)"
    Move-ADObject -Identity $user.DistinguishedName -TargetPath $disabledOU
    Write-Host "$Username disabled, removed from groups and moved to Disabled Users." -ForegroundColor Yellow
}
