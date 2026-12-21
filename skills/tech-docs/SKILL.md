---
name: tech-docs
description: Thiết kế hệ thống & viết tech design document (Architecture/ADR, Module Boundary, Data Model, API/Events, Failure Modes, Concurrency, Caching/Scale) từ BDD spec trước khi code. Use when bắt đầu feature mới ở Standard Track hoặc có thay đổi kiến trúc/API/DB/luồng dữ liệu.
keywords: [tech design, system design, architecture, adr, trade-off, api contract, db schema, technical spec, thiết kế kỹ thuật, thiết kế hệ thống, endpoint, migration]
not_for: [thay đổi nhỏ fast-track không đổi kiến trúc/contract, refactor nội bộ không đổi behavior]
on_success: [writing-plans]
on_failure: [bdd-specification]
requires_rules:
  - _global/context-engineering
  - _global/solid
  - _global/caching
  - _global/performance-baseline
  - _global/error-handling
  - _global/observability
  - "{stack}/architecture"
---

# Purpose
Thiết kế **đúng hệ thống** trước khi viết dòng code đầu tiên — chốt kiến trúc, ranh giới module, mô hình dữ liệu, xử lý lỗi/đồng thời và trade-off để tránh sửa kiến trúc tốn kém khi đã implement.

# Inputs
- BDD spec (`docs/specs/bdd/{UC-ID}.feature`) hoặc Product Brief đã chốt scope
- Codebase hiện tại (module structure, entity, hạ tầng DB/cache/queue)
- Stack rules (`{stack}/architecture`) + global baselines (`solid`, `caching`, `performance-baseline`, `error-handling`, `observability`)

# Steps
1. **Đọc BDD & xác định ràng buộc hệ thống**: Liệt kê UC/SC trong scope, ước lượng traffic/data volume, yêu cầu độ trễ, tính nhất quán (strong vs eventual) và blast radius nếu lỗi.
2. **Đánh giá phương án & ghi ADR** (cho quyết định khó đảo: chọn DB/storage, sync vs async, ranh giới service/module, chiến lược cache):
   - So sánh 2–3 phương án kèm trade-off (đơn giản / hiệu năng / chi phí vận hành).
   - Ghi rõ: chọn gì, loại bỏ gì, vì sao, hệ quả chấp nhận.
3. **Định ranh giới Module & SOLID**:
   - Vẽ luồng dữ liệu & ranh giới trách nhiệm (port/interface vs adapter).
   - Cấm use case phụ thuộc ORM/HTTP cụ thể; không gom nhiều lý do đổi vào God service; kiểm chiều phụ thuộc (không circular).
4. **Thiết kế Data Model & Access Patterns**:
   - Schema, kiểu dữ liệu, quan hệ và **index theo đúng query pattern** (tránh full-scan / N+1).
   - Chiến lược migration an toàn (zero-downtime / expand-contract cho cột NOT NULL hoặc đổi schema bảng lớn; rủi ro cao → dùng `templates/migration-plan-template.md`).
5. **Thiết kế Contract (API / Events / External)**:
   - HTTP/gRPC endpoints (request/response/error codes/auth/versioning).
   - Events/Messages (topic, schema, producer/consumer, backward compatibility).
   - External calls (timeout, retry + backoff, circuit breaker, fallback).
6. **Phân tích Failure Modes & Concurrency**:
   - Transaction boundary (cái gì phải atomic, cái gì tách async/outbox).
   - Race condition / double-submit (optimistic/pessimistic lock, unique constraint, idempotency key).
   - Partial failure: hệ thống ở trạng thái gì nếu bước giữa lỗi? Cách phục hồi / rollback?
7. **Scalability, Caching & Observability**:
   - Cache key, TTL, cơ chế invalidation và chống stampede (`_global/caching`).
   - Rate limiting, pagination/bounding payload (`_global/performance-baseline`).
   - Log/metric/alert cốt lõi để biết hệ thống đang khỏe hay lỗi (`_global/observability`).
8. **Lưu** vào `docs/specs/tech-design/{UC-ID}-tech-design.md` theo `templates/tech-design-template.md` (bỏ qua các mục không áp dụng thay vì viết cho có).

# Output
- File tech-design đủ sâu để dev implement thẳng không phải đoán kiến trúc hay xử lý lỗi.
- Reviewer kiểm tra theo checklist thiết kế hệ thống ở cuối template trước khi qua `writing-plans`.

# Ghi chú
- Không viết code implementation trong tech-design — chỉ thiết kế, contract và quyết định kỹ thuật.
- Nếu phát hiện thiếu/mâu thuẫn behavior khi thiết kế → quay lại `bdd-specification`.
# Failure recovery

- BDD thiếu hoặc mâu thuẫn: quay `bdd-specification`.
- Không chốt được trade-off: ghi options/risk và hỏi decision owner, không giấu assumption.

# Pressure scenarios

- **“API đơn giản, bỏ failure mode”:** vẫn ghi error, timeout, retry và rollback boundary.
- **“Code trước design”:** giữ tech design tối thiểu đủ contract để tránh rework.
