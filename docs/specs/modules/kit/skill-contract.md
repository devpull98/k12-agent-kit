# Skill contract — KIT-003

## Goal

Người mới đọc một skill có thể biết ngay khi nào dùng, cần artifact nào, phải làm gì, output nào được xem là đạt và xử lý thế nào khi bị block.

## Scope

- Chuẩn hóa skill legacy theo các section `Purpose`, `Inputs`, `Steps`, `Output`, `Failure recovery`, `Pressure scenarios`.
- Giữ nguyên routing và rule references trừ khi route cũ sai hoặc trỏ tới skill không tồn tại.
- Bổ sung template và global rule làm source of truth cho việc viết skill mới.

## Non-goals

- Không thay đổi business convention trong `rules/`.
- Không đổi canonical flow hoặc nghĩa của các gate.
- Không commit/push/merge.

## Acceptance criteria

- [ ] Sáu skill legacy có format mới và không còn section `Problem` thay cho `Purpose/Inputs/Steps`.
- [ ] Template mô tả đủ frontmatter, body và pressure scenarios.
- [ ] Global skill contract được `writing-skills` tham chiếu.
- [ ] Router/on_success/on_failure không có dangling reference.
- [ ] `git diff --check` sạch và custom contract check pass.
