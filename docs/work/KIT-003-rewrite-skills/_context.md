---
id: KIT-003
type: chore
status: in_progress
phase: review
modules: [kit]
track: standard
links:
  spec: docs/specs/modules/kit/skill-contract.md
  template: templates/skill-template.md
state:
  dev_selftest: na
  qc_status: na
  design_freeze: false
  freeze_artifact: null
  last_skill: writing-skills
  next_skill: verification-before-completion
---

# KIT-003 — Rewrite legacy skills

## Entry point

Đọc file này trước khi tiếp tục task. Chỉ đọc các artifact được link ở frontmatter.

## Constraints

- Giữ nguyên routing/gate behavior.
- Không sửa convention stack trong đợt này.
- Không commit hoặc push.

## Working notes

- Đã rewrite 6 skill legacy có format mơ hồ.
- Đã thêm skill contract và template.
