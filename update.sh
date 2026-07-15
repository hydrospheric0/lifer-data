#!/usr/bin/env bash
# Regenerate the lifer-needs snapshot from the current life list and republish.
# Runs the PyLifer pipeline, exports JSON into ./data, commits & pushes on change.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

PYLIFER="/media/hydrospheric/DATA/CODE/github/hydrospheric0/PRODUCTION/eBirdST/repos/PyLifer"
PY="$PYLIFER/.venv/bin/python"
OUT="$(pwd)/data"

echo "[1/3] rebuild seen-sets from MyEBirdData.csv"
( cd "$PYLIFER" && "$PY" build_seen_sets.py )

echo "[2/3] recompute lifer needs (eBird API only for uncached regions)"
( cd "$PYLIFER" && "$PY" build_lifer_needs.py )

echo "[3/3] export JSON -> $OUT"
( cd "$PYLIFER" && "$PY" export_lifers_data.py --out "$OUT" )

git add data
if git diff --cached --quiet; then
  echo "No changes to publish."
else
  git commit -q -m "snapshot: $(date -u +%FT%TZ)"
  git push
  echo "Published."
fi
