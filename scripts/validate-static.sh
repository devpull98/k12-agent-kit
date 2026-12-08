#!/usr/bin/env bash
# Static analysis gate: chạy các lệnh lint/type-check project khai báo (rules/_global/static-analysis.mdc).
# Config (project-context.yaml):
#   static_checks:
#     - npx eslint --quiet {files:js,jsx,ts,tsx}   # {files:…} = file đã đổi so với base, đúng đuôi; không có → bỏ qua lệnh
#     - npx tsc --noEmit                           # không có {files} → luôn chạy
# Không có mục static_checks → WARN (exit 0). `static_checks: []` = cố ý không dùng.
# Usage: ./scripts/validate-static.sh [base-ref]
# Escape: GOVERNANCE_SKIP=1
set -euo pipefail

TOP="${WORK_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd))}"
cd "$TOP"

echo "=== Static Checks ==="
if [[ "${GOVERNANCE_SKIP:-}" == "1" ]]; then echo "SKIP: GOVERNANCE_SKIP=1"; exit 0; fi

if ! grep -qE '^static_checks:' project-context.yaml 2>/dev/null; then
  echo "⚠ WARN: chưa khai báo static_checks trong project-context.yaml — CHƯA kiểm lint/type gì cả."
  exit 0
fi
CHECKS=$(tr -d '\r' < project-context.yaml | awk '
  /^static_checks:/ { on=1; next }
  on && /^[^[:space:]#-]/ { on=0 }
  on && /^[[:space:]]*-[[:space:]]+/ { sub(/^[[:space:]]*-[[:space:]]+/,""); sub(/[[:space:]]+#.*$/,""); print }')
if [[ -z "$CHECKS" ]]; then
  grep -qE '^static_checks:[[:space:]]*\[[[:space:]]*\]' project-context.yaml && { echo "SKIP: static_checks: []"; exit 0; }
  echo "FAIL: static_checks không đọc được — mỗi lệnh 1 dòng '  - <lệnh>'."; exit 1
fi

BASE="${1:-}"
if [[ -z "$BASE" ]]; then
  PROD=$(sed -nE 's/^[[:space:]]+production_branch:[[:space:]]*([^[:space:]#]+).*/\1/p' project-context.yaml | tr -d "\r\"'" | head -1)
  for r in ${PROD:+"origin/$PROD" "$PROD"} origin/master origin/main master main; do
    git rev-parse -q --verify "$r^{commit}" >/dev/null 2>&1 && { BASE="$r"; break; }
  done
fi
# Không xác định được base → kiểm mọi file, không lặng lẽ bỏ qua.
MB=$(git merge-base "$BASE" HEAD 2>/dev/null || true)
[[ -n "$MB" ]] || { echo "⚠ không tìm được base '${BASE:-?}' — kiểm toàn bộ file"; MB=$(git hash-object -t tree /dev/null); }
CHANGED=$( { git -c core.quotepath=off diff --name-only --diff-filter=ACMR "$MB"; git -c core.quotepath=off ls-files -o --exclude-standard; } | sort -u)

FAIL=0
while IFS= read -r cmd <&3; do
  if [[ "$cmd" =~ \{files:([A-Za-z0-9,]+)\} ]]; then
    ph="${BASH_REMATCH[0]}"; exts=",${BASH_REMATCH[1]},"
    files=()
    while IFS= read -r f; do
      [[ -f "$f" && "$exts" == *",${f##*.},"* ]] && files+=("$TOP/$f")
    done <<<"$CHANGED"
    if [[ ${#files[@]} -eq 0 ]]; then echo "– không có file đổi: $cmd"; continue; fi
    echo "▶ $cmd (${#files[@]} file)"
    script="${cmd%%"$ph"*}\"\$@\"${cmd#*"$ph"}"   # file truyền qua "$@" — tên file không bị shell diễn giải
    ok=1
    for ((i=0; i<${#files[@]}; i+=50)); do        # chia lô: Windows giới hạn độ dài dòng lệnh
      bash -c "$script" _ "${files[@]:i:50}" || ok=0
    done
  else
    echo "▶ $cmd"
    ok=1; bash -c "$cmd" || ok=0
  fi
  if [[ $ok -eq 1 ]]; then echo "✓ pass"; else echo "✗ FAIL: $cmd"; FAIL=1; fi
done 3<<<"$CHECKS"

[[ $FAIL -eq 0 ]] && echo "PASS: static checks." || { echo "FAIL: sửa lỗi ở file đã đổi; nợ cũ dùng baseline của tool (rules/_global/static-analysis.mdc)."; exit 1; }
