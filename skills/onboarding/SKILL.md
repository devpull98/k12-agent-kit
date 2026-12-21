---
name: onboarding
description: Tự động thiết lập (setup) framework, phát hiện stack công nghệ, cài đặt Git hooks, tạo project-context.yaml và CLAUDE.md cho dự án mới. Use khi bắt đầu làm việc với một repo mới clone hoặc chưa cấu hình kit.
keywords: [setup, onboarding, cài đặt kit, init project, cấu hình dự án, setup framework, install framework]
on_success: [product-discovery]
on_failure: [brainstorming]
requires_rules:
  - _global/git-safety
  - _global/agent-models
  - _global/static-analysis
  - _global/codebase-shape
---

# Purpose
Tự động hóa hoàn toàn quy trình onboarding của lập trình viên và thiết lập bộ kit lên dự án mới mục tiêu. Loại bỏ việc con người phải tự copy files, viết cấu hình và cài đặt hooks thủ công.

# Inputs
- Mã nguồn của dự án thật (để quét và phát hiện stack/dependencies).

# Steps
1.  **Phát hiện Stack công nghệ (Auto-detection):**
    *   Quét thư mục gốc để phát hiện loại dự án:
        *   Có `pom.xml` hoặc `build.gradle` $\rightarrow$ Stack: `spring` (Java/Kotlin).
        *   Có `composer.json` $\rightarrow$ Stack: `laravel` (PHP).
        *   Có `go.mod` $\rightarrow$ Stack: `golang`.
        *   Có `package.json` $\rightarrow$ Stack: `nodejs` (hoặc `react`/`nextjs` nếu có dependencies tương ứng).
        *   Có `requirements.txt` hoặc `pyproject.toml` $\rightarrow$ Stack: `django` / `python`.
        *   Có `pubspec.yaml` $\rightarrow$ Stack: `flutter`.
2.  **Tạo File Cấu Hình Dự Án (`project-context.yaml`):**
    *   Tự động copy mẫu `project-context.yaml` từ kit ra root của dự án thật.
    *   Tự động điền giá trị `stack:` đã phát hiện được ở Bước 1.
    *   Tự động detect các lệnh chạy test (ví dụ: `mvn test`, `npm test`, `go test ./...`) và điền vào trường `test_runner`.
    *   **Bắt buộc phỏng vấn lập trình viên (Interactive Questions):** Agent dừng lại và hỏi người dùng 3 câu hỏi nhanh dưới đây để chốt cấu hình chính xác:
        1. *"Vai trò mặc định của bạn trong dự án này là gì? (Dev / Tester / TechLead)?"*
        2. *"Công cụ chạy QC tự động của dự án là gì? (Playwright / Cypress / Postman / Selenium)?"*
        3. *"Các phân vùng domain nghiệp vụ chính bạn đang phụ trách trong dự án này là gì (ví dụ: order, payment, user)?"*
    *   Nhận phản hồi từ người dùng và điền chính xác các giá trị này vào `default_role`, `qc_stack`, và `domains` của file `project-context.yaml`.
2b. **Model cho subagent (`agent_models`, rule `_global/agent-models`):**
    *   Đề xuất trước 1 profile từ tín hiệu repo, rồi hỏi user xác nhận (1 câu, multiple choice, đề xuất đứng đầu):
        | Tín hiệu | Đề xuất |
        |----------|---------|
        | Có auth/payment/dữ liệu cá nhân, hoặc ≥5 module / monorepo | `balanced` |
        | Repo nhỏ, prototype, tool nội bộ | `economy` |
        | User nói ưu tiên chất lượng hơn chi phí (core platform, migration lớn) | `quality` |
    *   Câu hỏi: *"Model cho agent: **economy** (sonnet/haiku, rẻ nhất) · **balanced** (sonnet làm, opus thiết kế/review/bảo mật) · **quality** (opus gần hết)? Đề xuất: <X> vì <tín hiệu>."*
    *   Ghi `agent_models.profile`; user muốn ngoại lệ cho agent cụ thể → ghi `agent_models.overrides` (vd `{ developer: opus }`). KHÔNG tạo `.claude/agents/*.md` chỉ để đổi model.
    *   Nhắc: skill chạy trong phiên chính (brainstorming, clarify-spec…) dùng model của phiên — đổi bằng `/model`.
3.  **Chuẩn bị Rules Stack:**
    *   Kiểm tra thư mục `rules/{stack}/` xem đã có file `architecture.mdc` chưa.
    *   Nếu chưa có $\rightarrow$ Tự động sao chép các file mẫu `.mdc` từ `rules/_template/` sang thư mục `rules/{stack}/` của dự án và báo cho lập trình viên biết để điền các convention riêng (nếu có).
