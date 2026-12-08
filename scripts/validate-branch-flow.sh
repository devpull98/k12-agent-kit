#!/usr/bin/env bash
# Branch flow gate (rules/_global/git-safety.mdc):
#   1. FAIL nếu nhánh hiện tại chứa commit riêng của nhánh tích hợp (test) — tức tạo từ test
#      hoặc đã merge/pull test vào. Code nháp sẽ theo nhánh đó lên master.
#   2. WARN nếu test thiếu commit của master (quên back-merge). BRANCH_FLOW_STRICT=1 → FAIL.
# Usage: ./scripts/validate-branch-flow.sh
# CI: checkout với fetch-depth: 0. Trên GitHub Actions tự đọc GITHUB_HEAD_REF/GITHUB_BASE_REF.
# Exit 0 = OK/skip; Exit 1 = vi phạm.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Project đang đứng, không phải thư mục script (script có thể chạy từ plugin).
ROOT="${WORK_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd))}"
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
# Commit "riêng của test" = commit trên first-parent của test chưa có trên master
# (merge commit của PR vào test, back-merge, commit squash). Nhánh tạo từ master không chứa chúng.
# Riêng khi HEAD trùng đúng tip của test thì chỉ tính merge commit — để feature mà test
# lỡ fast-forward tới không bị chặn.
# shortcut: feature đó commit thêm (hoặc chạy trên CI, nơi HEAD là merge ref của PR) vẫn bị FAIL nhầm;
#   chấp nhận vì fast-forward vào test đã bị branch protection + git-guard chặn. Gặp thật → merge --no-ff lại test.
if [[ "$BRANCH" == "$INT" || "$BRANCH" == temp/* || "$TARGET" == "$INT" ]]; then
  echo "  SKIP check 1: '$BRANCH'${TARGET:+ → $TARGET} được phép chứa $INT"
else
  int_only=$(
    {
      git rev-list --first-parent --merges "$INT_REF" "^$PROD_REF"
      # Nếu test có commit thường (squash/direct) trên first-parent và HEAD không phải chính tip đó
      if [[ "$(git rev-parse HEAD)" != "$(git rev-parse "$INT_REF")" ]]; then
        git rev-list --first-parent --no-merges "$INT_REF" "^$PROD_REF"
      fi
    } | sort -u
  )
  leaked=$(comm -12 \
    <(printf '%s\n' "$int_only" | sed '/^$/d') \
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
