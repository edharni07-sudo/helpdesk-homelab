<#
.SYNOPSIS
    Frees disk space and fixes common Teams glitches by clearing the signed-in
    user's temp files and the new Teams cache. Skips files that are in use.

.EXAMPLE
    .\Clear-UserTempFiles.ps1
    .\Clear-UserTempFiles.ps1 -IncludeTeams
#>
param([switch]$IncludeTeams)

function Get-FolderSizeMB([string]$Path) {
    if (-not (Test-Path $Path)) { return 0 }
    $bytes = (Get-ChildItem $Path -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    [math]::Round([double]$bytes / 1MB, 1)
}

$targets = @($env:TEMP)

if ($IncludeTeams) {
    Write-Host 'Closing Teams...' -ForegroundColor Yellow
    Get-Process -Name 'ms-teams', 'Teams' -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 3
    # New Teams (2023+) cache location
    $targets += Join-Path $env:LOCALAPPDATA 'Packages\MSTeams_8wekyb3d8bbwe\LocalCache\Microsoft\MSTeams'
}

$totalFreed = 0
foreach ($path in $targets) {
    if (-not (Test-Path $path)) { continue }
    $before = Get-FolderSizeMB $path
    Get-ChildItem $path -Force -ErrorAction SilentlyContinue |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue   # in-use files are skipped
    $after = Get-FolderSizeMB $path
    $freed = $before - $after
    $totalFreed += $freed
    Write-Host ("{0,-90} freed {1} MB" -f $path, $freed)
}

Write-Host "`nTotal freed: $totalFreed MB" -ForegroundColor Green
if ($IncludeTeams) { Write-Host 'Reopen Teams - first launch takes a little longer while it rebuilds the cache.' -ForegroundColor Cyan }
