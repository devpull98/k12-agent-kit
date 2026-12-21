# KIT-001 Plan

## Non-goals / Restrictions

- Không tích hợp Jira/Confluence trong đợt này.
- Không thay đổi branch flow hiện có.
- Không cho agent tự chuyển freeze sang approved nếu thiếu người duyệt.

## Trade-offs

| Quyết định | Chọn | Lý do |
|---|---|---|
| Freeze state | field trong `_context.md` + artifact link | validator đọc được, không cần DB |
| PO workflow | skill điều phối, giữ skill spec/BDD/tech hiện có | tránh duplicate logic |

## Task Matrix

| Task ID | Component | Covers | Status | Verification |
|---|---|---|---|---|
| T1 | PO flow skill/router/workflow | FR-KIT-001, FR-KIT-002, KIT-001-SC1, KIT-001-SC2 | todo | `bash scripts/validate-skill-graph.sh` |
| T2 | Freeze template/state validator | FR-KIT-003, FR-KIT-004, FR-KIT-005, KIT-001-SC3 | todo | `bash scripts/validate-context-state.sh docs/work/KIT-001-po-flow-and-design-freeze/_context.md` |
| T3 | Docs/changelog | KIT-001-SC4, KIT-001-SC5 | todo | `git diff --check` |

## Verification

```bash
bash scripts/validate-skill-graph.sh
bash scripts/validate-context-state.sh docs/work/KIT-001-po-flow-and-design-freeze/_context.md
git diff --check
```
