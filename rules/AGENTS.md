# Uniclass Workflow (K12 Agent Kit) — Core Rules

Khi plugin `uniclass-workflow` đang bật, agent tuân thủ bộ quy tắc gốc trong `AGENTS.md` và `workflows/canonical-flow.md`:

- **Skill-first (`using-kit`)**: luôn kiểm `router.yaml` trước khi hành động; resolve `{stack}` từ `project-context.yaml` và nạp đủ `requires_rules` trong `rules/_global/` + `rules/{stack}/`.
- **System Design & Engineering core**: với Standard Track, ưu tiên làm rõ behavior (Brief/BDD) → **System Design (`tech-docs`)** (ADR, module boundary, data model, failure modes, concurrency) → **Plan (`writing-plans`)** → **Architecture Review (`spec-analyze`)** → **TDD (`tdd`)** → **Code Review** → **Ship**.
- **Work Package scoping**: chỉ đọc path khai báo trong `docs/work/<ID>-<slug>/_context.md`; cập nhật state bằng `bash scripts/work.sh set ...`.
- **Evidence-first (`verification-before-completion`)**: không tuyên bố pass/done khi chưa chạy lệnh kiểm chứng trong lượt hiện tại.
- **Git branch safety (`rules/_global/git-safety.mdc`)**: cấm commit/push trực tiếp lên `master`, `main`, `test`; luôn tạo nhánh từ `master`/`main` và mở PR.
- **Governance gate**: chạy `bash scripts/governance-check.sh` trước khi merge.
