#!/usr/bin/env pwsh
# Deprecated wrapper — use scan-volume.ps1
param([Parameter(Mandatory=$true)][string]$DriveLetter)
& "$PSScriptRoot/scan-volume.ps1" -Mount $DriveLetter @args
