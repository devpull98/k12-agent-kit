# KIT-002 Plan

## Non-goals / Restrictions

- Không copy pstack nguyên bộ.
- Không bỏ governance.
- Không merge/deploy tự động.

## Task Matrix

| Task ID | Component | Covers | Status | Verification |
|---|---|---|---|---|
| T1 | uniclass-mode skill/playbooks | FR-KIT-006, FR-KIT-007, KIT-002-SC2 | done | structural skill check |
| T2 | router/alias/agent | FR-KIT-008, FR-KIT-009, KIT-002-SC1, KIT-002-SC3 | done | route and agent reference check |
| T3 | docs/changelog | KIT-002-SC4 | done | `git diff --check` |

## Verification

```bash
bash scripts/validate-skill-graph.sh
git diff --check
```
