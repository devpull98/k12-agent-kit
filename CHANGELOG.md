# Changelog

Theo dõi thay đổi của kit `uniclass-workflow`. Format theo `templates/changelog-template.md`.
`sprint-retro` đọc file này để đối chiếu feature ship trong sprint.

## [Unreleased]

## [0.8.0] - 2026-12-21

- Chuẩn hóa cách viết skill cũ theo skill contract chung: purpose, inputs, steps, output, failure recovery và pressure scenarios; bổ sung template và rule để ngăn format mơ hồ quay lại.
- Chuyển orchestration entry point sang `uniclass-mode`, bổ sung playbook PO/Dev/QC, design freeze và solo-dev/hotfix.
- Thêm Codex-native setup qua `AGENTS.md`, `.codex/config.toml` và plugin manifest portable.
- Thêm skill contract và pre-commit firewall chặn comment mang tính prompt/AI-slop nhưng vẫn cho phép comment giải thích constraint hợp lệ.

### Added
- `uniclass-mode`: public orchestration entry point with feature, fast-track, bugfix, hotfix, solo-dev, refactor, performance and QC playbooks; `poteto-mode` remains a router alias only.
- `po-delivery-flow`: điều phối PRD review/refine, BDD, Tech Design và handoff giữa PO/Dev/QC.
- `design-freeze`: checkpoint bắt buộc trước QC, có `freeze.md`, approver và impact review.
- `design_freeze` + `freeze_artifact` trong work item; `validate-context-state.sh` chặn phase `qc` khi chưa freeze.

## [0.7.0] - 2026-12-09

### Added
- Chế độ tự động: rule `_global/autonomy` (`guided` mặc định | `auto`), skill `poteto-mode` phỏng theo pstack. `auto` bỏ bước chờ người duyệt, giữ nguyên test, gate và `git-guard`; luôn dừng trước merge/deploy. Bật bằng `/poteto-mode`, `KIT_AUTONOMY=auto` hoặc `autonomy: auto`.
- CodeGraph tùy chọn: rule `_global/code-navigation`, gắn vào skill; `onboarding` hỏi cài.
- Static analysis: rule `_global/static-analysis`, gate `scripts/validate-static.sh` chạy `static_checks` của project trên file đã đổi.
- Testing: rule `_global/testing-strategy` — chọn loại test theo rủi ro, kiểm test có giết được lỗi không.
- Codebase shape: rule `_global/codebase-shape`, mục "Mẫu code" trong `principles-template`.
- CI GitLab: `templates/ci/gitlab-quality.yml`; `audit-branch-flow.sh` nhận biết GitLab.

### Changed
- `debugging` (kiểm giả định sau 2 fix hỏng), `code-review` (chứng minh điều kiện an toàn), `performance-optimization` (giải thích số đo).

### Fixed
- `hooks/session-start` xuất ~12 KB nên Claude Code cắt còn 2 KB, mất phần lớn `using-kit`. Bỏ phần chép `AGENTS.md`, chỉ trỏ đường dẫn. Hook cũng không còn chết im lặng khi `project-context.yaml` thiếu `test_runner`/`qc_stack`.
- Gate chạy từ plugin kiểm chính kit nên **báo pass giả**; giờ kiểm project đang đứng. Project có thể thấy gate đỏ lần đầu — đó là lỗi trước đây bị che.
- `validate-sdd-gate.sh`: repo dùng `master` chỉ được so với `HEAD~1`; commit `[fast-track]` của người khác trên nhánh gốc làm gate bỏ qua.
- `using-kit`: agent không đọc file trong `requires_rules` vì Skill tool không tự nạp; giờ bắt buộc đọc.

## [0.6.2] - 2026-12-08

