# Docs Artifact Guide

Tài liệu trong thư mục này là nguồn sự thật cho quy trình enterprise.
Mô hình doc: **Work Package** (`rules/_global/doc-scoping.mdc`) — 1 task = 1 folder.

## Core files
- `principles.md`: governance của project (MUST/MUST NOT, tracks, quality gates, exception log).

## Stable truth — tầng spec/architecture (behavior/contract/architecture, phẳng)
- `architecture/`: Tài liệu kiến trúc hệ thống và thiết kế module (`system-overview.md`, etc.).
- `specs/modules/<module>/`: Product Brief / behavior contract (`spec-driven-development`).
- `specs/bdd/`: BDD scenarios (`{UC-ID}.feature`).
- `specs/tech-design/`: technical design (`{UC-ID}-tech-design.md`).

## Execution — Work Package (mỗi task/bug gom vào 1 folder)
```
docs/work/<KEY>-<slug>/
  _context.md    ← ENTRY POINT: index + YAML state (≤90 dòng, không nhật ký)
  plan.md        ← writing-plans (viết 1 lần; sau task chỉ tick AC)
  checklist.md   ← task breakdown, mỗi dòng traceable
  note.md        ← progress-logging (1 dòng/task) + SCARV khi ship
  bugs.md        ← bug-flow findings
  test-plan.md   ← qc-automation (optional)
```
- Mẫu package: `templates/_context.template.md`, `templates/plan-template.md` (kit không kèm dữ liệu project nào).
- Sprint-level retro (aggregate nhiều work package): `docs/retros/<sprint-id>.md`.

> **Legacy (deprecated):** `docs/plans/`, `docs/notes/`, `docs/logs/`, `docs/bugs/`, `docs/test-plans/`
> phẳng — chỉ đọc khi migrate. Task mới **chỉ** tạo trong `docs/work/`. Xem bảng mapping trong
> `rules/_global/doc-scoping.mdc`.

## Minimal operating rules
- Thay đổi behavior phải cập nhật spec/BDD trước hoặc cùng lúc code.
- Mọi kịch bản (scenario) trong BDD spec nên có test tương ứng; đặt SC-ID trong tên test để grep ra coverage.
- Chỉ merge khi cả `dev_selftest` và `qc_status` đều pass (ship gate: `scripts/validate-context-state.sh`).

## Suggested naming
- UC IDs: `UC-<domain>-<number>` (ví dụ: `UC-LMS-012`).
- Bug IDs: `BUG-<domain>-<number>` (ví dụ: `BUG-CLUB-004`).
- Work Package: `<JIRA-KEY>-<slug>` (không có Jira → `NOJIRA-<slug>`).

## Ownership
- Tech Lead/PO: duy trì `principles.md` và phê duyệt ngoại lệ.
- Dev: duy trì `specs/`, `tech-design/`, `work/<ID>/note.md`, cập nhật `dev_selftest` trong `_context.md`.
- Tester: duy trì `work/<ID>/test-plan.md`, `work/<ID>/bugs.md`, cập nhật `qc_status` trong `_context.md`.
