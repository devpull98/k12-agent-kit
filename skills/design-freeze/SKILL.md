---
name: design-freeze
description: Chốt bộ artifact PRD/BDD/Tech Design trước khi QC bắt đầu test và quản lý việc revoke freeze khi scope thay đổi. Use when cần design freeze, tech doc freeze, QC ready, hoặc handoff từ Dev sang QC.
keywords: [design freeze, freeze tech doc, qc ready, freeze document, đóng băng tài liệu, chốt tech doc, sẵn sàng QC]
not_for: [review PRD, viết BDD, thiết kế Tech Design — dùng po-delivery-flow hoặc skill chuyên môn tương ứng]
requires_rules:
  - _global/context-engineering
  - _global/doc-scoping
  - _global/governance
on_success: [qc-automation]
on_failure: [po-delivery-flow]
---

# Purpose

Tạo một checkpoint có người chịu trách nhiệm giữa Design/Development và QC. Freeze không có nghĩa là tài liệu vĩnh viễn không được sửa; mọi thay đổi sau freeze phải đi qua impact review.

# Inputs

- `_context.md` của work item.
- Product Brief/PRD đã approved.
- BDD đã approved.
- Tech Design đã approved.
- Danh sách owner/approver của PO, Tech/Dev và QC.

# Steps

1. Kiểm tra ba artifact bắt buộc tồn tại và không còn `[NEEDS CLARIFICATION]`:
   - PRD/Product Brief.
   - BDD với Scenario ID/Test ID.
   - Tech Design với Contract và Data Model nếu có.
2. Tạo hoặc cập nhật `freeze.md` trong work package, ghi path/version của từng artifact, approver, timestamp, impact review và danh sách known exclusions.
3. Xác nhận scope QC: scenario nào được test, scenario nào out-of-scope, dependency/external system nào cần mock hoặc environment thật.
4. Chỉ khi PO + Tech/Dev + QC đã xác nhận, đặt `design_freeze: true` trong `_context.md` và `freeze_artifact` trỏ tới `freeze.md`.
5. Chuyển phase sang `qc` và next skill sang `qc-automation`.
6. Khi có thay đổi sau freeze, đặt `design_freeze: false`, ghi lý do/impact vào `freeze.md`, cập nhật artifact nguồn trước, rồi chạy lại freeze.

# Freeze checklist

- [ ] PRD/Product Brief approved.
- [ ] BDD approved và có Scenario/Test ID.
- [ ] Tech Design approved.
- [ ] Contract và Data Model đã được review hoặc đánh dấu not applicable.
- [ ] QC scope và dependency đã rõ.
- [ ] Approver PO đã xác nhận.
- [ ] Approver Tech/Dev đã xác nhận.
- [ ] Approver QC đã xác nhận.

# Output

- `docs/work/<ID>-<slug>/freeze.md`.
- `_context.md` có `design_freeze: true` và `freeze_artifact`.
- Work item đủ điều kiện chuyển sang `qc-automation`.

# Pressure scenarios

| Áp lực | Cách xử lý bắt buộc |
|---|---|
| “QC cứ test trước, tài liệu sửa sau” | Giữ freeze false, trả về PO/Dev để chốt |
| “Chỉ sửa một field nhỏ thôi” | Vẫn impact review; có thể freeze lại nhanh nếu không ảnh hưởng scope |
| “Đã approve miệng trong chat” | Ghi approver vào `freeze.md`, không dựa vào trí nhớ agent |
# Failure recovery

- Artifact chưa đủ hoặc reviewer từ chối: quay `po-delivery-flow`/skill chuyên môn, không freeze giả.
- Scope đổi sau freeze: revoke freeze, impact review, cập nhật artifact rồi freeze lại.
