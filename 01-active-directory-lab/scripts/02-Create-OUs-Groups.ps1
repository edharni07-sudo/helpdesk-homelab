<#
.SYNOPSIS
    Builds a small-company structure in lab.local: OUs, security groups and
    department shared folders with group-based permissions.
#>

$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$domainDN    = (Get-ADDomain).DistinguishedName
$departments = 'IT', 'HR', 'Finance', 'Sales', 'Operations'

function New-OUIfMissing {
    param([string]$Name, [string]$Path)
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$Name'" -SearchBase $Path -SearchScope OneLevel -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $Name -Path $Path -ProtectedFromAccidentalDeletion $true
        Write-Host "Created OU $Name"
    }
}

# Top-level OU keeps lab objects separate from the built-in containers
New-OUIfMissing -Name '_LAB' -Path $domainDN
$labDN = "OU=_LAB,$domainDN"

foreach ($ou in 'Users', 'Computers', 'Groups', 'Disabled Users') {
    New-OUIfMissing -Name $ou -Path $labDN
}

foreach ($dept in $departments) {
    New-OUIfMissing -Name $dept -Path "OU=Users,$labDN"

    $groupName = "SG-$dept"
    if (-not (Get-ADGroup -Filter "Name -eq '$groupName'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $groupName -GroupScope Global -GroupCategory Security `
            -Path "OU=Groups,$labDN" -Description "All $dept staff"
        Write-Host "Created group $groupName"
    }
}

# Helpdesk group that will be delegated password-reset rights
if (-not (Get-ADGroup -Filter "Name -eq 'SG-Helpdesk'" -ErrorAction SilentlyContinue)) {
    New-ADGroup -Name 'SG-Helpdesk' -GroupScope Global -GroupCategory Security `
        -Path "OU=Groups,$labDN" -Description 'Tier 1 support - can reset passwords and unlock accounts'
}

# Shared folders: C:\Shared\<Dept>, shared as \\DC01\Shared
$root = 'C:\Shared'
New-Item -ItemType Directory -Path $root -Force | Out-Null
foreach ($dept in $departments) {
    $folder = Join-Path $root $dept
    New-Item -ItemType Directory -Path $folder -Force | Out-Null

    # Stop inheriting, keep Administrators + SYSTEM, grant the department group Modify
    $acl = Get-Acl $folder
    $acl.SetAccessRuleProtection($true, $false)
    $rules = @(
        New-Object System.Security.AccessControl.FileSystemAccessRule('BUILTIN\Administrators', 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
        New-Object System.Security.AccessControl.FileSystemAccessRule('NT AUTHORITY\SYSTEM',   'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
        New-Object System.Security.AccessControl.FileSystemAccessRule("LAB\SG-$dept",          'Modify',      'ContainerInherit,ObjectInherit', 'None', 'Allow')
    )
    foreach ($r in $rules) { $acl.AddAccessRule($r) }
    Set-Acl -Path $folder -AclObject $acl
}

if (-not (Get-SmbShare -Name 'Shared' -ErrorAction SilentlyContinue)) {
    # Share permissions open to authenticated users; NTFS permissions do the real control
    New-SmbShare -Name 'Shared' -Path $root -ChangeAccess 'Authenticated Users' -FullAccess 'Administrators' | Out-Null
}

# Access-based enumeration: users only see the folders they can open
Set-SmbShare -Name 'Shared' -FolderEnumerationMode AccessBased -Force

Write-Host "`nDone. Structure created under OU=_LAB and \\$env:COMPUTERNAME\Shared" -ForegroundColor Green
