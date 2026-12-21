param([string]$Configuration = "Debug", [string]$Platform = "x64")
$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$solutionDir = $repoRoot.TrimEnd("\") + "\"
function Invoke-MSBuild {
    param([string]$ProjectPath)
    $fullProjectPath = Join-Path $repoRoot $ProjectPath
    if (-not (Test-Path $fullProjectPath)) { throw "Project not found: $fullProjectPath" }
    Write-Host "Building $ProjectPath ($Configuration|$Platform)"
    & msbuild $fullProjectPath /m /nologo /verbosity:minimal "/p:Configuration=$Configuration" "/p:Platform=$Platform" "/p:SolutionDir=$solutionDir"
    if ($LASTEXITCODE -ne 0) { throw "MSBuild failed for $ProjectPath (exit code $LASTEXITCODE)" }
}
Invoke-MSBuild "Game\Game.vcxproj"
Invoke-MSBuild "UnitTest\UnitTest.vcxproj"
Write-Host "Build completed successfully."
