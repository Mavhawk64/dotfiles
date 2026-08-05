[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'
$distributions = @(wsl.exe --list --quiet) |
    ForEach-Object { ($_ -replace "`0", '').Trim() } |
    Where-Object { $_ }

if ($distributions.Count -eq 0) {
    Write-Error 'No WSL distributions were found.'
    exit 1
}

$failed = @()
foreach ($distribution in $distributions) {
    Write-Host "`n==> Updating $distribution" -ForegroundColor Cyan
    wsl.exe --distribution $distribution -- bash -lc '~/dotfiles/scripts/update-all.sh'
    if ($LASTEXITCODE -eq 0) {
        Write-Host "OK: $distribution" -ForegroundColor Green
    }
    else {
        Write-Warning "FAILED: $distribution (exit code $LASTEXITCODE)"
        $failed += $distribution
    }
}

if ($failed.Count -gt 0) {
    Write-Error "Updates failed in: $($failed -join ', ')"
    exit 1
}

Write-Host "`nAll WSL distributions updated successfully." -ForegroundColor Green
