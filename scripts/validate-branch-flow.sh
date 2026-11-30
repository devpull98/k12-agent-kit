#!/usr/bin/env bash
# Branch flow gate (rules/_global/git-safety.mdc):
#   1. FAIL nếu nhánh hiện tại chứa commit riêng của nhánh tích hợp (test) — tức tạo từ test
#      hoặc đã merge/pull test vào. Code nháp sẽ theo nhánh đó lên master.
#   2. WARN nếu test thiếu commit của master (quên back-merge). BRANCH_FLOW_STRICT=1 → FAIL.
# Usage: ./scripts/validate-branch-flow.sh
# CI: checkout với fetch-depth: 0. Trên GitHub Actions tự đọc GITHUB_HEAD_REF/GITHUB_BASE_REF.
# Exit 0 = OK/skip; Exit 1 = vi phạm.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "=== Branch Flow ==="

cfg() { # đọc `key: value` trong project-context.yaml (block git:), fallback default
  local v=""
  [[ -f project-context.yaml ]] && v=$(grep -E "^[[:space:]]+$1:" project-context.yaml | head -1 | sed -E "s/^[^:]+:[[:space:]]*//; s/[[:space:]]*#.*//; s/[\"']//g" | tr -d '\r')
  echo "${v:-$2}"
}
PROD=$(cfg production_branch master)
INT=$(cfg integration_branch test)
REMOTE="${BRANCH_FLOW_REMOTE:-origin}"

ref() { # ưu tiên remote ref, fallback local
  if git rev-parse -q --verify "$REMOTE/$1^{commit}" >/dev/null 2>&1; then echo "$REMOTE/$1"
  elif git rev-parse -q --verify "$1^{commit}" >/dev/null 2>&1; then echo "$1"; fi
}
PROD_REF=$(ref "$PROD")
INT_REF=$(ref "$INT")
if [[ -z "$PROD_REF" || -z "$INT_REF" ]]; then
  echo "  SKIP: thiếu nhánh '$PROD' hoặc '$INT' (git fetch $REMOTE?) — repo chưa dùng branch flow"
  exit 0
fi

BRANCH="${GITHUB_HEAD_REF:-$(git symbolic-ref --short -q HEAD || echo HEAD)}"
TARGET="${GITHUB_BASE_REF:-}"
FAIL=0

# ── 1. Nhánh chứa commit riêng của test ─────────────────────────────────────
# Commit "riêng của test" = first-parent history của test chưa có trên master
# (merge commit của PR vào test, back-merge). Nhánh tạo từ master không bao giờ chứa chúng.
if [[ "$BRANCH" == "$INT" || "$BRANCH" == temp/* || "$TARGET" == "$INT" ]]; then
  echo "  SKIP check 1: '$BRANCH'${TARGET:+ → $TARGET} được phép chứa $INT"
else
  leaked=$(comm -12 \
    <(git rev-list --first-parent "$INT_REF" "^$PROD_REF" | sort) \
    <(git rev-list HEAD "^$PROD_REF" | sort) | sed -n 1,5p)
  if [[ -n "$leaked" ]]; then
    echo "  FAIL: '$BRANCH' chứa commit của nhánh $INT (tạo từ $INT hoặc đã merge $INT vào):"
    while read -r c; do echo "    $(git log -1 --format='%h %s' "$c")"; done <<<"$leaked"
    echo "  Sửa: tạo nhánh mới từ $PROD rồi cherry-pick commit của bạn:"
    echo "    git switch -c ${BRANCH}-clean $PROD_REF && git cherry-pick <commit của bạn>"
    echo "  Conflict với $INT → dùng nhánh temp/<KEY>-to-test (skill git-workflow)."
    FAIL=1
  else
    echo "  ✓ '$BRANCH' sạch — không chứa commit của $INT"
  fi
fi

# ── 2. test thiếu commit của master (quên back-merge) ────────────────────────
missing=$(git rev-list --no-merges "$INT_REF..$PROD_REF" | wc -l | tr -d ' ')
if [[ "$missing" -gt 0 ]]; then
  echo "  WARN: $INT thiếu $missing commit đã có trên $PROD — cần PR back-merge $PROD → $INT:"
  git log -n 10 --no-merges --format='    %h %s' "$INT_REF..$PROD_REF"
  [[ "${BRANCH_FLOW_STRICT:-}" == "1" ]] && FAIL=1
else
  echo "  ✓ $INT đã có đủ commit của $PROD"
fi

exit $FAIL
