#!/usr/bin/env pwsh
# List local fixed/removable volumes with free space. Usage: list-volumes.ps1
param(
    [switch]$Json
)

function Get-VolumeRole([string]$Letter, [string]$UserProfile) {
    $userLetter = (Split-Path $UserProfile -Qualifier).TrimEnd(':').ToUpper()
    if ($Letter.ToUpper() -eq $userLetter) { return 'system' }
    return 'data'
}

$volumes = Get-Volume -EA SilentlyContinue |
    Where-Object { $_.DriveLetter -and $_.DriveType -in @('Fixed', 'Removable') -and $_.Size -gt 0 } |
    ForEach-Object {
        $letter = $_.DriveLetter
        $root = "${letter}:\"
        [PSCustomObject]@{
            id       = "${letter}:"
            mount    = $root
            label    = $_.FileSystemLabel
            total_gb = [math]::Round($_.Size / 1GB, 2)
            free_gb  = [math]::Round($_.SizeRemaining / 1GB, 2)
            used_pct = [math]::Round(100 * ($_.Size - $_.SizeRemaining) / $_.Size, 1)
            role     = Get-VolumeRole $letter $env:USERPROFILE
            platform = 'windows'
        }
    } | Sort-Object @{Expression={if($_.role -eq 'system'){0}else{1}}}, id

if ($Json) {
    $volumes | ConvertTo-Json -Depth 3
} else {
    $volumes | Format-Table id, label, total_gb, free_gb, used_pct, role, mount -AutoSize
}
