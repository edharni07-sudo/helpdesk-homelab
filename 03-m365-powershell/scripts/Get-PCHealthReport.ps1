<#
.SYNOPSIS
    Quick health snapshot of a Windows PC - the first things to check on a
    "my computer is slow / acting weird" ticket.

.EXAMPLE
    .\Get-PCHealthReport.ps1
    .\Get-PCHealthReport.ps1 -SaveTo C:\Temp
#>
param([string]$SaveTo)

$os   = Get-CimInstance Win32_OperatingSystem
$cs   = Get-CimInstance Win32_ComputerSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$bios = Get-CimInstance Win32_BIOS

$uptime = (Get-Date) - $os.LastBootUpTime
$ramGB  = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
$freeGB = [math]::Round($os.FreePhysicalMemory / 1MB, 1)

$report = [ordered]@{
    'Computer name'   = $env:COMPUTERNAME
    'Signed-in user'  = "$env:USERDOMAIN\$env:USERNAME"
    'Model'           = "$($cs.Manufacturer) $($cs.Model)"
    'Serial number'   = $bios.SerialNumber
    'Windows'         = "$($os.Caption) (build $($os.BuildNumber))"
    'CPU'             = $cpu.Name.Trim()
    'RAM'             = "$freeGB GB free of $ramGB GB"
    'Uptime'          = '{0} days {1} hours' -f $uptime.Days, $uptime.Hours
    'IP address(es)'  = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' }).IPAddress -join ', '
    'Domain joined'   = $cs.PartOfDomain
    'Domain'          = $cs.Domain
}

Write-Host "`n=== PC HEALTH REPORT ===" -ForegroundColor Cyan
$report.GetEnumerator() | ForEach-Object { '{0,-16}: {1}' -f $_.Key, $_.Value }

Write-Host "`n--- Disks ---" -ForegroundColor Cyan
$disks = Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
    $pct = [math]::Round($_.FreeSpace / $_.Size * 100)
    [pscustomobject]@{ Drive = $_.DeviceID; 'Size GB' = [math]::Round($_.Size / 1GB); 'Free GB' = [math]::Round($_.FreeSpace / 1GB); 'Free %' = $pct; Warning = if ($pct -lt 15) { 'LOW SPACE' } else { '' } }
}
$disks | Format-Table -AutoSize

Write-Host '--- Top 5 processes by memory ---' -ForegroundColor Cyan
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 5 Name,
    @{ n = 'Memory MB'; e = { [math]::Round($_.WorkingSet64 / 1MB) } } | Format-Table -AutoSize

Write-Host '--- System errors in the last 24 hours ---' -ForegroundColor Cyan
$errors = Get-WinEvent -FilterHashtable @{ LogName = 'System'; Level = 2; StartTime = (Get-Date).AddDays(-1) } -MaxEvents 10 -ErrorAction SilentlyContinue
if ($errors) { $errors | Select-Object TimeCreated, ProviderName, Id | Format-Table -AutoSize } else { 'None' }

if ($uptime.Days -ge 7) { Write-Host "Tip: not restarted in $($uptime.Days) days - a restart often fixes slowness." -ForegroundColor Yellow }

if ($SaveTo) {
    $file = Join-Path $SaveTo "PCHealth-$env:COMPUTERNAME-$(Get-Date -Format yyyyMMdd-HHmm).txt"
    $report.GetEnumerator() | ForEach-Object { '{0}: {1}' -f $_.Key, $_.Value } | Out-File $file
    $disks | Format-Table -AutoSize | Out-String | Add-Content $file
    Write-Host "Saved to $file" -ForegroundColor Green
}
