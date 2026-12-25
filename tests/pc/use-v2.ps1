# Drip PC test: switch this PowerShell window to app list v2.
# Usage (in PowerShell):  . $env:USERPROFILE\drip-test\use-v2.ps1
# Only this window is affected; nothing outside drip-test is touched.
$t = Join-Path $env:USERPROFILE "drip-test"
$env:DRIP_HOME = Join-Path $t "home"
$env:DRIP_BIN = Join-Path $t "bin"
$env:DRIP_INDEX_URL = "file://C:/Users/Keygan/drip-test/v2/index.json"
if (-not (($env:PATH -split ';') -contains $env:DRIP_BIN)) { $env:PATH = "$t;$env:DRIP_BIN;$env:PATH" }
Write-Host "Drip test mode: app list v2 (newer btree). Try: drip search"
