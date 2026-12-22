#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-}"
if [[ -z "$GODOT_BIN" ]]; then
  for candidate in \
    "$ROOT/.cache/godot-4.8/drive-distribution/Godot_v4.8-stable_linux.x86_64" \
    "$ROOT/.cache/godot-4.8/Godot_v4.8-stable_linux.x86_64"; do
    if [[ -x "$candidate" ]]; then
      GODOT_BIN="$candidate"
      break
    fi
  done
fi
if [[ -z "$GODOT_BIN" ]]; then
  GODOT_BIN="$(command -v godot || command -v godot4 || true)"
fi
if [[ -z "$GODOT_BIN" || ! -x "$GODOT_BIN" ]]; then
  echo "Godot 4.8 executable not found. Set GODOT_BIN to its path." >&2
  exit 2
fi
if ! command -v node >/dev/null 2>&1; then
  echo "Node.js is required for the repository JavaScript tests." >&2
  exit 2
fi

export XDG_DATA_HOME="${XDG_DATA_HOME:-${TMPDIR:-/tmp}/godot-whaleboat-qa}"
mkdir -p "$XDG_DATA_HOME"
cd "$ROOT"

checks=(
  godot-whaleboat-ai-timing-smoke.gd
  godot-whaleboat-graybox-smoke.gd
  godot-whaleboat-hunt-flow-smoke.gd
  godot-whaleboat-art-preview-smoke.gd
  godot-whaleboat-outcome-smoke.gd
  godot-whaleboat-route-integration-smoke.gd
  godot-whaleboat-svga-2d-prototype-smoke.gd
  godot-whaleboat-staging-redesign-smoke.gd
  godot-whaleboat-1000-cases.gd
)
for test_script in "${checks[@]}"; do
  echo "== Godot: $test_script =="
  "$GODOT_BIN" --headless --path "$ROOT" --script "res://tests/$test_script"
done

echo "== Node: browser playtest syntax =="
node --check tools/whaleboat-art-viewer/src/playtest.js
node --check tools/whaleboat-art-viewer/svga-2d-preview.js
node --check tools/whaleboat-art-viewer/staging-redesign-preview.js
node --check tools/whaleboat-art-viewer/staging-geometry-plan-preview.js
node --check tools/whaleboat-art-viewer/svga2d-preview.vite.config.js

echo "== Node: tests/*.test.js =="
node --test tests/*.test.js

echo "== Git: diff check =="
git diff --check

echo "Whaleboat QA suite passed."
