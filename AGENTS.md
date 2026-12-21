# Framework Kit — Agent Integration Guide

## Folder map

| Folder | Vai trò | Nội dung |
|--------|---------|---------|
| `rules/` | **Static knowledge** — WHAT | Conventions, patterns, baselines. `_global/`, `{stack}/`, `_template/`, `_examples/` |
| `skills/` | **Execution knowledge** — HOW | Quy trình + checklist. Tham chiếu rule qua `requires_rules` |
| `workflows/` | **Navigation** — WHEN & NEXT | `canonical-flow.md` là single source of truth |
| `scripts/` | **Governance runtime** — ENFORCE | validate-sdd-gate, validate-spec-clarity, validate-stack, validate-skill-graph, validate-context-state, validate-branch-flow, validate-static, governance-check, audit-branch-flow |
| `agents/` | **Personas** — WHO | Vai trò và output format |
| `templates/` | **Artifact scaffolds** | Spec, BDD, PR template, ... |
| `router.yaml` | **Intent routing** | intent → skill, strict-first + fallback |
| `project-context.yaml` | **Project config** | Stack, QC stack, domains, paths — copy vào root project |
| [`AI_Agent_Context_Engineering_Standard.md`](AI_Agent_Context_Engineering_Standard.md) | **Lý thuyết nền** — WHY | Vì sao tách rules/skills/workflows, progressive disclosure, context budget. Đọc khi viết/sửa rule hoặc skill |

## Canonical flow (đọc trước mọi task)

**Single source of truth:** `workflows/canonical-flow.md`

```
product-discovery → brainstorming → Product Brief → clarify → BDD → tech-docs → plan → analyze → execute (tdd + review 2 tầng) → review → qc → ship
```

| Spec layer | Skill | Artifact |
|------------|-------|----------|
| Product Brief | spec-driven-development | `docs/specs/modules/<module>/<spec>.md` |
| Behavior | bdd-specification | `docs/specs/bdd/{UC-ID}.feature` |
| System Design | tech-docs | `docs/specs/tech-design/{UC-ID}-tech-design.md` |

## Doc scoping — Work Package (bắt buộc)

**Stable truth** (behavior/contract) ở tầng module: `docs/specs/modules/<module>/`.
**Execution** của mỗi task/bug gom vào **1 folder duy nhất**:

```
docs/modules.yaml          ← registry module (key, PREFIX, code paths)
docs/work/INDEX.md         ← BOARD sinh tự động: đang chạy · bug mở · lịch sử theo module
docs/work/<ID>-<slug>/     ← 1 work item (ID = Jira key hoặc <PREFIX>-<NNN>, cấm NOJIRA)
  _context.md   ← ENTRY POINT — frontmatter = id/type/status/modules/links + state
  plan.md · checklist.md · note.md · bugs.md
```

- Tạo item: `bash scripts/work.sh new <type> <module> "<title>"` · chuyển bước: `work.sh set <ID> status=… phase=…` · board: `work.sh index` · lịch sử: `work.sh history <module|ID> --git` (skill `work-tracker`).
- Agent **chỉ đọc path liệt kê trong `_context.md`**; tra cứu chéo qua `INDEX.md`/`history`, KHÔNG glob package khác hay `docs/plans/`, `docs/notes/`, `docs/logs/` (legacy). Chi tiết: `rules/_global/work-items.mdc`, `rules/_global/doc-scoping.mdc`.
- Plan dùng **Task Matrix + Non-goals + lệnh Verification**; khi DONE thu gọn Working notes (`compact-on-DONE`).

## Governance runtime (bắt buộc trước merge)

```bash
bash scripts/governance-check.sh          # all checks (gồm cả 2 check dưới)
bash scripts/validate-sdd-gate.sh         # code ↔ spec
bash scripts/validate-spec-clarity.sh     # spec không còn [NEEDS CLARIFICATION]
bash scripts/validate-work-items.sh       # frontmatter work item, module registry, cấm file legacy mới
bash scripts/validate-branch-flow.sh      # nhánh không chứa code test; test không thiếu code master
# Ngoài gate (chỉ đọc, chạy khi áp dụng/kiểm định kỳ): bash scripts/audit-branch-flow.sh — project đã áp dụng branch flow đủ chưa
bash scripts/validate-static.sh           # lint/type theo static_checks, trên file đã đổi
bash scripts/validate-stack.sh            # stack rules exist
bash scripts/validate-skill-graph.sh      # router/on_success trỏ tới skill tồn tại (bắt dangling ref)
bash scripts/validate-context-state.sh    # ship gate: state block đủ pass mới ship-ready
bash scripts/validate-no-agent-instruction-comments.sh # chặn comment mang tính prompt/AI-slop
```

## Source comment firewall

Comment hợp lệ được phép khi giải thích business rule, constraint, compatibility, security, performance hoặc workaround không thể hiện rõ bằng code. Agent không được thêm prompt/hướng dẫn cho agent khác, TODO/FIXME/HACK, generated-by marker, commented-out code hoặc comment lặp lại identifier. Pre-commit hook sẽ block các dấu hiệu máy nhận biết được; reviewer quyết định comment hợp lệ có thực sự cần thiết hay không.

Chi tiết escape hatch (fast/hotfix): `rules/_global/governance.mdc`

## Stack rules — dev tự viết per stack