3b. **Module registry (`docs/modules.yaml`):** copy `templates/modules.template.yaml`, liệt kê module thật (key, PREFIX, paths code, aliases). Repo đã có `docs/work/` → chạy `bash scripts/work.sh migrate` (dry-run) và đặt `work_items_strict: false` tới khi migrate xong (skill `work-tracker` §D).
3b2. **Static checks (`_global/static-analysis`):** dò tool đã cài (package.json, composer.json, go.mod…), chạy thử từng lệnh, ghi lệnh chạy được vào `static_checks`. Không có tool nào → báo user, không tự cài.
3b3. **Mẫu code (`_global/codebase-shape`):** đọc code, đề xuất 2–3 "mẫu nên theo" và "mẫu cấm chép" kèm `file:line`, cùng 3–5 luồng sống còn → ghi vào `docs/principles.md` (từ `templates/principles-template.md`), user xác nhận.
3c. **CodeGraph (tùy chọn, `_global/code-navigation`):** hỏi user có muốn cài không; đồng ý → `npm i -g @colbymchenry/codegraph`, `codegraph telemetry off` (hoặc để user chọn bật), `codegraph install`, `codegraph init`, thêm `.codegraph/` vào `.gitignore`. Không → bỏ qua, kit dùng grep.
4.  **Cài đặt Git Hooks:**
    *   Thực thi lệnh shell cài đặt Git Hook chặn AI-spam:
        ```bash
        bash scripts/hooks/install-hooks.sh
        ```
4b. **Branch flow (`rules/_global/git-safety.mdc`):**
    *   Hỏi user: *"Nhánh production là `master` hay `main`? Nhánh tích hợp để QC tên gì (`test`/`dev`)?"* → điền block `git:` (`production_branch`, `integration_branch`) trong `project-context.yaml`.
    *   Copy từ kit (plugin root) vào repo project: `scripts/validate-branch-flow.sh`, `scripts/audit-branch-flow.sh` (+ `scripts/governance-check.sh` nếu dùng full gate), `templates/ci/branch-flow.yml` → `.github/workflows/branch-flow.yml`, `templates/ci/back-merge.yml` → `.github/workflows/back-merge.yml`, và `templates/ci/github-quality.yml` → `.github/workflows/quality-gates.yml` (Lớp 2 Quality Gates). Copy thêm `scripts/validate-static.sh`. Repo GitLab (có `.gitlab-ci.yml`) → dùng `templates/ci/gitlab-quality.yml` và làm theo hướng dẫn đầu file. CI khác → báo user tự chuyển, không bịa cấu hình.
    *   Kiểm tổng thể: `git fetch origin --prune` rồi chạy `bash scripts/audit-branch-flow.sh` (chỉ đọc) — báo user từng mục ✗/⚠.
        - Chưa có nhánh tích hợp → **hỏi user** trước khi tạo (`git push origin origin/<production>:refs/heads/<integration>`), không tự push.
        - WARN "thiếu N commit" → hướng dẫn back-merge 1 lần qua PR (skill `git-workflow` E), không tự merge.
    *   Việc chỉ user làm được (agent KHÔNG làm, chỉ liệt kê trong báo cáo): bật branch protection cho production + tích hợp (bắt buộc PR, ≥1 review, cấm push thẳng/force push), đặt job `branch-flow` là required check, tạo secret `BACK_MERGE_TOKEN` nếu muốn bot back-merge thẳng.
5.  **Tạo File `CLAUDE.md` ở Root:**
    *   Tự động tạo file `CLAUDE.md` ở root dự án thật bằng cách điền thông tin stack, cấu trúc thư mục phát hiện được và các lệnh build/test/run phổ biến lấy từ `package.json` hoặc cấu hình build (sử dụng template `templates/context-engineering/03-claude-md-template.md`).
6.  **Chạy Kiểm Tra Tổng Thể (Self-validation):**
    *   Chạy kiểm định tính hợp lệ của stack rules:
        ```bash
        bash scripts/validate-stack.sh
        ```
    *   Báo cáo trạng thái setup thành công cho lập trình viên.

# Output
- File `project-context.yaml` hoàn chỉnh được tạo ở root dự án. Có `agent_models.profile` (+ `overrides` nếu user yêu cầu).
- Thư mục rules stack `rules/{stack}/` chứa các files `.mdc` mẫu.
- Git Hooks đã được cài đặt và liên kết (symlinked).
- File `CLAUDE.md` cấu hình sẵn các lệnh build/test cho Agent.
- Branch flow: block `git:` trong `project-context.yaml`, `scripts/validate-branch-flow.sh` + 2 workflow CI trong repo, kết quả `audit-branch-flow.sh`, và danh sách việc user cần bật trên GitHub (branch protection, required check, `BACK_MERGE_TOKEN`).
# Failure recovery

- Không detect được stack: hỏi user, không tự tạo convention.
- Hook/config hoặc stack rule thiếu: dừng tại gate tương ứng và báo file cần bổ sung.

# Pressure scenarios

- **“Copy kit rồi chạy luôn”:** vẫn phải xác nhận stack, test runner và branch flow.
- **“Không cần hỏi config”:** ghi giá trị chưa biết là pending, không điền placeholder thành sự thật.