### Fixed
- `scripts/validate-sdd-gate.sh` lệch một commit: gate diff `BASE...HEAD`, mà trong hook `commit-msg` thì commit đang tạo **chưa tồn tại** — `HEAD` vẫn là commit trước. Hệ quả: commit thêm code không spec **lọt**, còn commit kế tiếp (thường chỉ sửa doc) lại bị chặn thay. Giờ diff **index** với **merge-base** — index là nội dung sắp commit, merge-base giữ ngữ nghĩa 3 chấm nên thay đổi của người khác trên base không bị tính nhầm. Chạy từ CI thì index trùng `HEAD`, hành vi không đổi.
- `scripts/tests/validate-sdd-gate.test.sh` (mới): 7 ca self-test cho gate — nhánh sạch, code staged không spec, code kèm spec, code đã commit không spec, chỉ đổi doc, `FAST_TRACK=1`, `GOVERNANCE_SKIP=1`. Ca 2 fail trên code cũ.

## [0.6.1] - 2026-12-08

### Added
- `AI_Agent_Context_Engineering_Standard.md` vào repo (lý thuyết nền: rules vs skills vs workflows, progressive disclosure, context budget, vì sao secrets/runtime data không nằm trong rule), link từ bảng Folder map của `AGENTS.md` dưới vai trò **WHY**.
- `rules/_global/context-engineering.mdc` — 24 dòng ràng buộc kiểm chứng được rút từ tài liệu trên: đặt tri thức đúng chỗ (rules/skills/workflows), rule global phải nhỏ, progressive disclosure, skill tham chiếu rule thay vì chép, spec cũng là context, cấm secret/runtime data. `globs` phủ `rules/ skills/ workflows/ agents/ docs/specs/ docs/work/**/plan.md`.
- Rule trên vào `requires_rules` của 5 skill sinh context agent sẽ đọc: `spec-driven-development`, `bdd-specification`, `tech-docs`, `writing-plans`, `writing-skills`.

## [0.6.0] - 2026-12-08

### Added
- Chọn model cho subagent: `model:` mặc định trong frontmatter 9 agent (opus: solution-architect, code-reviewer, security-auditor, orchestrator; sonnet: còn lại); rule `rules/_global/agent-models.mdc` (thứ tự ưu tiên, bảng profile `economy | balanced | quality`, điều chỉnh theo task); mục `agent_models` trong `project-context.yaml`; `executing-plans` + `orchestrator` truyền `model` tường minh theo rule và ghi vào ledger; `onboarding` bước 2b đề xuất profile từ tín hiệu repo rồi hỏi user. Thay cho việc chép agent vào `.claude/agents/` của project chỉ để đổi model.
- Branch flow `master` → `test` (nháp) → `release/*` → `master` + back-merge bắt buộc: `rules/_global/git-safety.mdc`, skill `git-workflow`, `scripts/validate-branch-flow.sh` (trong governance), hook agent `hooks/git-guard` (PreToolUse), CI mẫu `templates/ci/{branch-flow,back-merge}.yml`, self-test `scripts/tests/`.

- `scripts/audit-branch-flow.sh` (+ self-test): audit chỉ-đọc 1 project đã áp dụng branch flow đủ chưa — config, file CI (bắt cả bản `branch-flow.yml` cũ có script injection), hook, drift, mọi nhánh làm việc trên remote chứa code `test`, branch protection qua `gh`. Skill `git-workflow` mục H; QUICKSTART + onboarding dùng làm bước kiểm.

### Removed
- **Bỏ hẳn quy trình traceability** (`scripts/validate-trace.sh`, `skills/trace-validation`, `rules/_global/traceability.mdc`, `templates/trace-template.tsv`, `docs/trace/`, `trace_dir`, route `trace-validation`, phase `trace`, mục Trace trong hook `commit-msg`). File TSV `path::symbol` là bản sao chép tay của cấu trúc code: rename là sai, check "outdated trace" theo mtime làm đỏ commit không đổi behavior, và không ai đọc. Giữ `dev_selftest` / `qc_status` trong `_context.md` — ship gate vẫn là `scripts/validate-context-state.sh`. Coverage BDD ↔ test giờ suy ra từ **SC-ID trong tên test** (`UC-LMS-001-SC1: ...`), grep ra được, không khai báo ở file riêng.

  **Project sync cần làm:** chạy lại `bash scripts/hooks/install-hooks.sh` (hook cũ vẫn gọi `validate-trace.sh`); xoá `docs/trace/`; work item còn `phase: trace` phải đổi sang `qc` (`bash scripts/work.sh set <ID> phase=qc`, hoặc `work.sh migrate` tự map). Field `trace:` thừa trong `_context.md` không gây lỗi, xoá khi tiện.

