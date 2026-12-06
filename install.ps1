# RedOps Copilot - Skills installer (Windows / PowerShell)
# Copies the RedOps skills into your personal Claude Code skills directory.

$ErrorActionPreference = "Stop"
$src  = Join-Path $PSScriptRoot "skills"
$dest = Join-Path $env:USERPROFILE ".claude\skills"

Write-Host "RedOps Copilot - installing skills..." -ForegroundColor Cyan

if (-not (Test-Path $src)) {
    Write-Host "ERROR: skills folder not found next to this script." -ForegroundColor Red
    exit 1
}

New-Item -ItemType Directory -Force -Path $dest | Out-Null

Get-ChildItem -Path $src -Directory | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination $dest -Recurse -Force
    Write-Host ("  installed " + $_.Name) -ForegroundColor Green
}

Write-Host ""
Write-Host "Done. Skills are in: $dest" -ForegroundColor Cyan
Write-Host "Start Claude Code and they will be auto-discovered (or run /redteam-01-recon)." -ForegroundColor Gray
Write-Host "For the methodology RAG, see mcp\README.md" -ForegroundColor Gray
