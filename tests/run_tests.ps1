# Builds the test natively (--release) and runs it. Needs daomai and the
# tigr-asn1 and tigr-sha256 checkouts beside this repository.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tests/run_tests.ps1 [-Daomai path\to\daomai.exe]
param([string]$Daomai = 'daomai')
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$parent = Split-Path $root -Parent
$exe = Join-Path ([IO.Path]::GetTempPath()) "test_rsa-$PID.exe"
& $Daomai build tests/test_rsa.tg --path . --path (Join-Path $parent 'tigr-asn1') --path (Join-Path $parent 'tigr-sha256') --release -o $exe
if ($LASTEXITCODE -ne 0) { Write-Host 'BUILD FAILED'; exit 1 }
& $exe
$code = $LASTEXITCODE
Remove-Item $exe -ErrorAction SilentlyContinue
if ($code -ne 0) { Write-Host 'FAILED'; exit 1 }
Write-Host 'ALL TESTS PASSED'