### Changed
- Kit thành bộ base trung lập: bỏ dữ liệu project khỏi kit (demo `UC-LMS-001`, `src/`, `docs/architecture/trophy-system*`, `docs/principles.md` K12, `docs/modules.yaml`); ví dụ trong rule/skill/template đổi sang domain trung lập (order/payment, `PROJ-123`); `project-context.yaml` để `domains: []`; bỏ đường dẫn máy cá nhân (`e:/k12-agent-kit`) trong docs. Convention riêng project chỉ nằm ở `rules/_examples/`.

### Fixed
- `scripts/lib/work-lib.sh`: `wl_item_dirs` làm `validate-work-items.sh` thoát im lặng (fail) khi `docs/work/` rỗng — mọi project mới đều dính.
- `rules/_global/caching.mdc`: quy tắc cache — cache giá trị ĐÃ transform (parse ở write path, không parse mỗi hit), single-flight chống stampede, negative caching + trần khoá khi khoá đến từ URL, bắt buộc xuất hit/miss ra metrics, phần phụ thuộc thời điểm gọi không được nằm trong cache. Rút từ tối ưu `GET /in-class/items` (k12-product-api): 0 lần JSON.parse cho request sau lần đầu.
- Work-package hygiene v2: Non-goals / Trade-offs / Task Matrix + Verification bắt buộc trong `templates/plan-template.md`; Constraints mirror trong `_context.template.md`.
- Compact-on-DONE: `progress-logging` + `shipping` thu gọn Working notes; `note.md` template tách ephemeral vs RCA.
- `validate-context-state.sh`: enforce Non-goals + Verification trên plan có task; fail nếu Working notes còn nội dung khi `phase` ∈ {ship, done}.

### Changed
- `performance-optimization` + `code-review`: nạp `_global/caching`; perf skill thêm mục "Cache và chi phí parse" + checklist khi thêm cache; router nhận thêm keyword cache/caching/hit ratio/stampede/json parse.
- `rules/_global/performance-baseline.mdc`: dòng cache trỏ sang `_global/caching` thay vì tự mô tả.
- `rules/_global/doc-scoping.mdc`: bảng SoT vs Work Log; relative links bắt buộc; compact-on-DONE.
- Demo `docs/work/UC-LMS-001-teacher-create-assignment/` align template mới (mẫu đúng cho agent copy).

## [0.5.0] - 2026-11-18
Tổ chức tài liệu kiểu "GitHub Issues trong repo" — dựa trên khảo sát 2 project thật (k12-backend-java: 52 package, ~30 không parse được state, 39 `NOJIRA`; k12-product-api).

### Added
- `rules/_global/work-items.mdc` — mô hình work item: ID (Jira key hoặc `<PREFIX>-<NNN>`), frontmatter phẳng có enum (type/status/priority/phase), `modules` theo registry, link `fixes/relates_to/supersedes/prs`, quy ước bug 2 nơi, branch/commit chứa ID.
- `scripts/work.sh` — `new` (cấp ID, slug bỏ dấu), `set` (validate enum, tự `updated/closed`), `index` (board `docs/work/INDEX.md`: đang chạy + stale, bug đang mở, backlog, lịch sử theo module), `list`, `history <module|ID> [--git]`, `migrate [--apply]` (dry-run mặc định; map type/status/module/ngày từ git; gợi ý xử lý `docs/plans/*`, report trong `docs/architecture/`).
- `scripts/validate-work-items.sh` (gắn vào `governance-check.sh`) — frontmatter/enum/ID trùng/module lạ/closed; cấm file mới trong thư mục legacy; WARN stale >14 ngày và `INDEX.md` lỗi thời. `work_items_strict: false` cho giai đoạn migrate.
- `templates/modules.template.yaml`, skill `work-tracker`, route mới.
- Hook `prepare-commit-msg`: tự thêm trailer `Work-Item: <ID>` từ branch `<type>/<ID>-<slug>`.

