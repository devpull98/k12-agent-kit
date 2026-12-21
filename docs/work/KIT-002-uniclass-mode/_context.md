---
id: KIT-002
title: "Uniclass mode orchestration"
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
relates_to: [KIT-001]
supersedes: []
prs: []
last_skill: executing-plans
next_skill: code-review
dev_selftest: pending
qc_status: na
design_freeze: false
freeze_artifact: ""
---
# KIT-002 — Uniclass mode orchestration

## Spec anchor
- **File:** [docs/specs/modules/kit/uniclass-mode.md](../../specs/modules/kit/uniclass-mode.md)
- **Sections:** Requirements, Acceptance criteria

## Constraints
| Cấm / giới hạn | Lý do |
|---|---|
| Không copy Cursor-specific model slugs | Model availability khác theo runtime |
| Không merge/deploy tự động | Giữ safety boundary |
| Không tạo pipeline song song | Reuse canonical flow và skill hiện có |

## Read order
1. `_context.md`
2. `docs/specs/modules/kit/uniclass-mode.md`
3. `skills/uniclass-mode/SKILL.md`
4. `agents/uniclass-agent.md`
5. `router.yaml`

## Dependencies
- **Rules:** `rules/_global/autonomy.mdc`, `rules/_global/agent-models.mdc`, `rules/_global/git-safety.mdc`
- **Workflow:** `workflows/canonical-flow.md`

## Impact radius
- **Stores:** none
- **Messaging:** none
- **APIs:** none
