#!/usr/bin/env bash
# Self-test cho scripts/validate-branch-flow.sh trên repo git tạm.
# Usage: bash scripts/tests/validate-branch-flow.test.sh
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/validate-branch-flow.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"

git init -q -b master . && git config user.email t@t && git config user.name t && git config core.autocrlf false
mkdir scripts && cp "$SRC" scripts/
c() { echo "$1" > "$1.txt"; git add -A; git commit -qm "$1"; }
run() { bash scripts/validate-branch-flow.sh >/dev/null 2>&1; }
PASS=0; FAILS=0
expect() { # expect <exit-code> <mô tả>
  local got=0; run || got=$?
  if [[ "$got" == "$1" ]]; then PASS=$((PASS+1)); else echo "✗ $2 (exit $got, mong đợi $1)"; FAILS=$((FAILS+1)); fi
}

c base
git switch -qc test
git switch -qc feature/a master && c a
# Ngay cả khi test lỡ fast-forward tới feature/a ở lần merge đầu tiên, feature/a vẫn phải sạch:
git switch -q test && git merge -q --ff-only feature/a
git switch -q feature/a;                          expect 0 "feature/a vẫn sạch khi test lỡ fast-forward tới chính nó"
# Nhưng nhánh khác tạo từ test (đang ở commit của feature/a) rồi thêm commit sẽ bị chặn:
git switch -qc feature/bad-from-ff test && c bff; expect 1 "feature tạo từ test (dù test FF) bị chặn"
# Giới hạn đã biết (shortcut trong script): feature/a commit thêm sau khi test FF → FAIL nhầm.
# Test này ghim hành vi hiện tại — đổi logic thì cập nhật cả comment shortcut.
git switch -qc feature/a-more feature/a && c a2;  expect 1 "giới hạn đã biết: commit thêm sau FF bị chặn nhầm"
# Reset test về dùng --no-ff chuẩn:
git switch -q test && git reset -q --hard master && git merge -q --no-ff feature/a -m "merge a into test"

git switch -q feature/a;                          expect 0 "feature từ master sạch"
git switch -qc feature/bad test && c bad;         expect 1 "feature tạo từ test bị chặn"
git switch -qc feature/pull master && c p
git merge -q --no-ff test -m "pull test";         expect 1 "feature đã merge test bị chặn"
git switch -qc temp/A-to-test feature/a
git merge -q --no-ff test -m "resolve";           expect 0 "temp/* được phép merge test"
git switch -q test;                               expect 0 "đứng trên test"

git switch -q master && c hotfix
git switch -q feature/a;                          expect 0 "drift chỉ WARN"
BRANCH_FLOW_STRICT=1 expect 1 "drift + STRICT → fail"
git switch -q test && git merge -q --no-ff master -m "back-merge"
git switch -q feature/a; BRANCH_FLOW_STRICT=1 expect 0 "sau back-merge hết drift"
git switch -qc feature/after master && c x;       expect 0 "back-merge không làm bẩn nhánh mới từ master"

echo "branch-flow self-test: $PASS pass, $FAILS fail"
[[ $FAILS -eq 0 ]]
