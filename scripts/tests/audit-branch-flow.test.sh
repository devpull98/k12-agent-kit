#!/usr/bin/env bash
# Self-test cho scripts/audit-branch-flow.sh trên repo tạm có remote bare.
# Usage: bash scripts/tests/audit-branch-flow.test.sh
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
AUDIT="$KIT/scripts/audit-branch-flow.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export PATH="$(printf '%s' "$PATH" | tr ':' '\n' | grep -v -i 'gh' | paste -sd:)"  # mục [4] luôn WARN, không gọi API thật

git init -q --bare -b master "$TMP/origin.git"
git clone -q "$TMP/origin.git" "$TMP/p" 2>/dev/null
cd "$TMP/p"
git config user.email t@t; git config user.name t; git config core.autocrlf false
c() { echo "$1" > "$1.txt"; git add -A; git commit -qm "$1"; }

PASS=0; FAILS=0
expect() { # expect <exit> <mô tả> [chuỗi phải có trong output]
  local out got=0
  out=$(bash "$AUDIT" "$TMP/p" 2>&1) || got=$?
  if [[ "$got" == "$1" && ( -z "${3:-}" || "$out" == *"$3"* ) ]]; then PASS=$((PASS+1))
  else echo "✗ $2 (exit $got, mong đợi $1${3:+, chứa '$3'})"; echo "$out" | sed 's/^/    /'; FAILS=$((FAILS+1)); fi
}

c base && git push -q origin master
expect 1 "chưa có project-context / script / nhánh test" "chưa có nhánh tích hợp"

mkdir -p scripts .github/workflows
cp "$KIT/scripts/validate-branch-flow.sh" scripts/
cp "$KIT/templates/ci/branch-flow.yml" "$KIT/templates/ci/back-merge.yml" .github/workflows/
printf 'stack: x\ngit:\n  production_branch: master\n  integration_branch: test\n' > project-context.yaml
git add -A && git commit -qm "setup" && git push -q origin master
git push -q origin master:refs/heads/test && git fetch -q
expect 0 "setup đủ, test đồng bộ" "0 FAIL"

git switch -qc feature/a origin/master && c a && git push -q origin feature/a
git switch -qc test origin/test && git merge -q --no-ff feature/a -m "merge a into test" && git push -q origin test
expect 0 "feature/a sạch, đang QC trên test" "1 merge trên test"

git switch -qc feature/bad origin/test && c bad && git push -q origin feature/bad && git fetch -q
expect 1 "nhánh tạo từ test bị bắt" "feature/bad"

git push -q origin --delete feature/bad && git fetch -q --prune
git switch -q master && c hotfix && git push -q origin master && git fetch -q
expect 1 "test thiếu commit master" "chưa back-merge"

git switch -q test && git merge -q --no-ff origin/master -m "back-merge" && git push -q origin test && git fetch -q
expect 0 "sau back-merge"

git switch -q master
sed -i 's/HEAD_REF: \${{ github.head_ref }}/X: 1/; s/"\$HEAD_REF"/"${{ github.head_ref }}"/' .github/workflows/branch-flow.yml
expect 1 "branch-flow.yml bản cũ có script injection" "script injection"

echo "audit-branch-flow self-test: $PASS pass, $FAILS fail"
[[ $FAILS -eq 0 ]]
