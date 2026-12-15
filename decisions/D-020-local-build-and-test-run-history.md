# D-020: Record build/test runs locally and show them as a web page

- **Date:** 2026-12-14
- **Area:** Workflow
- **Status:** Accepted

**Why:** Sean wants to see when builds and tests ran and how they did, at no cost. Build.ps1 and Test.ps1 each append one JSON line per run (also failed runs) to `Saved/RunHistory/runs.jsonl`: time, type, pass/fail, duration, commit/branch/dirty, target or filter, test counts, failed test names, log path. `Scripts/Show-History.ps1` turns it into a self-contained `Saved/RunHistory/history.html` (no internet needed) and opens it.

**Scope:** Local to this PC and untracked (Saved/ is ignored). The shared record code is in `Scripts/Lib/RunHistory.ps1`.

**Alternatives considered:** GitHub Actions (can't build UE without a self-hosted runner); a CI server such as Jenkins (too heavy for one developer); committing the history (noisy diffs).
