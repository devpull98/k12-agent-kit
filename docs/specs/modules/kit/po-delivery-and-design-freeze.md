# KIT-001 — PO delivery flow and Design Freeze

## Objective

Make the kit usable by PO, Dev and QC as one delivery flow, with an explicit freeze point before QC starts test design.

## Scope

- Add a PO-oriented flow from product discovery through PRD review/refinement, BDD, Tech Design and traceability handoff.
- Add a Design Freeze artifact and a machine-checkable `design_freeze` state in work items.
- Block QC/ship phases when the freeze state is not approved.
- Keep existing Dev, TDD, branch and governance behavior unchanged outside the new gate.

## Requirements

- **FR-KIT-001**: A PO can start the flow with one skill and receive the next artifact and owner clearly.
- **FR-KIT-002**: The flow must distinguish PRD (product truth), BDD (behavior truth), Tech Design (system truth), and Test Plan (verification truth).
- **FR-KIT-003**: A work item entering `qc`, `ship`, or `done` must declare `design_freeze: true`.
- **FR-KIT-004**: Design Freeze must record PRD, BDD, Tech Design, approvers, frozen timestamp, and impact-review status.
- **FR-KIT-005**: If a post-freeze change affects behavior, contract, data model, or test scope, the freeze must be revoked and re-approved.

## Acceptance criteria

- **KIT-001-SC1**: Router resolves `PO flow`, `PRD review`, `refine PRD`, and `requirements handoff` to `po-delivery-flow`.
- **KIT-001-SC2**: Router resolves `design freeze`, `freeze tech doc`, and `QC ready` to `design-freeze`.
- **KIT-001-SC3**: `validate-context-state.sh` fails for a `qc`, `ship`, or `done` work item with `design_freeze` absent or false.
- **KIT-001-SC4**: The new skills include inputs, outputs, ownership, failure recovery, and pressure scenarios.
- **KIT-001-SC5**: Existing skill graph and JSON/YAML-facing files remain structurally valid.

## Non-goals

- No Jira or Confluence integration in this change.
- No automatic approval of PRD, BDD, or Tech Design.
- No change to existing branch protection policy.

## Open questions

- Whether the team wants an external document sync adapter after this local workflow is adopted.
