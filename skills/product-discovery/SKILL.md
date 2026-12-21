---
name: product-discovery
description: Tìm hiểu product và codebase đủ sâu để viết spec/design mà không đoán. Use khi onboarding repo, vào module lạ hoặc trước Product Brief/Tech Design.
keywords: [product discovery, codebase, explore, tìm hiểu, onboarding, module, architecture]
not_for: [debug lỗi cụ thể, viết code, review PR]
on_success: [brainstorming, spec-driven-development]
on_failure: []
requires_rules:
  - _global/code-navigation
  - _global/skill-contract
---

# Purpose

Tạo bản đồ ngắn gọn về mục tiêu sản phẩm, module, request/data flow, dependency, test và vận hành để người tiếp theo có thể viết spec hoặc thiết kế mà không mò mẫm.

# Inputs

- Repo root và `project-context.yaml` nếu có.
- Câu hỏi cần trả lời hoặc module/feature cần khảo sát.
- Thời lượng: quick scan 15 phút hoặc deep dive khi cần implement/design.

# Steps

1. Đọc README, entrypoint và project config; ghi product purpose, user/role và stack.
2. Xác định source dirs theo `project-context.yaml` hoặc config build; lập module map và ownership sơ bộ.
3. Trace một luồng thật từ entrypoint → use case/service → repository/external → response/event; ghi file:line và async boundary.
4. Kiểm data model, persistence/query pattern, error handling, auth, cache, config và external dependency liên quan.
5. Kiểm test/QC, CI/CD, observability và deployment đủ để biết cách verify thay đổi.
6. Với deep dive, trả lời thêm: module boundary, migration risk, concurrency, performance target, rollback và các pattern nên theo/tránh chép.
7. Đối chiếu phát hiện với code thật; đánh dấu `unknown` thay vì suy đoán. Lưu summary vào work item hoặc artifact được chỉ định.

# Output

Quick scan tối thiểu:

```text
Product / users / stack
Modules và entrypoints
Một request/data flow có file:line
Dependencies, test command, deploy/monitoring
Unknowns và rủi ro cần hỏi
```

Deep dive thêm module map, feature ownership, data model, performance baseline, test strategy và các link source. Kết thúc bằng lựa chọn `brainstorming` hoặc `spec-driven-development`.

# Failure recovery

- Không tìm thấy entrypoint/module: hỏi user scope và dùng code navigation theo rule, không glob toàn repo vô hạn.
- Code và docs mâu thuẫn: ghi cả hai nguồn, ưu tiên behavior chạy thật và tạo câu hỏi clarification.
- Phát hiện bug trong lúc khảo sát: không sửa trong discovery; tạo work item rồi chuyển `debugging`/`bug-flow`.

# Pressure scenarios

- **“Chỉ cần hiểu nhanh, bỏ qua test/deploy”:** quick scan được phép rút gọn, nhưng phải ghi unknown và không tuyên bố đủ context cho design nếu chưa kiểm contract.
- **“Đoán theo framework quen thuộc”:** chỉ kết luận khi có file:line hoặc config chứng minh; phần chưa biết ghi `unknown`.
