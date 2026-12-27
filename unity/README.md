# ETHERIA — Unity 6 migration

This folder contains the parallel Unity implementation. The original Godot project at the repository root is preserved and remains the reference implementation.

## Editor
Open this folder (`unity/`) with Unity Hub using a Unity 6 LTS editor. The exact editor patch is intentionally not pinned until the team confirms the installed Unity 6 LTS release.

## Current migration stage
Stage 0 — safe parallel project scaffold and migration architecture.

The first playable Unity milestone will include:
- Android portrait/landscape-safe bootstrap (initial target: landscape);
- third-person player movement and camera;
- touch controls plus keyboard/editor fallback;
- one small test area;
- no changes to the Godot project or its save data.

## Open
1. Install Unity Hub and a Unity 6 LTS Editor.
2. Add Android Build Support, Android SDK & NDK Tools, and OpenJDK in Unity Hub.
3. In Unity Hub choose **Add > Add project from disk** and select this `unity` folder.
4. Let Unity import the project, then open the scene created in the next migration milestone.

## Compatibility rule
Do not delete or move root-level Godot files. Unity code, assets, scenes, packages and settings belong only under `unity/`.

## Migration policy
The Godot implementation is the behavioral reference. Systems are ported incrementally from the approved design documents and existing game data; they are not replaced with placeholder redesigns. Combat formulas, race/class data, progression, item rules, quests, floors and save behavior must be compared against the Godot implementation before each system is considered migrated.
