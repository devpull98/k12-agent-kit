---
name: debugging
description: Tìm và sửa lỗi bằng bằng chứng theo chuỗi reproduce → localize → test fail → fix → verify. Use when test fail, build lỗi, behavior sai hoặc có exception.
keywords: [debug, bug, fix, lỗi, error, exception, test failure, root cause]
not_for: [bug nhiều layer chưa biết điểm khởi phát — dùng root-cause-tracing trước]
on_success: [tdd]
on_failure: [root-cause-tracing]
requires_rules:
  - _global/error-handling
  - _global/skill-contract
---

# Purpose

Xác định root cause rồi sửa đúng điểm đó, có test chứng minh lỗi tồn tại trước fix và không tạo regression.

# Inputs

- Work item và mô tả triệu chứng/repro/log.
- File, test, build command và stack rule liên quan.
- Khả năng chạy test hoặc thêm instrumentation tạm thời.

# Steps

1. **Tạo work item hoặc mở work item hiện có.** Ghi symptom, môi trường, thời điểm và expected/actual.
2. **Reproduce.** Chạy repro tối thiểu. Nếu chưa ổn định, thêm log ở từng biên UI/API/DB/external; lỗi xuyên nhiều layer thì chuyển `root-cause-tracing`.
3. **Localize.** Lập 1 giả thuyết có file/line và lý do. Kiểm giả thuyết bằng một quan sát nhỏ; không thử nhiều thay đổi cùng lúc.
4. **Prove it.** Viết test mô phỏng bug và chạy để xác nhận **FAIL đúng vì behavior**, không phải typo/import/compile.
5. **Fix tối thiểu.** Sửa root cause, không tiện tay refactor hay thêm scope.
6. **Verify.** Chạy test repro (PASS), test liên quan, static checks, build/full suite theo project. Nếu đã thử 3 hướng mà vẫn lệch, dừng và báo user thay vì đoán tiếp.
7. **Cập nhật work item.** Ghi symptom → root cause → fix → lệnh và output verify; chuyển sang `tdd`/`code-review` theo state.

# Output

- Test regression đã từng FAIL trước fix và PASS sau fix.
- Diff tối thiểu và báo cáo root cause có `file:line`.
- Bằng chứng verify mới: command, kết quả, và các gate chưa chạy (nếu có).

# Failure recovery

- Không reproduce được: giữ trạng thái `blocked`, yêu cầu log/repro tối thiểu; không sửa mò.
- Root cause nằm ngoài module: dùng `root-cause-tracing`, ghi dependency và quay lại bước 3.
- Test fail do môi trường: tách lỗi môi trường khỏi lỗi code, không đánh dấu fix PASS.

# Pressure scenarios

- **“Hotfix ngay, không cần test”:** dùng hotfix track, nhưng vẫn cần repro test nhỏ nhất; nếu không thể chạy test phải ghi rõ rủi ro và xin quyết định.
- **“Đã sửa 2 chỗ rồi, giữ lại cho đỡ phí”:** dừng, quay về giả thuyết và bỏ thay đổi không chứng minh được root cause.
