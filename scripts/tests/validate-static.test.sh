#!/usr/bin/env bash
# Self-test scripts/validate-static.sh + governance chạy từ plugin phải soi project đang đứng.
# Usage: bash scripts/tests/validate-static.test.sh
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"
unset WORK_ROOT GOVERNANCE_SKIP FAST_TRACK HOTFIX
git init -q -b master . && git config user.email t@t && git config user.name t && git config core.autocrlf false
echo "BAD cũ" > legacy.js
printf 'stack: nodejs\n' > project-context.yaml
git add -A && git commit -qm "feat: seed [fast-track]" && git switch -qc feature/a

PASS=0; FAILS=0
expect() { # expect <exit> <mô tả> <chuỗi phải có> <script> [args]
  local want="$1" desc="$2" has="$3" out got=0; shift 3
  out=$(bash "$KIT/scripts/$1" "${@:2}" 2>&1) || got=$?
  if [[ "$got" == "$want" && "$out" == *"$has"* ]]; then PASS=$((PASS+1))
  else echo "✗ $desc (exit $got, mong đợi $want, chứa '$has')"; echo "$out" | sed 's/^/    /'; FAILS=$((FAILS+1)); fi
}
S=validate-static.sh
conf() { printf 'stack: nodejs\n%s\n' "$1" > project-context.yaml; }

expect 0 "chưa cấu hình → cảnh báo" "CHƯA kiểm" $S
conf 'static_checks: []';                         expect 0 "cố ý tắt" "SKIP" $S
conf 'static_checks: npx eslint';                 expect 1 "cấu hình sai không được pass" "không đọc được" $S
LINT='static_checks:
  - "true"
  - ! grep -l BAD {files:js,ts}  # lint giả
git:
  production_branch: master'
conf "${LINT/  - \"true\"
/}"
expect 0 "lỗi cũ ở file không đụng → không chặn" "không có file đổi" $S
echo ok > 'a $(touch pwned) b.js'
expect 0 "file mới sạch, tên file lạ" "(1 file)" $S
[[ ! -e pwned ]] && PASS=$((PASS+1)) || { echo "✗ tên file bị shell thực thi"; FAILS=$((FAILS+1)); }
echo BAD > new.ts;                                expect 1 "file mới chưa add có lỗi" "FAIL" $S
git add -A && git commit -qm x;                   expect 1 "lỗi đã commit trên nhánh" "FAIL" $S
git rm -q new.ts;                                 expect 0 "xoá file lỗi" "PASS" $S
echo more >> legacy.js;                           expect 1 "đụng file cũ thì phải sạch" "FAIL" $S
conf $'static_checks:\n  - exit 3';               expect 1 "lệnh không có {files}" "FAIL: exit 3" $S
conf $'static_checks:\n  - ! grep -l BAD {files:js}\r'; expect 1 "file CRLF, base không tồn tại → kiểm hết" "toàn bộ file" $S no-such-ref

# Chạy từ plugin: phải soi project ở cwd
conf 'static_checks: []'; mkdir -p src; echo x > src/a.js; git add -A
expect 1 "sdd-gate soi project, marker trên base không bypass" "Base: master" validate-sdd-gate.sh
expect 1 "governance soi project" "Stack: nodejs" governance-check.sh
expect 0 "stack rule lấy từ kit" "PASS" validate-stack.sh

echo "static self-test: $PASS pass, $FAILS fail"
[[ $FAILS -eq 0 ]]
