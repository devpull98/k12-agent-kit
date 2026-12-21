---
name: executing-plans
description: Thực thi plan đã duyệt theo từng task, có TDD, review, ledger và verification độc lập. Use khi plan đã duyệt và spec-analyze không còn CRITICAL.
keywords: [execute plan, thực thi plan, implement plan, subagent, chạy plan]
not_for: [plan chưa duyệt, thay đổi nhỏ một file — dùng tdd]
on_success: [code-review]
on_failure: [debugging, writing-plans]
requires_rules:
  - _global/git-safety
  - _global/sdd-gate
  - _global/agent-models
  - _global/skill-contract
  - "{stack}/architecture"
---

# Purpose

Đưa approved plan tới branch sẵn sàng review mà không lệch spec; mỗi task đều được implement, review, verify và ghi vết.

# Inputs

- `_context.md`, approved `plan.md`, linked spec/tech design và `docs/principles.md`.
- Feature branch hợp lệ, baseline test và lệnh `Verification:` của từng task.
- `project-context.yaml` để chọn stack rules/model profile.

# Steps

1. Chọn `inline` cho tối đa 3 task scope rõ; chọn `subagent` cho standard track hoặc từ 4 task. Ghi mode và base SHA.
2. Tạo branch từ production branch; chạy baseline; đọc `_context.md` → `plan.md` → spec; tạo todo cho từng `T0xx`.
3. Mỗi task: implement theo TDD → review spec compliance → review code quality → chạy verification độc lập → ghi `note.md`.
4. Chỉ chấp nhận status `DONE`, `DONE_WITH_CONCERNS`, `NEEDS_CONTEXT`, `BLOCKED`; không ép retry khi thiếu context hoặc plan sai.
5. Fix loop tối đa 3 vòng; quá giới hạn thì ghi finding/ruling vào ledger và báo user.
6. Khi mọi task done: whole-branch review, full suite/build/governance check, cập nhật state và chuyển `code-review`.

# Output

- Branch feature; mọi `T0xx` có status và ledger.
- `note.md` ghi command + kết quả verification.
- State block `phase: review`, `next_skill: code-review`, `dev_selftest: pass|fail`.

# Failure recovery

- Baseline đỏ: dừng, ghi lỗi có sẵn, không trộn với task mới.
- Thiếu context/vượt scope: `NEEDS_CONTEXT` hoặc `BLOCKED`; quay `writing-plans` khi cần.
- Verification fail: chuyển `debugging`/`tdd`; không đặt `dev_selftest: pass`.

# Pressure scenarios

- **“Cứ chạy hết plan, review sau”:** mỗi task phải review và verify trước task tiếp theo.
- **“Deadline gấp, bỏ ledger/governance”:** dùng fast track nếu hợp lệ, nhưng giữ branch safety, verification và ghi escape hatch.
