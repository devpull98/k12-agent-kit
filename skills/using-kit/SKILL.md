---
name: using-kit
description: Kỷ luật bootstrap của kit — BẮT BUỘC kiểm skill trước MỌI hành động (kể cả câu hỏi làm rõ). Được hook session-start nạp sẵn. Use when bắt đầu session, nhận yêu cầu mới, hoặc sắp hành động mà chưa chọn skill.
keywords: [using kit, bootstrap, chọn skill, which skill, skill nào]
not_for: [thực thi task — skill này chỉ quy định cách chọn và tuân thủ skill]
requires_rules:
  - _global/governance
on_success: []
on_failure: []
---

# Purpose
Biến skill từ "gợi ý" thành **quy trình bắt buộc**. Nếu có ≥1% khả năng một skill áp dụng cho việc đang làm → load skill đó và làm theo. Không thương lượng, không "lần này thôi".

# Thứ tự ưu tiên chỉ dẫn
1. **User** (yêu cầu trực tiếp, `CLAUDE.md`, `docs/principles.md`) — cao nhất.
2. **Kit** (skill, rule, canonical flow, governance script) — ghi đè hành vi mặc định của agent.
3. **Hành vi mặc định** của agent — thấp nhất.

User nói "bỏ qua TDD lần này" → làm theo user, ghi lý do vào `_context.md`. Agent tự thấy "không cần TDD" → **không được**.

# Mức tự chủ
Dòng `Autonomy:` ở đầu phiên. `auto` → có việc cần thực thi thì **luôn** load `uniclass-mode` trước (kể cả bug nhỏ) và đi tới commit + PR — bật `auto` nghĩa là user đã yêu cầu commit/push nhánh làm việc; mọi bước hỏi/xin duyệt trong skill được thay theo `_global/autonomy`. Vẫn dừng trước merge, deploy, dữ liệu thật, secret.

# Steps (trước mỗi phản hồi)
1. Có work item cho việc này? (branch `<type>/<ID>-…` hoặc `docs/work/INDEX.md`) → đọc `docs/work/<ID>-<slug>/_context.md` TRƯỚC, nối tiếp `next_skill`. Chưa có → `work-tracker` tạo item trước khi làm.
2. Khớp intent với `router.yaml` (hook `route-hint` đã gợi ý — vẫn tự kiểm `not_for_skills`).
3. Chọn skill theo thứ tự: **process skill trước** (brainstorming, debugging, clarify-spec) → **execution skill sau** (tdd, executing-plans, tech-docs).
   - "Làm feature X" → brainstorming trước, không nhảy vào code.
   - "Sửa bug Y" → debugging trước, không sửa đoán.
4. Load skill (Skill tool) rồi **đọc mọi file trong `requires_rules`** (`rules/<tên>.mdc` ở project, không có thì ở thư mục kit; `cat` một lần, đã đọc trong phiên thì thôi) — Skill tool không tự nạp rule. **Thông báo**: "Đang dùng skill `<name>` để <mục đích>".
5. Skill có checklist → tạo todo cho TỪNG mục, làm tuần tự.
6. Trước khi tuyên bố xong bất cứ thứ gì → `verification-before-completion`.
7. Xong skill → `bash scripts/work.sh set <ID> status=… phase=… last_skill=… next_skill=…` theo `on_success`, rồi `work.sh index`.

# Red flags — dừng lại, bạn đang tự biện hộ

| Suy nghĩ | Thực tế |
|----------|---------|
| "Chỉ là câu hỏi đơn giản" | Câu hỏi cũng là task. Kiểm skill. |
| "Để xem code trước đã" | Skill nói CÁCH xem. Kiểm skill trước. |
| "Cần thêm context đã rồi chọn skill" | Kiểm skill trước khi hỏi/khám phá. |
| "Việc này không cần quy trình" | Việc "đơn giản" là nơi giả định sai gây hại nhất. |
| "Skill này overkill" | Đã có skill thì dùng. Fast track có sẵn cho việc nhỏ. |
| "Mình nhớ skill này rồi" | Skill thay đổi theo version. Đọc bản hiện tại. |
| "Làm nhanh 1 cái trước đã" | Không hành động nào trước khi kiểm skill. |
| "Spec rõ rồi, khỏi BDD" | Track chọn theo tiêu chí trong canonical-flow hoặc do user, không phải cảm giác. |
| "Test pass rồi, xong" | Chưa chạy lại trong message này = chưa có bằng chứng. |

# Loại skill
- **Rigid** (tdd, debugging, verification-before-completion, governance gate): làm đúng từng bước, không "thích nghi" bỏ kỷ luật.
- **Flexible** (brainstorming, product-discovery, tech-docs): áp nguyên tắc theo ngữ cảnh.

# Output
- Mỗi task bắt đầu bằng 1 dòng: skill nào đang dùng và vì sao (hoặc "không skill nào khớp — fallback: <lý do>").
# Inputs

- User request, repo instructions và trạng thái work item đang mở.
- `router.yaml`, canonical flow và skill/rule liên quan.

# Failure recovery

- Không có route match: fallback quét skill và nêu lý do chọn; không tự bỏ qua bootstrap.
- Skill/rule bị thiếu: dừng và báo file cần tạo, không bịa convention.

# Pressure scenarios

- **“Chỉ trả lời một câu hỏi, khỏi chọn skill”:** vẫn chọn skill nếu câu hỏi có thể dẫn đến hành động.
- **“Lần này bỏ gate”:** chọn fast/hotfix đúng rule, không vô hiệu hóa governance.
