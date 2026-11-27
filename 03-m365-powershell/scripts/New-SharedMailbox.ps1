<#
.SYNOPSIS
    Creates a shared mailbox and gives users Full Access and Send As.

.EXAMPLE
    .\New-SharedMailbox.ps1 -Name "Support" -Alias support -Members "jsmith@contoso.onmicrosoft.com","ppatel@contoso.onmicrosoft.com"
#>
param(
    [Parameter(Mandatory)][string]$Name,
    [Parameter(Mandatory)][string]$Alias,
    [Parameter(Mandatory)][string[]]$Members
)

$ErrorActionPreference = 'Stop'
Connect-ExchangeOnline -ShowBanner:$false

if (-not (Get-Mailbox -Identity $Alias -ErrorAction SilentlyContinue)) {
    New-Mailbox -Shared -Name $Name -DisplayName $Name -Alias $Alias | Out-Null
    Write-Host "Created shared mailbox $Name" -ForegroundColor Green
}

foreach ($m in $Members) {
    # Full Access = open the mailbox; AutoMapping adds it to their Outlook automatically
    Add-MailboxPermission -Identity $Alias -User $m -AccessRights FullAccess -InheritanceType All -AutoMapping $true | Out-Null
    # Send As = send email that appears to come from the shared address
    Add-RecipientPermission -Identity $Alias -Trustee $m -AccessRights SendAs -Confirm:$false | Out-Null
    Write-Host "  $m -> Full Access + Send As"
}

Write-Host "`nMembers will see '$Name' in Outlook within about an hour (restart Outlook to speed it up)." -ForegroundColor Cyan
Get-MailboxPermission -Identity $Alias | Where-Object { $_.User -like '*@*' } | Format-Table User, AccessRights
