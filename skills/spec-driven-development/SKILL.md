---
name: spec-driven-development
description: Viết feature Product Brief (scope, boundaries, success criteria) trước BDD. Use when bắt đầu feature mới standard track, requirement chưa rõ, hoặc task tốn hơn 30 phút implement.
keywords: [spec, requirement, acceptance criteria, specify, success criteria]
not_for: [sửa lỗi 1 dòng, task tự mô tả rõ scope]
on_success: [clarify-spec, bdd-specification]
on_skip: [writing-plans]
on_failure: [brainstorming]
requires_rules:
  - _global/context-engineering
  - _global/sdd-gate
  - "{stack}/architecture"
---

# Purpose
Tạo **feature Product Brief** (lớp spec 1/3): định nghĩa cái gì được xây, vì sao, boundaries, và biết khi nào "done" — trước BDD và code. Không thay thế BDD (behavior) hay tech-docs (technical contract).

# Inputs
- Thiết kế đã chốt từ brainstorming (nếu có)
- Codebase/dependency file hiện tại (để xác định stack, version)

# Steps
1. Nêu rõ giả định đang đưa ra (assumptions) trước khi viết spec — không tự điền ngầm yêu cầu mơ hồ.
2. Copy `templates/spec-template.md`, điền đầy đủ các mục (Objective, Requirements `FR-xxx`, Tech stack/commands, Project structure, Code style, Testing strategy, Boundaries, Success criteria, Open questions). Nếu project chưa có `docs/principles.md`, copy `templates/principles-template.md` và điền MUST/MUST NOT riêng của project (principles = "constitution" của project, mọi spec/plan phải tuân thủ).
3. Tập trung **WHAT/WHY**, không viết HOW (framework, API, schema để dành cho `tech-docs`).
4. Chỗ nào không suy ra được từ yêu cầu → đánh dấu `[NEEDS CLARIFICATION: <câu hỏi cụ thể>]` thay vì đoán (tối đa 3 marker quan trọng nhất; phần còn lại dùng default hợp lý và ghi vào Assumptions).
5. Quy đổi yêu cầu mơ hồ ("nhanh hơn", "tốt hơn") thành success criteria cụ thể, đo được, không phụ thuộc công nghệ.
6. Lưu spec (stable truth) vào `docs/specs/modules/<module>/<spec>.md` và thêm entry vào `docs/specs/modules/<module>/_index.md`. Nếu chưa có work item: `bash scripts/work.sh new feature <module> "<title>"` (skill `work-tracker`) — điền Spec anchor trỏ về file spec vừa lưu. Commit. Xem `rules/_global/doc-scoping.mdc`.
7. Xin user review và duyệt spec trước khi sang bước Plan/Tasks (`auto`: theo `_global/autonomy`, không chờ).
8. Sau khi Product Brief được duyệt: còn marker `[NEEDS CLARIFICATION]` hoặc feature rủi ro cao → **clarify-spec**; không → **bdd-specification** (standard track) hoặc writing-plans (fast track).
9. Coi spec là tài liệu sống: khi quyết định/scope đổi, sửa spec trước, rồi mới sửa code. Gỡ điểm mơ hồ bằng cách sửa đúng section trong file, không chạy lại cả pipeline.

# Output
- File spec đã commit, được user duyệt
- Danh sách giả định đã chốt + success criteria cụ thể, đo được
- Boundaries rõ ràng (Always/Ask first/Never) cho phần còn lại của task
# Failure recovery

- Brief còn mơ hồ: chuyển `clarify-spec`; ý tưởng chưa đủ: quay `brainstorming`.
- Scope đổi: cập nhật stable truth trước, không sửa BDD/code theo chat rời rạc.

# Pressure scenarios

- **“Feature nhỏ khỏi viết spec”:** chỉ skip theo rule fast-track; ghi non-goals và acceptance criteria tối thiểu.
- **“Viết cả tương lai”:** giữ scope hiện tại, ghi ý tưởng ngoài scope riêng.
