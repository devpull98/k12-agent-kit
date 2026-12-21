---
name: bdd-specification
description: Viết BDD specification (Given/When/Then scenarios) từ yêu cầu hoặc ticket. Use when có feature mới cần xác định behavior trước khi code, hoặc khi tester cần spec để thiết kế test.
keywords: [bdd, scenario, given when then, acceptance criteria, feature spec, behavior, kịch bản]
not_for: [sửa bug nhỏ rõ ràng, refactor không đổi behavior]
on_success: [tech-docs, qc-automation]
on_failure: [spec-driven-development]
requires_rules:
  - _global/context-engineering
  - _global/sdd-gate
---

# Purpose
Tạo BDD specification làm nguồn sự thật chung giữa dev và tester — định nghĩa chính xác hệ thống phải làm gì, dưới góc nhìn hành vi người dùng, trước khi viết bất kỳ dòng code hoặc test nào.

# Inputs
- Yêu cầu / ticket / mô tả feature (dù mơ hồ)
- Context hệ thống hiện tại (nếu có)
- Spec hoặc brainstorm đã có (nếu có)

# Steps
1. **Xác định UC-ID**: Theo convention `{DOMAIN}-{NUMBER}` (xem `rules/_global/governance.mdc`). Ví dụ: `ORD-001`, `PAY-012`, `AUTH-003`. Copy `templates/bdd-template.feature` làm starting point.
2. **Xác định actors**: Ai là người dùng? (customer, staff, admin, system...)
3. **Liệt kê scenarios**: Mỗi scenario = 1 luồng hành vi cụ thể:
   - Happy path (luồng chính thành công)
   - Alternate paths (luồng thành công khác)
   - Error/edge cases (dữ liệu sai, không có quyền, timeout...)
4. **Viết Given/When/Then** cho mỗi scenario:
   - `Given` — trạng thái ban đầu / điều kiện tiên quyết
   - `When` — hành động xảy ra
   - `Then` — kết quả mong đợi (đủ cụ thể để test được)
5. **Lưu** vào `docs/specs/bdd/{UC-ID}.feature` — UC-ID nằm trong tên file, không cần metadata trong nội dung.
   ```
   ```
6. **Xin review**: Hỏi dev + tester xem scenario có đủ, có đo được không trước khi chốt.

# Output
- File `.feature` với đầy đủ scenarios
- Danh sách SC-ID (SC1, SC2...) tương ứng từng scenario để dev và tester tham chiếu
- Open questions nếu có ambiguity chưa giải quyết được

# Ghi chú
- `Then` phải đủ cụ thể để viết assertion: "hệ thống trả về 401" tốt hơn "hệ thống báo lỗi".
- Mỗi scenario chỉ test 1 behavior — không nhét nhiều hành động vào 1 `When`.
- Sau khi chốt BDD spec → chuyển sang `tech-docs` (dev) hoặc `qc-automation` (tester).
# Failure recovery

- Requirement chưa đủ: quay `clarify-spec`/`spec-driven-development`; không bịa scenario.
- Scenario mâu thuẫn: ghi conflict vào spec và dừng handoff.

# Pressure scenarios

- **“Viết nhanh vài Given/When/Then”:** vẫn map từng AC và nêu expected result cụ thể.
- **“Dev tự hiểu rồi”:** BDD vẫn là contract dùng chung cho dev/QC.
