<#
.SYNOPSIS
    Runs AigenticARPG automation tests headless and summarizes the results.
.DESCRIPTION
    Runs UnrealEditor-Cmd.exe with no rendering, sound or splash screen, then reads the
    JSON report from Saved\TestReports\index.json. Exits non-zero if any test fails,
    if no tests ran, or if the report is missing.
.EXAMPLE
    .\Scripts\Test.ps1
    .\Scripts\Test.ps1 -Filter AigenticARPG.Combat -Build
#>
[CmdletBinding()]
param(
    [string]$Filter = "AigenticARPG",
    [switch]$Build
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$Project  = Join-Path $RepoRoot "AigenticARPG.uproject"
$UERoot   = if ($env:UE_ROOT) { $env:UE_ROOT } else { "E:\Epic Games\UE_5.8" }
$Editor   = Join-Path $UERoot "Engine\Binaries\Win64\UnrealEditor-Cmd.exe"

if ($Build) {
    & (Join-Path $PSScriptRoot "Build.ps1")
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

if (-not (Test-Path $Editor)) {
    Write-Host "ERROR: UnrealEditor-Cmd.exe not found at $Editor. Set UE_ROOT to the engine folder." -ForegroundColor Red
    exit 2
}

$ReportDir = Join-Path $RepoRoot "Saved\TestReports"
$LogDir    = Join-Path $RepoRoot "Saved\Logs"
if (Test-Path $ReportDir) { Remove-Item -Recurse -Force $ReportDir }
New-Item -ItemType Directory -Force -Path $ReportDir, $LogDir | Out-Null
$LogFile = Join-Path $LogDir ("Test-{0}.log" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

Write-Host "Running automation tests matching '$Filter' ..."
$sw = [Diagnostics.Stopwatch]::StartNew()

$editorArgs = @(
    "`"$Project`"",
    "-ExecCmds=`"Automation RunTests $Filter`"",
    "-TestExit=`"Automation Test Queue Empty`"",
    "-ReportExportPath=`"$ReportDir`"",
    "-unattended", "-nullrhi", "-nosplash", "-nosound", "-nopause", "-NoP4",
    "-stdout", "-FullStdOutLogOutput"
)
$proc = Start-Process -FilePath $Editor -ArgumentList $editorArgs -NoNewWindow -Wait -PassThru `
    -RedirectStandardOutput $LogFile -RedirectStandardError "$LogFile.err"
$sw.Stop()
$secs = [int]$sw.Elapsed.TotalSeconds

$Index = Join-Path $ReportDir "index.json"
if (-not (Test-Path $Index)) {
    Write-Host "TESTS FAILED: no report at $Index. Either no tests matched '$Filter' or the run crashed; see the log. (editor exit code $($proc.ExitCode), ${secs}s)" -ForegroundColor Red
    Write-Host "Log: $LogFile"
    exit 1
}

# The report may carry a byte-order mark; read it as UTF-8 and let ConvertFrom-Json handle it.
$report = (Get-Content -Raw -Encoding UTF8 $Index).TrimStart([char]0xFEFF) | ConvertFrom-Json
$tests  = @($report.tests)
$passed = @($tests | Where-Object { $_.state -eq "Success" })
$failed = @($tests | Where-Object { $_.state -eq "Fail" })
$other  = @($tests | Where-Object { $_.state -ne "Success" -and $_.state -ne "Fail" })

Write-Host ("Tests: {0} run, {1} passed, {2} failed, {3} not run ({4}s)" -f `
    $tests.Count, $passed.Count, $failed.Count, $other.Count, $secs)

foreach ($t in $failed) {
    Write-Host "FAIL: $($t.fullTestPath)" -ForegroundColor Red
    foreach ($e in @($t.entries)) {
        if ($e.event.type -eq "Error") { Write-Host "    $($e.event.message)" }
    }
}

Write-Host "Report: $Index"
Write-Host "Log: $LogFile"

if ($tests.Count -eq 0) {
    Write-Host "TESTS FAILED: no tests matched '$Filter'" -ForegroundColor Red
    exit 1
}
if ($failed.Count -gt 0 -or $other.Count -gt 0) {
    Write-Host "TESTS FAILED" -ForegroundColor Red
    exit 1
}
Write-Host "TESTS PASSED" -ForegroundColor Green
exit 0
