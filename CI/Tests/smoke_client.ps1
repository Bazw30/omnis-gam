$ErrorActionPreference = "Stop"
$root = $env:GITHUB_WORKSPACE
$packageRoot = if ($env:OMNIS_CLIENT_PACKAGE_ROOT) { $env:OMNIS_CLIENT_PACKAGE_ROOT } else { Join-Path $root "Build/Omnis/Windows" }
$exe = Get-ChildItem -Path $packageRoot -Filter "Omnis.exe" -File -Recurse | Select-Object -First 1
if ($null -eq $exe) { throw "Packaged Omnis.exe was not found." }
$log = Join-Path $exe.DirectoryName "omnis-client-smoke.log"
if (Test-Path $log) { Remove-Item -LiteralPath $log -Force }
$process = Start-Process -FilePath $exe.FullName -ArgumentList @("-game","-nullrhi","-unattended","-log","-port=17778","-AbsLog=`"$log`"") -WorkingDirectory $exe.DirectoryName -PassThru
try {
    $ready = $false
    for ($i=0; $i -lt 60; $i++) {
        Start-Sleep -Seconds 1
        if (Test-Path $log) {
            $content = Get-Content -LiteralPath $log -Raw
            if ($content -match "Running engine for game|Browse.*Omnis_OpenWorld|World Partition") { $ready = $true; break }
        }
        if ($process.HasExited) { throw "Client exited before runtime readiness (exit $($process.ExitCode)). Log: $log" }
    }
    if (!$ready) { throw "Client did not reach runtime readiness within 60 seconds. Log: $log" }
    "OMNIS packaged client startup passed: $($exe.FullName)"
} finally {
    if (!$process.HasExited) { Stop-Process -Id $process.Id -Force }
}
