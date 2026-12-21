---
name: performance-optimization
description: Đo và tối ưu hiệu năng bằng số liệu baseline → thay đổi nhỏ → đo lại. Use when có báo cáo chậm, N+1, CPU/DB tăng hoặc feature sắp chịu tải cao.
keywords: [performance, tối ưu, chậm, n+1, latency, query, payload, cache]
not_for: [bug correctness chưa rõ — dùng debugging]
on_success: [code-review]
on_failure: [debugging]
requires_rules:
  - _global/performance-baseline
  - _global/caching
  - _global/skill-contract
---

# Purpose

Giảm bottleneck có đo lường, giữ behavior và không biến tối ưu hóa thành thay đổi kiến trúc không cần thiết.

# Inputs

- Work item, SLA/target và đường chạy cần tối ưu.
- Baseline: latency/throughput, số query, CPU/memory hoặc profile tương ứng.
- Test/benchmark có thể chạy lặp lại.

# Steps

1. Ghi target và baseline với số lần chạy, dữ liệu, môi trường và độ nhiễu.
2. Profile để xác định bottleneck thật; kiểm tra code path có thực sự chạy và cache có làm sai phép đo không.
3. Chọn một thay đổi nhỏ nhất. Với vòng lặp có query, ưu tiên bulk query; chỉ lấy trường cần dùng thì dùng projection.
4. Nếu thêm cache: thiết kế key/TTL/invalidation, single-flight, giới hạn key và metric hit/miss trước khi code.
5. Viết/điều chỉnh benchmark hoặc test bảo vệ behavior và boundary.
6. Đo lại cùng điều kiện. Chỉ kết luận khi cải thiện vượt nhiễu; nếu không cải thiện thì revert/ghi lại.
7. Chạy static checks, test liên quan và review diff; ghi số liệu trước/sau vào work item.

# Output

- Baseline và kết quả sau thay đổi, cùng điều kiện đo.
- Diff tối thiểu, test/benchmark và rủi ro vận hành (cache, migration, rollback).

# Failure recovery

- Chưa có baseline: dừng tối ưu và tạo bước đo.
- Số liệu không lặp lại: giảm nhiễu hoặc giữ nguyên code, không tuyên bố cải thiện.
- Thay đổi ảnh hưởng behavior: quay về `tdd`/`debugging` và cập nhật scope.

# Pressure scenarios

- **“Release hôm nay, cứ thêm cache”:** chỉ làm nếu có metric, TTL, invalidation và rollback; nếu không, chọn query/payload fix có thể chứng minh.
- **“Giảm 1 ms theo cảm giác”:** yêu cầu benchmark cùng input và độ nhiễu; không merge khi chưa có chênh lệch đáng tin.
