#!/usr/bin/env bash
# Self-test cho scripts/validate-sdd-gate.sh trên repo git tạm.
# Trọng tâm: gate phải soi NỘI DUNG SẮP COMMIT (index), không phải HEAD —
# chạy trong hook commit-msg thì commit đang tạo chưa tồn tại.
# Usage: bash scripts/tests/validate-sdd-gate.test.sh
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/validate-sdd-gate.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"

git init -q -b main . && git config user.email t@t && git config user.name t && git config core.autocrlf false
mkdir -p scripts && cp "$SRC" scripts/
printf 'stack: nodejs\n' > project-context.yaml
mkdir -p docs/specs
echo seed > README.md
git add -A && git commit -qm seed
git branch -f origin-main main   # đóng vai origin/main (repo tạm không có remote)

PASS=0; FAILS=0
expect() { # expect <exit-code> <mô tả>
  local want="$1" desc="$2" got=0
  bash scripts/validate-sdd-gate.sh origin-main >/dev/null 2>&1 || got=$?
  if [[ "$got" == "$want" ]]; then PASS=$((PASS+1)); else echo "✗ $desc (exit $got, mong đợi $want)"; FAILS=$((FAILS+1)); fi
}
reset_branch() { # sach hoan toan: file stage cua ca truoc khong duoc ro ri sang ca sau
  git checkout -q -B work origin-main
  git reset -q --hard origin-main
  git clean -qfd
}

# 1. Không có gì thay đổi → pass
reset_branch
expect 0 "nhánh sạch"

# 2. Code staged chưa commit, không spec → FAIL (đây là ca lỗi off-by-one)
reset_branch
mkdir -p src && echo 'export const a=1' > src/a.ts && git add src/a.ts
expect 1 "code staged không spec — phải chặn NGAY commit vi phạm"

# 3. Code + spec cùng staged → pass
reset_branch
mkdir -p src docs/specs && echo 'export const a=1' > src/a.ts && echo spec > docs/specs/a.md
git add src/a.ts docs/specs/a.md
expect 0 "code kèm spec"

# 4. Code đã commit trên nhánh, không spec → vẫn FAIL (gate ở mức nhánh vs base)
reset_branch
mkdir -p src && echo 'export const a=1' > src/a.ts && git add -A && git commit -qm "code"
expect 1 "code đã commit không spec"

# 5. Chỉ sửa doc → pass
reset_branch
echo more >> README.md && git add README.md
expect 0 "chỉ đổi file ngoài source dir"

# 6. Escape hatch
reset_branch
mkdir -p src && echo 'export const a=1' > src/a.ts && git add src/a.ts
got=0; FAST_TRACK=1 bash scripts/validate-sdd-gate.sh origin-main >/dev/null 2>&1 || got=$?
if [[ "$got" == 0 ]]; then PASS=$((PASS+1)); else echo "✗ FAST_TRACK=1 phải bypass (exit $got)"; FAILS=$((FAILS+1)); fi
got=0; GOVERNANCE_SKIP=1 bash scripts/validate-sdd-gate.sh origin-main >/dev/null 2>&1 || got=$?
if [[ "$got" == 0 ]]; then PASS=$((PASS+1)); else echo "✗ GOVERNANCE_SKIP=1 phải bypass (exit $got)"; FAILS=$((FAILS+1)); fi

echo "sdd-gate self-test: $PASS pass, $FAILS fail"
[[ $FAILS -eq 0 ]]
