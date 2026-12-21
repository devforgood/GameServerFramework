param([int]$Port = 29190, [int]$StartupTimeoutSeconds = 25)
$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$reportRoot = Join-Path $repoRoot "test-results"
New-Item -ItemType Directory -Force -Path $reportRoot | Out-Null
$gameExe = Get-ChildItem -Path $repoRoot -Filter "Game.exe" -File -Recurse | Where-Object { $_.FullName -match "[\\/]x64[\\/]Debug[\\/]Game\.exe$" } | Select-Object -First 1
if (-not $gameExe) { $gameExe = Get-ChildItem -Path $repoRoot -Filter "Game.exe" -File -Recurse | Select-Object -First 1 }
if (-not $gameExe) { throw "Game.exe was not produced by the build." }
$stdoutPath = Join-Path $reportRoot "server.stdout.log"
$stderrPath = Join-Path $reportRoot "server.stderr.log"
$server = Start-Process -FilePath $gameExe.FullName -ArgumentList @("$Port") -WorkingDirectory $repoRoot -PassThru -NoNewWindow -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath
$listenerReady = $false
$deadline = (Get-Date).AddSeconds($StartupTimeoutSeconds)
try {
    while ((Get-Date) -lt $deadline) {
        $server.Refresh()
        if ($server.HasExited) { throw "Game server exited during startup (exit code $($server.ExitCode))." }
        $client = [System.Net.Sockets.TcpClient]::new()
        try { $connectTask = $client.ConnectAsync("127.0.0.1", $Port); if ($connectTask.Wait(1000) -and $client.Connected) { $listenerReady = $true; break } }
        catch { }
        finally { $client.Dispose() }
        Start-Sleep -Milliseconds 300
    }
    if (-not $listenerReady) { throw "Game server did not listen on 127.0.0.1:$Port within $StartupTimeoutSeconds seconds." }
    Write-Host "Server startup smoke test passed: TCP $Port is accepting connections."
} finally {
    $server.Refresh()
    if (-not $server.HasExited) { Stop-Process -Id $server.Id -Force; $server.WaitForExit() }
}
