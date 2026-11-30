#!/usr/bin/env bash
# Self-test cho hooks/git-guard (PreToolUse): nạp lệnh mẫu, kiểm chặn (exit 2) / cho qua (exit 0).
# Usage: bash scripts/tests/git-guard.test.sh
set -euo pipefail

HOOK="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/hooks/git-guard"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
git -C "$TMP" init -q -b master && git -C "$TMP" -c user.email=t@t -c user.name=t commit -q --allow-empty -m base
export CLAUDE_PROJECT_DIR="$TMP"
on() { git -C "$TMP" switch -q -C "$1" 2>/dev/null; }

PASS=0; FAILS=0
check() { # check <exit mong đợi> <lệnh>
  local json got=0
  json=$(jq -n --arg c "$2" '{tool_name:"Bash",tool_input:{command:$c}}')
  printf '%s' "$json" | bash "$HOOK" 2>/dev/null || got=$?
  if [[ "$got" == "$1" ]]; then PASS=$((PASS+1)); else echo "✗ [$(git -C "$TMP" branch --show-current)] '$2' → exit $got, mong đợi $1"; FAILS=$((FAILS+1)); fi
}

on master
check 2 'git commit -m "x"'
check 0 'git switch -c feature/K-1-a origin/master'
check 2 'git push origin master'
check 2 'git push origin HEAD:test'
check 0 'git reset --hard origin/master'
check 2 'git reset --hard HEAD~1'
check 2 'git merge origin/test'
check 0 'ls -la'
check 0 'echo "git push origin master" > notes.txt; cat notes.txt' # shortcut: echo không phải lệnh git

on feature/K-1-a
check 0 'git add -A && git commit -m "feat: a"'
check 2 'git commit --no-verify -m x'
check 2 'git merge origin/test'
check 2 'git fetch && git pull origin test'
check 2 'git rebase test'
check 0 'git merge origin/master'
check 0 'git push -u origin feature/K-1-a'
check 0 'git push --force-with-lease origin feature/K-1-a'
check 2 'git push --no-verify'
check 2 'git checkout -b feature/K-2-b origin/test'
check 2 'git branch feature/K-3 test'
check 2 'git branch -f feature/K-3 origin/test'
check 0 'git switch -c temp/K-1-to-test origin/test'
check 0 'git branch -D feature/old'
check 2 'gh pr create --base master --title x'
check 2 'gh pr create --title x'
check 0 'gh pr create --base test --title x'
check 2 'gh pr merge 12 --merge'
check 0 'git -C /tmp/x status'

on temp/K-1-to-test
check 0 'git merge origin/test'

on test
check 2 'git checkout -b feature/K-4'
check 0 'git merge origin/master'

on release/v1.2.0
check 2 'git merge test'
check 0 'git merge --no-ff origin/feature/K-1-a'
check 2 'git push -f origin release/v1.2.0'
check 0 'gh pr create --base master --title "release v1.2.0"'

on hotfix/K-9-fix
check 0 'gh pr create --base master --title fix'

GIT_GUARD=off check 0 'git push origin master'

echo "git-guard self-test: $PASS pass, $FAILS fail"
[[ $FAILS -eq 0 ]]
