<#
.SYNOPSIS
    Builds the AigenticARPG project from the command line with the engine's Build.bat.
.DESCRIPTION
    Engine root comes from the UE_ROOT environment variable (default E:\Epic Games\UE_5.8).
    Full output goes to Saved\Logs\Build-<timestamp>.log. Exits non-zero on failure.
.EXAMPLE
    .\Scripts\Build.ps1
    .\Scripts\Build.ps1 -Target AigenticARPG -Config Shipping
#>
[CmdletBinding()]
param(
    [string]$Target = "AigenticARPGEditor",
    [string]$Config = "Development",
    [string]$Platform = "Win64"
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$Project  = Join-Path $RepoRoot "AigenticARPG.uproject"
$UERoot   = if ($env:UE_ROOT) { $env:UE_ROOT } else { "E:\Epic Games\UE_5.8" }
$BuildBat = Join-Path $UERoot "Engine\Build\BatchFiles\Build.bat"

if (-not (Test-Path $BuildBat)) {
    Write-Host "ERROR: Build.bat not found at $BuildBat. Set UE_ROOT to the engine folder." -ForegroundColor Red
    exit 2
}

# An open editor locks the project's DLLs, so the link step would fail. Say so up front.
$openEditors = Get-Process -Name "UnrealEditor" -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowTitle -like "AigenticARPG*" }
if ($openEditors -and $Target -like "*Editor") {
    Write-Host "ERROR: the Unreal Editor has AigenticARPG open (PID $($openEditors.Id -join ', ')). Close it, then build again." -ForegroundColor Red
    exit 3
}

$LogDir = Join-Path $RepoRoot "Saved\Logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$LogFile = Join-Path $LogDir ("Build-{0}.log" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

Write-Host "Building $Target $Platform $Config ..."
$sw = [Diagnostics.Stopwatch]::StartNew()

& $BuildBat $Target $Platform $Config "-Project=$Project" -WaitMutex -NoHotReloadFromIDE *>&1 |
    Tee-Object -FilePath $LogFile | Out-Null
$code = $LASTEXITCODE
$sw.Stop()

# Show compiler errors and warnings so the caller doesn't have to open the log.
$issues = Select-String -Path $LogFile -Pattern ": (fatal )?error |: warning " | Select-Object -First 40
if ($issues) {
    Write-Host "--- Errors / warnings ---"
    $issues | ForEach-Object { Write-Host $_.Line }
}

$secs = [int]$sw.Elapsed.TotalSeconds
if ($code -eq 0) {
    Write-Host "BUILD SUCCEEDED ($Target $Platform $Config, ${secs}s)" -ForegroundColor Green
} else {
    Write-Host "BUILD FAILED with exit code $code ($Target $Platform $Config, ${secs}s)" -ForegroundColor Red
}
Write-Host "Log: $LogFile"
exit $code
