$ErrorActionPreference = "Stop"
$root = $env:GITHUB_WORKSPACE
$packageRoot = if ($env:OMNIS_SERVER_PACKAGE_ROOT) { $env:OMNIS_SERVER_PACKAGE_ROOT } else { Join-Path $root "Build/OmnisServer/Windows" }
$exe = Get-ChildItem -Path $packageRoot -Filter "OmnisServer.exe" -File -Recurse | Select-Object -First 1
if ($null -eq $exe) { throw "Packaged OmnisServer.exe was not found." }
$log = Join-Path $exe.DirectoryName "omnis-server-smoke.log"
if (Test-Path $log) { Remove-Item -LiteralPath $log -Force }
$process = Start-Process -FilePath $exe.FullName -ArgumentList @("-server","-log","-unattended","-nullrhi","-port=17777","-AbsLog=`"$log`"") -WorkingDirectory $exe.DirectoryName -PassThru
try {
    $ready = $false
    for ($i=0; $i -lt 45; $i++) {
        Start-Sleep -Seconds 1
        if (Test-Path $log) {
            $content = Get-Content -LiteralPath $log -Raw
            if ($content -match "GameNetDriver|LogNetVersion|NetDriver") { $ready = $true; break }
        }
        if ($process.HasExited) { throw "Dedicated server exited before network readiness (exit $($process.ExitCode)). Log: $log" }
    }
    if (!$ready) { throw "Dedicated server did not initialize its network driver within 45 seconds. Log: $log" }
    "OMNIS packaged dedicated server startup passed: $($exe.FullName)"
} finally {
    if (!$process.HasExited) { Stop-Process -Id $process.Id -Force }
}
