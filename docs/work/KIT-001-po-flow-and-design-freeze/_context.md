---
id: KIT-001
title: "PO delivery flow and Design Freeze"
type: feature
status: in-progress
priority: P1
modules: [kit]
track: standard
phase: implement
created: 2026-12-21
updated: 2026-12-21
closed: ""
assignee: ""
jira: ""
fixes: []
relates_to: []
supersedes: []
prs: []
last_skill: writing-plans
next_skill: executing-plans
dev_selftest: pending
qc_status: na
design_freeze: false
---
# KIT-001 — PO delivery flow and Design Freeze

## Spec anchor
- **File:** [docs/specs/modules/kit/po-delivery-and-design-freeze.md](../../specs/modules/kit/po-delivery-and-design-freeze.md)
- **Sections:** Objective, Requirements, Acceptance criteria

## Constraints
| Cấm / giới hạn | Lý do |
|---|---|
| Không tích hợp Jira/Confluence | Giữ scope local-first |
| Không tự approve artifact | Freeze phải do người phụ trách duyệt |
| Không thay branch policy | Không trộn governance concerns |

## Read order
1. `_context.md`
2. `plan.md`
3. `checklist.md`
4. `docs/specs/modules/kit/po-delivery-and-design-freeze.md`
5. `skills/po-delivery-flow/SKILL.md`
6. `skills/design-freeze/SKILL.md`
7. `scripts/validate-context-state.sh`

## Dependencies
- **Rules:** `rules/_global/work-items.mdc`, `rules/_global/context-engineering.mdc`
- **Workflow:** `workflows/canonical-flow.md`

## Impact radius
- **Stores:** none
- **Messaging:** none
- **APIs:** none
