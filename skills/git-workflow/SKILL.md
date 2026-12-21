---
name: git-workflow
description: Thủ tục git theo branch flow của kit — tạo nhánh từ master, đưa lên test để QC, giải conflict bằng nhánh temp, cắt release chọn lọc, hotfix, back-merge master → test, gỡ feature lỗi trước/sau khi lên master, audit project đã áp dụng flow chưa. Use when tạo nhánh mới, PR vào test bị conflict, chuẩn bị nhánh release, hotfix, test bị thiếu code của master, cần gỡ 1 feature khỏi release, hoặc kiểm tra project (mới/cũ) đã áp dụng branch flow đủ chưa.
keywords: [git, branch, nhánh, merge, conflict, back-merge, release branch, cắt release, hotfix branch, revert, cherry-pick, thiếu code, lệch nhánh, audit branch flow, kiểm tra quy trình git, áp dụng quy trình git]
not_for: [deploy/rollout/monitor production — dùng shipping, review nội dung code — dùng code-review]
on_success: []
on_failure: [debugging]
requires_rules:
  - _global/git-safety
---

# Purpose
Giữ `master` sạch và `test` không bao giờ thiếu code của `master`. Quy ước (nhánh nào tạo từ đâu, hướng merge cấm) ở `rules/_global/git-safety.mdc`; skill này là thủ tục. Tên nhánh lấy từ `project-context.yaml` → `git.production_branch` / `git.integration_branch` (mặc định `master` / `test`).

# Inputs
- Work item ID (`docs/work/<ID>-<slug>/_context.md`) hoặc ticket key
- Tình huống: bắt đầu task | đưa lên test | release | hotfix | back-merge | gỡ feature | audit project

# Steps

## A. Bắt đầu task
```bash
git fetch origin
git switch -c feature/<KEY>-<desc> origin/master     # bugfix/… tương tự — KHÔNG từ test
```
- Commit atomic, message `<type>: <mô tả>`. Nhánh sống ≤ 3–5 ngày; chưa xong mà phải lên master → feature flag OFF.
- Định kỳ đồng bộ với master (không phải test): `git merge origin/master` (hoặc rebase nếu nhánh chưa ai dùng chung).
- Tùy chọn: `git config rerere.enabled true` để Git nhớ cách giải conflict và tự áp lại khi gặp đúng conflict đó lần sau. Bộ nhớ này **chỉ nằm trên máy của bạn** — chỉ có ích khi chính bạn gặp lại conflict (vd tự merge feature vào `release/*`); người phụ trách release không dùng lại được cách giải của dev.

## B. Đưa lên `test` để QC
1. PR `feature/<KEY>-…` → `test` (merge bằng `--no-ff`, không fast-forward).
2. **Conflict với test** → trước tiên thử đồng bộ `master` (`git fetch origin && git merge origin/master`):
   - Nếu hết conflict (do code gây conflict đã lên `master`): push `feature/<KEY>-…` như bình thường.
   - Nếu vẫn conflict (do đụng với feature khác đang thử nghiệm trên `test` nhưng chưa lên `master`) → **KHÔNG merge test vào feature**, dùng nhánh `temp/*`:
     ```bash
     git switch -c temp/<KEY>-to-test feature/<KEY>-<desc>
     git merge origin/test            # resolve conflict ở đây
     git push -u origin temp/<KEY>-to-test   # PR temp → test, xoá temp sau khi merge
     ```
     Feature giữ nguyên, sạch để vào release.
3. QC fail → sửa trên `feature/*`, lặp lại B.

## C. Cắt release (người phụ trách release)
```bash
git fetch origin
git switch -c release/vX.Y.Z origin/master
git merge --no-ff origin/feature/<KEY1>-…   # chỉ feature đã pass trên test + nằm trong danh sách chốt
git merge --no-ff origin/feature/<KEY2>-…
```
- Deploy release lên Staging/UAT. Lỗi nhỏ → sửa trên `feature/*` gốc rồi merge bổ sung vào release.
- Checklist trước PR release → master: đối chiếu danh sách ticket chốt ↔ `git log --merges origin/master..release/vX.Y.Z`; migration DB tương thích ngược; không mang config/`.env` của môi trường dev.
- PR `release/vX.Y.Z` → `master` (merge commit) → tag `vX.Y.Z` → skill `shipping` (rollout, CHANGELOG).

## D. Hotfix
```bash
git switch -c hotfix/<KEY>-<desc> origin/master
```
Repro test FAIL trước (bug-flow/tdd) → PR → `master` → tag patch → **E. back-merge** ngay.

