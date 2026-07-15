#!/usr/bin/env pwsh
# Quick volume overview. Usage: scan-volume.ps1 -Mount C  (letter only, no colon)
param(
    [Parameter(Mandatory = $true)]
    [string]$Mount,

    [int]$TopN = 15,
    [double]$MinGB = 0.1
)

$DriveLetter = $Mount.TrimEnd(':').ToUpper()[0]
$root = "${DriveLetter}:\"
if (-not (Test-Path $root)) {
    Write-Error "Mount $root not found"
    exit 1
}

function Get-DirSizeGB([string]$Path) {
    if (-not (Test-Path $Path)) { return $null }
    $sum = (Get-ChildItem $Path -Recurse -File -Force -EA SilentlyContinue |
        Measure-Object Length -Sum).Sum
    if (-not $sum) { return 0 }
    return [math]::Round($sum / 1GB, 2)
}

$sysLetter = (Split-Path $env:USERPROFILE -Qualifier).TrimEnd(':')
$isSystem = ($DriveLetter -eq $sysLetter)

$vol = Get-Volume -DriveLetter $DriveLetter -EA SilentlyContinue
if ($vol) {
    [PSCustomObject]@{
        Type    = 'Volume'
        Mount   = "${DriveLetter}:"
        Role    = if ($isSystem) { 'system' } else { 'data' }
        TotalGB = [math]::Round($vol.Size / 1GB, 2)
        FreeGB  = [math]::Round($vol.SizeRemaining / 1GB, 2)
        UsedPct = [math]::Round(100 * ($vol.Size - $vol.SizeRemaining) / $vol.Size, 1)
    } | Format-Table -AutoSize
}

Write-Output "`n--- Top folders on $root ---"
Get-ChildItem $root -Force -EA SilentlyContinue | ForEach-Object {
    $sizeGB = if ($_.PSIsContainer) { Get-DirSizeGB $_.FullName } else { [math]::Round($_.Length / 1GB, 2) }
    if ($null -ne $sizeGB -and $sizeGB -ge $MinGB) {
        [PSCustomObject]@{ Name = $_.Name; Path = $_.FullName; SizeGB = $sizeGB }
    }
} | Sort-Object SizeGB -Descending | Select-Object -First $TopN | Format-Table -AutoSize

if ($isSystem) {
    Write-Output "`n--- System volume caches ---"
    $caches = @(
        @{ Name = 'NVIDIA DXCache'; Path = "$env:LOCALAPPDATA\NVIDIA\DXCache" },
        @{ Name = 'npm cache'; Path = "$env:LOCALAPPDATA\npm-cache" },
        @{ Name = 'pip cache'; Path = "$env:LOCALAPPDATA\pip\Cache" },
        @{ Name = 'TEMP'; Path = $env:TEMP },
        @{ Name = 'Cursor state.vscdb'; Path = "$env:APPDATA\Cursor\User\globalStorage\state.vscdb" },
        @{ Name = 'Ollama'; Path = "$env:USERPROFILE\.ollama" },
        @{ Name = 'Claude VM'; Path = "$env:APPDATA\Claude\vm_bundles" }
    )
    $cacheResults = foreach ($c in $caches) {
        if (Test-Path $c.Path) {
            $item = Get-Item $c.Path -Force -EA SilentlyContinue
            $gb = if ($item.PSIsContainer) { Get-DirSizeGB $c.Path } else { [math]::Round($item.Length / 1GB, 2) }
            if ($gb -ge $MinGB) { [PSCustomObject]@{ Name = $c.Name; Path = $c.Path; SizeGB = $gb } }
        }
    }
    $cacheResults | Sort-Object SizeGB -Descending | Format-Table -AutoSize
} else {
    Write-Output "`n--- Data volume targets ---"
    $names = @('$RECYCLE.BIN', 'Downloads', 'DeliveryOptimization', 'dev-cache\pip', 'conda_envs', 'huggingface', 'Steam', 'xwechat_files\Backup')
    $targetResults = foreach ($n in $names) {
        $t = Join-Path $root $n
        if (Test-Path $t) {
            $gb = Get-DirSizeGB $t
            if ($gb -ge $MinGB) { [PSCustomObject]@{ Name = (Split-Path $t -Leaf); Path = $t; SizeGB = $gb } }
        }
    }
    $targetResults | Sort-Object SizeGB -Descending | Format-Table -AutoSize
}
