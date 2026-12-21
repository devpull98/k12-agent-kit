---
id: KIT-004
type: chore
status: in_progress
phase: review
modules: [kit]
track: fast
links:
  spec: docs/specs/modules/kit/no-agent-instruction-comments.md
state:
  dev_selftest: na
  qc_status: na
  design_freeze: false
  freeze_artifact: null
  last_skill: writing-skills
  next_skill: verification-before-completion
---

# KIT-004 — No-agent-instruction-comments firewall

## Entry point

Đọc spec link ở frontmatter trước khi sửa policy.

## Constraints

- Không rewrite toàn bộ comment cũ trong repository.
- Không block comment hợp lệ giải thích constraint trong source.
- Không sửa trực tiếp `main`; branch hiện tại là `codex/no-agent-comments`.
