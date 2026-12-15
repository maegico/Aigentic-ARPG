# AigenticARPG

Single-player ARPG demo in Unreal Engine 5.8.4 (C++). Windows only.

## Build and test

Run from the repo root in PowerShell. Close the Unreal Editor first: it locks the game DLL.

- Build: `.\Scripts\Build.ps1` (editor target, Win64 Development)
- Test: `.\Scripts\Test.ps1` (all `AigenticARPG.*` tests, headless), or `.\Scripts\Test.ps1 -Filter AigenticARPG.<Area> -Build`
- History: `.\Scripts\Show-History.ps1` opens a page of past build/test runs (D-020)

Both exit non-zero on failure and print the log path. The engine root comes from `UE_ROOT` (default `E:\Epic Games\UE_5.8`).
A change is done only when the build succeeds and the tests pass.

## Decisions

- Read `decisions/INDEX.md` first. Open only the decision files that relate to your task.
- Record new decisions as `decisions/D-NNN-*.md` with a row in `INDEX.md` (see `decisions/README.md`).
- Name automation tests `AigenticARPG.<Area>.<Name>` (D-019).

## Rules

- Keep changes scoped to the task. No unrelated refactors.
- Never force-push or rewrite pushed history.
- Don't edit binary assets (.uasset/.umap) from the command line.
- `ARPG_Blueprint.md` holds the design overview.
