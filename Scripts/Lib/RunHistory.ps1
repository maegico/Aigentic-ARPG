# Shared helper for Build.ps1 and Test.ps1: appends one JSON line per run to
# Saved\RunHistory\runs.jsonl (untracked). Show-History.ps1 turns that file into a page.

function Get-GitState {
    param([string]$RepoRoot)
    $state = [ordered]@{ commit = ""; branch = ""; dirty = $false }
    try {
        $state.commit = (git -C $RepoRoot rev-parse --short HEAD 2>$null) -join ""
        $state.branch = (git -C $RepoRoot rev-parse --abbrev-ref HEAD 2>$null) -join ""
        $state.dirty  = [bool]((git -C $RepoRoot status --porcelain 2>$null) -join "")
    } catch { }
    return $state
}

function Add-RunRecord {
    param(
        [Parameter(Mandatory)][string]$RepoRoot,
        [Parameter(Mandatory)][ValidateSet("build", "test")][string]$Type,
        [Parameter(Mandatory)][bool]$Passed,
        [Parameter(Mandatory)][DateTime]$Started,
        [double]$DurationSeconds = 0,
        [hashtable]$Details = @{},
        [string]$Note = "",
        [string]$LogPath = "",
        [string]$ReportPath = ""
    )
    $git = Get-GitState -RepoRoot $RepoRoot
    $record = [ordered]@{
        timestamp = $Started.ToString("yyyy-MM-ddTHH:mm:sszzz")
        type      = $Type
        result    = if ($Passed) { "pass" } else { "fail" }
        duration  = [math]::Round($DurationSeconds, 1)
        commit    = $git.commit
        branch    = $git.branch
        dirty     = $git.dirty
        details   = $Details
        note      = $Note
        log       = $LogPath
        report    = $ReportPath
    }
    $dir = Join-Path $RepoRoot "Saved\RunHistory"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $line = ($record | ConvertTo-Json -Compress -Depth 6) + "`n"
    # UTF-8 without BOM so every line parses as plain JSON.
    [IO.File]::AppendAllText((Join-Path $dir "runs.jsonl"), $line, (New-Object Text.UTF8Encoding($false)))
}
