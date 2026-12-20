# Godot engine decision and verification record

**Project:** Moby-Dick adventure, including the separate whaleboat gameplay slice.
**Decision:** use Godot 4.8 stable for Godot-project development in this repository.
**Recorded:** 2026-12-19 (UTC).

This is the validated engine choice for this project, not a request to migrate the browser adventure or to use Beacon9. The Godot project is rooted at `project.godot`; its current entry scene is `godot/main.tscn`.

## Verification

- Engine reported: `4.8.stable.official.6b1d9928d`.
- The locally sourced Linux x86_64 distribution's SHA-256 was checked against its supplied checksum, and the archive contents and manifest hashes were verified.
- Headless editor import completed successfully after fixing Godot 4.8 parser/API compatibility in `godot/main.gd`.
- Headless startup/runtime smoke completed without `SCRIPT ERROR`, `ERROR:` or `WARNING:` entries.
- `tests/godot-runtime-smoke.gd` passed: boot, movement, inn interaction, progress flags, scene transitions, and masked water.
- `tests/godot-whaleboat-route-integration-smoke.gd` passed: canonical first-sighting handoff, isolated 3D hunt, outcome return to the saved deck checkpoint, preserved route flags, and retry.
- `node --test tests/*.test.js` passed all 11 tests on the original recorded validation run; the later whaleboat-layout contract suite adds 3 more subtests (14 passing in total on 2026-12-19).
- These checks do **not** constitute a visual/manual playtest, and they do not support performance guarantees.

## Repeat the focused runtime smoke test

With Godot 4.8 available on Linux, run it using a separate user-data directory so test saves do not touch the normal save:

```bash
mkdir -p /tmp/godot-moby-smoke
XDG_DATA_HOME=/tmp/godot-moby-smoke godot --headless --path . --script res://tests/godot-runtime-smoke.gd
```

The verified engine distribution used during the original check is local-only under `.cache/godot-4.8/drive-distribution/`; the source archive is under the ignored `google_drive/` directory. Neither engine binaries nor the archive belong in Git. On another machine, install/use Godot 4.8 stable and rerun the smoke test.

## Continuity rule

Treat this as the standing engine baseline for future Moby-Dick Godot work unless the user explicitly changes it. Record any engine-version change and rerun import, runtime, and project tests before continuing gameplay work.