Framework ship **reference stacks** (spring, laravel, golang, nodejs) + **template** (`rules/_template/`). Implement (`tdd`) đọc `rules/_global/solid.mdc` + `rules/_global/clean-code.mdc` — layer đúng chưa đủ; test xanh chưa xong nếu God service, tên mơ hồ, hàm dài, magic number.

**`rules/_examples/`** — Convention cụ thể của từng project thật (không phải rule generic). Ví dụ: `rules/_examples/nodejs-k12-product-api/architecture.mdc` chứa convention riêng của service đó. Agent đọc file này khi làm việc với đúng project đó — không áp dụng chéo sang project khác.

Thêm stack mới:

1. Copy `rules/_template/architecture.mdc` → `rules/{stack}/architecture.mdc`
2. Copy `rules/_template/test-patterns.mdc` → `rules/{stack}/test-patterns.mdc`
3. Set `stack: {stack}` trong `project-context.yaml`
4. Chạy `bash scripts/validate-stack.sh` — phải pass

Project-specific convention (ví dụ k12-product-api) → `docs/principles.md` hoặc `rules/_examples/`, không nhét vào rule generic.

## Cách agent chọn skill

> **Kỷ luật bootstrap (`skills/using-kit`)** — hook session-start nạp sẵn: kiểm skill TRƯỚC mọi hành động; trước mọi tuyên bố "xong/pass" phải chạy `verification-before-completion`.

1. Đọc `router.yaml`, so khớp keyword với intent.
2. 1 route match → dùng skill đó. Nhiều match → loại theo `not_for_skills`.
3. Không match → fallback: quét `skills/*/SKILL.md`, **bắt buộc nêu lý do**.
4. Resolve `{stack}` trong `requires_rules` theo `project-context.yaml`.
5. Nếu `rules/{stack}/` thiếu file → **dừng**, hướng dẫn dev tạo từ `_template/` (không bịa convention).

## Orchestration — bước tiếp theo sau mỗi skill

Mỗi skill khai báo `on_success` và `on_failure` trong frontmatter YAML.
Sau khi skill hoàn thành, agent **chỉ patch state trong frontmatter `_context.md`** qua `bash scripts/work.sh set <ID> status=… phase=… last_skill=… next_skill=…` (tự cập nhật `updated`) rồi đọc `on_success` để biết bước kế — không cần tự đọc lại workflow file. **Không** append recap vào `_context.md`/`plan.md`; nhật ký 1 dòng → `note.md` (`progress-logging`). Chi tiết: `rules/_global/doc-scoping.mdc` § Artifact hygiene.

- **Không chắc bước tiếp theo** → gọi skill `next-step` (hoặc user hỏi "giờ làm gì?")
- **on_success** → skill tiếp theo khi output đạt yêu cầu
- **on_failure** → skill cần quay lại khi output không đạt / gate fail
- **on_skip** → skip skill hiện tại (fast track) và đi thẳng sang đây

> **Hook `git-guard` (PreToolUse — Bash/PowerShell)** chặn lệnh git/gh sai branch flow trước khi chạy (danh sách: `rules/_global/git-safety.mdc` § 6). Bị chặn → làm theo gợi ý trong thông báo hoặc hỏi user; agent không tự tắt guard (`GIT_GUARD=off` chỉ user đặt).
>
> **Hook `route-hint` (UserPromptSubmit)** tự đọc `router.yaml` + work package đang mở, ghim gợi ý skill và `next_skill` vào context mỗi lượt. Đây là tín hiệu tham khảo — **không** thay việc agent kiểm `not_for_skills`. Gate cứng vẫn là script governance.

## Delivery tracks

| Track | Spec pipeline | Governance |
|-------|---------------|------------|
| Standard | Product Brief → BDD → Tech → Plan | Full gate |
| Fast | Plan rút gọn | `[fast-track]` escape SDD gate |
| Hotfix | bug-flow + repro test | `[hotfix]` escape SDD gate |

## Quality signals

- Coverage BDD ↔ test: đặt SC-ID trong **tên test** (ví dụ `UC-LMS-001-SC1: ...`) — suy ra bằng grep, không khai báo ở file riêng.
- `dev_selftest` (dev, bắt buộc `pass`) vs `qc_status` (tester, `pass` hoặc `na`; bật `REQUIRE_QC=1` để bắt buộc `pass`) — lưu trong **`_context.md`**. Ship gate: `scripts/validate-context-state.sh`.

## Nguyên tắc bất biến

- AI Agent **TUYỆT ĐỐI KHÔNG** được chủ động commit hoặc đẩy mã nguồn trực tiếp lên các nhánh bảo vệ (`master`, `main`, `test`). Mọi thay đổi bắt buộc phải được thực hiện trên nhánh mới **tạo từ `master`** và đưa qua Pull Request. `test` là nhánh nháp — không bao giờ merge `test` lên `master` hay vào nhánh feature; sau mỗi lần `master` đổi phải back-merge `master` → `test` (`rules/_global/git-safety.mdc`, skill `git-workflow`).
- Rule không chứa workflow/step-by-step.
- Skill không hardcode convention — luôn qua `requires_rules`.
- Workflow không chứa logic theo stack — tham chiếu `canonical-flow.md`.
- Script governance là source of truth cuối — không thay bằng lời hứa trong chat.
- Skill mới chỉ xuất hiện sau session mới.
