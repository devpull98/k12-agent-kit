---
name: code-review
description: Review diff qua hai tầng: đúng spec trước, chất lượng và rủi ro sau. Use when task sắp merge, PR cần review hoặc cần xử lý feedback review.
keywords: [review, pull request, pr, code review, merge, feedback]
not_for: [tìm root cause của bug đang chạy — dùng debugging; deploy — dùng shipping]
on_success: [qc-automation]
on_failure: [tdd]
requires_rules:
  - _global/code-navigation
  - _global/static-analysis
  - _global/testing-strategy
  - _global/security-baseline
  - _global/observability
  - _global/performance-baseline
  - _global/error-handling
  - _global/solid
  - _global/clean-code
  - _global/skill-contract
  - "{stack}/architecture"
---

# Purpose

Phát hiện thiếu behavior, regression và rủi ro quality/security/performance trước khi merge; finding phải chỉ được file:line và severity.

# Inputs

- Work item, Product Brief/BDD/Tech Design liên quan.
- Diff/PR head hiện tại, test và build command.
- Rules trong `requires_rules` và stack architecture.

# Steps

1. Xác định base/head và phạm vi diff; đọc artifact nguồn trước khi đọc code.
2. **Tầng 1 — spec compliance:** map từng FR/SC/AC với code và test. Thiếu hoặc làm thừa ngoài scope là finding block/required.
3. **Tầng 2 — quality:** kiểm correctness/error path, readability, module boundary/SOLID, security, performance, observability và test quality.
4. Kiểm tra caller/contract/DB/event khi public signature hoặc behavior thay đổi.
5. Chạy test/build/static checks trên head; không approve dựa trên report cũ.
6. Viết report theo severity: `Critical` block merge, `Required`, `Nit`, `Optional`, `FYI`; mỗi finding có evidence và hướng sửa.
7. Khi nhận feedback: reproduce/đọc code để xác nhận, sửa hoặc phản biện bằng lý do; chạy lại verification sau mỗi sửa.

# Output

- `Approved` hoặc `Change Requested`.
- Danh sách finding có `severity`, `file:line`, rule/spec tham chiếu và bằng chứng.
- Lệnh verify mới và kết quả; nếu chưa chạy được phải ghi `not verified`.

# Failure recovery

- Spec thiếu/mâu thuẫn: quay `bdd-specification`/`tech-docs`, không đoán để approve.
- Test/build fail: chuyển `tdd` hoặc `debugging`; không hạ severity để merge.
- Không đủ context: ghi `NEEDS_CONTEXT`, yêu cầu artifact cụ thể.

# Pressure scenarios

- **“PR nhỏ, approve nhanh”:** vẫn kiểm spec trước và chạy verification tối thiểu; nhỏ không miễn gate.
- **“CI đang xanh nên bỏ qua review”:** CI chỉ là một bằng chứng; review vẫn phải kiểm contract, security và diff.
