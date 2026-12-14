# D-018: Project is named AigenticARPG and lives in the repo root

- **Date:** 2026-12-14
- **Area:** Technical
- **Status:** Accepted

**Why:** One C++ project at the repo root keeps build paths simple for command-line builds (D-011). It was copied from the engine's TP_Blank C++ template, so the layout matches what the editor would create.

**Layout:** `AigenticARPG.uproject` (EngineAssociation 5.8), `Source/AigenticARPG/` (primary game module), `Source/AigenticARPG.Target.cs` and `Source/AigenticARPGEditor.Target.cs`, `Config/`, `Content/`. Generated folders (Binaries, Intermediate, Saved, DerivedDataCache) and solution files (.sln, .slnx) are ignored.

**Engine:** `E:\Epic Games\UE_5.8` (launcher install, 5.8.4). Editor build: `Engine\Build\BatchFiles\Build.bat AigenticARPGEditor Win64 Development -Project=<repo>\AigenticARPG.uproject`.

**Alternatives considered:** Creating the project through the editor's New Project wizard (needs a person at the editor); putting the project in a subfolder.
