---
name: uniclass-mode
description: Cửa vào duy nhất để chạy một task theo playbook của Uniclass Workflow. Use when user muốn agent tự điều phối feature, fast-track, bugfix, hotfix, solo-dev, refactor, performance hoặc QC.
keywords: [uniclass-mode, kit-mode, autopilot, tự điều phối, cứ làm đi, đừng hỏi, tự làm hết, poteto, poteto-mode]
not_for: [câu hỏi hoặc đánh giá không cần sửa code, deploy production, merge PR]
requires_rules:
  - _global/autonomy
  - _global/code-navigation
  - _global/git-safety
  - _global/agent-models
  - _global/work-items
on_success: []
on_failure: [debugging]
---

# Purpose

Đưa một yêu cầu vào đúng playbook rồi điều phối các skill hiện có tới trạng thái sẵn sàng review. Đây là orchestration layer, không thay thế `canonical-flow.md`, work item, branch safety hoặc governance.

# Playbook selector

| Playbook | Khi dùng | Chuỗi chính |
|---|---|---|
| `feature` | Behavior mới hoặc thay đổi lớn | `product-discovery` → `spec-driven-development` → `bdd-specification` → `tech-docs` → `writing-plans` → `spec-analyze` → `executing-plans` → `code-review` → `design-freeze` → `qc-automation` |
| `fast-track` | Config/copy/UI nhỏ, không đổi behavior chính | `writing-plans` rút gọn → `tdd`/`executing-plans` → `code-review` → `shipping` |
| `bugfix` | Bug chưa phải production incident | `bug-flow` → `debugging` → `tdd` → `code-review` → `qc-automation` |
| `hotfix` | Production incident | `bug-flow` → repro test → `debugging` → `tdd` → focused `code-review` → `shipping` |
| `solo-dev` | Một Dev tự làm cả product/tech/QC | mini brief → acceptance criteria → tech check → `design-freeze` self-review → `tdd` → verification |
| `refactor` | Không đổi behavior | `refactoring` → `tdd` → `code-review` |
| `performance` | Có triệu chứng hoặc số đo hiệu năng | `performance-optimization` → `code-review` → verification |
| `qc` | QC nhận BDD đã chốt | `design-freeze` → `qc-automation` |

# Steps

1. Nêu lại mục tiêu và thay đổi nhỏ nhất đạt được nó.
2. Đọc hoặc tạo work item trước khi thực thi; nối branch theo `git-workflow`.
3. Chọn đúng một playbook. Nếu yêu cầu là feature mới, không tự chuyển sang hotfix chỉ vì gấp.
4. Chạy các skill theo `canonical-flow.md` và cập nhật `_context.md` sau mỗi checkpoint.
5. Khi cần delegate, dùng agent chuyên biệt hoặc `agents/uniclass-agent.md`; subagent phải đọc `_context.md` và chỉ đọc dependency được khai báo.
6. Sau mỗi task, kiểm điều kiện an toàn bằng test/lint/runtime evidence. Không coi report của subagent là bằng chứng.
7. Trước khi kết thúc, chạy `verification-before-completion` và `scripts/governance-check.sh` khi scope yêu cầu governance.
8. Tạo commit/PR nếu autonomy cho phép; không merge, deploy hoặc thao tác dữ liệu thật.

# Autonomy boundary

`guided` là mặc định. `auto` chỉ bỏ bước chờ người ở các hành động đảo ngược được; vẫn dừng trước merge, deploy production, xoá dữ liệu, secret và thay đổi quyền truy cập.

# Output

Báo cáo ngắn gồm: playbook đã chọn, artifact đã đổi, verification đã chạy, quyết định tự chọn cần review và việc còn block.

# Pressure scenarios

| Áp lực | Phản ứng đúng |
|---|---|
| “Cứ làm hotfix vì feature này gấp” | Phân biệt feature mới với production incident; dùng fast-track nếu không phải bug production |
| “Bỏ spec để nhanh” | Chỉ bỏ phần standard khi fast-track hợp lệ; vẫn giữ acceptance criteria và verification |
| “Subagent báo DONE” | Tự đọc diff và chạy verification trước khi cập nhật state |
| “Auto thì merge luôn” | Không merge/deploy; chỉ đưa PR tới trạng thái review-ready |
# Inputs

- User request và repo instructions.
- Work item state hoặc thông tin đủ để tạo work item mới.
- Playbook phù hợp: `feature`, `fast-track`, `bugfix`, `hotfix`, `solo-dev`, `refactor`, `performance`, hoặc `qc`.

# Failure recovery

- Không phân loại được playbook: dùng `product-discovery`/`brainstorming`, không chạy autopilot mù.
- Gate fail: dừng ở gate, cập nhật state và chuyển skill recovery tương ứng.
