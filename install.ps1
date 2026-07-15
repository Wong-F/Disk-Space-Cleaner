#!/usr/bin/env pwsh
# Install disk-space-cleanup skill into Cursor user skills directory.
param(
    [string]$SkillName = 'disk-space-cleanup',
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$Source = $PSScriptRoot
$Target = Join-Path $env:USERPROFILE ".cursor\skills\$SkillName"

$items = @('SKILL.md', 'references', 'scripts')
foreach ($item in $items) {
    if (-not (Test-Path (Join-Path $Source $item))) {
        throw "Missing required item in repo: $item"
    }
}

if ((Test-Path $Target) -and -not $Force) {
    Write-Host "Skill already exists at: $Target" -ForegroundColor Yellow
    Write-Host "Re-run with -Force to overwrite." -ForegroundColor Yellow
    exit 1
}

New-Item -ItemType Directory -Path $Target -Force | Out-Null
Copy-Item (Join-Path $Source 'SKILL.md') $Target -Force
Copy-Item (Join-Path $Source 'references') $Target -Recurse -Force
Copy-Item (Join-Path $Source 'scripts') $Target -Recurse -Force

Write-Host "Installed to: $Target" -ForegroundColor Green
Write-Host "Platforms: Windows / macOS / Linux" -ForegroundColor Green
Write-Host "Invoke in Cursor with: /disk-space-cleanup" -ForegroundColor Green
