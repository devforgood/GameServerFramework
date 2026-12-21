param([string]$ReportDirectory = "test-results")
$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$reportRoot = Join-Path $repoRoot $ReportDirectory
New-Item -ItemType Directory -Force -Path $reportRoot | Out-Null
$testExe = Get-ChildItem -Path $repoRoot -Filter "UnitTest.exe" -File -Recurse | Where-Object { $_.FullName -match "[\\/]x64[\\/]Debug[\\/]UnitTest\.exe$" } | Select-Object -First 1
if (-not $testExe) { $testExe = Get-ChildItem -Path $repoRoot -Filter "UnitTest.exe" -File -Recurse | Select-Object -First 1 }
if (-not $testExe) { throw "UnitTest.exe was not produced by the build." }
$reportPath = Join-Path $reportRoot "unit-tests.xml"
Write-Host "Running unit tests: $($testExe.FullName)"
Push-Location $repoRoot
try { & $testExe.FullName "--gtest_output=xml:$reportPath"; $testExitCode = $LASTEXITCODE } finally { Pop-Location }
if ($testExitCode -ne 0) { throw "Unit tests failed (exit code $testExitCode)." }
if (-not (Test-Path $reportPath)) { Write-Warning "Google Test XML report was not created." }
Write-Host "Unit tests passed."