### Changed
- `templates/_context.template.md`: frontmatter thay state block (ship gate đọc được cả 2). `bug-report-template.md`: heading `## <ID>-B<n>` + `Status/Severity` máy đọc được.
- Skill `progress-logging`, `bug-flow`, `shipping`, `spec-driven-development`, `sprint-retro`, `next-step`, `onboarding`, `using-kit` dùng `work.sh` thay vì sửa tay.
- Hook `route-hint`: chỉ hiện item đang chạy (tối đa 5) + item của branch hiện tại, thay vì mọi package chưa `done`.
- Reference example `UC-LMS-001` chuyển sang frontmatter; thêm `docs/modules.yaml`, `docs/work/INDEX.md`.

### Fixed
- Hook `session-start`/`route-hint` đọc `project-context.yaml`, `docs/work`, `docs/principles.md` từ **plugin root** thay vì project đang mở → nay dùng `CLAUDE_PROJECT_DIR` (fallback plugin root).
- `route-hint` fallback không-jq bẹp xuống dòng.

### ⚠️ BREAKING (consumer)
- `governance-check` thêm gate **Work items**: package thiếu frontmatter / module không có trong `docs/modules.yaml` → FAIL. Lộ trình: tạo `docs/modules.yaml` → `work_items_strict: false` → `bash scripts/work.sh migrate` (duyệt) → `--apply` trên nhánh riêng → bỏ `work_items_strict`.

## [0.4.0] - 2026-11-18
Tham chiếu: obra/superpowers (kỷ luật thực thi) + github/spec-kit (chất lượng spec).

### Added
- Skill `using-kit` — bootstrap "kiểm skill trước mọi hành động", bảng red flags; hook `session-start` nạp sẵn (chạy lại sau compaction).
- Skill `verification-before-completion` — iron law: không tuyên bố xong khi chưa chạy lệnh verify trong message; bảng bằng chứng hợp lệ cho `dev_selftest`/governance.
- Skill `clarify-spec` — quét 10 nhóm ambiguity, ≤5 câu hỏi từng câu một có khuyến nghị, ghi `## Clarifications` vào spec, gỡ marker `[NEEDS CLARIFICATION]`.
- Skill `spec-analyze` — phân tích read-only Brief ↔ BDD ↔ Tech ↔ Plan ↔ principles (6 pass, severity, coverage FR/SC→Task) + requirement-quality checklist.
- Skill `executing-plans` — thực thi plan inline hoặc subagent-driven, review 2 tầng (spec compliance → code quality), status DONE/DONE_WITH_CONCERNS/NEEDS_CONTEXT/BLOCKED, ledger, chọn model.
- Skill `writing-skills` — contract skill của kit + pressure-test (TDD cho skill).
- Script `validate-spec-clarity.sh` (gắn vào `governance-check.sh`): FAIL nếu `docs/specs/**` còn `[NEEDS CLARIFICATION]` ngoài HTML comment; WARN với `docs/work/**`.

### Changed
- Canonical flow: `Brief → clarify → BDD → tech → plan → analyze → executing-plans → review…`; thêm bảng "Kỷ luật xuyên suốt" + failure map cho gate mới.
- `tdd`: iron law (code trước test → xóa), verify RED đúng lý do, bảng rationalization.
- `debugging`: iron law "không sửa khi chưa có root cause"; verify regression test fail-khi-revert.
- `writing-plans`: Principles Check gate, task ID `T0xx`, marker `[P]`, `Covers: FR/SC`, bước 2–5 phút; `on_success` → `spec-analyze`.
- `spec-driven-development`: requirement `FR-xxx`, chỉ WHAT/WHY, marker `[NEEDS CLARIFICATION]` thay vì đoán; `on_success` → `clarify-spec | bdd-specification`.
- `code-review`: review 2 tầng (spec compliance trước, quality sau) + tự verify trước Approve.
- `brainstorming`: hard gate không code trước khi thiết kế được duyệt. `progress-logging`, `shipping`: bắt buộc bằng chứng verify mới.
- Template `spec-template.md` (Requirements, Assumptions, Clarifications), `plan-template.md` (Principles Check, Complexity Tracking, task T0xx/[P]/Covers/Steps).
- Router: 5 route mới; `next-step` lookup table đồng bộ.

