# D-019: Build and test with Scripts/Build.ps1 and Scripts/Test.ps1

- **Date:** 2026-12-14
- **Area:** Workflow
- **Status:** Accepted

**Why:** Gives agents one fixed way to check a change (D-011). Build.ps1 wraps the engine's Build.bat. Test.ps1 runs automation tests headless with UnrealEditor-Cmd.exe and reads Saved/TestReports/index.json. Both exit non-zero on failure. The engine root comes from the `UE_ROOT` env var (default `E:\Epic Games\UE_5.8`).

**Test naming:** `AigenticARPG.<Area>.<Name>` (for example `AigenticARPG.Combat.DamageFormula`), so `-Filter AigenticARPG.<Area>` runs one area. Tests live in `Source/AigenticARPG/Tests/` behind `WITH_DEV_AUTOMATION_TESTS`.

**Known limit:** The editor must be closed while building, since it locks the game DLL.

**Alternatives considered:** RunUAT BuildCookRun/Gauntlet (heavier than needed now); building through Visual Studio (needs a person).
