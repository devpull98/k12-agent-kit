---
name: spec-analyze
description: Architecture & Design Review READ-ONLY trước khi implement — phản biện thiết kế hệ thống (coupling/SOLID, failure modes, concurrency, performance/cache, migration risk, security) và kiểm nhất quán Spec ↔ Tech Design ↔ Plan ↔ principles. Use when tech-docs/writing-plans vừa xong, trước executing-plans/tdd, hoặc cần review thiết kế hệ thống.
keywords: [analyze, architecture review, design review, phân tích nhất quán, consistency, cross-artifact, spec analyze, review thiết kế]
not_for: [review code đã viết — dùng code-review]
requires_rules:
  - _global/sdd-gate
  - _global/solid
  - _global/performance-baseline
  - _global/error-handling
  - _global/security-baseline
on_success: [executing-plans]
on_failure: [tech-docs, writing-plans, bdd-specification, clarify-spec]
---

# Purpose
Chặn **lỗ hổng thiết kế hệ thống** trước khi nó thành code khó sửa. Skill này phản biện kiến trúc & kiểm nhất quán giữa Spec ↔ System Design ↔ Plan **trước** khi implement.

# Nguyên tắc
- **READ-ONLY**: không sửa file nào. Chỉ xuất report + đề xuất remediation; chỉ sửa khi user duyệt (`auto`: theo `_global/autonomy`, không chờ).
- **Principles là luật**: xung đột với MUST trong `docs/principles.md` → luôn CRITICAL; sửa thiết kế/plan, không "diễn giải lại" principle.
- **Không bịa**: section/constraint thiếu → báo thiếu, không tự điền.
- **Tập trung rủi ro hệ thống**: ưu tiên lỗi kiến trúc/concurrency/data-loss hơn lỗi câu chữ. Tối đa 50 finding.

# Inputs (chỉ đọc path trong `_context.md`)
- Tech / System Design (`docs/specs/tech-design/{UC-ID}-tech-design.md`), `plan.md` (`T0xx`), BDD `.feature` (`SC{N}`), Product Brief (nếu có), `docs/principles.md`

# Detection passes (Architecture-first)
| Pass | Tìm gì |
|------|--------|
| A. Architecture & Coupling | God service, circular dependency, use case dính thẳng ORM/HTTP (vi phạm DIP), thiếu ADR cho quyết định khó đảo |
| B. Concurrency & Failure Modes | Race condition chưa có lock/unique constraint/idempotency, transaction boundary sai, partial failure không có recovery/rollback, external call thiếu timeout/retry/fallback |
| C. Data, Scale & Migration | Query thiếu index hoặc nguy cơ N+1, payload không giới hạn/không pagination, cache thiếu invalidation/TTL/anti-stampede, migration khóa bảng lớn hoặc breaking backward compatibility |
| D. Security & Boundaries | Thiếu AuthZ ở tầng domain, lộ PII/secret, input validation lỏng lẻo |
| E. Principles & Consistency | Vi phạm MUST/MUST NOT trong `docs/principles.md`, tech choice mâu thuẫn, thứ tự task ngược dependency, scenario lõi không có task (`Covers:`) |
| F. Ambiguity | Yêu cầu/NFR mơ hồ không đo được, còn placeholder `TODO`, `???`, `[NEEDS CLARIFICATION]` |

# Severity
- **CRITICAL** — nguy cơ mất/hỏng dữ liệu, lỗ hổng bảo mật/authZ, breaking migration không rollback được, vi phạm principle MUST, hoặc scenario lõi 0 coverage → **chặn implement**.
- **HIGH** — race condition / partial failure chưa xử lý, N+1 / thiếu index trên hot path, coupling nặng/God service, external call không timeout/fallback.
- **MEDIUM** — thiếu cache invalidation/observability, thiếu task NFR, edge case chưa rõ.
- **LOW** — lệch thuật ngữ, wording, dư thừa nhỏ.

# Steps
1. Đọc Tech Design, Plan, BDD, `docs/principles.md`.
2. Chạy pass A–F, gắn severity và chỉ rõ vị trí (`Tech Design §6`, `plan.md T003`, `UC-xxx.feature SC2`).
3. Xuất report (format dưới), đề xuất top remediation cụ thể, hỏi user có muốn áp dụng không (`auto`: theo `_global/autonomy`, không chờ).

# Output format
```markdown
## Architecture & Design Review — <UC-ID>
| ID | Category | Severity | Location | Summary | Recommendation |
|----|----------|----------|----------|---------|----------------|
| D1 | Concurrency | HIGH | Tech Design §6 | Chưa có idempotency key cho webhook/retry | Thêm unique constraint `(source, event_id)` |

### Spec ↔ Plan Coverage (tóm tắt)
- SC covered: x/y · Unmapped tasks: <list hoặc none> · Principles issues: <n>

### Summary
CRITICAL: n · HIGH: n · MEDIUM: n · LOW: n

### Next
CRITICAL > 0 → quay về tech-docs / writing-plans sửa trước (on_failure). Không → executing-plans.
```
- State block: `last_skill: spec-analyze`, `next_skill: executing-plans` (hoặc skill sửa lỗi)
# Failure recovery

- Có CRITICAL: quay artifact gây ra gap (`tech-docs`, `writing-plans`, `bdd-specification` hoặc `clarify-spec`).
- Không đủ source: ghi `NEEDS_CONTEXT`, không suy diễn architecture.

# Pressure scenarios

- **“Chỉ review nhanh trước code”:** design gap rẻ hơn code gap; giữ read-only gate.
- **“Plan đã viết rồi nên bỏ qua”:** plan sai vẫn phải quay lại artifact nguồn.
