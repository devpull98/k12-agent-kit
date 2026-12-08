#!/usr/bin/env bash
# Run all governance checks. Use in CI and pre-merge.
# Usage: ./scripts/governance-check.sh [git-base-ref]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Project đang đứng, không phải thư mục script (script có thể chạy từ plugin).
ROOT="${WORK_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd))}"
cd "$ROOT"

BASE="${1:-}"
echo "Project: $ROOT"
FAIL=0

run() {
  local name="$1"
  shift
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "▶ $name"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  if "$@"; then
    echo "✓ $name passed"
  else
    echo "✗ $name failed"
    FAIL=1
  fi
}

# Toàn vẹn của kit — project chỉ copy scripts/ thì không có skills/.
if [[ -d "$SCRIPT_DIR/../skills" ]]; then run "Skill graph" bash "$SCRIPT_DIR/validate-skill-graph.sh"; fi
run "Stack rules" bash "$SCRIPT_DIR/validate-stack.sh"
run "Branch flow" bash "$SCRIPT_DIR/validate-branch-flow.sh"
run "Work items" bash "$SCRIPT_DIR/validate-work-items.sh" ${BASE:+"$BASE"}
run "Spec clarity" bash "$SCRIPT_DIR/validate-spec-clarity.sh"
run "SDD gate" bash "$SCRIPT_DIR/validate-sdd-gate.sh" ${BASE:+"$BASE"}
if ! grep -qE '^static_checks:' project-context.yaml 2>/dev/null; then
  echo ""; echo "⚠ Static checks: CHƯA CẤU HÌNH — không có lint/type nào được kiểm (rules/_global/static-analysis.mdc)"
else
  run "Static checks" bash "$SCRIPT_DIR/validate-static.sh" ${BASE:+"$BASE"}
fi
run "Context state / ship gate" bash "$SCRIPT_DIR/validate-context-state.sh"

echo ""
if [[ $FAIL -eq 0 ]]; then
  echo "✓ All governance checks passed"
  exit 0
else
  echo "✗ Governance checks failed — see above"
  exit 1
fi
