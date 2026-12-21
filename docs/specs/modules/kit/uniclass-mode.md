# KIT-002 — Uniclass mode orchestration

## Objective

Provide one public entry point that selects a delivery playbook while preserving the kit's existing rules, work items, branch safety and governance gates.

## Requirements

- **FR-KIT-006**: `uniclass-mode` is the canonical orchestration skill.
- **FR-KIT-007**: The mode supports feature, fast-track, bugfix, hotfix, solo-dev, refactor, performance and QC playbooks.
- **FR-KIT-008**: Existing `poteto-mode` prompts remain routable as a compatibility alias during migration.
- **FR-KIT-009**: Subagent work uses a kit-specific brief with work-item and verification constraints.

## Acceptance criteria

- **KIT-002-SC1**: `router.yaml` resolves `uniclass-mode`, `kit-mode`, and legacy `poteto-mode` to `uniclass-mode`.
- **KIT-002-SC2**: The new skill names all supported playbooks and preserves governance boundaries.
- **KIT-002-SC3**: `agents/uniclass-agent.md` defines scoped context and evidence-based handoff.
- **KIT-002-SC4**: Skill names, router references and manifests validate structurally.

## Non-goals

- Do not copy pstack's Cursor-specific manifest or model slugs.
- Do not add unattended merge/deploy behavior.
- Do not remove the existing canonical flow or governance scripts.
