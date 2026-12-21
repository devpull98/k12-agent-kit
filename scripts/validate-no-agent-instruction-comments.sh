#!/usr/bin/env bash
set -euo pipefail

if [[ "${GOVERNANCE_SKIP:-}" == "1" ]]; then
  exit 0
fi

git diff --cached --diff-filter=ACMR --unified=0 -- | awk '
  function source_file(path) {
    return path ~ /\.(c|cc|cpp|cs|css|dart|go|h|hpp|html|java|js|jsx|kt|php|py|rb|rs|scss|sh|sql|swift|ts|tsx|vue|svelte|ps1)$/
  }
  function forbidden(line) {
    lower=tolower(line)
    if (lower ~ /(todo|fixme|hack|generated[[:space:]]+(by|with)|co-authored-by)/) return 1
    if (lower ~ /(ai|agent|bot|copilot|cursor|codex|claude|chatgpt)[[:space:]_-]*(instruction|prompt|note|comment|generated|edit|change|do not)/) return 1
    if (lower ~ /(do not|don't|never|always)[[:space:]]+(edit|change|remove|touch|modify|rewrite|ask|ignore)/) return 1
    if (line ~ /^\+[[:space:]]*(\/\/|\/\*|<!--[[:space:]]*)[[:space:]]*(const|let|var|function|class|if|else|for|while|return|import|export|new|throw|SELECT|INSERT|UPDATE|DELETE)\b/) return 1
    return 0
  }
  /^\+\+\+ b\// { file=substr($0, 7); active=source_file(file); next }
  active && /^\+/ && forbidden($0) { print "AGENT_COMMENT_BLOCKED: " file ":" substr($0, 2); failed=1 }
  END { exit failed ? 1 : 0 }
' 

echo "No agent-instruction comments detected."
