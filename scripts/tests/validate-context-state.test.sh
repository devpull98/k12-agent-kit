#!/usr/bin/env bash
# Regression test cho Design Freeze gate.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/validate-context-state.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"
mkdir -p docs/work/ITEM

make_ctx() {
  local phase="$1" freeze="$2" artifact="$3"
  cat > docs/work/ITEM/_context.md <<EOF
---
phase: $phase
track: standard
dev_selftest: pass
qc_status: pass
design_freeze: $freeze
freeze_artifact: "$artifact"
---
EOF
}

expect() {
  local want="$1"; shift
  local got=0
  bash "$SRC" docs/work/ITEM/_context.md >/dev/null 2>&1 || got=$?
  [[ "$got" == "$want" ]]
}

make_ctx qc false freeze.md
expect 1

touch docs/work/ITEM/freeze.md
make_ctx qc true freeze.md
expect 0

make_ctx ship false freeze.md
expect 1

echo "validate-context-state design-freeze test: pass"
