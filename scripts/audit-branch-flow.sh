#!/usr/bin/env bash
# Audit 1 project đã áp dụng branch flow (rules/_global/git-safety.mdc) tới đâu — CHỈ ĐỌC, không sửa gì.
# Khác validate-branch-flow.sh (gate cho 1 nhánh/PR): script này quét cả repo — config, file CI,
# hook, nhánh tích hợp, mọi nhánh làm việc trên remote, branch protection (nếu có gh).
# Usage: bash scripts/audit-branch-flow.sh [project-dir]     (mặc định: repo git chứa thư mục hiện tại)
#        BRANCH_FLOW_REMOTE=upstream … để đổi remote (mặc định origin). Nên `git fetch` trước.
# Exit 0 = đã áp dụng (có thể còn WARN); Exit 1 = còn mục FAIL phải xử lý.
set -uo pipefail

PROJ="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$PROJ" || { echo "Không vào được $PROJ"; exit 1; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "FAIL: $PROJ không phải repo git"; exit 1; }

FAILS=0; WARNS=0
ok()   { echo "  ✓ $1"; }
warn() { echo "  ⚠ $1"; [[ -n "${2:-}" ]] && echo "      → $2"; WARNS=$((WARNS+1)); }
fail() { echo "  ✗ $1"; [[ -n "${2:-}" ]] && echo "      → $2"; FAILS=$((FAILS+1)); }

cfg() {
  local v=""
  [[ -f project-context.yaml ]] && v=$(grep -E "^[[:space:]]+$1:" project-context.yaml | head -1 | sed -E "s/^[^:]+:[[:space:]]*//; s/[[:space:]]*#.*//; s/[\"']//g" | tr -d '\r')
  echo "$v"
}
REMOTE="${BRANCH_FLOW_REMOTE:-origin}"

echo "=== Branch flow audit: $PROJ ==="

echo "[1] Cấu hình"
PROD=$(cfg production_branch); INT=$(cfg integration_branch)
if [[ ! -f project-context.yaml ]]; then
  fail "thiếu project-context.yaml" "chạy skill onboarding"
elif [[ -z "$PROD" || -z "$INT" ]]; then
  warn "project-context.yaml chưa có block git: (đang dùng mặc định master/test)" "thêm git.production_branch / git.integration_branch"
else
  ok "git: production=$PROD, integration=$INT"
fi
PROD="${PROD:-master}"; INT="${INT:-test}"

echo "[2] File trong repo"
[[ -f scripts/validate-branch-flow.sh ]] && ok "scripts/validate-branch-flow.sh" \
  || fail "thiếu scripts/validate-branch-flow.sh" "copy từ kit — CI chạy trong repo project"
if [[ -f scripts/governance-check.sh ]] && ! grep -q validate-branch-flow scripts/governance-check.sh; then
  warn "scripts/governance-check.sh là bản cũ (chưa gọi validate-branch-flow.sh)" "copy bản mới từ kit"
