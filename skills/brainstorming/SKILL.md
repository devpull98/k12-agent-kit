---
name: brainstorming
description: Khám phá ý định người dùng và thiết kế giải pháp trước khi viết spec hoặc code. Use when bắt đầu feature/task mới, ý tưởng còn mơ hồ, hoặc chưa rõ requirement/constraint/success criteria.
keywords: [brainstorm, ideation, design, ý tưởng, requirement chưa rõ, clarify]
not_for: [bug fix có repro rõ ràng, task 1 dòng]
requires_rules:
  - _global/autonomy
on_success: [spec-driven-development]
on_failure: []
---

# Purpose
Biến ý tưởng thô thành thiết kế đủ rõ để viết spec, qua hội thoại hỏi-đáp tuần tự — không code, không scaffold trước khi có thiết kế được duyệt.

# Inputs
- Yêu cầu ban đầu của user (có thể mơ hồ)
- Codebase/context hiện tại của project (nếu đang sửa project có sẵn)

# Hard gate
KHÔNG viết code, scaffold, hay gọi skill implement nào cho tới khi thiết kế được user duyệt — kể cả việc "trông đơn giản". Việc đơn giản thì thiết kế ngắn (vài câu chốt trong chat), nhưng vẫn phải chốt. `auto`: agent tự chốt thiết kế và ghi lại theo `_global/autonomy`, bỏ chờ ở bước 3 và 5.

# Steps
1. Khảo sát context hiện tại (file, docs, commit gần đây) trước khi hỏi bất cứ gì.
2. Đánh giá phạm vi: nếu yêu cầu gộp nhiều subsystem độc lập, đề xuất tách nhỏ trước khi đi sâu.
3. Hỏi từng câu một (không hỏi dồn nhiều câu/message), ưu tiên multiple-choice, tập trung vào: mục đích, constraint, success criteria.
4. Đề xuất 2-3 hướng giải quyết kèm trade-off, có khuyến nghị rõ ràng. Nếu một hướng còn ẩn số kỹ thuật cần thực nghiệm để chốt → tách 1 spike theo `templates/spike-template.md`.
5. Trình bày thiết kế theo từng phần (architecture, components, data flow, error handling, testing), xin xác nhận sau mỗi phần.
6. Tự rà soát thiết kế: không còn placeholder/TBD, không mâu thuẫn nội bộ, phạm vi đủ nhỏ cho 1 spec, không còn câu mơ hồ. Điểm user chưa chốt được → ghi rõ để spec-driven-development đánh marker `[NEEDS CLARIFICATION]`, không tự đoán. Bám YAGNI: cắt mọi tính năng "để sau có thể cần".
7. Bàn giao cho spec-driven-development để viết spec chính thức. Khi cần chuẩn bị input cho session mới hoặc handoff, dùng `templates/context-engineering/04-session-context-card.md`.

# Output
- Thiết kế đã được user duyệt (ghi lại dưới dạng tóm tắt hoặc note, không bắt buộc file riêng nếu spec-driven-development sẽ chốt lại)
- Danh sách giả định/quyết định đã chốt, sẵn sàng đưa vào spec
# Failure recovery

- Ý tưởng chưa đủ context: chuyển `product-discovery`; requirement mơ hồ sau brainstorm: chuyển `clarify-spec`.
- User đổi mục tiêu: chốt lại decision và cập nhật artifact, không tiếp tục theo assumption cũ.

# Pressure scenarios

- **“Code luôn cho nhanh”:** dừng ở decision đủ rõ và xin/ghi approval trước khi scaffold.
- **“Hỏi hết một lần”:** hỏi từng câu có mục đích; câu chưa cần cho quyết định thì để sau.
