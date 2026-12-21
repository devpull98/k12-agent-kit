---
name: po-delivery-flow
description: Điều phối flow PO từ discovery đến PRD, BDD, Tech Design và handoff cho QC. Use when PO bắt đầu feature, cần review/refine PRD, thống nhất nguồn chân lý, hoặc bàn giao requirement cho Dev/QC.
keywords: [po flow, product flow, prd review, review prd, refine prd, requirements handoff, bàn giao yêu cầu, nguồn chân lý]
not_for: [viết Product Brief đơn lẻ — dùng spec-driven-development, viết BDD đơn lẻ — dùng bdd-specification, thiết kế kỹ thuật đơn lẻ — dùng tech-docs]
requires_rules:
  - _global/context-engineering
  - _global/doc-scoping
  - _global/governance
on_success: [bdd-specification]
on_failure: [brainstorming]
---

# Purpose

Điều phối một flow chung cho PO, Dev và QC. Skill này không thay thế các skill chuyên môn; nó xác định artifact nào là nguồn chân lý, ai duyệt, và khi nào được chuyển bước.

# Source of truth

| Artifact | Owner | Vai trò |
|---|---|---|
| Product Brief / PRD | PO | Scope, business rules, acceptance criteria |
| BDD | PO + Dev + QC | Observable behavior, Given/When/Then |
| Tech Design | Tech Lead + Dev | Contract, data model, architecture, failure modes |
| Test Plan / Automation | QC | Verification theo scenario và Test ID |

# Steps

1. Đọc `_context.md` và xác định work item, module, track, artifact hiện có.
2. Nếu chưa có PRD/Product Brief, gọi `spec-driven-development`; không viết code.
3. Review PRD theo bốn nhóm: business terminology, acceptance criteria, business rules, integration assumptions. Các điểm chưa rõ phải ghi `[NEEDS CLARIFICATION]`, không tự đoán.
4. Refine PRD theo nhóm lỗ hổng (business, boundary, integration, data, error), không xử lý 1 danh sách lỗi dài theo kiểu từng dòng rời rạc.
5. Sau khi PO duyệt PRD, chuyển `bdd-specification`. BDD phải có Scenario ID/Test ID ổn định và cover acceptance criteria.
6. Sau khi BDD được duyệt, chuyển `tech-docs`. Tech Design phải có Contract, Data Model/Access Pattern nếu áp dụng, Failure Modes và Impact Radius.
7. Khi Tech Design được duyệt, gọi `design-freeze` trước khi QC viết test plan/automation.
8. Không chuyển sang QC nếu chưa có freeze approved. Nếu thay đổi sau freeze ảnh hưởng behavior, contract, data model hoặc test scope, revoke freeze và quay lại artifact nguồn.
9. Cập nhật `last_skill`, `next_skill`, `phase` trong `_context.md`; log một dòng vào `note.md`.

# Output

- PRD/Product Brief đã được review/refine và PO duyệt.
- BDD có Scenario ID/Test ID truy vết được.
- Tech Design có contract/data model khi cần.
- Handoff cho `design-freeze` rõ người duyệt và artifact cần freeze.

# Pressure scenarios

| Áp lực | Không được làm |
|---|---|
| “PRD dài quá, cứ viết Tech Doc luôn” | Không bỏ qua review/refine PRD và BDD |
| “QC cần test ngay” | Không mở QC trước Design Freeze |
| “AI tự hiểu business rule này” | Không biến assumption thành requirement đã duyệt |
# Inputs

- User problem, Product Brief/PRD và module work item.
- Decision owner, scope, priority, success criteria và dependency liên quan.
# Failure recovery

- Requirement chưa đủ: quay `brainstorming`/`clarify-spec`; không chuyển handoff khi còn marker mơ hồ.
- Reviewer không đồng thuận: ghi decision/risk và xác định owner, không tự coi là approved.

# Pressure scenarios

- **“PO bận, Dev tự đoán”:** dùng solo-dev playbook nhưng vẫn giữ stable truth và decision log.
- **“Bỏ freeze để QC test sớm”:** QC chỉ nhận artifact có freeze hoặc explicit risk/approval.
