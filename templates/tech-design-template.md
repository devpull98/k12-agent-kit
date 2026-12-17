# System & Tech Design — {UC-ID}: {Feature Name}

<!-- uc_id: {UC-ID} | bdd_version: 1.0 | status: draft -->

## 1. Bối cảnh & Ràng buộc hệ thống
<!-- 2-3 câu: bài toán cần giải, giả định tải/dữ liệu, yêu cầu consistency/latency -->
- **BDD Spec:** `docs/specs/bdd/{UC-ID}.feature` (SC: ...)
- **Scale & Latency assumptions:** QPS dự kiến, kích thước dữ liệu, SLA p95
- **Consistency & Blast radius:** Strong vs Eventual; nếu thành phần này lỗi thì ảnh hưởng tới đâu?

---

## 2. Phương án Kiến trúc & ADR (quyết định khó đảo)
<!-- So sánh 2-3 hướng thiết kế trước khi chốt. Bỏ qua nếu thay đổi hiển nhiên. -->
| # | Phương án | Ưu điểm | Nhược điểm / Trade-off | Chọn? |
|---|-----------|---------|------------------------|-------|
| 1 | ... | ... | ... | ✓ |
| 2 | ... | ... | ... | |

- **ADR:** Chọn phương án #1 vì ...; loại bỏ #2 vì ...; hệ quả chấp nhận: ...

---

## 3. Luồng dữ liệu & Module / Layer Map
<!-- Vẽ luồng chính (mermaid nếu nhiều thành phần). Port vs Adapter theo _global/solid (DIP). -->
| Layer | Module / File | Trách nhiệm (SRP) | Phụ thuộc |
|-------|--------------|-------------------|-----------|
| Controller / Handler | {module}/controller/ | HTTP/Event in-out, validate, map DTO | Use case port |
| Use case / Domain | {module}/service/ | Nghiệp vụ lõi (1 lý do đổi) | Port repo/clock/external |
| Port | {module}/.../port | Interface | không |
| Adapter | {module}/repository/ | ORM / Cache / HTTP / Queue client | Port + driver |

---

## 4. Data Model & Access Patterns (nếu có DB change)

### Query patterns chính
- Q1: `...` (tần suất cao/thấp → index `idx_...`)

### New table / collection: `{table_name}`
| Field | Type | Nullable | Index / Constraint | Mô tả |
|-------|------|----------|--------------------|-------|
| id | BIGINT PK | No | PK | |
| ... | | | | |

### Migration & Backward Compatibility
```sql
-- Forward-only / expand-contract (không lock bảng lớn, backfill trước NOT NULL)
ALTER TABLE {table} ADD COLUMN {col} {type};
CREATE INDEX idx_{table}_{col} ON {table}({col});
```
- **API Versioning / Rollback:** Có breaking change cho client cũ không? Rollback code có chạy được với schema mới không?

---

## 5. Contracts (API / Events / External — chỉ điền mục có dùng)

### 5.1 API Endpoint: `POST /api/{resource}`
- **Auth / RBAC:** JWT / Role: ...
- **Request:** `{ "field": "string (required)" }`
- **Response 200:** `{ "code": 200, "data": { ... } }`
- **Errors:** `400 INVALID_REQUEST` · `401 UNAUTHORIZED` · `404 NOT_FOUND` · `409 CONFLICT` · `500 SYSTEM_ERROR`

### 5.2 Events / Messages: `{topic-name}`
- **Producer → Consumer:** ...
- **Schema:** `{ "eventType": "...", "payload": { ... }, "timestamp": "ISO-8601" }`
- **Idempotency & Ordering:** Key chống trùng, xử lý out-of-order.

### 5.3 External Services
- **Service / Protocol:** ...
- **Timeout / Retry / Fallback:** Connect/Read timeout, exponential backoff, circuit breaker, fallback khi sập.

---

## 6. Concurrency, State & Failure Modes
<!-- Phần quan trọng nhất để hệ thống không hỏng trên production -->
- **Transaction boundary:** Thao tác nào nằm trong 1 DB transaction? Thao tác nào tách async/outbox?
- **Concurrency & Race condition:** 2 request song song vào cùng resource → dùng unique constraint / optimistic lock (`version`) / distributed lock / idempotency key?
- **Partial failure & Recovery:** Nếu bước giữa fail (VD: ghi DB xong nhưng publish event/gọi API ngoài lỗi) → trạng thái dữ liệu thế nào, retry/compensate ra sao?

---

## 7. Performance, Caching, Security & Observability
- **Caching (`_global/caching`):** Key format, TTL, trigger invalidation, chống cache stampede.
- **Performance (`_global/performance-baseline`):** Rate limit, pagination/giới hạn kích thước response, tránh N+1.
- **Security (`_global/security-baseline`):** AuthZ check ở tầng domain, bảo vệ PII/secret, input validation.
- **Observability (`_global/observability`):** Structured log (correlation ID), metric chính (latency/error rate), alert khi vượt ngưỡng.

---

## 8. Technical Open Questions
- [ ] ...

---

## 9. System Design Review Checklist
- [ ] Quyết định khó đảo đã có so sánh trade-off / ADR chưa?
- [ ] Module boundary sạch (SOLID, không God service, không circular dependency)?
- [ ] Index khớp query pattern thực tế; migration zero-downtime & tương thích ngược?
- [ ] Race condition, idempotency, transaction boundary và partial failure đã có phương án?
- [ ] Timeout / Retry / Fallback cho external call đã có số cụ thể?
- [ ] Cache invalidation, rate limit, authZ và observability (log/metric) đã đầy đủ?
