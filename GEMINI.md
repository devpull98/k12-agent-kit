# Uniclass Workflow — Gemini & Antigravity Integration

Bộ kit này tuân theo single source of truth tại `AGENTS.md`, `router.yaml`, và `workflows/canonical-flow.md`.

Release hiện tại: `0.8.0`. Cửa vào chính cho người mới là `uniclass-mode`.

## Quy tắc bắt buộc
1. **Kiểm skill trước mọi hành động (`skills/using-kit/SKILL.md`):** đối chiếu `router.yaml` (strict-first, lọc theo `not_for_skills`); không khớp thì fallback quét `skills/*/SKILL.md` và nêu lý do.
2. **Đọc `workflows/canonical-flow.md` trước khi triển khai:** chọn đúng track (`standard` | `fast` | `hotfix`). Với `standard`, trọng tâm là **Product Brief → BDD → System Design (`tech-docs`) → Plan → Architecture Review (`spec-analyze`) → Build (`tdd`) → Review → Ship**.
3. **Resolve stack rules:** đọc `project-context.yaml` ở root dự án để nạp `rules/_global/*` và `rules/{stack}/*`. Thiếu `rules/{stack}/` thì dừng và hướng dẫn tạo từ `rules/_template/` — không tự bịa convention.
4. **Work Package scoping:** mọi artifact thực thi nằm trong `docs/work/<ID>-<slug>/` (entry point là `_context.md`). Chỉ đọc path liệt kê trong `_context.md`.
5. **Bằng chứng trước tuyên bố (`verification-before-completion`):** chưa chạy lệnh verify trong lượt hiện tại thì không được tuyên bố "xong/pass".
6. **Git safety (`rules/_global/git-safety.mdc`):** tuyệt đối không commit hoặc push trực tiếp lên `master`, `main`, `test`; mọi thay đổi phải qua nhánh mới tạo từ `master`/`main` và Pull Request.
7. **Governance gate trước merge:** nhắc user chạy `bash scripts/governance-check.sh`.
8. **Comment firewall:** cho phép comment giải thích constraint; cấm prompt/instruction cho agent, TODO/FIXME/HACK, generated marker và commented-out code. Pre-commit kiểm tra các trường hợp máy nhận biết được.

Chi tiết đầy đủ: đọc `AGENTS.md`.