## E. Back-merge `master` → `test` (sau MỖI lần master đổi)
- Có `templates/ci/back-merge.yml` → CI tự mở PR; chỉ cần review + merge.
- Thủ công:
  ```bash
  git switch -c temp/back-merge-<yyyymmdd> origin/master
  git merge origin/test            # resolve conflict ở đây, không sửa trực tiếp test
  # PR temp/back-merge-… → test
  ```
- Kiểm: `bash scripts/validate-branch-flow.sh` không còn WARN "test thiếu N commit".

## F. Gỡ feature lỗi khỏi đợt release
**Chưa lên master** (đang Staging): không revert lắt nhắt — cắt lại release mới từ `master` (`release/vX.Y.Z-r2`), chỉ merge các feature đạt. Feature lỗi giữ nguyên nhánh cho đợt sau.

**Đã lên master:**
```bash
git switch -c hotfix/revert-<KEY> origin/master
git revert -m 1 <merge-commit-của-feature>   # merge commit nhờ --no-ff ở bước C
```
PR → master → back-merge (E).

**Release lại feature đã bị revert** — bắt buộc revert-the-revert, nếu không Git bỏ qua toàn bộ code cũ của feature:
```bash
git switch -c feature/<KEY>-reland origin/master
git revert <hash-commit-revert>     # khôi phục code gốc
git merge origin/feature/<KEY>-…    # hoặc cherry-pick commit fix
```
Feature lớn/rủi ro → ưu tiên feature flag để tắt trong vài giây thay vì revert code.

## G. Lỡ làm sai
| Tình huống | Sửa |
|------------|-----|
| Nhánh tạo từ test / đã merge test vào (script FAIL) | `git switch -c <nhánh>-clean origin/master` → `git cherry-pick <commit của mình>` → PR từ nhánh clean |
| Đã commit trên master/test local | `git switch -c feature/<KEY>-<desc>` (giữ commit) → `git switch master && git reset --hard origin/master` (chỉ local, chưa push) |
| test thiếu code master | Chạy E |

## H. Audit project đã áp dụng branch flow chưa (project mới hoặc cũ)
```bash
git fetch origin --prune
bash scripts/audit-branch-flow.sh            # chưa copy vào project → bash <kit-root>/scripts/audit-branch-flow.sh <project-dir>
```
Chỉ đọc, không sửa gì. Kiểm: block `git:` trong `project-context.yaml`; `validate-branch-flow.sh`, `governance-check.sh` mới, 2 workflow CI (phát hiện cả bản `branch-flow.yml` cũ có script injection); git hook trên máy; nhánh tích hợp tồn tại + đủ commit của production; **mọi nhánh feature/bugfix/hotfix/release/refactor trên remote** có chứa code của `test` không; nhánh `chore/*`; branch protection + required check `branch-flow` (cần `gh` đã đăng nhập).
- Báo user nguyên văn danh sách ✗ (FAIL) và ⚠ (WARN) kèm gợi ý sửa của script; ✗ ở mục [3] → sửa theo E (back-merge) hoặc G (tạo lại nhánh sạch). Agent không tự push/merge để sửa — hỏi user.
- Thứ tự cho project cũ: back-merge 1 lần → làm sạch nhánh bẩn → mới bật `branch-flow` là required check (bật sớm sẽ chặn hết PR đang mở).
- Không kiểm được từ repo: hook agent `git-guard` trên máy từng người — nhắc cập nhật plugin + mở session mới.

# Verification
- `bash scripts/validate-branch-flow.sh` pass (không FAIL; WARN drift đã xử lý bằng E).
- `bash scripts/governance-check.sh` pass trước merge.
- Audit project (H): `bash scripts/audit-branch-flow.sh` exit 0 (0 FAIL).

# Output
- Nhánh đúng nguồn, PR đúng đích; release chỉ chứa feature đã chốt; `test` đồng bộ với `master`.
# Failure recovery

- Branch sai hoặc có thay đổi trên branch bảo vệ: dừng và chuyển sang branch hợp lệ; không tự reset.
- Conflict chưa rõ ownership: tạo nhánh temp, ghi conflict và xin quyết định thay vì resolve mù.

# Pressure scenarios

- **“Push thẳng cho kịp release”:** giữ PR/branch protection; chỉ hướng dẫn người có quyền thực hiện.
- **“Merge test vào master”:** từ chối hướng merge sai, dùng release/hotfix flow trong rule.
