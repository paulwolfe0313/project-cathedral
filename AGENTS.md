# Project Cathedral

Build an original, premium 2D dark fantasy action RPG in Godot 4.8 Stable, GDScript and GL Compatibility. Preserve the cathedral's gothic pixel art, deliberate combat, meaningful build choices and freedom to explore horizontally and vertically. Let players leave hard encounters and return stronger. Create original characters, artwork, music, writing and layouts.

## Start with evidence

- Read [current status](docs/PROJECT_STATUS.md), inspect Git status including untracked work, then inspect the affected scenes, scripts and tests. A local asset can be essential even if absent from HEAD.
- Before major work, read the [design brief](docs/GAME_DESIGN_DOCUMENT.md), [architecture](docs/TECHNICAL_ARCHITECTURE.md), [roadmap](docs/DEVELOPMENT_ROADMAP.md) and applicable system guide. The brief links the world, combat, boss, progression, skill, equipment and art documents.
- Treat named designs, example numbers and milestones as proposals until adopted. Follow the user's current scope. Documentation work does not imply permission to start implementing the plan.

## Working conventions

- Keep reusable scenes in `scenes/`, player behavior in `scripts/player/`, other gameplay under `scripts/`, HUD in `ui/`, isolated previews in `scenes/tests/` and regression suites in `tests/`. Preserve the current startup scene, controls, renderer and prototype unless the task calls for changing them.
- Use UTF-8, snake_case files, functions, variables, signals and action names, PascalCase nodes and classes, UPPER_SNAKE_CASE constants, and tab-indented GDScript. Prefer typed boundaries, small scenes and explicit dependencies. Keep physics and damage authoritative over presentation. Use stable authored IDs for persistent facts. Introduce abstractions when actual reuse warrants them.
- Author layered Aseprite masters under `art_source/`. Retain its empty `.gdignore` and source visibility to Git. Export the saved master through [export_art.ps1](tools/export_art.ps1) to matching `assets/` paths. Use [the art guide](docs/ART_DIRECTION.md) for tags, anchors, untrimmed sheets, nearest filtering, lossless imports and previews. Keep `tools/aseprite/` generators separate from re-export. Never regenerate over edited masters.
- Profile frame time, memory, active rooms and transition hitches on representative hardware. Cull inactive work before adding pools or background loading complexity.

## Validate and hand off

- For implementation, follow the [validation procedure](docs/TECHNICAL_ARCHITECTURE.md#validation-procedure). Run relevant suites, add regression coverage, inspect errors and test visible changes at native scale. Distinguish simulated inputs from physical devices. On documentation-only tasks, check links and diffs without importing, exporting or launching the engine.
- Preserve user changes and untracked files. Keep related sources, import metadata and UIDs together. Exclude `.godot/` caches. Avoid destructive Git operations. Do not stage, commit, push or change Git settings unless requested.
- Update status and affected design documents as systems evolve. Record accepted decisions separately from proposals, remaining risks, tests actually run and any blocked checks.