### ⚠️ BREAKING (consumer)
- `governance-check.sh` thêm gate **Spec clarity** — spec đã merge còn `[NEEDS CLARIFICATION]` sẽ FAIL. Xử lý: chạy `clarify-spec`, hoặc tạm `GOVERNANCE_SKIP=1`.

## [0.3.0] - 2026-07-06
### Added
- Validate command path trong `validate-skill-graph.sh` (section 5): `commands/*.md` phải trỏ file tồn tại, cấm `.claude/skills/` — chặn tái diễn lỗi command path chết.
- Workflow drift-guard: role-view workflow phải tham chiếu `canonical-flow.md`.
- `CHANGELOG.md` làm input thật cho `sprint-retro`.
- 2 agent persona: `solution-architect` (thiết kế/ADR) và `orchestrator` (điều phối đa domain, delegate qua Task) — tổng 9 persona.

### Changed
- Bump plugin `0.2.0 → 0.3.0`.
- Mỏng hóa 4 role-view workflow (dev/enterprise/qc/feature): bỏ phần flow/gate/failure-map trùng, single-source về `canonical-flow.md`. Sửa drift thật (code-review fail: role-view cũ nói `refactoring`, canonical nói `tdd`).

### ⚠️ BREAKING (consumer)
- **`validate-stack.sh`: thiếu `project-context.yaml` hoặc `stack:` rỗng → FAIL** (trước chỉ WARN). Đóng lỗ hổng onboarding, nhưng **project chưa có `project-context.yaml` sẽ bắt đầu fail `governance-check`**.
  - **Cách xử lý:** tạo `project-context.yaml` ở root (chạy skill `onboarding`), hoặc tạm `GOVERNANCE_SKIP=1`.

### Rollback note
- Trigger rollback: gate `project-context.yaml` chặn nhầm CI/consumer hợp lệ.
- Đã rollback: no. Escape: `GOVERNANCE_SKIP=1`.

## [0.2.0] - 2026-07-06
### Added
- `commands/` ở plugin root: `feature`, `product-discovery` giờ do plugin phân phối (tự tới project cài plugin, hết cần copy tay).
- Reference example đầy đủ vòng đời theo Work Package: `docs/work/UC-LMS-001-teacher-create-assignment/` (ship-ready, governance verify được).
- Wire 4 template trước đây orphan (migration-plan, spike, tech-debt, few-shot) vào skill/router.
- Khai báo `docs/retros/` trong `rules/_global/doc-scoping.mdc`.

### Changed
- Bump plugin `0.1.0 → 0.2.0` để `/plugin update` nhận diện.
- `docs/README.md` + `docs/command-skill-pattern.md` đồng bộ về mô hình Work Package + layout plugin (`skills/`, `commands/` ở root).

### Fixed
- Command `/product-discovery` trỏ path chết `.claude/skills/...` → `skills/product-discovery/SKILL.md`.
- Ref chết `config.yaml` trong `spec-template.md` → `project-context.yaml`.
- Di dời reference example khỏi layout legacy (`docs/bugs|logs|test-plans`) sang `docs/work/` cho khớp rule kit tự enforce.

## [0.1.0] - 2026-07-03
### Added
- Bộ khung Rule / Skill / Workflow + router intent→skill, scoped theo tech stack.
- Governance runtime: `validate-sdd-gate`, `validate-stack`, `governance-check`.
- Enterprise flow, canonical-flow, delivery tracks (standard/fast/hotfix), branch protection hook.
