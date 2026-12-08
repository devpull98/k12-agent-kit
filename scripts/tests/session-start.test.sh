#!/usr/bin/env bash
# Self-test hooks/session-start: output đủ nhỏ để không bị cắt, mức autonomy đúng thứ tự ưu tiên.
# Usage: bash scripts/tests/session-start.test.sh
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export CLAUDE_PLUGIN_ROOT="$KIT" CLAUDE_PROJECT_DIR="$TMP"
unset KIT_AUTONOMY
FAILS=0
expect() { # expect <mức> <mô tả> — dùng KIT_AUTONOMY hiện tại
  local out; out=$(bash "$KIT/hooks/session-start") || true
  [[ "$out" == *"Autonomy: $1 "* ]] || { echo "✗ $2: thiếu 'Autonomy: $1'"; FAILS=$((FAILS+1)); }
  (( $(printf '%s' "$out" | wc -c) < 9000 )) || { echo "✗ $2: output ≥ 9000 byte"; FAILS=$((FAILS+1)); }
  [[ "$out" == *"Chi tiết kit"* ]] || { echo "✗ $2: output thiếu phần cuối"; FAILS=$((FAILS+1)); }
}

expect guided "project chưa có config"
echo 'stack: nodejs' > "$TMP/project-context.yaml";  expect guided "config cũ không có autonomy"
echo 'autonomy: auto  # x' >> "$TMP/project-context.yaml"; expect auto "project bật auto"
export KIT_AUTONOMY=guided; expect guided "env ghi đè project"
export KIT_AUTONOMY=bậy;    expect guided "giá trị lạ → guided"
export KIT_AUTONOMY=auto;   rm "$TMP/project-context.yaml"; expect auto "env bật auto"

(( FAILS == 0 )) && echo "PASS: session-start" || exit 1
