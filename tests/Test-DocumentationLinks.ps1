#Requires -Version 5.1
# Check local Markdown file links in README only; no network or deployment.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$readme = [IO.File]::ReadAllText((Join-Path $root 'README.md'))
$links = [regex]::Matches($readme, '\[[^\]\r\n]+\]\((docs/[^)\r\n]+\.md)\)')
if ($links.Count -eq 0) { throw 'No local documentation links found.' }
$paths = @($links | ForEach-Object { $_.Groups[1].Value })
foreach ($path in $paths) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $path) -PathType Leaf)) { throw "Broken README link: $path" }
    Write-Host "PASS: $path"
}
if ('docs/MAINTENANCE_CHECKLIST_zh-TW.md' -notin $paths) { throw 'Missing maintenance checklist index.' }
Write-Host "README_DOCUMENTATION_LINKS_PASS=$($paths.Count)"