fi
if [[ -f .gitlab-ci.yml ]]; then
  grep -qs validate-branch-flow .gitlab-ci.yml .gitlab/*.yml && ok "GitLab CI gọi validate-branch-flow" \
    || warn "GitLab CI chưa chạy gate của kit" "copy templates/ci/gitlab-quality.yml"
else for wf in branch-flow back-merge; do
  [[ -f ".github/workflows/$wf.yml" ]] && ok ".github/workflows/$wf.yml" \
    || warn "thiếu .github/workflows/$wf.yml" "copy templates/ci/$wf.yml (CI khác GitHub Actions → tự chuyển tương đương)"
done; fi
if [[ -f .github/workflows/branch-flow.yml ]] && grep -q '\${{ *github.head_ref' .github/workflows/branch-flow.yml \
   && ! grep -q 'HEAD_REF:' .github/workflows/branch-flow.yml; then
  fail "branch-flow.yml là bản cũ — chèn github.head_ref thẳng vào script (script injection)" "copy lại templates/ci/branch-flow.yml"
fi
HOOKS_DIR=$(git rev-parse --git-path hooks)
[[ -e "$HOOKS_DIR/pre-commit" ]] && ok "git hook pre-commit đã cài (máy này)" \
  || warn "chưa cài git hook trên máy này" "bash scripts/hooks/install-hooks.sh"

echo "[3] Nhánh"
git rev-parse -q --verify "$REMOTE/$PROD^{commit}" >/dev/null || { fail "không thấy $REMOTE/$PROD" "git fetch $REMOTE, hoặc sửa git.production_branch"; echo; echo "Kết quả: $FAILS FAIL, $WARNS WARN"; exit 1; }
if ! git rev-parse -q --verify "$REMOTE/$INT^{commit}" >/dev/null; then
  fail "chưa có nhánh tích hợp $REMOTE/$INT" "tạo từ production: git push $REMOTE $REMOTE/$PROD:refs/heads/$INT"
else
  missing=$(git rev-list --no-merges --count "$REMOTE/$INT..$REMOTE/$PROD")
  [[ "$missing" -eq 0 ]] && ok "$INT có đủ commit của $PROD" \
    || fail "$INT thiếu $missing commit của $PROD (chưa back-merge)" "PR back-merge $PROD → $INT (skill git-workflow E)"

  only=$(git log --first-parent --merges --format='%h %s' "$REMOTE/$PROD..$REMOTE/$INT" | wc -l | tr -d ' ')
  [[ "$only" -gt 0 ]] && echo "  ℹ $only merge trên $INT chưa lên $PROD (feature đang QC/chờ release): git log --first-parent --merges $REMOTE/$PROD..$REMOTE/$INT"

  # Nhánh làm việc chứa commit riêng của test = tạo từ test hoặc đã merge test vào (cùng logic validate-branch-flow.sh)
  int_only=$(git rev-list --first-parent "$REMOTE/$INT" "^$REMOTE/$PROD" | sort)
  dirty=()
  while IFS= read -r b; do
    [[ -z "$b" ]] && continue
    [[ -n "$int_only" ]] || break
    if [[ -n "$(comm -12 <(printf '%s\n' "$int_only") <(git rev-list "$b" "^$REMOTE/$PROD" | sort) | head -1)" ]]; then
      dirty+=("${b#"$REMOTE"/}")
    fi
  done < <(git for-each-ref --format='%(refname:short)' "refs/remotes/$REMOTE/feature" "refs/remotes/$REMOTE/bugfix" \
             "refs/remotes/$REMOTE/hotfix" "refs/remotes/$REMOTE/release" "refs/remotes/$REMOTE/refactor")
  if [[ ${#dirty[@]} -eq 0 ]]; then
    ok "không nhánh feature/bugfix/hotfix/release/refactor nào chứa code của $INT"
  else
    fail "${#dirty[@]} nhánh chứa code của $INT: ${dirty[*]}" "tạo lại từ $PROD + cherry-pick commit của mình (skill git-workflow G)"
  fi
fi
legacy=$(git for-each-ref --format='%(refname:short)' "refs/remotes/$REMOTE/chore" | wc -l | tr -d ' ')
[[ "$legacy" -gt 0 ]] && warn "$legacy nhánh chore/* — type không hợp lệ theo git-safety § 5" "đổi sang docs/, refactor/, build/… khi tạo nhánh mới"

echo "[4] Branch protection (GitHub)"
url=$(git remote get-url "$REMOTE" 2>/dev/null || true)
slug=$(printf '%s' "$url" | sed -nE 's#.*github\.com[:/]([^/]+/[^/]+)$#\1#p' | sed 's/\.git$//')
if [[ -z "$slug" ]]; then
  warn "remote không phải GitHub — tự kiểm branch protection trên nền tảng của bạn"
elif ! command -v gh >/dev/null 2>&1 || ! gh auth status >/dev/null 2>&1; then
  warn "không có gh CLI đã đăng nhập — không kiểm được protection của $slug" "cài gh + gh auth login, hoặc xem Settings → Branches"
else
  for br in "$PROD" "$INT"; do
    prot=$(gh api "repos/$slug/branches/$br/protection" 2>/dev/null) || { fail "$br chưa bật branch protection" "Settings → Branches: bắt buộc PR + review, cấm force push"; continue; }
    checks=$(printf '%s' "$prot" | jq -r '[.required_status_checks.contexts[]?, .required_status_checks.checks[]?.context] | join(",")' 2>/dev/null)
    reviews=$(printf '%s' "$prot" | jq -r '.required_pull_request_reviews.required_approving_review_count // 0' 2>/dev/null)
    [[ "${reviews:-0}" -ge 1 ]] && ok "$br: bắt buộc PR ≥$reviews review" || fail "$br: chưa bắt buộc review PR"
    [[ ",$checks," == *",branch-flow,"* ]] && ok "$br: required check branch-flow" \
      || warn "$br: branch-flow chưa là required check" "bật sau khi không còn nhánh bẩn (mục [3])"
  done
fi

echo
echo "Kết quả: $FAILS FAIL, $WARNS WARN"
echo "Không kiểm được từ repo: hook agent git-guard trên máy từng người (cập nhật plugin + session mới)."
[[ $FAILS -eq 0 ]]
